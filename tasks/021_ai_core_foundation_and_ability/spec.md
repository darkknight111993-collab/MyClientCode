# Spec: Lõi nền AI & Bảng khả năng (`IAIAbleObject`, `CAIBattleAbility`, `CAIGoal`, `CAIGoalComposite`, `CAIGoalWait`, `CAIGoalProvocation`, `CAIGoalMoveOneDir`, `CAIGoalBomb`)

> Nguồn đối chiếu: `AnalizeVNClient/ca_unpacked.exe` & `ca_unpacked.exe.i64` (IDA MCP + disassembly + PE `.rdata`), `ai_core_matrix.md`, Unicorn `traces/021_ai_core_foundation_expected.json` (55/55 case pass).

## 1. `IAIAbleObject` (`vt+0..vt+172`, 44 slot)
- **`[XÁC NHẬN — IDA]`** 6 vtable `.rdata`:
  - Pure base `IAIAbleObject`: `0x00C33AEC`
  - `CGOBomber` (`+1524`): `0x00C34834`
  - `CGOAIBattleBomber` (`+1524`): `0x00C60254` (subclass `0x00C11914`, `0x00C1C43C`)
  - `CGOTutorialBomber` (`+1524`): `0x00C613AC`
  - `CGOAINpcBasicMon` (`+1400`, `this[350]`, ctor `sub_75A420`): `0x00C5B0B4`
  - `CGOZzolmanAIMonster` (`+1400`, `this[350]`, ctor `sub_7BC0A4`): `0x00C65EA4`
- **`[XÁC NHẬN — IDA]`** 5 bitmask hành động trả qua `int* action_mask` (`sub_7929E9`):
  - `0x000F`: hướng di chuyển (`1..4` -> `(dir_bits - 1) ∈ [0..3]`; `0` = dừng)
  - `0x0010`: đặt bom (`CAIGoalBomb`)
  - `0x0020`: hành động phụ / `vtable+116`
  - `0x1000`: provocation / emote / `vtable+16` (`CAIGoalProvocation`)
  - `0x2000`: cờ lock / override (`CAIGoalMoveOneDir`)
- **`[XÁC NHẬN — Unicorn]`** `vt+88` `GetTicksPerTile() -> uint` (`sub_594E2C` @ `0x00594E2C`, `sub_7578CE` @ `0x007578CE`):
  - `dbl_C33EF8 = 33.33333206176758`, `dbl_C25DE0 = 40.0`.
  - Gọi `speed = vt+56(0)` (đơn vị: px / 1000ms theo tick 30fps).
  - `v2_f32 = float32(float64(speed) / 33.33333206176758)`
  - Trả `uint32(trunc(40.0 / v2_f32))` (nếu `speed <= 0`, phòng vệ trả `0` ở GDScript).
  - Kết quả Unicorn: `2 -> 666`, `5 -> 266`, `10 -> 133`, `50 -> 26`, `100 -> 13`, `150 -> 8`, `200 -> 6`, `300 -> 4`.
- **`[XÁC NHẬN — IDA]`** 4 slot cuối & 2 slot mới giải:
  - `vt+140`: `sub_599CAA` (`CGOBomber`) / `sub_757995` (`return 0` trên `CGOAINpcBasicMon`)
  - `vt+144`: `sub_599726` (`CGOBomber`) / `sub_757998` (`return 0` trên `CGOAINpcBasicMon`)
  - `vt+164`: `CheckItemPickup()` (`sub_59C2B2` / `sub_5B12D8` / `sub_758CD3`)
  - `vt+168`: `OnPushBlockTick()` (`0x0041E601` no-op trên `CGOBomber` / `sub_758E88` trên `CGOAINpcBasicMon`)
  - `vt+172`: `CanPickItem()` (`0x0041E602` `return 1` / `sub_757F48` `return 1`)

## 2. `CAIBattleAbility` (`sub_78831C`, `sub_788261`, `sub_7883DA`, `sub_788816`, `sub_788215`, `sub_788366`, `sub_78839F`)
- **`[XÁC NHẬN — IDA]`** Ctor là `sub_78831C`, Dtor là `sub_788261` (lưu ý file Godot cũ đang gắn đảo ngược!).
- **`[XÁC NHẬN — IDA]`** Dùng **7 cấp (`ai_level = 0..6`)**, ánh xạ `ability_id (0..12) -> Vector3i(p0, p1, p2)`. Mặc định không có key trong map => `has_ability(id) == false`. `sub_7879FE` tạo `(-1, -1, -1)`, `sub_787A0C(p0, p1, p2)` tạo tuple.
- **`[XÁC NHẬN — IDA]`** Bảng cấu hình `sub_7883DA(level)`:

