"""Reusable emu-mcp fixture for sub_797F6A (bomb blast ray + recursive chain explosion via sub_79739E).

Every struct offset and global below is verified directly against
AnalizeVNClient/ca_unpacked.exe.i64 via IDA Pro MCP.

Offset provenance:
  CGridMan (this):
    +0x04  cells_ptr        sub_793CED (0x793d0f): this[1] + 52 * (x + y * this[3])
    +0x08  bomb_list_man    sub_79739E (0x7973c1, 0x7973fe), sub_797F6A (0x797fcf, 0x797fde)
    +0x0C  width            sub_793CC7 (0x793cdd), sub_793CED (0x793d0f)
    +0x10  height           sub_793CC7 (0x793ce8)
    +0x2C  special_set      sub_79739E (0x7973e6): std::set<Cell*> header at (this + 44)

  Cell (sizeof = 0x34 = 52 bytes):
    +0x00  x                sub_7938C8 (0x7938cb)
    +0x04  y                sub_7938C8 (0x7938d0)
    +0x08  blast_tag        sub_793B89 (0x793b96): cell[2] = a5
    +0x0C  tile_type        sub_7939B3 (0x7939b6), sub_7939B7 (0x7939bd)
                            0=empty, 1=wall, 2=destructible block, 3=multi-HP block, 4=solid
    +0x10  pass_flags       sub_793999 (0x7939af): (cell[4] & (0x100 << dir)) != 0
    +0x14  ground_flag      sub_793B15 (0x793b18), sub_793B08 (0x793b0e)
    +0x18  item_id          sub_7939C8 (0x7939ce): set to -1 on blast of empty cell
    +0x2C  block_hp         sub_793B89 (0x793bc6..0x793bd8): decremented when tile_type == 3

  Bomb (sizeof >= 0x18 = 24 bytes):
    +0x00  x                sub_793677 (0x7936a9)
    +0x04  y                sub_793677 (0x7936ac)
    +0x08  bomb_id          sub_793677 (0x79369d), sub_79739E (0x7973fe)
    +0x14  power            sub_79739E (0x7973c9): flame radius (caller passes power - 1)

  BombListMan (this->bomb_list_man):
    +0x00  active_head      sub_7934E3 (0x7934eb), sub_793677 (0x793687): std::list<Bomb*>::_Myhead
    +0x04  active_size      sub_79351A (0x793541): std::list<Bomb*>::_Mysize
    +0x0C  done_head        sub_7934B4 (0x7934d9): secondary std::list<Bomb*>::_Myhead
    List node (12 bytes):   {next, prev, Bomb*}

  MSVC std::set<Cell*> (header + 20-byte RB-tree node):
    hdr+0x04  _Myhead       sub_797088 (0x797090), sub_794FAD (0x794fb0)
    hdr+0x08  _Mysize       sub_795C13 (0x795c1b, 0x795c3d)
    node+0x00 _Left         node+0x04 _Parent   node+0x08 _Right
    node+0x0C _Myval        node+0x10 _Color (0=red, 1=black)   node+0x11 _Isnil (1=sentinel)

  Globals:
    0x00EA5728  dword_EA5728  grid width stride (sub_793934, sub_79394A, sub_79396B)
    0x00EA5738  dword_EA5738  Bomb** parallel grid array
    0x00EA5734  dword_EA5734  uint32* parallel grid array cleared in sub_79394A
    0x00EA575C  dword_EA575C  lazy init flag for dir table 0x00EA573C..0x00EA5758
"""

from __future__ import annotations

import json
import struct
from pathlib import Path
from typing import Any

from emu_mcp.engine import Engine

BINARY_PATH = Path(r"AnalizeVNClient\ca_unpacked.exe")
GOLDEN_OUT = Path(r"Client\tests\golden\sub_797f6a.json")

