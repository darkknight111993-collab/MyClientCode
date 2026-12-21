#ifndef AI_GRID_MAN_TYPES_H
#define AI_GRID_MAN_TYPES_H

// ===== CGridMan (76 B, vtable 0x00C61288, ctor sub_799BB2, dtor sub_799C10) =====
//   this[0]  (+0x00): vftable*
//   this[1]  (+0x04): map/owner helper
//   this[2]  (+0x08): bomb list container (BombEntry 24 B)
//   this[3]  (+0x0C): int cols (width in tiles, 40px each)
//   this[4]  (+0x10): int rows (height in tiles, 40px each)
//   this[5]  (+0x14): uint32 danger_version / revision counter
//   this[6]  (+0x18): CPlayMap* / raw tile map ptr
//   this[7..10]:  danger cell set
//   this[11..14]: linked/domino cell set
//   this[15..17]: 0x67 (103) bucket spatial/hash table

// Global flat arrays used by CGridNode helpers:
//   dword_EA5728: int cols
//   dword_EA5734: uint32* danger_tick   (indexed by x + cols * y)
//   dword_EA5738: BombEntry** bomb_at   (indexed by x + cols * y; non-zero = bomb present)

// ===== CGridNode (12+ dwords, 48+ B) =====
//   this[0]  (+0x00): int x
//   this[1]  (+0x04): int y
//   this[2]  (+0x08): uint32 last_blast_tick
//   this[3]  (+0x0C): int block_kind (0=ground, 1=static, 2=box, 3=multi_hp_box, 4=obstacle)
//   this[5]  (+0x14): int tile_sub_flag (2=hazard_tile, 4=no_bomb_tile)
//   this[6]  (+0x18): int item_id (-1 = none)
//   this[11] (+0x2C): int box_hp (-1 = indestructible)

// ===== BombEntry (24 B, ctor sub_794ADC) =====
//   this[0]: int x
//   this[1]: int y
//   this[2]: int owner_id
//   this[3]: int bomb_id
//   this[4]: uint32 explode_tick
//   this[5]: int power

// ===== Direction table (sub_794B11, dword_EA573C..dword_EA5758) =====
//   DIR_LEFT  = 0 -> (-1,  0)
//   DIR_UP    = 1 -> ( 0, -1)
//   DIR_RIGHT = 2 -> ( 1,  0)
//   DIR_DOWN  = 3 -> ( 0,  1)
//   opposite_dir(d) = (d + 2) % 4  (sub_793D20)

// ===== Verified tick / geometry / search constants =====
#define GRID_TILE_PX              40   // pixel width/height per tile
#define GRID_ACTIVE_FLAME_TICKS   26   // 0x1A: cur_tick < last_blast_tick + 26
#define GRID_DANGER_LEAVE_TICKS   40   // 0x28: leave_tick > danger_tick + 40
#define GRID_DANGER_REMAIN_TICKS  70   // 0x46: danger_tick - cur_tick + 70
#define GRID_HAZARD_PENALTY       1000 // tile_sub_flag == 2 penalty
#define GRID_FLAME_PENALTY_MULT   5    // 5 * (last_blast_tick - enter_tick + 26)
#define GRID_SAFE_BOMB_BFS_LIMIT  20   // 0x14 (sub_799014)
#define GRID_REACHABLE_BFS_LIMIT  40   // 0x28 (sub_79A866)
#define GRID_SURROUND_RADIUS      2    // 5x5 scan (sub_796297)
// Hitbox danger threshold (sub_798E02): danger_area >= 2 * rect.w * rect.h / 3 (320 for 32x15)

#endif
