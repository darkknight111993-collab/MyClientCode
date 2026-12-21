# RESULT: tasks/003_bomber_ui_avatar_hierarchy

## Trạng thái
`XONG (chưa chạy test)`

## File đã sửa / tạo (đúng phạm vi 6 file)
1. `Client/sim/bomb/go_display_bomber.gd` (sửa)
2. `Client/sim/bomb/go_navi_bomber.gd` (sửa)
3. `Client/sim/bomb/goca_hero_dlg_bomber.gd` (sửa)
4. `Client/tests/bomber/test_bomber_ui_avatar_hierarchy.gd` (tạo mới)
5. `Client/tests/run_tests.gd` (sửa — chỉ thêm `TestBomberUIAvatarHierarchy.new()` vào `_bomber_suites()`)
6. `tasks/003_bomber_ui_avatar_hierarchy/RESULT.md` (tạo mới)

## Tóm tắt dò tay `cases.json` (26/26 case)
- **`hero_get_action_type` (`0x0041DFE5`, 12 case)**:
  - `state` `0, 12, 15, 25, 30` → `1`
  - `state` `16, 17, 19` → `4`
  - `state` `20, 22, 23` → `2`
  - `state` `24` → `0`
- **`hero_set_action` (`0x0041DF68`, 6 case, dùng `+12/+16/+20/24` theo disassembly)**:
  - `(a=0, d=-1, init_state=15, init_dir=1)` → `ret=24, dir=1`
  - `(a=1, d=3, init_state=0, init_dir=0)` → `ret=15, dir=3`
  - `(a=2, d=2, init_state=0, init_dir=0)` → `ret=22, dir=2`
  - `(a=4, d=0, init_state=0, init_dir=3)` → `ret=16, dir=0`
  - `(a=1, d=-1, init_state=0, init_dir=2)` → `ret=14, dir=2`
  - `(a=3, d=-1, init_state=15, init_dir=2)` → `ret=15, dir=2`
- **`navi_set_move_state` (`0x00452137`, 3 case)**:
  - `mode=0` → `14`, `mode=1` → `22`, `mode=2` (từ `state=15`) → giữ `15`
- **`navi_is_walking` (`0x00452177`, 5 case)**:
  - `state=0, 14, 20, 23` → `false`; `state=22` → `true`
- **Các hàm vòng đời & thứ tự vẽ đã dò tay**:
  - `GODisplayBomber`: `extends GOAvatar`, nhúng `char_decorator_set`, `get_draw_order()` trả `["shadow", "deco_back", "avatar", "deco_front"]`, `step_anim()` step `char_decorator_set` rồi gọi `super.step_anim()`.
  - `GONaviBomber`: `extends GOAvatar`, nhúng `char_decorator_set`, `set_pos(x, y)` đồng bộ `char_decorator_set.set_all_pos(x, y)`, `step_anim()` tính `target_x = nav_step_index * nav_step_width + 18` và cập nhật `is_navi_walking()` / `set_navi_move_state()`.
  - `GOCAHeroDlgBomber`: `extends GOAvatar`, nhúng `char_decorator_set` + `emotion_actor` (đã `stop_emotion()` trong `_init`), `set_pos(x, y)` cập nhật `deco`, `chat_balloon_pos = (x+20, y-80)`, `emotion_actor.set_pos(x, y)` và `stop_emotion()`; `step_anim()` xử lý `act == 0` và `act == 4 && v2 == 2` (so sánh unsigned 32-bit `hero_slot_index & 0xFFFFFFFF`).