# Code addresses from IDA
ADDR_SUB_797F6A = 0x00797F6A
ADDR_NEW = 0x009DBE57      # operator new(size) __cdecl
ADDR_DELETE = 0x009DADB6   # operator delete(ptr) __cdecl

# Global addresses from IDA
GLOB_STRIDE = 0x00EA5728
GLOB_BOMB_AUX = 0x00EA5734
GLOB_BOMB_GRID = 0x00EA5738

# Synthetic memory map inside emulator
BASE_GRID = 0x20000000
BASE_CELLS = 0x20001000
BASE_BOMB_GRID = 0x20004000
BASE_BOMB_AUX = 0x20005000
BASE_BLM = 0x20006000
BASE_LIST_ACTIVE_HEAD = 0x20006100
BASE_LIST_DONE_HEAD = 0x20006200
BASE_LIST_NODES = 0x20006400
BASE_BOMBS = 0x20007000
BASE_SPECIAL_SENTINEL = 0x20008000
BASE_SPECIAL_NODES = 0x20008040
BASE_OUT_SET = 0x20008100
BASE_OUT_SENTINEL = 0x20008200
BASE_STACK_TOP = 0x20010400
RET_SENTINEL = 0xDEADB000
BASE_HEAP_CURSOR = 0x20020000
BASE_HEAP_POOL = 0x20020100

CELL_SIZE = 52
PASS_ALL_DIRS = 0x0F00  # bits 8,9,10,11 (0x100 << 0..3)


def _w(eng: Engine, sid: str, addr: int, data: bytes) -> None:
    eng.dispatch("write_memory", {"session_id": sid, "address": hex(addr), "data_hex": data.hex()})


def _r(eng: Engine, sid: str, addr: int, size: int) -> bytes:
    res = eng.dispatch("read_memory", {"session_id": sid, "address": hex(addr), "size": size})
    return bytes.fromhex(res["hex"])


def _u32(eng: Engine, sid: str, addr: int) -> int:
    return struct.unpack("<I", _r(eng, sid, addr, 4))[0]


def install_heap_stubs(eng: Engine, sid: str) -> None:
    """Install native x86 bump allocator at operator new (0x009DBE57) and no-op at delete."""
    # mov eax, [BASE_HEAP_CURSOR]
    # mov ecx, [esp+4]
    # add ecx, 15
    # and ecx, 0xFFFFFFF0
    # add ecx, eax
    # mov [BASE_HEAP_CURSOR], ecx
    # ret
    new_stub = (
        b"\xa1" + struct.pack("<I", BASE_HEAP_CURSOR)
        + b"\x8b\x4c\x24\x04"
        + b"\x83\xc1\x0f"
        + b"\x83\xe1\xf0"
        + b"\x01\xc1"
        + b"\x89\x0d" + struct.pack("<I", BASE_HEAP_CURSOR)
        + b"\xc3"
    )
    del_stub = b"\x33\xc0\xc3"  # xor eax, eax; ret
    _w(eng, sid, ADDR_NEW, new_stub)
    _w(eng, sid, ADDR_DELETE, del_stub)


def init_rb_set(eng: Engine, sid: str, hdr_addr: int, sentinel_addr: int) -> None:
    """Initialize an empty MSVC std::set<Cell*> header + sentinel node."""
    # sentinel: left=parent=right=self, val=0 (+0x0C), color=1 (+0x10), isnil=1 (+0x11)
    sentinel = struct.pack("<IIII", sentinel_addr, sentinel_addr, sentinel_addr, 0) + b"\x01\x01\x00\x00"
    _w(eng, sid, sentinel_addr, sentinel)
    # header: +0x00 unused, +0x04 _Myhead, +0x08 _Mysize
    _w(eng, sid, hdr_addr, struct.pack("<III", 0, sentinel_addr, 0))


