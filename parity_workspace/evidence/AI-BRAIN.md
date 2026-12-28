# AI-BRAIN Evidence: `CAIGoalThink` & Evaluators (`AI-001`..`AI-008`)

- **IDs:** `AI-001`..`AI-008`
- **IDB:** `AnalizeVNClient/ca_unpacked.exe.i64` (imagebase `0x400000`)
- **Unicorn Binary:** `AnalizeVNClient/ca_unpacked.exe` (`emu-mcp`, session `emu-1`)
- **Godot Targets:**
  - `Client/sim/ai/ai_goal_think.gd` (`AI-001`..`AI-004`, **LỆCH — chưa sửa**)
  - `Client/sim/ai/ai_battle_ability.gd` (`AI-005`, 7 tuple khớp, 2 dòng shim thừa)
  - `Client/sim/ai/ai_goal.gd` (`AI-006`, **KHỚP**)
  - `Client/sim/ai/ai_goal_evaluator.gd` (`AI-007`, **KHỚP**)
  - `Client/sim/ai/ai_goal_*_evaluator.gd` (`AI-008`, **KHỚP**)
- **Parity Test:** `Client/tests/parity/test_ai_brain_parity.gd`

## Vtable & Core Symbols (`??_7CAIGoalThink@@6B@` @ `0x00C60FC8`)

| Symbol | Address | Role | Status vs GDScript |
| --- | --- | --- | --- |
| `CAIGoalThink::CAIGoalThink` | `0x00791166` | Constructor (sets `this[28] = sub_96EFBA(v34, 1) ? 3 : 6`) | **LỆCH** (`ai_goal_think.gd` comment ghi nhầm `0x7901E4`) |
| `CAIGoalThink::~CAIGoalThink` | `0x007901E4` | Destructor | — |
| `CAIGoalThink::Process` | `0x00790E77` | Vtable slot `[3]` (`+0x0C`) | **LỆCH** (xem bên dưới) |
| `CAIGoalThink::HandleMessage` | `0x00790C15` | Vtable slot `[6]` (`+0x18`), switch `1..8` | **LỆCH** (đánh số `0..8`, thiếu `3/7/8`, thêm cooldown) |
| `CAIGoalThink::AddNextSubgoal` | `0x007903CB` | Real `Arbitrate()` | **LỆCH** (comment ghi nhầm `0x790B1A`) |
| `sub_790A19` | `0x00790A19` | Queue **6** `CAIGoalStupid` (`sub_78F22E`) khi Escape fail & ab `3` | **LỆCH** (port chỉ queue 1) |
| `sub_790829` | `0x00790829` | Event 6 reset + 7 handicap tuples + `CAIGoalStupid` | 7 tuple khớp (`5:(4,1,200)`, `2,3:(-1,-1,-1)`, `6:(7,7,1)`, `7:(5,7,2000)`, `8:(90,10,2000)`, `11:(0,-1,-1)`); còn shim thừa |
| `CAIGoalComposite::GetFrontSubgoal` | `0x00789640` | Returns first element of `std::deque` at `this+0x18` or `0` | **KHỚP** |
| `CAIGoal::GetGoalType` | `0x007889AE` | Returns `this[4]` (`+0x10`) | **KHỚP** |
| `CAIGoalComposite::GetFrontSubgoalType` | `0x0078F303` | `GetFrontSubgoal()` -> `GetGoalType()` or `0` | **KHỚP** |
| `CAIGoalUtil::RandRange` | `0x0078BB75` | `min < max ? min + (rand % (max - min)) : min` | **KHỚP** |
| `Tuple3i()` / `Tuple3i(a,b,c)` | `0x007879FE` / `0x00787A0C` | Init `(-1,-1,-1)` / `(a,b,c)` | **KHỚP** |

## Evaluator `CalculateDesirability` & Goal Type IDs

- Goal ctors verified: `Fight=2` (`0x78DB22`), `GetItem=3` (`0x78DE14`), `BlockBreak=4` (`0x78B272`), `Escape=5` (`0x78B642`), `Save=6` (`0x78EE20`), `MoveAside=7` (`0x78E993`), `PushBlock=8` (`0x78ED6F`), `Stupid=9` (`0x78F22E`), `AvoidStalker=10` (`0x78B0B9`), `Wait=13` (`0x7916D4`), `Provocation=16` (`0x78EB5D`).
- Evaluator ctor order in `sub_791166`: `MoveAside` (`0x78CDF7`), `[!v13] Fight` (`0x78CD2B`), `BlockBreak` (`0x78CC67`), `[a6 != 15] GetItem` (`0x78D45B`), `PushBlock` (`0x78CE86`).
- Evaluator ranges (all match `calculate_desirability_c`):
  - `Fight` (`0x78CD7D`): ab `0` -> `[25, 45)`, else `[35, 55)`.
  - `BlockBreak` (`0x78CCB9`): `path_size <= 5` (unsigned `jbe`) -> `[20, 40)`, else `[10, 30)`.
  - `GetItem` (`0x78D754`): priority match -> `[30, 50)`, else `[20, 40)`.
  - `MoveAside` (`0x78CE49`): ab `1` -> `[5, 30)`, else `[5, 15)`.
  - `PushBlock` (`0x78CED8`): `[1, 10)`.

