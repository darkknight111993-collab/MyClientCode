# Spec: Cây kế thừa UI Bomber (`CGODisplayBomber`, `CGONaviBomber`, `CGOCAHeroDlgBomber`)

> Nguồn đối chiếu: `AnalizeVNClient/ca_unpacked.exe` & `ca_unpacked.exe.i64` (IDA MCP + disassembly), `bomber_tree_matrix.md` §1 & §3, Unicorn `traces/003_bomber_ui_avatar_expected.json` (26/26 case).

## 1. Kế thừa chung (`CGOAvatar` + `CGOCharDecoratorSet`)
- **`[XÁC NHẬN]`**: Cả 3 lớp đều kế thừa trực tiếp **`CGOAvatar`** (`sub_58EC45` / `sub_58E548`), **không** đi qua `CGOBomberBase` / `CGOBomber`.
- **`[XÁC NHẬN]`**: Cả 3 lớp đều nhúng **`CGOCharDecoratorSet`** (`sub_5AA2F4`) tại offset `+1288` (`this[322]`).

## 2. `CGODisplayBomber`
- **Ctor `sub_44ECDE` (`0x0044ECDE`) / Dtor `sub_44ED1C` (`0x0044ED1C`) `[XÁC NHẬN]`**: Kế thừa `CGOAvatar` + nhúng `char_decorator_set`.
- **Draw `sub_44ED5A` (`0x0044ED5A`) `[XÁC NHẬN]`**: Thứ tự vẽ: shadow → `char_decorator_set.get_back_slots()` → `CGOAvatar` 13 slot → `char_decorator_set.get_front_slots()`.
- **StepAnim `sub_44ED9A` (`0x0044ED9A`) `[XÁC NHẬN]`**: `char_decorator_set.step_all()` rồi `super.step_anim()`.

## 3. `CGONaviBomber`
- **Ctor `sub_451FCE` (`0x00451FCE`) / Dtor `sub_45201E` (`0x0045201E`) `[XÁC NHẬN]`**: Khởi tạo `nav_step_index` (`this[803]`) = `0`, `nav_step_width` (`this[804]`) = `0`, `navi_flag` (`+3220`, tên gốc `[UNKNOWN]`) = `0`.
- **SetPos `sub_452076` (`0x00452076`) `[XÁC NHẬN]`**: `super.set_pos(x, y)` rồi `char_decorator_set.set_all_pos(x, y)`.
- **Draw `sub_45209D` (`0x0045209D`) `[XÁC NHẬN]`**: `DrawBack` → `CGOAvatar::Draw` → `DrawFront`.
- **SetNaviMoveState `sub_452137` (`0x00452137`) `[XÁC NHẬN — Unicorn]`**:
  - `mode == 0` → `state = 14` (`StopRight`)
  - `mode == 1` → `state = 22` (`WalkRight`)
  - giá trị khác → giữ nguyên `state` hiện tại.
- **IsNaviWalking `sub_452177` (`0x00452177`) `[XÁC NHẬN — Unicorn]`**: Trả `true` khi và chỉ khi `state == 22`.
- **StepAnim `sub_4520D8` (`0x004520D8`) `[XÁC NHẬN]`**:
  - `target_x = nav_step_index * nav_step_width + 18`
  - Nếu `pos_x < target_x`: gọi `set_pos(pos_x + 1, pos_y)`, `moving = 1`; ngược lại `moving = 0`.
  - Nếu `int(is_navi_walking()) != moving`: gọi `set_navi_move_state(moving)`.
  - Gọi `char_decorator_set.step_all()` rồi `super.step_anim()`.

## 4. `CGOCAHeroDlgBomber`
- **Ctor `sub_41DDFE` (`0x0041DDFE`) / Dtor `sub_41DE82` (`0x0041DE82`) `[XÁC NHẬN]`**:
  - Kế thừa `CGOAvatar` + nhúng `char_decorator_set` (`+1288`) + nhúng `emotion_actor` (`+3212`, đã stop qua `sub_5AB892`) + `hero_dir` (`this[853]`) = `-2` (`DEFAULT_HERO_SLOT = -2`).
  - Chat balloon offset `(x + 20, y - 80)` (`+3416`).
- **SetPos `sub_41E09E` (`0x0041E09E`) `[XÁC NHẬN]`**:
  - `super.set_pos(x, y)`
  - `char_decorator_set.set_all_pos(x, y)`
  - Cập nhật `chat_balloon_pos = Vector2i(x + 20, y - 80)`
  - `emotion_actor.set_pos(x, y)` rồi gọi `stop_emotion()` (`sub_41E02D`).
- **SetAction `sub_41DF68` (`0x0041DF68`) `[XÁC NHẬN — Assembly 0x41dfac..0x41dfc9 & Unicorn]`**:
  - **CẢNH BÁO:** Hex-Rays decompile hiển thị `+3 / +4 / +5` do pointer scaling sai; mã máy thật và Unicorn xác nhận cộng **`+12 / +16 / +20`**:
    - Nếu `p_dir != -1`: gán `hero_dir = p_dir`, gọi `char_decorator_set.set_all_dir_state(p_dir, true)`.
    - `action == 0` → `target = 24`
    - `action == 1` → `target = hero_dir + 12`
    - `action == 2` → `target = hero_dir + 20`
    - `action == 4` → `target = hero_dir + 16`
    - Giá trị khác → giữ nguyên `state` hiện tại.
    - Chỉ gọi `set_state_and_reset(target)` khi `state != target`. Trả `target`.
- **GetActionType `sub_41DFE5` (`0x0041DFE5`) `[XÁC NHẬN — Unicorn]`**:
  - `state ∈ [16..19]` → `4`
  - `state ∈ [20..23]` → `2`
  - `state == 24` → `0`
  - `state < 16` hoặc `state > 24` → `1`
- **GetHeroDir `sub_41E016` (`0x0041E016`) `[XÁC NHẬN]`**: Trả `hero_dir` (`this[853]`).
- **StopEmotion `sub_41E02D` (`0x0041E02D`) `[XÁC NHẬN]`**: Gọi `emotion_actor.stop_emotion()`.
- **Draw `sub_41DEE1` (`0x0041DEE1`) `[XÁC NHẬN]`**: Nếu `emotion_actor.is_active()` thì vẽ `emotion_actor` (bỏ qua `char_decorator_set` & 13 slot `CGOAvatar`); ngược lại vẽ `DrawBack` → `CGOAvatar` → `DrawFront`; cuối cùng vẽ chat balloon.
- **StepAnim `sub_41E0EE` (`0x0041E0EE`) `[XÁC NHẬN]`**:
  - Nếu `emotion_actor.is_active()`: `emotion_actor.step_anim()`.
  - `char_decorator_set.step_all()`.
  - `v2 = super.step_anim()`.
  - `act = get_action_type()`:
    - Nếu `act == 0`: nếu `anim_index <= 20`, gọi `char_decorator_set.set_all_dir_state(3 - (anim_index % 4), true)`; nếu `v2 == 2`, gọi `set_action(1, 3)`.
    - Nếu `act == 4 && v2 == 2`: nếu `(hero_dir & 0xFFFFFFFF) < 2`, gọi `set_action(1, 0)`; elif `hero_dir == 2 || hero_dir == 3`, gọi `set_action(1, 2)`.
  - Trả `v2`.