def read_rb_set(eng: Engine, sid: str, hdr_addr: int) -> list[int]:
    """Read all values stored in an MSVC std::set<Cell*> via in-order traversal."""
    head = _u32(eng, sid, hdr_addr + 4)
    size = _u32(eng, sid, hdr_addr + 8)
    root = _u32(eng, sid, head + 4)
    values: list[int] = []

    def walk(node: int, seen: set[int]) -> None:
        if node == 0 or node == head or node in seen:
            return
        seen.add(node)
        data = _r(eng, sid, node, 20)
        left, _parent, right, val = struct.unpack("<IIII", data[:16])
        isnil = data[17]
        if isnil:
            return
        walk(left, seen)
        values.append(val)
        walk(right, seen)

    walk(root, set())
    assert len(values) == size, f"RB-tree traversal count {len(values)} != _Mysize {size}"
    return values


def populate_rb_set(eng: Engine, sid: str, hdr_addr: int, sentinel_addr: int, node_base: int, values: list[int]) -> None:
    """Populate an MSVC std::set<Cell*> header + sorted values as a valid left-skewed black RB-tree."""
    vals = sorted(set(values))
    if not vals:
        init_rb_set(eng, sid, hdr_addr, sentinel_addr)
        return
    # Build a simple valid BST with black nodes (sufficient for lookup/iteration; sub_79739E only reads special_set).
    node_addrs = [node_base + i * 24 for i in range(len(vals))]
    for i, val in enumerate(vals):
        addr = node_addrs[i]
        parent = node_addrs[i - 1] if i > 0 else sentinel_addr
        left = sentinel_addr
        right = node_addrs[i + 1] if i + 1 < len(vals) else sentinel_addr
        _w(eng, sid, addr, struct.pack("<IIII", left, parent, right, val) + b"\x01\x00\x00\x00")
    # sentinel: _Left=min, _Parent=root, _Right=max, _Color=1, _Isnil=1
    _w(eng, sid, sentinel_addr, struct.pack("<IIII", node_addrs[0], node_addrs[0], node_addrs[-1], 0) + b"\x01\x01\x00\x00")
    _w(eng, sid, hdr_addr, struct.pack("<III", 0, sentinel_addr, len(vals)))