| ID | Lv 0 | Lv 1 | Lv 2 | Lv 3 | Lv 4 | Lv 5 | Lv 6 |
| :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| `0` | `(-1,-1,-1)` | `(-1,-1,-1)` | — | — | — | — | — |
| `1` | `(-1,-1,-1)` | `(-1,-1,-1)` | — | — | — | — | — |
| `2` | `(-1,-1,-1)` | `(-1,-1,-1)` | — | — | — | — | — |
| `3` | `(-1,-1,-1)` | `(-1,-1,-1)` | — | — | — | — | `(-1,-1,-1)` |
| `4` | — | `(-1,-1,-1)` | `(-1,-1,-1)` | `(-1,-1,-1)` | `(-1,-1,-1)` | `(-1,-1,-1)` | `(-1,-1,-1)` |
| `5` | `(4,1,200)` | `(10,3,60)` | `(12,8,60)` | — | — | — | `(11,5,60)` |
| `6` | `(5,7,30)` | `(5,3,30)` | `(3,0,30)` | — | — | — | `(5,2,30)` |
| `7` | `(5,7,2000)` | `(5,4,1000)` | `(3,2,500)` | `(2,1,100)` | — | — | `(4,3,800)` |
| `8` | `(30,10,2000)` | `(30,10,1000)` | — | — | — | — | `(30,10,1000)` |
| `9` | — | — | — | `(50,-1,-1)` | `(100,-1,-1)` | `(100,-1,-1)` | — |
| `10` | — | — | `(50,-1,-1)` | `(85,-1,-1)` | `(100,-1,-1)` | `(100,-1,-1)` | `(20,-1,-1)` |
| `11` | — | — | `(0,1,-1)` | `(1,-1,-1)` | `(1,-1,-1)` | `(1,-1,-1)` | `(0,1,-1)` |

- **`[XÁC NHẬN — IDA]`** `sub_788816()`: chèn ability **`12 = (1, -1, 800)`** (Event NPC Provocation: `1%`, `-1`, `800 ms`).
- **`[XÁC NHẬN — Unicorn]`** `IsManyBombs` (`sub_789105` @ `0x00789105`):
  - Nếu không có ability `5` -> trả `false` (`0`).
  - Với `(p0, p1, p2) = ability[5]` và `elapsed_ticks` (từ `sub_6E2146`):
    - `num = uint32(30 * elapsed_ticks)`
    - `den = uint32(1000 * p2)`
    - Nếu `num >= den`: `ratio_f32 = 1.0`
    - Ngược lại: `ratio_f32 = float32(float64(num) / float64(den))` (cắt về float32 giống `fstp dword [ebp-0x14]`).
    - `threshold = int(trunc(float64(p0) - float64(p0 - p1) * float64(ratio_f32)))` (`sub_9DC010`).
    - Trả `bomb_count >= threshold` (`setnl al`).
  - Kết quả Unicorn: `(4,1,200)` `el=0->4, el=3333->2, el=6667->1`; `(10,3,60)` `el=0->10, el=1000->6, el=2000->3`; `(12,8,60)` `el=1000->10`; `(11,5,60)` `el=1000->8`.

## 3. `CAIGoal` (`sub_7888EE`, `sub_788914`, `sub_78891B`, `sub_7889AE`, `sub_7889D2`, `sub_7889DC`, `sub_788A3C`)
- **`[XÁC NHẬN — Unicorn]`** Trạng thái (`this[3]`):
  - `STATUS_INACTIVE = 0`
  - `STATUS_ACTIVE = 1`
  - **`STATUS_FAILED = 2`** (`sub_7889D2` @ `0x007889D2`: `this[3] == 2` -> `0, 0, 1, 0`)
  - **`STATUS_COMPLETED = 3`** (`sub_7889DC` @ `0x007889DC`: `this[3] == 3` -> `0, 0, 0, 1`)
- **`[XÁC NHẬN — IDA]`** 15 Goal Type ID (`this[4]`, ID `15` không tồn tại trong binary):
  - `0=NONE`, `1=THINK`, `2=FIGHT`, `3=GET_ITEM`, `4=BLOCK_BREAK`, `5=ESCAPE`, `6=SAVE`, `7=MOVE_ASIDE`, `8=PUSH_BLOCK`, `9=STUPID`, `10=AVOID_STALKER`, `11=MOVE_ONE_DIR`, `12=MOVE`, `13=WAIT`, `14=BOMB`, `16=PROVOCATION`.
- **`[XÁC NHẬN — IDA]`** Ctor `sub_7888EE`, Dtor `sub_788914`, `Activate` `sub_78891B` (đặt `status = STATUS_ACTIVE`), `ActivateIfInactive` `sub_788A3C` (nếu `status == 0` gọi `activate()`).
- Vtable 14 slot (`+0..+52`): dtor, activate, terminate, process, debug_draw, on_subgoal_notify, handle_message, reset, find_path, get_owner, get_grid_man, get_ability, get_avoid_list, collect_debug_strings.

