// Verified struct offsets & .rdata tables from AnalizeVNClient/ca_unpacked.exe (IDA MCP + pefile)

// CGOBomber offsets relevant to absorbed/held CGOFieldItem & CGOCharDecoratorSet:
//   +1576 (this[394])  : slot/team index (checked >= 0 in sub_5A7112 / sub_5A6410)
//   +7244 (this[1811]) : embedded CGOCharDecoratorSet
//   +9332 (this[2333]) : flag checked by sub_594D4A (Godot: emotion_block_flag; exact C++ name [UNKNOWN])
//   +9340 (this[2335]) : held item id (-1 = none; drawn by sub_59900F)
//   +9344 (this[2336]) : absorbed item pop flag (checked by sub_594DAF / set by sub_594866)
//   +9840 (this[2460]) : held item queue count (decremented in sub_598F08)
//   +9892 (this[2473]) : absorbed item anim frame (0..8 active, cleared when == 9)
//   +9896 (this[2474]) : absorbed CGOFieldItem* (0 = none)

// CGOFieldItem offsets:
//   +188 (this[47]) : sprite/template handle (returned by sub_5B590C)
//   +240 (this[60]) : absorbed direction index 0..3 (returned by sub_5B58E1)

// CGOCharDecorator (base of CGOCharDecoratorFollower, stride 212 B):
//   +28  (this[7])   : is_valid (int via sub_414543)
//   +144             : active/initialized byte
//   +148 (this[37])  : dir_state (int)
//   sub_5C37ED(tpl, state): 1 -> DrawBack (sub_5A96B1), 0 -> DrawFront (sub_5A9601)

// CGOCharDecoratorSet (sub_5AA2F4):
//   +8    : CGOCharDecoratorFollower slots[9] (stride 212 B)
//   +1916 : enabled byte (init 1)

// .rdata tables in AnalizeVNClient/ca_unpacked.exe (index = frame + 9 * dir, dir 0..3, frame 0..8):
//   byte_E2E8E8  @ 0x00E2E8E8 (4x9 uint8)  : 1 = behind body, 0 = front of body
//     dir 0: [1, 1, 1, 1, 1, 0, 0, 0, 0]
//     dir 1: [1, 1, 1, 1, 1, 1, 1, 1, 1]
//     dir 2: [1, 1, 1, 1, 1, 0, 0, 0, 0]
//     dir 3: [1, 1, 1, 1, 1, 0, 0, 0, 0]
//   byte_E2E8C4  @ 0x00E2E8C4 (4x9 uint8)  : 1 = sub_A270D0 translucent (alpha 153/255), 0 = sub_A270C0 opaque (alpha 255)
//     dir 0: [1, 1, 1, 1, 1, 1, 1, 0, 0]
//     dir 1: [1, 1, 1, 1, 1, 1, 1, 1, 1]
//     dir 2: [1, 1, 1, 1, 1, 1, 1, 0, 0]
//     dir 3: [1, 1, 1, 1, 1, 1, 1, 0, 0]
//   dword_E2E810 @ 0x00E2E810 (4x9 int32)  : X offset px added to pos_x
//     dir 0: [12, 12, 12,  5,  5,  -8,  -8, -16, -16]
//     dir 1: [12, 12, 12, 10, 10,   7,   7,   5,   5]
//     dir 2: [12, 12, 12, 13, 13,  20,  20,  27,  27]
//     dir 3: [12, 12, 12, 10, 10,   7,   7,   5,   5]
//   dbl_E2E910   @ 0x00E2E910 (9 double)   : W/H scale per frame 0..8
//     [0.55, 0.55, 0.55, 0.65, 0.65, 0.9, 0.9, 1.0, 1.0]
//   dbl_C34088   @ 0x00C34088 (1 double)   : 0.55 (held item scale in sub_59900F, x+12, y, alpha 153)