def setup_scenario(
    eng: Engine,
    sid: str,
    width: int,
    height: int,
    tiles: dict[tuple[int, int], dict[str, int]],
    bombs: list[dict[str, int]],
    special_set_xy: list[tuple[int, int]] | None = None,
) -> None:
    """Populate grid, cells, bomb arrays, BombListMan, sets, and bump heap cursor."""
    _w(eng, sid, BASE_HEAP_CURSOR, struct.pack("<I", BASE_HEAP_POOL))
    _w(eng, sid, BASE_HEAP_POOL, b"\x00" * 0x400)

    # Grid cells
    cells_buf = bytearray(CELL_SIZE * width * height)
    for y in range(height):
        for x in range(width):
            idx = x + y * width
            off = idx * CELL_SIZE
            t = tiles.get((x, y), {})
            struct.pack_into("<I", cells_buf, off + 0x00, x)
            struct.pack_into("<I", cells_buf, off + 0x04, y)
            struct.pack_into("<I", cells_buf, off + 0x08, t.get("blast_tag", 0))
            struct.pack_into("<I", cells_buf, off + 0x0C, t.get("tile_type", 0))
            struct.pack_into("<I", cells_buf, off + 0x10, t.get("pass_flags", PASS_ALL_DIRS))
            struct.pack_into("<I", cells_buf, off + 0x14, t.get("ground_flag", 0))
            struct.pack_into("<I", cells_buf, off + 0x18, t.get("item_id", 0))
            struct.pack_into("<I", cells_buf, off + 0x2C, t.get("block_hp", 0))
    _w(eng, sid, BASE_CELLS, bytes(cells_buf))

    # Parallel bomb grid + aux grid
    bomb_grid = [0] * (width * height)
    bomb_aux = [0] * (width * height)

    # Active std::list<Bomb*> circular doubly-linked list
    list_node_addrs = [BASE_LIST_NODES + i * 16 for i in range(len(bombs))]
    for i, b in enumerate(bombs):
        bomb_addr = BASE_BOMBS + i * 32
        bx, by = b["x"], b["y"]
        bomb_grid[bx + by * width] = bomb_addr
        _w(eng, sid, bomb_addr, struct.pack("<IIIIII", bx, by, b["id"], 0, 0, b["power"]))
        nxt = list_node_addrs[i + 1] if i + 1 < len(bombs) else BASE_LIST_ACTIVE_HEAD
        prv = list_node_addrs[i - 1] if i > 0 else BASE_LIST_ACTIVE_HEAD
        _w(eng, sid, list_node_addrs[i], struct.pack("<III", nxt, prv, bomb_addr))

    if bombs:
        active_head = struct.pack("<III", list_node_addrs[0], list_node_addrs[-1], 0)
    else:
        active_head = struct.pack("<III", BASE_LIST_ACTIVE_HEAD, BASE_LIST_ACTIVE_HEAD, 0)
    _w(eng, sid, BASE_LIST_ACTIVE_HEAD, active_head)
    _w(eng, sid, BASE_LIST_DONE_HEAD, struct.pack("<III", BASE_LIST_DONE_HEAD, BASE_LIST_DONE_HEAD, 0))

    # BombListMan: +0x00 active_head, +0x04 active_size, +0x0C done_head
    _w(eng, sid, BASE_BLM, struct.pack("<IIII", BASE_LIST_ACTIVE_HEAD, len(bombs), 0, BASE_LIST_DONE_HEAD))

    # Globals
    _w(eng, sid, BASE_BOMB_GRID, struct.pack(f"<{len(bomb_grid)}I", *bomb_grid))
    _w(eng, sid, BASE_BOMB_AUX, struct.pack(f"<{len(bomb_aux)}I", *bomb_aux))
    _w(eng, sid, GLOB_STRIDE, struct.pack("<I", width))
    _w(eng, sid, GLOB_BOMB_GRID, struct.pack("<I", BASE_BOMB_GRID))
    _w(eng, sid, GLOB_BOMB_AUX, struct.pack("<I", BASE_BOMB_AUX))

    # CGridMan header + special_set at BASE_GRID + 0x2C
    _w(eng, sid, BASE_GRID, struct.pack("<IIIII", 0, BASE_CELLS, BASE_BLM, width, height))
    special_ptrs = [cell_addr(width, x, y) for x, y in (special_set_xy or [])]
    populate_rb_set(eng, sid, BASE_GRID + 0x2C, BASE_SPECIAL_SENTINEL, BASE_SPECIAL_NODES, special_ptrs)
    init_rb_set(eng, sid, BASE_OUT_SET, BASE_OUT_SENTINEL)


def cell_addr(width: int, x: int, y: int) -> int:
    return BASE_CELLS + CELL_SIZE * (x + y * width)


