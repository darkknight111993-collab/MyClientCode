#ifndef AI_GOAL_EVALUATORS_TYPES_H
#define AI_GOAL_EVALUATORS_TYPES_H

// ===== CAIGoalEvaluator base layout (52 B, ctor sub_78CBD1, dtor sub_78CC22) =====
//   this[0]  (+0x00): vftable* (+0 dtor, +4 Init, +8 CalculateDesirability)
//   this[1]  (+0x04): debug/log sink
//   this[2]  (+0x08): CGridMan* (shared_ptr raw)
//   this[3]  (+0x0C): IAIAbleObject* (dynamic_cast -> IGridBaseBombUseAbleObject*)
//   this[4]  (+0x10): CAIGoalThink* (vt+32 = FindPath(path_type, out_path*), vt+48 = GetAvoidList)
//   this[5]  (+0x14): CAIBattleAbility*
//   this[6..11] (+0x18..+0x2F): cached_path (this[10] at +0x28 = path.size())
//   this[12] (+0x30): int goal_id

// ===== Goal / FindPath IDs used by evaluators =====
//   Fight:      goal_id = 2, path_type = 1  (sub_78CD2B / sub_78CD7D)
//   GetItem:    goal_id = 3, FindReachableItems (sub_78D45B / sub_78D754 / sub_79AEEC)
//   BlockBreak: goal_id = 4, path_type = 4  (sub_78CC67 / sub_78CCB9)
//   MoveAside:  goal_id = 7, path_type = 6  (sub_78CDF7 / sub_78CE49)
//   PushBlock:  goal_id = 8, path_type = 7  (sub_78CE86 / sub_78CED8)

// ===== CAIGoalGetItemEvaluator (ctor sub_78D45B, dtor sub_78D1D8) =====
//   this[13..15]: std::set<int> blacklist = { 7, 8, 11 }
//   Priority candidates in sub_78D51A (sorted desc by weight, tie-break item_id desc):
//     ALWAYS prepends item 10 before appending entries with weight > 0:
//     (112, spd_def + 1), (2, spd_def), (5, pwr_def + 1), (1, pwr_def),
//     (0, bmb_def), (117, 10), (123, 10)
//   where:
//     spd_def = owner->GetMaxSpeed(vt+52) - owner->GetCurrentSpeed(vt+56, 0)
//     pwr_def = bomb_iface->GetMaxBombPower(vt+144) - owner->GetBombPower(vt+36)
//     bmb_def = bomb_iface->GetMaxBombCap(vt+140) - bomb_iface->GetBombLimit(vt+132)

// ===== Evaluator exact int score ranges (sub_78BB75(min, max) = [min, max)) =====
//   Fight:      bombs==limit -> 0; no path -> 0; ab(0) -> [25,45); else -> [35,55)
//   BlockBreak: bombs==limit -> 0; no path -> 0; len<=5 -> [20,40); else -> [10,30)
//   GetItem:    disabled -> 0; no items -> 0; !ab(2) & priority match -> [30,50); fallback -> [20,40)
//   MoveAside:  no path -> 0; ab(1) -> [5,30); else -> [5,15)
//   PushBlock:  no path -> 0; else -> [1,10)

// ===== CGridMan::FindReachableItems (sub_79AEEC / sub_7980A2 / sub_793DF6) =====
//   Max expanded cells: 100 (0x64)
//   Arrival tick check: leave_tick = cur_tick + int(steps * ticks_per_tile / 30)
//   Only collects cells with item_id != -1 && danger_tick == 0
//   Sort order (sub_793DF6): cost asc, tie-break steps asc
//   Filters out cells where is_enclosed_or_cornered(cell, avoid_list) is true

#endif
