#pragma once
#include <stdint.h>

// Offsets verified in IDA Pro (ca_unpacked.exe.i64)
enum {
    MON_ATTACK_GAGE_BAR_WIDTH = 82, // 0x0075BDC9
    MON_BASIC_GAGE_BAR_WIDTH  = 38, // 0x0075F0C5
    GAGE_BAR_FILL_OFFSET_X    = 2,  // 0x0075DEE4
    GAGE_BAR_FILL_OFFSET_Y    = 2,  // 0x0075DEE7
    GAGE_BAR_FRAME_BG         = 0,  // 86x11 in BM00_gagebar
    GAGE_BAR_FRAME_ANGER      = 1,  // 1x7 slice when hp <= anger_hp
    GAGE_BAR_FRAME_NORMAL     = 2,  // 1x7 slice when hp > anger_hp
    MON_STATE_DIE             = 1,  // 0x0075E0C1
};

// Strings from .rdata:
//   0xC5B88C: "Monster/BM00_gagebar"
//   0xC5BB18: "Monster/mon_gagebar"

// Field offsets on CGONpcBasicMon / CGONpcAttackMon:
//   +0x438 (this[270]): hp (obfuscated int via sub_414543)
//   +0x444 (this[273]): max_hp
//   +0x450 (this[276]): gage_bar_sprite*
//   +0x458 (this[278]): gage_bar_pos (x, y)
//   +0x460 (this[280]): gage_bar_width
//   +0x46C (this[283]): anger_hp
//   +0x478 (this[286]): gage_bar_enabled flag
