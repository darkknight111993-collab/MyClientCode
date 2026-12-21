# STATUS — Tiến độ port `Bomber` (từ `bomber_tree_matrix.md`)

> Kiểm tra lần chạy đầu: ĐẠT
> - IDA MCP (`ida-pro`): mở được `AnalizeVNClient/ca_unpacked.exe.i64` (Hex-Rays sẵn sàng, đọc byte mã máy trực tiếp tại `0x005AB9A5`, `0x00970B60`, `0x00971E0B` — không bị pack).
> - Unicorn / pefile: `unicorn 2.1.4`, `pefile 2024.8.26`. Mặc định chạy `tools/uc_run.py` trên `AnalizeVNClient/ca_unpacked.exe`.
> - Godot 4 headless: `Godot_v4.7.2-stable_win64_console.exe` (`4.7.2.stable`). Lưu ý baseline `Client/tests/run_tests.gd` có sẵn vài lỗi ở AI/ThreePhases/UI không thuộc task này; kiểm chứng hồi quy bám sát các suite bomber.

| Cơ chế | Hàm gốc | Spec | Port | Kiểm chứng (Unicorn / asm / video / chưa) |
| --- | --- | --- | --- | --- |
| `001_bomber_emotion_actor` — `CGOEmotionActor` & pipeline `emote/` trên `CGOBomber` | `sub_5AB9A5`, `sub_5ABF0D`, `sub_5AB892`, `sub_5ABA84`, `sub_5ABBA5`, `sub_595D7A`, `sub_970B60`, `sub_971E0B`, `sub_5A1A97`, `sub_5A700B` | xong | xong | Unicorn (`sub_970B60` 18/18) + asm + Godot headless |
| `002_bomber_absorbed_item_draw` — `CGOBomber::Draw` item hút/cầm `CGOFieldItem` (`byte_E2E8E8`, `byte_E2E8C4`, `dword_E2E810`, `dbl_E2E910`, `dbl_C34088`) & tách khỏi `CGOCharDecoratorSet` | `sub_5A700B`, `sub_59900F`, `sub_5AA2F4` | xong | xong | Unicorn (`sub_595F46` 3/3) + `.rdata` (118/118) + asm + Godot headless |
| `003_bomber_ui_avatar_hierarchy` — `CGODisplayBomber`, `CGONaviBomber`, `CGOCAHeroDlgBomber` kế thừa `CGOAvatar` + nhúng `CGOCharDecoratorSet` (+ `CGOEmotionActor` cho `CGOCAHeroDlgBomber`) | `sub_44ECDE`, `sub_451FCE`, `sub_41DDFE`, `sub_41DEE1`, `sub_41E0EE` | xong | đang làm | chưa |
| `004_bomber_factory_and_quest_npc` — Master factory `case 0..26` & `CGOLobbySquareQuestNpc` kế thừa `CGOLobbySquareBomber` | `sub_576FCD`, `sub_4BE46B` | chưa | thiếu/lệch | chưa |
| `005_bomber_draw_layers_and_transforms` — các layer `CGOBomber::Draw` còn lại (`Ship` front, `IceBubble`, `IconCouple`, `KartSand`, `FirstPlaceFlag`, `FinalFlag`, `RainbowBlur`/`StripeBlur`, `.strip()` `GourdBottleEffect`) & biến hình mode (`Hedgehog`, `Zombie Z01`, `IamBoss B01`, `SnowBall`/`SnowBear`) | `sub_4C6FD5`, `sub_74A690`, `sub_7AB992`, `sub_4A3E40`, `sub_7CFAF0`, `sub_447D36` | chưa | một phần | chưa |
| `006_bomber_attr_and_subclasses_verify` — kiểm chứng `CBomberAttr` & các subclass factory còn lại | `sub_971B9A`, `sub_9710C1`, `sub_97124A`, `sub_9718F2` | chưa | có sẵn | chưa |