## 4. `CAIGoalComposite` (`sub_789C68`, `sub_789CAC`, `sub_789CE3`, `sub_789E9E`, `sub_789EDE`)
- **`[XÁC NHẬN — IDA]`** Kế thừa `CAIGoal`, thêm `subgoals: Array[AIGoal]` và cờ `continue_on_fail: bool = false` (`this[12]`).
- **`[XÁC NHẬN — IDA]`** `ProcessSubgoals` (`sub_789CE3` @ `0x00789CE3`):
  1. Trong khi `!subgoals.is_empty()`:
     - Lấy `front = subgoals[0]`.
     - Nếu `front.is_completed()` (`status == 3`): `front.terminate()`, xóa `front`, lặp tiếp.
     - Nếu `front.is_failed()` (`status == 2`):
       - Nếu `!continue_on_fail`: gọi `remove_all_subgoals()` và **trả về `STATUS_FAILED (2)`**.
       - Nếu `continue_on_fail`: `front.terminate()`, xóa `front`, lặp tiếp.
     - Ngược lại (`INACTIVE` hoặc `ACTIVE`): `break`.
  2. Nếu `subgoals.is_empty()`: trả `STATUS_COMPLETED (3)`.
  3. Gọi `res = front.process(...)`.
  4. Nếu `res == STATUS_COMPLETED (3)` và `subgoals.size() > 1`: trả `STATUS_ACTIVE (1)`.
  5. Ngược lại: trả `res`.
- **`[XÁC NHẬN — IDA]`** `RemoveAllSubgoals` (`sub_789CAC`): duyệt toàn bộ `subgoals`, gọi `terminate()` rồi xóa sạch.
- **`[XÁC NHẬN — IDA]`** `RemoveSubgoalByType(type_id)` (`sub_789EDE`): tìm phần tử đầu tiên có `goal_type == type_id`, gọi `terminate()`, xóa khỏi danh sách, trả `true`; không tìm thấy trả `false`.

## 5. `CAIGoalWait`, `CAIGoalProvocation`, `CAIGoalMoveOneDir`, `CAIGoalBomb`
- **`CAIGoalWait` (`ID = 13`, `extends AIGoal`)** (`sub_7916D4`, `sub_79170D`, `sub_791750`, `sub_79176A`):
  - **`[XÁC NHẬN — Unicorn]`** `Activate` (`sub_791750`): lưu `start_tick = cur_tick`, `status = STATUS_ACTIVE (1)`.
  - **`[XÁC NHẬN — Unicorn]`** `Process(cur_tick)` (`sub_79176A` @ `0x0079176A`): gọi `activate_if_inactive()`. Nếu `cur_tick > start_tick + duration_ticks` (strict `>`, asm `jbe` @ `0x791785`) thì `status = STATUS_COMPLETED (3)`; ngược lại giữ nguyên `status` (`100, 119, 120 -> 1`; `121 -> 3` với `start=100, dur=20`).
- **`CAIGoalProvocation` (`ID = 16`, `extends AIGoal`)** (`sub_78EB5D`, `sub_78EB96`, `sub_78EBD9`, `sub_78EBF3`):
  - **`[XÁC NHẬN — Unicorn]`** `Activate` (`sub_78EBD9`): lưu `start_tick = cur_tick`, `status = STATUS_ACTIVE (1)`.
  - **`[XÁC NHẬN — Unicorn]`** `Process(cur_tick, action_state)` (`sub_78EBF3` @ `0x0078EBF3`): gọi `activate_if_inactive()`. Nếu `cur_tick > start_tick + duration_ticks` thì `status = STATUS_COMPLETED (3)` (KHÔNG sửa `action_mask`); ngược lại gán `action_mask = 0x1000` (`4096`) (lưu ý `=`, không `|=`, đúng asm `mov [eax], 1000h` @ `0x78EC1E`) và trả `status`. (`start=100, dur=26`: `100, 126 -> status=1, mask=4096`; `127 -> status=3, mask unchanged`).
- **`CAIGoalMoveOneDir` (`ID = 11`, `extends AIGoalComposite`)** (`sub_78EA44`, `sub_78EA7D`, `sub_78EAA9`):
  - **`[XÁC NHẬN — IDA]`** Kế thừa **`CAIGoalComposite`** (không phải leaf `CAIGoal`).
  - **`[XÁC NHẬN — Unicorn]`** `Process(action_state)` (`sub_78EAA9` @ `0x0078EAA9`): gọi `activate_if_inactive()`, thực hiện `action_mask |= (move_dir + 1) | 0x2000`, trả `status`. (`dir=0..3`, `init=0 -> 8193..8196`, `init=0x10 -> 8209..8212`).
- **`CAIGoalBomb` (`ID = 14`, `extends AIGoal`)** (`sub_78B323`, `sub_78B356`, `sub_78B399`, `sub_78B3E6`, `sub_78B43B`):
  - **`[XÁC NHẬN — IDA]`** Giữ nguyên tại `Client/sim/bomb/ai_goal_bomb.gd` (không nhân bản vào `sim/ai/`), đổi lớp cha từ `RefCounted` sang **`AIGoal`**, dùng `GOAL_BOMB` (`14`), `STATUS_INACTIVE=0`, `STATUS_ACTIVE=1`, `STATUS_COMPLETED=3`, `ACTION_FLAG_BOMB=0x10`.
