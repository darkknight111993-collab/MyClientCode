// Resolved unknowns from CodeMatrix/game_state_interaction_audit_matrix.md
// Verified via IDA Pro MCP on AnalizeVNClient/ca_unpacked.exe.i64 (session 8e1ad168)

// 0xC34CAC (CGOBomber::vftable + 704) -> 0x005A6128 (u32le = 5923112)
int __thiscall sub_5A6128(_DWORD *this)
{
  int v1; // edi

  v1 = 3; /*0x5a612c*/
  if ( sub_5A5993() ) /*0x5a612f*/
    return 0; /*0x5a6138*/
  if ( (*(int (__thiscall **)(_DWORD *))(this[381] + 148))(this + 381) && sub_59C555(this) >= 0 ) /*0x5a6157*/
    return 1; /*0x5a615b*/
  if ( sub_59C878(this) ) /*0x5a6160*/
    return 2; /*0x5a616b*/
  return v1; /*0x5a616e*/
}

// 0x00715E1B (caller of sub_705AF4 / sub_712006)
void __thiscall sub_715E1B(_DWORD *this, int a2, int a3)
{
  char v4; // al
  int v5; // [esp+0h] [ebp-8h]
  int v6; // [esp+4h] [ebp-4h]

  v4 = sub_414543((int)(this + 5540)); /*0x715e28*/
  sub_413F32(this + 5540, v4 + 1); /*0x715e35*/
  if ( !(sub_414543((int)(this + 5500)) % 50) ) /*0x715e49*/
    sub_705AF4(); /*0x715e57 -> jmp 0x132171E (segment ________, VM/packer)*/
  if ( sub_6FFFE2(this) && !(sub_414543((int)(this + 5500)) % 10) ) /*0x715e76*/
    sub_712006(); /*0x715e7e -> jmp 0x1329638 (segment ________, VM/packer)*/
  sub_705D23(v5, v6); /*0x715e85*/
}

// 0x00705AF4: push ebp; mov ebp, esp; sub esp, 18h; push esi; mov esi, ecx; jmp near ptr word_132171E
// 0x00712006: push ebp; mov ebp, esp; sub esp, 10h; push esi; mov esi, ecx; jmp near ptr dword_1329638
// Both target addresses are inside the protected/packer segment ________ with no static function code in IDA.
// Keep Callable stub + # TODO_VERIFY in Client/sim/game_stage.gd.