## Unicorn (`emu-mcp`, `emu-1`) Verification

| Function | Input | Observed Output | Insns |
| --- | --- | --- | --- |
| `sub_78BB75` | `(25, 25)` | `eax = 0x19` (25), `esp +0x0C` | 14 |
| `sub_789640` | `this=0x110000`, `_Mysize=1`, `front=0x110400` | `eax = 0x110400` | 54 |
| `sub_7889AE` | `this=0x110400`, `[+0x10]=5` | `eax = 5` | 2 |
| `sub_78F303` | `this=0x110000`, `_Mysize=1`, `goal_type=5` | `eax = 5` | 120 |
| `sub_78F303` | `this=0x110000`, `_Mysize=0` | `eax = 0` | 16 |
| `sub_7879FE` | `this=0x110500` | `eax = 0x110500`, mem = `(-1, -1, -1)` | 5 |
| `sub_787A0C` | `this=0x110520`, `(4, 1, 200)` | `eax = 0x110520`, mem = `(4, 1, 200)` | 11 |
| `sub_790C15` | `msg=1,2,3,6`, `_Mysize=0` | Dispatched to `0x78F854`, `0x78F322`, `0x790733`, `0x790829` | 28–29 |
| `sub_790C15` | `msg=9`, `_Mysize=0` | Returned `eax = 0`, `esp +0x0C` | 29 |
| `sub_790E77` | `_Mysize=0` (inactive) | Entered `0x7903CB` (`AddNextSubgoal`) | 24 |
| `sub_790E77` (`0x790E92`) | `*a2 = 0x2003` | Entered `0x78F64A` with `[esp+4] = 2` | 36 |
| `sub_790E77` (`0x790E92`) | `*a2 = 0x0003` | Entered `0x78FC94` (`DangerMove`) | 30 |

## Known Gaps (`AI-001`..`AI-004`)

- `sub_790E77` (`Process`): missing `(*a2 & 0x2000)` (`sub_78F64A`), `DangerMove` (`sub_78FC94`), auto `Item/Shield` (`sub_790CB5`), auto `Item/ItemNiddle` (`sub_790D50`), `sub_78F3A5` (`owner->vtable[+0xA8]` when front type `== 8`); Escape fail queues 1 instead of 6 `CAIGoalStupid`.
- `sub_7903CB` (`AddNextSubgoal`): missing `this[27]`/`this[28]` counter and `sub_799565` -> `CAIGoalWait((rand%800+100)/30)` branch for `case 7`; extra `stupid_chance_pct` roll at start.
- `sub_790C15` (`HandleMessage`): event IDs shifted (`0..8` vs `1..8`); missing `case 3`, `case 7`, `case 8`; extra cooldowns (`_save_roll_cooldown = 15`, `provocation_cooldown`).
- Not yet analyzed: `Process()` bodies of sub-helpers (`sub_78B52D`, `sub_78B578`, `sub_78B6AD`, `sub_78B82C`, `sub_78D9AA`, `sub_78DC20`, `sub_78DC57`, `sub_78E842`, `sub_78EE9C`) and `test_ai_goals_and_battle.gd` shim assertions.

## `sub_799565` & `sub_96EFBA` / `dword_E54644`

- **`sub_96EF69(a1)` (`0x0096EF69`)**: returns `a1 <= 6 ? dword_E54644[a1] : -1`.
  - `dword_E54644` (`0x00E54644`): `[3, 10, 52, 109, 163, 226, 43]` (indices `0..6`).
- **`sub_96EFBA(a1, a2)` (`0x0096EFBA`)**: returns `sub_96EF69(a1) <= sub_96EF69(a2)`.
  - In `CAIGoalThink::CAIGoalThink` (`0x00791166`): `this[28] = !sub_96EFBA(v29, 1) ? 3 : 6;` (so `6` when `rank(v29) <= 10`, else `3`).
- **`sub_799565(grid_man, pos, tick, threshold=5, enemy_cells)` (`0x00799565`)**:
  - Looks up cell `v8 = sub_793CED(this, pos.x, pos.y)`; returns `0` if `!v8`, `sub_793D84(this, v8_pos, 1, 1)` (blocked), or `sub_7938FB(v8)`.
  - Iterates candidate neighbor nodes (`sub_793A5C` / `sub_797743`), runs `sub_79820A(this, node, tick, out_vec, enemy_cells)`; returns `1` as soon as `out_vec.size() > threshold` (`> 5`), else `0`.

