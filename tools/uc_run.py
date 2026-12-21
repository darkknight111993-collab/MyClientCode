"""Chay mot ham x86 32-bit goc bang Unicorn, sinh expected.json.
  pip install unicorn pefile
  python uc_run.py game.exe 0x401000 cases.json expected.json
cases.json: [{"name":"c1", "args":[1,2], "ecx":0,
  "mem":[{"addr":"0x20000000","hex":"01000000"}],
  "read":[{"addr":"0x20000000","len":4}],
  "stubs":{"0x402000":{"ret":4,"pop":0}},
  "iat":{"0xc0f40c":{"ret":0,"pop":8}},
  "ret_float":false,
  "ret_xmm0":false}]
ecx dung cho thiscall. pop = so byte ham bi stub tu don (stdcall), cdecl = 0.
iat dung cho lenh goi gian tiep WinAPI/CRT qua bang IAT (tu dien thunk vao o IAT).
stub tuy chon: "ret_seq":[10,20] (tra lan luot, het thi giu phan tu cuoi);
  "alloc":true (+ "alloc_arg":0 hoac "alloc_reg":"ecx") cap phat 16-byte tu HEAP 0x40000000 (16 MB);
  "realloc":true (old_ptr, new_sz tren stack, copy du lieu cu sang block moi);
  "free":true (no-op tra 0).
ret_float: true doc ST(0) double IEEE-754 vao "ret_float".
ret_xmm0: "f32" | "f64" | true doc XMM0 vao "ret_xmm0".
"""
import json, struct, sys
import pefile
from unicorn import Uc, UcError, UC_ARCH_X86, UC_MODE_32, UC_HOOK_CODE
from unicorn.x86_const import (UC_X86_REG_EAX, UC_X86_REG_ECX,
                               UC_X86_REG_EDX, UC_X86_REG_EBX,
                               UC_X86_REG_ESI, UC_X86_REG_EDI,
                               UC_X86_REG_EIP, UC_X86_REG_ESP,
                               UC_X86_REG_GDTR, UC_X86_REG_CS, UC_X86_REG_DS,
                               UC_X86_REG_ES, UC_X86_REG_SS, UC_X86_REG_FS)

REGS = {"eax": UC_X86_REG_EAX, "ecx": UC_X86_REG_ECX, "edx": UC_X86_REG_EDX,
        "ebx": UC_X86_REG_EBX, "esi": UC_X86_REG_ESI, "edi": UC_X86_REG_EDI}

STACK, DATA, STOP = 0x10000000, 0x20000000, 0x30000000
TEB, GDT, THUNK = 0x31000000, 0x32000000, 0x33000000
HEAP, HEAP_SIZE = 0x40000000, 0x1000000


def page(n):
    return (n + 0xFFF) & ~0xFFF


def _gdt_entry(base, limit, access, flags):
    return struct.pack("<HHBBBB",
                       limit & 0xFFFF,
                       base & 0xFFFF,
                       (base >> 16) & 0xFF,
                       access,
                       ((flags & 0xF) << 4) | ((limit >> 16) & 0xF),
                       (base >> 24) & 0xFF)


