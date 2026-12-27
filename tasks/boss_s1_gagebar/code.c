// Extracted from IDA Pro (AnalizeVNClient/ca_unpacked.exe.i64)
// Addresses:
//   0x0075BD63 CGONpcAttackMon::InitFromScriptInfo
//   0x0075EF83 CGONpcBasicMon::InitFromScriptInfo
//   0x0075E08A CGONpcBasicMon::ShouldDrawGageBar (vtable+380)
//   0x0075DD0D CGONpcBasicMon::DrawGageBar

BOOL __thiscall sub_75E08A(_DWORD *this)
{
  return (*(int (__thiscall **)(_DWORD *))(*this + 88))(this) != 1
      && sub_414543((int)(this + 286))
      && this[276]
      && sub_414543((int)(this + 270)) > 0;
}

int __thiscall sub_75BD63(_DWORD *this, int a2, int *a3)
{
  sub_75EF83((int)this, a2, a3);
  this[359] = a3[59];
  this[365] = a3[66];
  this[366] = a3[67];
  this[367] = a3[68];
  this[368] = a3[69];
  if ( sub_414543((int)(this + 286)) )
  {
    sub_413F32(this + 280, 82);
    this[276] = load_sprite("Monster/BM00_gagebar"); // 0xC5B88C
  }
  this[310] = 0;    // dmg popup x
  this[311] = -177; // dmg popup y
  this[312] = 0;    // crit popup x
  this[313] = -177; // crit popup y
  return set_state(this, 0);
}

// Non-RPG branch of sub_75DD0D (0x0075DE4F..0x0075DF36)
void draw_gage_bar_non_rpg(_DWORD *this, int bg_x, int bg_y)
{
  draw_sprite_frame(this[276], bg_x, bg_y, 0); // frame 0: 86x11 bg
  int width = sub_414543(this + 280);          // 82 (boss) or 38 (basic)
  int hp = sub_414543(this + 270);
  int max_hp = sub_414543(this + 273);
  int fill_px = (int)((double)hp / (double)max_hp * (double)width); // sub_9DC010 (_ftol2_sse)
  if ( fill_px > width || hp == max_hp )
    fill_px = width;
  int fill_x = bg_x + 2; // 0x75DEE4
  int fill_y = bg_y + 2; // 0x75DEE7
  int anger_hp = sub_414543(this + 283);
  int fill_frame = (hp > anger_hp) + 1; // 0x75DEFF..0x75DF09: 2=normal, 1=anger
  for ( int i = 0; i < fill_px; ++i )
    draw_sprite_frame(this[276], fill_x + i, fill_y, fill_frame);
}