## Giả định, chỗ chưa chắc, mâu thuẫn
1. **Cảnh báo Hex-Rays pointer scaling trong `sub_41DF68` (`0x0041DF68`)**: Mã nguồn trong `code.c` đã đúng `+12 / +16 / +20 / 24`, khớp disassembly (`0x0041DFAC..0x0041DFC9`), `types.h`, `spec.md`, và `cases.json`. Không dùng `+3/+4/+5`.
2. **Tránh shadow biến cha `avatar_color_id`**: `GOAvatar` đã khai báo `var avatar_color_id: int = -1`. Trong `GODisplayBomber` (sau khi đổi sang `extends GOAvatar`), đã bỏ khai báo trùng `var avatar_color_id` và gán `avatar_color_id = GameplayEnums.ETeamColor.TEAM_NONE` trong `_init()` để tránh lỗi compile GDScript 4.
3. **Tên gốc C++ của `GONaviBomber.navi_flag` (`+3220`)**: `unknown`.
4. **Chi tiết nhỏ `sub_452137` (`code.c` dòng 111 vs `TASK.md`)**: `code.c` gọi `sub_58D3E9(v2)` vô điều kiện ở cuối hàm; `TASK.md` chỉ gọi `set_state_and_reset(target)` khi `state != target`. Đã làm theo `TASK.md` để không reset nhầm `anim_index`/`anim_counter` khi state không đổi.
5. **Tương thích `TestBombModesAndBombers`**: Đã giữ nguyên toàn bộ thuộc tính và hàm cũ (`equip_decorator`, `clear_decorator`, `decorator_ids`, `hero_slot_index == -2`, `play_emotion`, `show_chat_balloon`, `update`, `dispose`, `set_navi_target`, `set_motion`).
6. **Xử lý 32-bit unsigned trong `GOCAHeroDlgBomber.step_anim()`**: Dùng `hero_slot_index & 0xFFFFFFFF` khi kiểm tra `< 2` (vì GDScript `int` là 64-bit có dấu, giá trị khởi tạo `-2` ở C++ unsigned tương ứng `0xFFFFFFFE`, không nhỏ hơn `2`).

## Cần lead cung cấp / kiểm tra
- Chạy bộ test headless Godot trên máy thật (đặc biệt `TestBomberUIAvatarHierarchy`, `TestBombModesAndBombers`, `TestGOAvatarCParity`).
- Xác nhận thực tế các thư mục assets trên Google Drive.

## ASSETS
(Đã tra `assets_compact.txt`; không mở được Google Drive từ sandbox nên đánh dấu `chưa xác nhận trên Drive`.)

| Đường dẫn trên Drive | Đích res:// | Hàm dùng | Trạng thái |
|---|---|---|---|
| `fx/BnbNavi/` (20 mục, vd. `fx/BnbNavi/ContentListWnd_Btn_TitleBarFold/`, `fx/BnbNavi/ContentListWnd_Img_NewIcon/`) | `res://assets/fx/BnbNavi/` (tra qua `CatalogDB`) | `GONaviBomber` (UI/Navi) | chưa xác nhận trên Drive (đã thấy trong `assets_compact.txt`) |
| `fx/CAHero/` (62 mục, vd. `fx/CAHero/Dlg_BG_Back01/`, `fx/CAHero/Dlg_BG_Back02/`, `fx/CAHero/Dlg_BG_Back03/`) | `res://assets/fx/CAHero/` (tra qua `CatalogDB`) | `GOCAHeroDlgBomber` (Hero dialog UI) | chưa xác nhận trên Drive (đã thấy trong `assets_compact.txt`) |
| `fx/Character/` (2186 mục, vd. `fx/Character/B01-AttackB_DownLayerStatic/`) | `res://assets/fx/Character/` (tra qua `CatalogDB`) | `GOAvatar` (base cho 3 lớp UI Bomber) | chưa xác nhận trên Drive (đã thấy trong `assets_compact.txt`) |
| `charte/AvatarDeco/` (1565 mục, vd. `charte/AvatarDeco/A02_10_0001_0LayerAdjust/`, `charte/AvatarDeco/A02_10_0001_0LayerStatic/`) | `res://assets/charte/AvatarDeco/` (tra qua `CatalogDB`) | `GOAvatar` (13-slot composite) | chưa xác nhận trên Drive (đã thấy trong `assets_compact.txt`) |
| `charte/CharDeco/` (663 mục, vd. `charte/CharDeco/CharDeco_A0012/`, `charte/CharDeco/CharDeco_A0015Down/`) | `res://assets/charte/CharDeco/` (tra qua `CatalogDB`) | `GOCharDecoratorSet` (nhúng trong 3 lớp) | chưa xác nhận trên Drive (đã thấy trong `assets_compact.txt`) |
| `emote/Character/` (1370 mục, vd. `emote/Character/C00-EmotionA000LayerAdjust/`, `emote/Character/C00-EmotionA000LayerStatic/`) | `res://assets/emote/Character/` (tra qua `CatalogDB`) | `GOCAHeroDlgBomber.emotion_actor` (`GOEmotionActor`) | chưa xác nhận trên Drive (đã thấy trong `assets_compact.txt`) |