def run(pe, func, case):
    mu = Uc(UC_ARCH_X86, UC_MODE_32)
    base = pe.OPTIONAL_HEADER.ImageBase
    img = pe.get_memory_mapped_image()
    mu.mem_map(base, page(max(len(img), pe.OPTIONAL_HEADER.SizeOfImage)))
    mu.mem_write(base, img)
    for addr, size in ((STACK, 0x100000), (DATA, 0x400000), (STOP, 0x1000),
                       (TEB, 0x2000), (GDT, 0x1000), (THUNK, 0x1000),
                       (HEAP, HEAP_SIZE)):
        mu.mem_map(addr, size)
    # Dựng GDT + FS trỏ TEB để hàm C++ có __EH_prolog3 / SEH (fs:[0]) không crash.
    gdt = (b"\x00" * 8
           + _gdt_entry(0, 0xFFFFF, 0x9A, 0xC)
           + _gdt_entry(0, 0xFFFFF, 0x92, 0xC)
           + _gdt_entry(TEB, 0x1FFF, 0x92, 0x4))
    mu.mem_write(GDT, gdt)
    mu.reg_write(UC_X86_REG_GDTR, (0, GDT, len(gdt) - 1, 0))
    mu.reg_write(UC_X86_REG_CS, 0x08)
    mu.reg_write(UC_X86_REG_DS, 0x10)
    mu.reg_write(UC_X86_REG_ES, 0x10)
    mu.reg_write(UC_X86_REG_SS, 0x10)
    mu.reg_write(UC_X86_REG_FS, 0x18)
    mu.mem_write(TEB + 0x00, struct.pack("<I", 0xFFFFFFFF))
    mu.mem_write(TEB + 0x04, struct.pack("<I", STACK + 0x100000))
    mu.mem_write(TEB + 0x08, struct.pack("<I", STACK))
    mu.mem_write(TEB + 0x18, struct.pack("<I", TEB))
    for m in case.get("mem", []):
        mu.mem_write(int(m["addr"], 16), bytes.fromhex(m["hex"]))
    args = case.get("args", [])
    esp = STACK + 0xF0000
    mu.mem_write(esp, struct.pack("<%dI" % (len(args) + 1), STOP,
                                  *[a & 0xFFFFFFFF for a in args]))
    mu.reg_write(UC_X86_REG_ESP, esp)
    mu.reg_write(UC_X86_REG_ECX, case.get("ecx", 0))
    stubs = {int(k, 16): v for k, v in case.get("stubs", {}).items()}
    for idx, (k, v) in enumerate(case.get("iat", {}).items()):
        t = THUNK + idx * 4
        mu.mem_write(int(k, 16), struct.pack("<I", t))
        stubs[t] = v

    heap_ptr = [HEAP]
    allocs = {}
    calls = {}

    def _alloc(sz):
        if sz == 0 or sz > 0x400000:
            sz = 0x1000
        sz = (sz + 15) & ~15
        if heap_ptr[0] + sz > HEAP + HEAP_SIZE:
            raise RuntimeError("het bo nho HEAP")
        ptr = heap_ptr[0]
        heap_ptr[0] += sz
        allocs[ptr] = sz
        return ptr

    def stub(uc, addr, size, _):
        s = stubs.get(addr)
        if s is None:
            return
        sp = uc.reg_read(UC_X86_REG_ESP)
        ret = struct.unpack("<I", uc.mem_read(sp, 4))[0]
        if s.get("alloc"):
            if "alloc_reg" in s:
                sz = uc.reg_read(REGS[s["alloc_reg"].lower()])
            else:
                sz = struct.unpack("<I", uc.mem_read(sp + 4 + 4 * s.get("alloc_arg", 0), 4))[0]
            val = _alloc(sz)
        elif s.get("realloc"):
            old_ptr = struct.unpack("<I", uc.mem_read(sp + 4, 4))[0]
            sz = struct.unpack("<I", uc.mem_read(sp + 8, 4))[0]
            val = _alloc(sz)
            if old_ptr:
                n = min(allocs.get(old_ptr, sz), sz)
                uc.mem_write(val, bytes(uc.mem_read(old_ptr, n)))
        elif s.get("free"):
            val = 0
        elif s.get("ret_seq"):
            seq = s["ret_seq"]
            idx = calls.get(addr, 0)
            calls[addr] = idx + 1
            val = seq[min(idx, len(seq) - 1)]
        else:
            val = s.get("ret", 0)
        uc.reg_write(UC_X86_REG_EAX, val & 0xFFFFFFFF)
        uc.reg_write(UC_X86_REG_ESP, sp + 4 + s.get("pop", 0))
        uc.reg_write(UC_X86_REG_EIP, ret)

    if stubs:
        mu.hook_add(UC_HOOK_CODE, stub)
    mu.emu_start(func, STOP, count=5_000_000)
    if mu.reg_read(UC_X86_REG_EIP) != STOP:
        raise RuntimeError("qua gioi han lenh, ham chua return")
    out = {"name": case["name"], "ret": mu.reg_read(UC_X86_REG_EAX),
           "mem": [bytes(mu.mem_read(int(r["addr"], 16), r["len"])).hex()
                   for r in case.get("read", [])]}
    if case.get("ret_float"):
        mu.mem_write(STOP, b"\xdd\x1c\x24")  # fstp qword ptr [esp]
        mu.emu_start(STOP, STOP + 3, count=0)
        out["ret_float"] = struct.unpack("<d", mu.mem_read(mu.reg_read(UC_X86_REG_ESP), 8))[0]
    if case.get("ret_xmm0"):
        if case["ret_xmm0"] == "f32":
            mu.mem_write(STOP, b"\xf3\x0f\x11\x04\x24")  # movss [esp], xmm0
            mu.emu_start(STOP, STOP + 5, count=0)
            out["ret_xmm0"] = struct.unpack("<f", mu.mem_read(mu.reg_read(UC_X86_REG_ESP), 4))[0]
        else:
            mu.mem_write(STOP, b"\xf2\x0f\x11\x04\x24")  # movsd [esp], xmm0
            mu.emu_start(STOP, STOP + 5, count=0)
            out["ret_xmm0"] = struct.unpack("<d", mu.mem_read(mu.reg_read(UC_X86_REG_ESP), 8))[0]
    return out


def main():
    exe, func, cases, out = sys.argv[1:5]
    pe = pefile.PE(exe)
    results, failed = [], 0
    for c in json.load(open(cases, encoding="utf-8")):
        try:
            results.append(run(pe, int(func, 16), c))
        except (UcError, RuntimeError) as e:
            failed += 1
            if failed == 1:
                print("Loi o case", c["name"], ":", e)
    json.dump(results, open(out, "w"), indent=1)
    print("%d ok, %d loi" % (len(results), failed))
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