## Subgoal `Process()` Vtable Slots (`+0x0C`)

| Goal Class | `goal_type` | `Process()` Address | Key Behavior |
| --- | --- | --- | --- |
| `CAIGoalEscape` | `5` | `0x0078B95F` | Lazy-inits `this[15]`/`this[13]`; if `owner+132(-1)` returns `1` (inactive/reset); checks `!sub_78B52D \|\| sub_78B578(this[16])` else `COMPLETED(3)`; `ProcessSubgoals`; `sub_78B6AD` clears low nibble of `*a2`; on `FAILED(2)` calls `sub_78B82C` to replan (`status=1`, clear `*a2`) |
| `CAIGoalFight` | `2` | `0x0078DA1C` | `ActivateIfInactive` -> `ProcessSubgoals`; if `ACTIVE(1)` calls `sub_78D9AA(this, a2)` |
| `CAIGoalGetItem` | `3` | `0x0078DCC5` | `ActivateIfInactive` -> if `sub_7889C8`: if `sub_78DC20` -> `COMPLETED(3)`; else `ProcessSubgoals`, if `ACTIVE(1)` calls `sub_78DC57(this, a2)` |
| `CAIGoalBlockBreak` | `4` | `0x0078B179` | `ActivateIfInactive` -> `this[3] = ProcessSubgoals(this, a2)` |
| `CAIGoalMoveAside` | `7` | `0x0078E8B4` | `ActivateIfInactive` -> `ProcessSubgoals`; if `ACTIVE(1)` calls `sub_78E842(this, a2)` |
| `CAIGoalPushBlock` | `8` | `0x0078EC92` | `ActivateIfInactive` -> if `sub_7889C8`: `this[3] = ProcessSubgoals(this, a2)` |
| `CAIGoalStupid` | `9` | `0x0078F146` | `ActivateIfInactive` -> `this[3] = ProcessSubgoals(this, a2)` |
| `CAIGoalSave` | `6` | `0x0078EF70` | `ActivateIfInactive` -> `ProcessSubgoals`; on `FAILED(2)` calls `sub_78EE9C`, if true resets `this[3]=0` and returns `1` |
| `CAIGoalAvoidStalker` | `10` | `0x0078A14D` | `ActivateIfInactive` -> `ProcessSubgoals`; returns `this[3]` (does not overwrite `this[3]` with return value) |
| `CAIGoalWait` | `13` | `0x0079176A` | `ActivateIfInactive` -> if `now <= duration + start` returns `status`, else `COMPLETED(3)` |
| `CAIGoalProvocation` | `16` | `0x0078EBF3` | `ActivateIfInactive` -> if `now <= duration + start` sets `*a2 = 0x1000` (4096) and returns `status`, else `COMPLETED(3)` |

## Subgoal Helper Functions Verified

| Helper | Address | Used By | Behavior |
| --- | --- | --- | --- |
| `sub_78B52D` | `0x0078B52D` | `CAIGoalEscape` | Checks ability `9` (`rand % 100 < ab9.x`) to allow early exit check |
| `sub_78B578` | `0x0078B578` | `CAIGoalEscape` | If `(arg & 1) != 0`, returns `sub_798FFE(grid_man, pos_rect, now)` |
| `sub_78B6AD` | `0x0078B6AD` | `CAIGoalEscape` | Guarded by ability `6` (`sub_79AABD`); if dir `1..4` moves from safe (`!sub_79A040(now)`) into danger (`sub_79A040(now+1)`), clears `*a2 &= 0xFFFFFFF0` |
| `sub_78B82C` | `0x0078B82C` | `CAIGoalEscape` | On `FAILED(2)`: checks ability `4` + `Item/Spring`; scans dirs `0..3` via `sub_794D06` and uses Spring |
| `sub_78D9AA` | `0x0078D9AA` | `CAIGoalFight` | Calls `sub_788EE0(..., 2, 2, 50)`; if true sets `*a2 \|= 0x10` (bomb) |
| `sub_78DC20` | `0x0078DC20` | `CAIGoalGetItem` | Returns `sub_793F40(this[19], x, y) == 0` (item gone -> `COMPLETED(3)`) |
| `sub_78DC57` | `0x0078DC57` | `CAIGoalGetItem` | Calls `sub_788EE0(..., 1, 1, 50)`; if true sets `*a2 \|= 0x10` (bomb) |
| `sub_78E842` | `0x0078E842` | `CAIGoalMoveAside` | Calls `sub_788EE0(..., 1, 4, 50)`; if true sets `*a2 \|= 0x10` (bomb) |
| `sub_78EE9C` | `0x0078EE9C` | `CAIGoalSave` | Checks ally `owner+152` && `owner+136`, calls `sub_79A866(..., 40)`; true resets `status=0` |