def run_case(eng: Engine, sid: str, case: dict[str, Any]) -> dict[str, Any]:
    w, h = case["width"], case["height"]
    special_xy = [tuple(p) for p in case.get("special_set_xy", [])]
    setup_scenario(eng, sid, w, h, case["tiles"], case["bombs"], special_xy)

    start_x, start_y = case["start_xy"]
    start_cell = cell_addr(w, start_x, start_y)
    # __thiscall sub_797F6A(this, cell*, remain_steps, dir, blast_tag, out_set*)  retn 20 (5 args)
    stack = struct.pack(
        "<IIIIII",
        RET_SENTINEL,
        start_cell,
        case["remain_steps"],
        case["dir"],
        case["blast_tag"],
        BASE_OUT_SET,
    )
    _w(eng, sid, BASE_STACK_TOP, stack)
    _w(eng, sid, BASE_STACK_TOP - 0x400, b"\x00" * 0x400)
    eng.dispatch("write_registers", {"session_id": sid, "registers": {
        "eax": "0xffffffff",
        "ecx": hex(BASE_GRID),
        "esp": hex(BASE_STACK_TOP),
    }})
    res = eng.dispatch("emulate_until", {
        "session_id": sid,
        "start": hex(ADDR_SUB_797F6A),
        "stop": hex(RET_SENTINEL),
        "max_instructions": 50000,
    })

    # Inspect state after run
    cells_after = _r(eng, sid, BASE_CELLS, CELL_SIZE * w * h)
    bombs_after = struct.unpack(f"<{w * h}I", _r(eng, sid, BASE_BOMB_GRID, 4 * w * h))
    blasted_cells = []
    remaining_blocks = []
    for y in range(h):
        for x in range(w):
            off = (x + y * w) * CELL_SIZE
            tag = struct.unpack_from("<I", cells_after, off + 0x08)[0]
            ttype = struct.unpack_from("<I", cells_after, off + 0x0C)[0]
            if tag == case["blast_tag"]:
                blasted_cells.append([x, y])
            if ttype in (1, 2, 3, 4):
                remaining_blocks.append({"xy": [x, y], "tile_type": ttype})

    set_ptrs = read_rb_set(eng, sid, BASE_OUT_SET)
    set_xy = []
    for ptr in set_ptrs:
        idx = (ptr - BASE_CELLS) // CELL_SIZE
        set_xy.append([idx % w, idx // w])

    remaining_bombs = [
        [i % w, i // w] for i, ptr in enumerate(bombs_after) if ptr != 0
    ]
    heap_used = _u32(eng, sid, BASE_HEAP_CURSOR) - BASE_HEAP_POOL
    esp_after = res["registers_changed"].get("esp", {}).get("after")

    return {
        "name": case["name"],
        "input": {
            "grid": [w, h],
            "start_xy": [start_x, start_y],
            "remain_steps": case["remain_steps"],
            "dir": case["dir"],
            "blast_tag": case["blast_tag"],
            "tiles_init": {f"{x},{y}": v for (x, y), v in case["tiles"].items()},
            "bombs_init": case["bombs"],
            "special_set_xy": case.get("special_set_xy", []),
        },
        "expected": case["expected"],
        "actual": {
            "blasted_cells": blasted_cells,
            "out_set_cells": set_xy,
            "remaining_blocks": remaining_blocks,
            "remaining_bombs": remaining_bombs,
            "instructions": res["instructions"],
            "pc_after": res["pc"],
            "esp_after": esp_after,
            "heap_bytes_used": heap_used,
            "fault": res["fault"],
        },
    }


def main() -> None:
    eng = Engine()
    info = eng.ida_sync_from_idb(binary_path=str(BINARY_PATH), arch="x86")
    sid = info["session_id"]
    install_heap_stubs(eng, sid)

    # Dir table (verified in sub_794B11): 0=(-1,0), 1=(0,-1), 2=(1,0), 3=(0,1)
    cases = [
        {
            "name": "wall_blocked",
            "width": 5, "height": 4,
            "start_xy": [1, 1], "remain_steps": 3, "dir": 2, "blast_tag": 77,
            "tiles": {(2, 1): {"tile_type": 1}},
            "bombs": [],
            "expected": {
                "blasted_cells": [[1, 1]],
                "out_set_cells": [],
                "remaining_bombs": [],
            },
        },
        {
            "name": "block_broken",
            "width": 5, "height": 4,
            "start_xy": [1, 1], "remain_steps": 3, "dir": 2, "blast_tag": 88,
            "tiles": {(2, 1): {"tile_type": 2}},
            "bombs": [],
            "expected": {
                "blasted_cells": [[1, 1]],
                "out_set_cells": [[2, 1]],
                "remaining_bombs": [],
            },
        },
        {
            "name": "chain_explosion",
            "width": 5, "height": 4,
            "start_xy": [0, 1], "remain_steps": 2, "dir": 2, "blast_tag": 99,
            "tiles": {(1, 2): {"tile_type": 2}},
            "bombs": [{"x": 1, "y": 1, "id": 101, "power": 2}],
            "expected": {
                "blasted_cells": [[1, 0], [0, 1], [1, 1], [2, 1], [3, 1]],
                "out_set_cells": [[1, 2]],
                "remaining_bombs": [],
            },
        },
        {
            "name": "map_edge",
            "width": 5, "height": 4,
            "start_xy": [3, 1], "remain_steps": 5, "dir": 2, "blast_tag": 55,
            "tiles": {},
            "bombs": [],
            "expected": {
                "blasted_cells": [[3, 1], [4, 1]],
                "out_set_cells": [],
                "remaining_bombs": [],
            },
        },
        {
            "name": "multi_hp_block_type3",
            "width": 5, "height": 4,
            "start_xy": [1, 1], "remain_steps": 3, "dir": 2, "blast_tag": 66,
            "tiles": {(2, 1): {"tile_type": 3, "block_hp": 2}},
            "bombs": [],
            "expected": {
                "blasted_cells": [[1, 1]],
                "out_set_cells": [[2, 1]],
                "remaining_bombs": [],
            },
        },
        {
            "name": "special_set_non_empty",
            "width": 5, "height": 4,
            "start_xy": [0, 1], "remain_steps": 2, "dir": 2, "blast_tag": 44,
            "tiles": {(3, 2): {"tile_type": 2}},
            "bombs": [
                {"x": 1, "y": 1, "id": 201, "power": 1},
                {"x": 3, "y": 3, "id": 202, "power": 1},
            ],
            "special_set_xy": [[1, 1], [3, 3]],
            "expected": {
                # Bomb at (1,1) power=1 (remain=0) blasts (1,1) + (0,1),(1,0),(2,1),(1,2)
                # Caller starts at (0,1) remain=2 -> (1,1) remain=1 -> (2,1) remain=0 (stops before (3,1))
                # special_set also detonates (3,3) with remain=0 -> blasts (3,3) + (2,3),(4,3) and hits block (3,2) -> out_set
                "blasted_cells": [[1, 0], [0, 1], [1, 1], [2, 1], [1, 2], [2, 3], [3, 3], [4, 3]],
                "out_set_cells": [[3, 2]],
                "remaining_bombs": [],
            },
        },
    ]

    results = []
    all_ok = True
    for c in cases:
        r = run_case(eng, sid, c)
        exp, act = r["expected"], r["actual"]
        match = (
            act["pc_after"] == hex(RET_SENTINEL)
            and act["esp_after"] == hex(BASE_STACK_TOP + 24)
            and act["blasted_cells"] == exp["blasted_cells"]
            and act["out_set_cells"] == exp["out_set_cells"]
            and act["remaining_bombs"] == exp["remaining_bombs"]
        )
        r["match"] = match
        all_ok = all_ok and match
        print(
            f"{r['name']}: match={match} insns={act['instructions']} "
            f"heap={act['heap_bytes_used']}B blasted={act['blasted_cells']} "
            f"set={act['out_set_cells']} bombs_left={act['remaining_bombs']}"
        )
        results.append(r)

    GOLDEN_OUT.write_text(json.dumps({
        "binary": str(BINARY_PATH).replace("\\", "/"),
        "function": "sub_797F6A",
        "address": hex(ADDR_SUB_797F6A),
        "recursive_callee": "sub_79739E (0x79739e)",
        "heap_stubs": {
            "operator_new": hex(ADDR_NEW),
            "operator_delete": hex(ADDR_DELETE),
        },
        "all_match": all_ok,
        "cases": results,
    }, indent=2) + "\n", encoding="utf-8")
    raise SystemExit(0 if all_ok else 1)


if __name__ == "__main__":
    main()
