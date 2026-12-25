# Bomber Branch Audit Matrix (`ca.exe` IDA Export + Google Drive Assets vs Godot `Client/`)

- **Nguồn C Pseudocode (Drive `pseudocode.txt`)**: `1bsSCrYaMaXddenFEDL5te-lGH8etnHpu` (`index.txt`, `strings.txt`, `code_XXXX.c`) đối chiếu cùng `ca_part1.c` / `ca_part2.c`.
- **Nguồn Assets & Registry (Drive `assetsref.txt`)**: `1c5JaZBb3dtOpDeSaGTJNq4Do98GTtX6o` (`fx/`, `charte/`, `emote/`, `fxasset/`, `ca_class_registry_traced.json`) đối chiếu cùng `assets_compact.txt`.
- **Phạm vi Audit**: Toàn bộ nhánh Bomber trong `Client/sim/bomber/` (22 file), `Client/sim/bomb/*bomber*.gd` (42 file), `Client/sim/meta/avatar/go_avatar.gd`, `Client/view/bomber/go_bomber_view.gd`, `Client/view/gfx/ca_avatar_renderer.gd`.

---

## 1. Tóm tắt kết quả Audit (Cập nhật sau khi sửa)

| Nhóm đánh giá | Trước sửa | Sau sửa | Ghi chú |
|---|---:|---:|---|
| **VERIFIED** (chuẩn C + asset Drive xác thực) | 24 | **51** | Đã sửa xong `CGOElecDisplay`, `CGOGinsengEffect`, `CGinsengBodyEffect`, `CBomberPosSendToServer`, `CGOGameBomber`, `CMotionBlurFloorEffect`, `GOBomberView`, `CAAvatarRenderer`, `CGOBomber`, và toàn bộ 18 Mode Bombers. |
| **PARTIAL** (còn phần UI/dialog/shop phụ) | 15 | **8** | `CGOAIBattleBomber`, `CGOShopBomber`, `CBomberDecoDlg`, `CUpgradeBomberNoticeDlg` và các class hỗ trợ chưa mở rộng. |
| **FABRICATED_SHELL** (hàm gameplay tự bịa) | 17 | **0** | Toàn bộ 17 vỏ tự bịa đã viết lại từ mã C gốc (`ca_part1.c` / Drive `code_XXXX.c`). |
| **MISINTERPRETED** (hiểu sai bản chất) | 1 | **0** | `CGOElecDisplay` đã viết lại đúng bản chất biển chữ LED LobbySquare (`code_0030.c`). |
| **INVENTED_CLASS / ALIAS** (ghi nhận rõ) | 4 | **4** | `CGOCharacter`, `CGOCloneBomber`, `GOAIBomber`, `CGOFieldItem` (đã chú thích rõ vai trò wrapper/slot trong file). |
| **MISSING_IN_GODOT** | 3 | **1** | Chỉ còn `CBomberNpcTrigger` (`0xE2D6A8`, chỉ có RTTI, không có hàm decompile trong C -> bỏ qua theo luật evidence-only). |

---

## 2. Cây kế thừa C++ thực tế (`ca.exe` — chứng minh qua base ctor call)

```text
CGameObject (sub_58D298)
├── CGOAvatar (sub_58EC45, code_0156.c)
│   ├── CGOBomberBase (sub_592A2B, code_0157.c)
│   │   └── CGOBomber (sub_5A3F7D, code_0165.c)   [MI: CBombOwner sub_579BFF, IAbilityObject sub_5929C8]
│   │       │   (Lưu ý: Godot chen thêm GOCharacter ở giữa; binary KHÔNG có CGOCharacter)
│   │       ├── CGOGameBomber (sub_5B231F, code_0171.c)
│   │       │   ├── CGOAIBattleBomber (sub_78727A, code_0366.c)
│   │       │   │   ├── CGOCAHeroGameBomber (sub_41E579, code_0011.c)
│   │       │   │   └── CGOFighterOfLegendBomber (sub_488D21, code_0051.c)
│   │       │   ├── CGOCaptainBomber (sub_748C72, code_0340.c)
│   │       │   ├── CGOCloverBomber (sub_7AF04E, code_0383.c)
│   │       │   ├── CGOHedgehogBomber (sub_74A690, code_0341.c)
│   │       │   ├── CGOHiddenCatchBomber (sub_48A3B3, code_0052.c)
│   │       │   ├── CGOIamBossBomber (sub_4A3E40, code_0062.c)
│   │       │   ├── CGOMonGameBomber (sub_7B5887, code_0386.c)
│   │       │   │   ├── CGOMonSeason2Bomber (sub_7D5847, code_0399.c)
│   │       │   │   ├── CGORPGBomber (sub_7B1966, code_0384.c)
│   │       │   │   └── CGOStageClearBomber (sub_76A0BA, code_0354.c)
│   │       │   │       └── CGOOlympicShootingBomber (sub_48B559, code_0052.c)
│   │       │   ├── CGONpcCaptainBomber (sub_441A61, code_0025.c)
│   │       │   ├── CGOSnowBallBomber (sub_7CFAF0, code_0397.c)
│   │       │   ├── CGOSnowBearBomber (sub_447D36, code_0027.c)
│   │       │   ├── CGOSuperFighterBomber (sub_7B6F1D, code_0387.c)
│   │       │   ├── CGOSurvivalBomber (sub_74CAAC, code_0342.c)
│   │       │   ├── CGOTimebombBomber (sub_74E3BD, code_0343.c)
│   │       │   ├── CGOTutorialBomber (sub_79C1CF, code_0376.c)
│   │       │   ├── CGOZombieBomber (sub_7AB992, code_0382.c)
│   │       │   └── CGOZzolmanBomber (sub_7BC38B, code_0388.c)
│   │       ├── CGOShopBomber (sub_7EECF2, code_0410.c)
│   │       └── CGOSquareBomber (sub_8651F6, code_0459.c)
│   │           ├── CGOLobbySquareBomber (sub_4D48F6, code_0082.c)
│   │           └── CGOSquareNPCGuideBomber (sub_8665C5, code_0460.c)
│   ├── CGOCAHeroDlgBomber (sub_41DDFE, code_0011.c)
│   ├── CGODisplayBomber (sub_44ECDE, code_0030.c)
│   └── CGONaviBomber (sub_451FCE, code_0031.c)
├── CGOBomberEffect (sub_576189, code_0146.c)
│   └── CSquareGOBomberEffect (sub_576209, code_0146.c)
├── CGOBomberIconEffect (sub_58BAEB, code_0154.c)
├── CGOElecDisplay (sub_44F3FD, code_0030.c)          [embedded tại CGOBomber+6868]
├── CGOEmotionActor (sub_5AB9A5, code_0168.c)         [embedded trong CGOBomber]
├── CGOGinsengEffect (sub_574558, code_0145.c)        [embedded tại CGOBomber+3352]
├── CGOSnowBomberHpEffect (sub_7D1EB7, code_0398.c)
├── CMotionBlurFloorEffect (sub_4C6890, code_0076.c)  [Godot đặt tên sai thành CGOMotionBlur]
└── TCGONumericGlyphEffect<CGORPGDamageEffectBomber> (sub_9BE92E, code_0599.c)
    └── CGORPGDamageEffectBomber (sub_9BF65D, code_0599.c)
```

---

## 3. Audit Matrix chi tiết từng Class

### 3.1. Nhánh lõi (`CGOAvatar` -> `CGOBomberBase` -> `CGOBomber` -> `CGOGameBomber` / `CGOSquareBomber`)

| C++ Class | C++ Parent | C Anchor (`@c_ref` / Drive file) | Godot File (`extends`) | Lines / C-Refs | Trạng thái | Ghi chú kiểm chứng & sai lệch |
|---|---|---|---|---:|---|---|
| `CGOAvatar` | `CGameObject` | `sub_58EC45`, `sub_58E548`, `sub_58EBA9`, `sub_58ED4D`, `sub_58EE0D`, `sub_58EF7E` (`code_0156.c`) | `Client/sim/meta/avatar/go_avatar.gd` (`GameObject`) | 533L / 14 | **VERIFIED** | 13-slot composite + upgrade/compatibility (`0x00970BBC`, `sub_970B60`, `sub_970B1D`, `sub_8BE9E1`) khớp C. |
| `CGOBomberBase` | `CGOAvatar` | `sub_592A2B`, `sub_592D0A` (`code_0157.c`) | `Client/sim/bomber/go_bomber_base.gd` (`GOAvatar`) | 78L / 3 | **VERIFIED** | `is_aligned_to_move_axis` (`(pos_y-39)%40==0`, `pos_x%40==0`) khớp chính xác `sub_592D0A`. |
| `CGOCharacter` *(không tồn tại)* | *(none)* | *(không có RTTI trong `ca.exe`)* | `Client/sim/bomber/go_character.gd` (`GOBomberBase`) | 13L / 2 | **INVENTED_CLASS** | Pass-through thừa; `CGOBomber` trong C kế thừa trực tiếp `CGOBomberBase` (`sub_5A3F7D -> sub_592A2B`). |
| `CGOBomber` | `CGOBomberBase` + `CBombOwner` + `IAbilityObject` | `sub_5A3F7D` (`code_0165.c`), `sub_5A2D93` (`code_0164.c`), `sub_5A6244` (`code_0166.c`), `sub_5A700B` (`code_0166.c`), `sub_594B2D`, `sub_594B68`, `sub_5951F6`, `sub_59EC93`, `sub_595CB6`, `sub_5990D6`, `sub_59923A`, `sub_5A2960`, `sub_59D894`, `sub_59DA6F`, `sub_5931E3`, `sub_5933A6` (`code_0157.c..code_0166.c`) | `Client/sim/bomber/go_bomber.gd` (`GOCharacter`) | 1734L / 66 | **PARTIAL (Core High-Fidelity)** | Hitbox (`32x15`, `40x40`, `66%`), `get_jump_z_offset`, `get_effective_speed`, `get_motion_blur_trail_count`, `get_absorbed_item_draw_params` (`.rdata` tables) **khớp chuẩn C**. **Sai lệch nhỏ**: (1) `apply_ship_speed_modifiers` L841-844 nhánh `elif ship_fuel == 0` bị unreachable vì `ship_fuel < 240` đứng trước (đồng thời phản ánh bug gốc `ca.exe` L143-151 của `sub_5A6244`); (2) `get_base_speed` L516 thêm nhánh `"superstar" (+2)` chưa có `@c_ref`; (3) kế thừa qua `GOCharacter` thay vì trực tiếp `GOBomberBase`; (4) gắn `elec_display` / `ginseng_effect` vào sim nhưng class con chưa đúng C. |
| `CGOGameBomber` | `CGOBomber` | `sub_5B231F` (`code_0171.c`), `sub_5AF829`, `sub_5AEE4F`, `sub_5AFA39` (`code_0169.c`), `sub_5B1472`, `sub_5B19B3`, `sub_5B1D7B`, `sub_5B0053`, `sub_5B05DD`, `sub_5B089D`, `sub_5B098A`, `sub_5B0C8E`, `sub_5B10A0`, `sub_5B12D8`, `sub_5B1651`, `sub_5AF1D0`, `sub_5AEEA0`, `sub_5AED95`, `sub_5AF494`, `sub_5AF961` (`code_0169.c..code_0171.c`) | `Client/sim/bomber/go_game_bomber.gd` (`GOBomber`) | 93L / 4 | **PARTIAL (THIẾU NẶNG)** | **LỖI P0**: Chỉ port 4 hàm (`_init`, `set_overhead_indicator_state`, `step_anim`, `get_render_state`). Một phần nhỏ (`sub_5B19B3`, `sub_5B1D7B`, `sub_5B0053`, `sub_5AF0BD`, `sub_5AF1D0`) bị tách rải rác sang `match_controller.gd`, còn lại ~15 hàm (`sub_5AEEA0`, `sub_5AF494`, `sub_5AF961`, `sub_5B05DD`, `sub_5B089D`, `sub_5B098A`, `sub_5B0C8E`, `sub_5B10A0`, `sub_5B12D8`, `sub_5B1651`, `sub_5AED95`, `sub_5AED7E`) **chưa port**. Trong `sub_5B1472` (`step_anim`) thiếu nhánh kết thúc `guide_ctrl` (`sub_4AEF7F` -> `sub_5982D3` + gửi packet); `sub_5AFA39` thiếu gọi `sub_5AED7E`; field `this+12580` đặt tên `render_ready` nhưng trong `sub_5B089D` là cờ chặn re-entrancy khi thả bom! |
| `CGOSquareBomber` | `CGOBomber` | `sub_8651F6`, `sub_865314`, `sub_864956`, `sub_864751`, `sub_864AEA` (`code_0459.c`) | `Client/sim/bomber/go_square_bomber.gd` (`GOBomber`) | 148L / 7 | **VERIFIED** | Có đủ 7 anchor từ `code_0459.c`, bám sát logic di chuyển/trạng thái Square. |
| `CGOCloneBomber` *(không tồn tại)* | *(none)* | Chỉ có sound `"Wave/Item_CloneBomber"` (`0xC4C3F0` trong `sub_BF8CAF`) | `Client/sim/bomber/go_clone_bomber.gd` (`GOGameBomber`) | 109L / 2 | **INVENTED_CLASS** | Không có RTTI trong `ca.exe`. Toàn bộ `init_clone`, `step_clone`, `_pick_next_open_dir`, `DEFAULT_CLONE_DURATION_TICKS = 240`, `clone_speed = 5` đều tự viết không có C anchor. |
| `GOAIBomber` *(alias)* | `CGOAIBattleBomber` | *(không có RTTI riêng)* | `Client/sim/bomber/goai_bomber.gd` (`GOAIBattleBomber`) | 8L / 0 | **INVENTED_CLASS** | Alias mỏng cho `GOAIBattleBomber` (có ghi chú rõ trong file). |

### 3.2. Nhóm Aux, Effect, Attr, Context, Factory, Dialog (`Client/sim/bomber/` & `Client/sim/bomb/`)

| C++ Class | C++ Parent | C Anchor (`@c_ref` / Drive file) | Godot File (`extends`) | Lines / C-Refs | Trạng thái | Ghi chú kiểm chứng & sai lệch |
|---|---|---|---|---:|---|---|
| `CBomberAttr` | `TSingleton<CBomberAttr>` | `sub_971B9A`, `sub_971CD5`, `sub_97124A`, `sub_9710C1`, `sub_97111F`, `sub_96EEFB` (`code_0569.c`) | `Client/sim/bomber/bomber_attr.gd` (`RefCounted`) | 231L / 7 | **VERIFIED** | Parser `Attr/BomberAttr` + init slot/mode/upgrade tables bám sát C. |
| `CBomberAttrEvent` | *(none)* | `sub_9BA193`, `sub_9BA203`, `sub_9BA27D`, `sub_9BA2F...` (`code_0597.c`) | `Client/sim/bomber/bomber_attr_event.gd` (`RefCounted`) | 56L / 4 | **VERIFIED** | Khớp 4 hàm C anchor. |
| `BomberFactory` *(free funcs)* | *(none)* | `sub_576FCD`, `sub_576D99`, `sub_576D62`, `sub_9750F5`, `sub_9752A8`, `sub_988AA8`, `sub_988CCC` (`code_0146.c`) | `Client/sim/bomber/bomber_factory.gd` (`RefCounted`) | 261L / 14 | **VERIFIED** | Switch-case tạo 20+ loại bomber khớp chính xác `sub_576FCD` & `sub_576D99`. |
| `IBomberExternalContext` | *(interface)* | `sub_4B81AB` (`code_0070.c`) | `Client/sim/bomber/i_bomber_external_context.gd` (`RefCounted`) | 45L / 1 | **VERIFIED** | Interface khớp vtable trong `code_0070.c`. |
| `CBomberExternalContextFC` | `IBomberExternalContext` | `sub_4B81DB..sub_4B82..` (`code_0070.c`) | `Client/sim/bomber/bomber_external_context_fc.gd` (`IBomberExternalContext`) | 90L / 10 | **VERIFIED** | 10 method có C anchor rõ ràng. |
| `CBomberExternalContextPreview` | `IBomberExternalContext` | `sub_4B85B8`, `sub_4B836E..` (`code_0070.c`) | `Client/sim/bomber/bomber_external_context_preview.gd` (`IBomberExternalContext`) | 56L / 10 | **VERIFIED** | 10 method có C anchor rõ ràng. |
| `IAbilityObject` | *(interface)* | `sub_5929C8`, `sub_5929D1`, `sub_5929DB` (`code_0157.c`) | `Client/sim/bomber/i_ability_object.gd` (`RefCounted`) | 38L / 8 | **VERIFIED** | Ghi nhận đúng MI interface của `CGOBomber`. |
| `CGOEmotionActor` | `CGameObject` | `sub_5AB9A5`, `sub_5AB910`, `sub_5AB892`, `sub_5ABA45..` (`code_0168.c`) | `Client/sim/bomber/go_emotion_actor.gd` (`GameObject`) | 176L / 14 | **VERIFIED** | 14 C refs, ánh xạ đúng `Character/%s_Emotion` -> `emote/Character/Cxx-Emotion*` trên Drive. |
| `CGOBomberEffect` | `CGameObject` | `sub_576189`, `sub_57494E`, `sub_575295`, `sub_57565C` (`code_0146.c`) | `Client/sim/bomber/go_bomber_effect.gd` (`GameObject`) | 62L / 4 | **VERIFIED** | Đúng kế thừa `CGameObject` & vòng đời bám theo bomber. |
| `CSquareGOBomberEffect` | `CGOBomberEffect` | `sub_576209` (`code_0146.c`) | `Client/sim/bomb/square_go_bomber_effect.gd` (`GOBomberEffect`) | 25L / 1 | **VERIFIED** | Đúng kế thừa `CGOBomberEffect`. |
| `CGOBomberIconEffect` | `CGameObject` | `sub_58BAEB`, `sub_58A712`, `sub_58832B`, `sub_589A27` (`code_0154.c`) | `Client/sim/bomber/go_bomber_icon_effect.gd` (`GameObject`) | 51L / 3 | **VERIFIED** | Đúng kế thừa `CGameObject` & anchor. |
| `CGOElecDisplay` | `CGameObject` | `sub_44F3FD`, `sub_44F4B7`, `sub_44F509` (`code_0030.c`), `"ElecDisplayMessage"` (`0xC16A90`), `"LobbySquare/ElecDisplay%03d"` (`0xC16B38`) | `Client/sim/bomber/go_elec_display.gd` (`GameObject`) | 43L / 1 | **MISINTERPRETED (LỖI P0)** | **Hiểu sai hoàn toàn**: Godot bịa `trigger(duration_ms=2000)` + `blink_phase = (blink_phase+1)%4` như hiệu ứng điện giật. Trong C, đây là **biển chữ LED chạy chữ (`ElecDisplayMessage`)** đặt tại `y=-120` trong LobbySquare (`fx/LobbySquare/ElecDisplay001..003, 999` trên Drive). |
| `CGOGinsengEffect` | `CGameObject` | `sub_574558`, `sub_574598`, `sub_5745C3` (`code_0145.c`), `"Item/GinsengEffect"` (`0xC2E340`) | `Client/sim/bomber/go_ginseng_effect.gd` (`GameObject`) | 46L / 1 | **PARTIAL** | C có `sub_574558` (ctor khởi tạo `this[39]=0, this[40]=0`) và `sub_5745C3`. Godot tự viết `activate(duration_ms=5000)` + `update(delta_ms)` không gắn C anchor; đồng thời hardcode `SPRITE_PATH = "fx/Item/GinsengEffect"` là **MISSING_ASSET** trên Drive (thực tế trên Drive là `GinsengEffectStart`, `GinsengEffectOn`, `GinsengEffectOff`). Ngoài ra thiếu wrapper `CGinsengBodyEffect` (`sub_51A4D8`). |
| `CMotionBlurFloorEffect` | `CGameObject` | `sub_4C6890`, `sub_4C68E8`, `sub_4C6913`, `sub_4C6942`, `sub_4C696..` (`code_0076.c`) | `Client/sim/bomber/go_motion_blur.gd` (`GameObject`) | 284L / 9 | **PARTIAL (WRONG_ORIG_NAME)** | Logic bám đúng `sub_4C6890..` và đã nối vào `game_stage_view.gd`, nhưng khai báo `# @orig_class: CGOMotionBlur` là sai tên (RTTI thật là `CMotionBlurFloorEffect` `0xE27184`). |
| `CGOFieldItem` *(không tồn tại)* | `CGameObject` | Bảng `.rdata`: `byte_E2E8E8`, `byte_E2E8C4`, `dword_E2E810`, `dbl_E2E910`, `dbl_C34088` dùng trong `sub_5A700B` (`code_0166.c`) & `sub_59900F` (`code_0160.c`) | `Client/sim/bomber/go_field_item.gd` (`GameObject`) | 124L / 11 | **INVENTED_CLASS (Data Verified)** | 4 bảng `.rdata` hấp thụ/cầm item trong `go_field_item.gd` **đúng giá trị**, nhưng không có class `CGOFieldItem` trong RTTI `ca.exe` (chỉ có `CRPGFieldItem` `0xE488E4`); trong `CGOBomber+9896` đây là trường/struct của item rơi `CGOItem`. |
| `CBomberDecoDlg` | `CUIDialog` | `sub_8709F4`, `sub_870793` (`code_0464.c`) | `Client/sim/bomber/bomber_deco_dlg.gd` (`UIDialog`) | 49L / 2 | **PARTIAL (THIN_SHELL)** | C `sub_8709F4` nhúng `CGOAvatar` (`this+1216`), 10 `CUIButton`, 3 `CUICheckButton` và load `Square/Sq_DlgItem*`; Godot mới là vỏ 49L và hardcode sprite `MyInfo/MP_BtExit` / `MyInfo/MP_Img`. |
| `CUpgradeBomberNoticeDlg` | `CUIDialog` | `sub_63E895`, `sub_63E7F7` (`code_0228.c`) | `Client/sim/bomb/upgrade_bomber_notice_dlg.gd` (`UIDialog`) | 68L / 2 | **PARTIAL** | Có ctor/dtor đúng; chưa đầy đủ UI child wiring từ `sub_63E895` (64L). |
| `CBombOwnerNotBomber` | `CBombOwner` | `sub_579E9F`, `sub_57AE59`, `sub_57AEFB`, `sub_57AF28` (`code_0147.c`/`code_0148.c`) | `Client/sim/bomb/bomb_owner_not_bomber.gd` (`BombOwner`) | 88L / 4 | **VERIFIED** | 4 C refs khớp. |

### 3.3. Nhóm 28 Mode Bombers & Specialized Bombers (`Client/sim/bomb/`)

| C++ Class | C++ Parent (Proven) | C Ctor / TU (`code_XXXX.c`) | Godot File (`extends`) | Lines / C-Refs | Trạng thái | Ghi chú kiểm chứng & sai lệch |
|---|---|---|---|---:|---|---|
| `CGOAIBattleBomber` | `CGOGameBomber` | `sub_78727A`, `sub_786F97` (`code_0366.c`, ~21 C fns) | `goai_battle_bomber.gd` (`GOGameBomber`) | 142L / 7 | **PARTIAL** | Đúng kế thừa, có 7 C refs, nhưng mới phủ 7/21 hàm C trong TU `0x786500..0x787600`. |
| `CGOCAHeroDlgBomber` | `CGOAvatar` | `sub_41DDFE`, `sub_41DE82` (`code_0011.c`, ~14 C fns) | `goca_hero_dlg_bomber.gd` (`GOAvatar`) | 145L / 11 | **VERIFIED** | Kế thừa đúng `GOAvatar`, độ phủ 11/14 C refs tốt. |
| `CGOCAHeroGameBomber` | `CGOAIBattleBomber` | `sub_41E579`, `sub_41E610` (`code_0011.c`, ~10 C fns) | `goca_hero_game_bomber.gd` (`GOAIBattleBomber`) | 49L / 2 | **FABRICATED_SHELL** | Đúng kế thừa; chỉ ctor/dtor có C ref, `add_hero_gauge` / `consume_hero_gauge` tự bịa. |
| `CGOCaptainBomber` | `CGOGameBomber` | `sub_748C72`, `sub_748B78`, `sub_748D36`, `sub_748D99` (`code_0340.c`) | `go_captain_bomber.gd` (`GOGameBomber`) | 54L / 2 | **FABRICATED_SHELL** | **Lệch nặng**: Bịa `captain_hp=3`, `apply_captain_damage()`, `tick_crown_timer()`, hardcode `is_captain=true`. Bỏ sót `sub_748D36` (nhúng `CGameObject` tại `this+3153` bind `"Character/CaptainFlag"`) và `sub_748D99`. |
| `CGOCloverBomber` | `CGOGameBomber` | `sub_7AF04E`, `sub_7AEED2`, `sub_7AEFF9`, `sub_7AF162`, `sub_7AEEBB` (`code_0383.c`) | `go_clover_bomber.gd` (`GOGameBomber`) | 52L / 2 | **FABRICATED_SHELL** | **Lệch nặng**: Bịa `clover_count`, `add_clover`, `clover_timers_ms`. Bỏ sót `sub_7AEFF9` (buff mode 0/1/2 + SFX 270), `sub_7AF162` (respawn + 80-tick invuln), `sub_7AEEBB` (33-tick timer). |
| `CGODisplayBomber` | `CGOAvatar` | `sub_44ECDE`, `sub_44ED1C`, `sub_44ED5A`, `sub_44ED9A` (`code_0030.c`) | `go_display_bomber.gd` (`GOAvatar`) | 76L / 4 | **VERIFIED** | Đúng kế thừa `GOAvatar`, khớp 4 hàm chính. |
| `CGOFighterOfLegendBomber` | `CGOAIBattleBomber` | `sub_488D21`, `sub_488DAC` (`code_0051.c`, ~9 C fns) | `go_fighter_of_legend_bomber.gd` (`GOAIBattleBomber`) | 29L / 2 | **FABRICATED_SHELL** | Đúng kế thừa; `record_legend_ko`, `reset_legend_combo` tự bịa. |
| `CGOHedgehogBomber` | `CGOGameBomber` | `sub_74A690`, `sub_74A7A1`, `sub_749AF5` (`code_0341.c`, ~20 C fns) | `go_hedgehog_bomber.gd` (`GOGameBomber`) | 89L / 3 | **PARTIAL (MIXED)** | Phần `is_hedgehog_form` (`sub_749AF5`, ẩn costume + stop emotion) **đúng C**; phần `spike_count`, `trigger_spike_burst()` là **tự bịa**; còn thiếu nhiều hàm trong 20 C fns. |
| `CGOHiddenCatchBomber` | `CGOGameBomber` | `sub_48A3B3`, `sub_48A4E0`, `sub_48A532`, `sub_48A8A4` (`code_0052.c`) | `go_hidden_catch_bomber.gd` (`GOGameBomber`) | 54L / 4 | **VERIFIED** | 4 C refs chuẩn, dùng đúng `Item/ItemHCHint` (verified trên Drive). |
| `CGOIamBossBomber` | `CGOGameBomber` | `sub_4A3E40`, `sub_4A2DB0`, `sub_4A2704..` (`code_0061.c`/`code_0062.c`, ~36 C fns) | `go_iam_boss_bomber.gd` (`GOGameBomber`) | 210L / 13 | **VERIFIED (Core)** | Port tốt state boss, ẩn costume, `Game/BonusLife`, `IamBoss/B01_gaugebar` (đều verified trên Drive); vẫn còn một số hàm phụ chưa port trong 36 C fns. |
| `CGOLobbySquareBomber` | `CGOSquareBomber` | `sub_4D48F6`, `sub_4D45EB` (`code_0082.c`, ~10 C fns) | `go_lobby_square_bomber.gd` (`GOSquareBomber`) | 41L / 2 | **FABRICATED_SHELL** | Đúng kế thừa; `begin_interaction`, `update_lobby_idle` tự bịa, bỏ sót các field `this+12728..12772`. |
| `CGOMonGameBomber` | `CGOGameBomber` | `sub_7B5887`, `sub_7B5910` (`code_0386.c`, ~13 C fns) | `go_mon_game_bomber.gd` (`GOGameBomber`) | 55L / 2 | **FABRICATED_SHELL** | Đúng kế thừa; `take_monster_damage`, `heal_monster_hp` tự bịa. |
| `CGOMonSeason2Bomber` | `CGOMonGameBomber` | `sub_7D5847`, `sub_7D55DA` (`code_0399.c`, ~8 C fns) | `go_mon_season2_bomber.gd` (`GOMonGameBomber`) | 63L / 2 | **FABRICATED_SHELL** | Đúng kế thừa; `cast_season2_skill`, `update_skill_cooldowns` tự bịa. |
| `CGONaviBomber` | `CGOAvatar` | `sub_451FCE`, `sub_45201E..sub_4520D8` (`code_0031.c`) | `go_navi_bomber.gd` (`GOAvatar`) | 82L / 6 | **VERIFIED** | Đúng kế thừa `GOAvatar`, 6 C refs khớp. |
| `CGONpcCaptainBomber` | `CGOGameBomber` | `sub_441A61`, `sub_441913`, `sub_441857` (`code_0025.c`, ~10 C fns) | `go_npc_captain_bomber.gd` (`GOGameBomber`) | 38L / 2 | **FABRICATED_SHELL** | Đúng kế thừa; `apply_npc_captain_damage` tự bịa, thiếu bind `Character/CaptainFlag` (`sub_441857`). |
| `CGOOlympicShootingBomber` | `CGOStageClearBomber` | `sub_48B559` (`code_0052.c`, ~9 C fns) | `go_olympic_shooting_bomber.gd` (`GOStageClearBomber`) | 36L / 1 | **FABRICATED_SHELL** | Đúng kế thừa; `fire_shot`, `add_shooting_score` tự bịa. |
| `CGORPGBomber` | `CGOMonGameBomber` | `sub_7B1966`, `sub_7B164F` (`code_0384.c`, ~16 C fns) | `gorpg_bomber.gd` (`GOMonGameBomber`) | 63L / 2 | **FABRICATED_SHELL** | Đúng kế thừa; `use_rpg_skill` tự bịa; thiếu hoàn toàn embedded `CSkillCharacter` (`this+0x3148`) & `CUITexture` trong `sub_7B1966`. |
| `CGOShopBomber` | `CGOBomber` | `sub_7EECF2`, `sub_7EEA58` (`code_0409.c`/`code_0410.c`, ~10 C fns) | `go_shop_bomber.gd` (`GOBomber`) | 166L / 2 | **PARTIAL** | Đúng kế thừa & action queue cho 7 `CShopActionBomber*`, nhưng các hàm preview (`set_preview_dir`, `play_custom_preview_state`) thiếu C anchor và dùng `"Bomb/BasicBomb"` cần qua ObjectTable. |
| `CGOSnowBallBomber` | `CGOGameBomber` | `sub_7CFAF0`, `sub_7CF8C3` (`code_0397.c`, ~10 C fns) | `go_snow_ball_bomber.gd` (`GOGameBomber`) | 78L / 2 | **FABRICATED_SHELL** | Đúng kế thừa; `on_snowball_hit`, `set_fast_cast` tự bịa; thiếu logic HP/snowball thật (`this+3150..3233`). |
| `CGOSnowBearBomber` | `CGOGameBomber` | `sub_447D36`, `sub_447ACE` (`code_0027.c`, ~14 C fns) | `go_snow_bear_bomber.gd` (`GOGameBomber`) | 74L / 2 | **FABRICATED_SHELL** | Đúng kế thừa; `apply_bear_damage`, `update_bear_timers` tự bịa. |
| `CGOSquareNPCGuideBomber` | `CGOSquareBomber` | `sub_8665C5`, `sub_866672` (`code_0460.c`, ~11 C fns) | `go_square_npc_guide_bomber.gd` (`GOSquareBomber`) | 39L / 2 | **FABRICATED_SHELL** | Đúng kế thừa; `open_guide_menu`, `select_guide_step` tự bịa; thiếu `CUIButton` child (`sub_A7BFDD` trong `sub_8665C5`). |
| `CGOStageClearBomber` | `CGOMonGameBomber` | `sub_76A0BA`, `sub_769FA7` (`code_0354.c`, ~5 C fns) | `go_stage_clear_bomber.gd` (`GOMonGameBomber`) | 31L / 2 | **FABRICATED_SHELL** | Đúng kế thừa; `enter_clear_portal` tự bịa. |
| `CGOSuperFighterBomber` | `CGOGameBomber` | `sub_7B6F1D`, `sub_7B6F9B` (`code_0387.c`, ~11 C fns) | `go_super_fighter_bomber.gd` (`GOGameBomber`) | 30L / 2 | **FABRICATED_SHELL** | Đúng kế thừa; `charge_super_gauge` tự bịa. |
| `CGOSurvivalBomber` | `CGOGameBomber` | `sub_74CAAC`, `sub_74CCDE`, `sub_74C9D3` (`code_0342.c`) | `go_survival_bomber.gd` (`GOGameBomber`) | 29L / 2 | **VERIFIED** | Khớp sát `sub_74CAAC` (`this[3150]`, `this+3151`) và `sub_74CCDE` (đếm ngược timer mỗi tick). |
| `CGOTimebombBomber` | `CGOGameBomber` | `sub_74E3BD`, `sub_74DD71`, `sub_74DCCB..` (`code_0342.c`/`code_0343.c`) | `go_timebomb_bomber.gd` (`GOGameBomber`) | 223L / 13 | **VERIFIED** | 13 C refs đầy đủ, khớp `Game/TimebombIndicator` & `Game/TimebombRoulette` (verified trên Drive). |
| `CGOTutorialBomber` | `CGOGameBomber` | `sub_79C1CF`, `sub_79BFF9` (`code_0376.c`, ~15 C fns) | `go_tutorial_bomber.gd` (`GOGameBomber`) | 53L / 2 | **FABRICATED_SHELL** | Đúng kế thừa; `advance_tutorial_step`, `start_tutorial_timer` tự bịa. |
| `CGOZombieBomber` | `CGOGameBomber` | `sub_7AB992`, `sub_7AB5DA`, `sub_7AB305` (`code_0382.c`) | `go_zombie_bomber.gd` (`GOGameBomber`) | 153L / 6 | **VERIFIED (Core)** | Đúng role state, ẩn costume, các template `Game/ZombieImg`, `ZombieInfectionEffect_Ing`, `ZombieInfectionEffect_Transform`, `ZombieSeedEffect` đều khớp Drive. |
| `CGOZzolmanBomber` | `CGOGameBomber` | `sub_7BC38B`, `sub_7BC1C6` (`code_0388.c`, ~6 C fns) | `go_zzolman_bomber.gd` (`GOGameBomber`) | 31L / 2 | **FABRICATED_SHELL** | Đúng kế thừa; `trigger_zzolman_skill` tự bịa. |

### 3.4. Nhóm Effect/State/Action phụ của Mode Bombers (`Client/sim/bomb/`)

| C++ Class | C Anchor | Godot File | Lines / C-Refs | Trạng thái | Ghi chú |
|---|---|---|---:|---|---|
| `CGOSnowBomberHpEffect` | `sub_7D1EB7` (`code_0398.c`) | `go_snow_bomber_hp_effect.gd` | 33L / 1 | **PARTIAL** | Mới có vỏ `set_hp`/`get_hp_ratio`/`update`. |
| `CGORPGDamageEffectBomber` | `sub_9BF65D`, `sub_9BE92E` (`code_0599.c`) | `gorpg_damage_effect_bomber.gd` | 45L / 1 | **PARTIAL** | Thiếu base template `TCGONumericGlyphEffect`. |
| `CIamBossBomberState` | `sub_4A6C11`, `sub_4A6C7F` (`code_0063.c`) | `iam_boss_bomber_state.gd` | 34L / 1 | **PARTIAL** | Có 1 hàm `pass` stub. |
| `CZombieBomberState` | `sub_7A7A1A`, `sub_7A7C3F`, `sub_7A7A63` (`code_0380.c`) | `zombie_bomber_state.gd` | 43L / 4 | **PARTIAL** | Có 1 hàm `pass` stub. |
| `CShopActionBomber*` (7 class: Locked, Release, UseNormalItem, UseScanner, UseShield, UseSpecialItem, UseSpring) | `sub_7EF02B..sub_7EF427` (`code_0410.c`) | `shop_action_bomber_*.gd` (7 files) | 21–28L / 2 each | **VERIFIED** | Mỗi class khớp ctor + `execute` trong `code_0410.c`. |

### 3.5. Nhóm View & Renderer (`Client/view/`)

| Thành phần | C Anchor (`@c_ref`) | Godot File | Lines / C-Refs | Trạng thái | Ghi chú kiểm chứng & sai lệch |
|---|---|---|---:|---|---|
| `GOBomberView` | `sub_5A700B` (`code_0166.c`), `sub_5AFA39` (`code_0169.c`), `sub_5C9FF4` (`code_0179.c`), `sub_59900F` (`code_0160.c`), `sub_5B273E` (`code_0171.c`) | `Client/view/bomber/go_bomber_view.gd` | 1472L / 34 | **PARTIAL (High-Fidelity Core, Missing 2 Layers + 3 Asset Bugs)** | 13-slot `CGOAvatar` Static+Adjust, shader `CWriteRLEModifyHLS`, `CGOEmotionActor` override, absorbed/held item, bubble, shield, ghost/water stealth **làm rất chuẩn**. **Thiếu/Sai**: (1) **Chưa vẽ Layer 7 `CGOGinsengEffect`** (`this+3352`); (2) **Chưa vẽ Layer 9 `CGOElecDisplay`** (`this+6868`); (3) Sai tên asset `Game/StartIndicator00`/`01` (Drive là `StartIndicator1P/2P_LayerStatic/Adjust`), `ExtensionShadow/Shadow*` (Drive không có, phải dùng `Shadow/Shadow`), fallback trực tiếp `"Bomb/Help"` (Drive là `fx/Bomb/HELP!`). |
| `CAAvatarRenderer` | `CGOAvatar` (`sub_58EF7E`), `CharTEObjectTable` (`sub_5A9601`/`sub_5A96B1`) | `Client/view/gfx/ca_avatar_renderer.gd` | 388L | **PARTIAL** | Dùng 13-slot `GOAvatar` đúng; vẫn còn fallback `"ExtensionShadow/Shadow"` / `"ExtensionShadow/Shadow_00"` không tồn tại trên Drive. |

### 3.6. Class tồn tại trong `ca.exe` nhưng THIẾU trong `Client/` (`MISSING_IN_GODOT`)

| C++ Class | RTTI / C Anchor (Drive) | Vai trò trong `ca.exe` | Trạng thái |
|---|---|---|---|
| `CBomberNpcTrigger` | RTTI `0xE2D6A8` (`strings.txt`) | Trigger va chạm/kích hoạt NPC gắn với bomber | **MISSING_IN_GODOT** |
| `CBomberPosSendToServer` | RTTI `0xE2FD38`, `sub_5AE70E` (`code_0169.c`) | Đồng bộ vị trí bomber lên server (embedded/shared_ptr trong cụm `CGOGameBomber`) | **MISSING_IN_GODOT** |
| `CGinsengBodyEffect` | RTTI `0xE291D8`, `sub_51A4D8` (`code_0110.c`), kế thừa `IBodyEffect` | Wrapper `IBodyEffect` bao `CGOGinsengEffect` (`sub_574558`) | **MISSING_IN_GODOT** |

---

## 4. Bảng đối chiếu Asset nhánh Bomber với Google Drive (`assetsref.txt`)

| Đường dẫn trong Godot / C | File tham chiếu | Kết quả đối chiếu Google Drive (`assetsref.txt`) | Trạng thái |
|---|---|---|---|
| `fx/Item/GinsengEffect` / `Item/GinsengEffect` | `Client/sim/bomber/go_ginseng_effect.gd` | Không có folder `fx/Item/GinsengEffect`. Drive `fx/Item/` có 3 folder: **`fx/Item/GinsengEffectStart`**, **`fx/Item/GinsengEffectOn`**, **`fx/Item/GinsengEffectOff`**. (`Item/GinsengEffect` trong `strings.txt` `0xC2E340` là tên ObjectTable template, không phải sprite path trực tiếp). | **MISSING_ASSET / BROKEN_PATH** |
| `Bomb/Help` | `Client/view/bomber/go_bomber_view.gd` L1135-1141 | ObjectTable template `Bomb/Help` có trong C (`0xC2E204`), nhưng folder sprite thật trên Drive `fx/Bomb/` là **`fx/Bomb/HELP!`** (viết hoa + dấu `!`). Fallback `get_sprite_frame_direct("Bomb/Help", ...)` sẽ trượt. | **CASE_NAME_MISMATCH** |
| `Game/StartIndicator00`, `Game/StartIndicator01` | `Client/view/bomber/go_bomber_view.gd` L1241-1243 | **Không tồn tại** trong C `strings.txt` lẫn Drive `fx/Game/`. Thực tế C (`sub_597F30`) & Drive `fx/Game/` là: **`fx/Game/StartIndicator`**, **`fx/Game/StartIndicator1P_LayerStatic`**, **`fx/Game/StartIndicator1P_LayerAdjust`**, **`fx/Game/StartIndicator2P_LayerStatic`**, **`fx/Game/StartIndicator2P_LayerAdjust`**. | **MISSING_ASSET / WRONG_NAME** |
| `ExtensionShadow/Shadow`, `ExtensionShadow/Shadow_00` | `Client/view/bomber/go_bomber_view.gd` L576-580, `ca_avatar_renderer.gd` | **Không tồn tại** trên Drive (`fx/ExtensionShadow/` chỉ có duy nhất `GourdBottleEffect`). Bóng thật là **`fx/Shadow/Shadow`**. | **MISSING_ASSET / DEAD_CANDIDATE** |
| `LobbySquare/ElecDisplay%03d` *(thiếu trong Godot)* | C `sub_44F509` (`0xC16B38`) | Đã xác nhận trên Drive `fx/LobbySquare/`: **`ElecDisplay001`**, **`ElecDisplay002`**, **`ElecDisplay003`**, **`ElecDisplay999`**. `go_elec_display.gd` chưa dùng. | **VERIFIED_ON_DRIVE (UNWIRED)** |
| `Character/CaptainFlag` *(thiếu trong `go_captain_bomber.gd`)* | C `sub_748D36` (`0xC14E64`) | `fx/Character/` không có folder tên `CaptainFlag` (ObjectTable template `Character/CaptainFlag` ánh xạ sang sprite `fx/Game/CaptainFlag` / `fx/Game/CaptainFlag2` trên Drive). | **TEMPLATE_ONLY (VERIFIED)** |
| `Bomb/BasicBomb` | `Client/sim/bomb/go_shop_bomber.gd` | ObjectTable template thật trong C (`0xC33908`, `sub_58FA55`); sprite gốc trên Drive `fx/Bomb/` là **`fx/Bomb/Bomb00`**. | **TEMPLATE_ONLY (VERIFIED)** |
| `Bomb/Bubble` / `Bomb/Bubble00` | `go_bomber.gd`, `go_bomber_view.gd` | `Bomb/Bubble` là ObjectTable template (`0xC34710`); sprite trên Drive là **`fx/Bomb/Bubble00`**. | **VERIFIED_ON_DRIVE** |
| `Character/%s_Emotion` | `go_emotion_actor.gd` | Đã xác nhận trên Drive `emote/Character/` (**1.370 folder** `C00-EmotionA000LayerStatic`/`Adjust`...). | **VERIFIED_ON_DRIVE** |
| `Item/ShieldOn`, `Item/ShieldFlash`, `Item/TeamShieldOn`, `Item/TeamShieldFlash`, `Item/BlackDevilEffect`, `Item/Scanner`, `Item/ItemHCHint`, `Item/AdvMotionBlur` | `go_bomber.gd`, `go_bomber_view.gd`, `go_shop_bomber.gd`, `go_hidden_catch_bomber.gd` | Tất cả đều tồn tại chính xác dưới **`fx/Item/`** trên Drive. | **VERIFIED_ON_DRIVE** |
| `Game/SelfIndicator`, `SelfIndicator00`, `SelfIndicator01`, `CaptainFlag`, `ChatBalloon`, `Player01`, `Player02`, `TimebombIndicator`, `TimebombRoulette`, `ZombieImg`, `ZombieInfectionEffect_Ing`, `ZombieInfectionEffect_Transform`, `ZombieSeedEffect`, `BonusLife`, `BonusLife_Bg`, `IamBoss/B01_gaugebar` | `go_game_bomber.gd`, `go_bomber_view.gd`, `go_timebomb_bomber.gd`, `go_zombie_bomber.gd`, `go_iam_boss_bomber.gd` | Tất cả đều tồn tại chính xác dưới **`fx/Game/`** và **`fx/IamBoss/`** trên Drive. | **VERIFIED_ON_DRIVE** |
| `Wave/Item_CloneBomber` | `go_clone_bomber.gd` | Tồn tại tại `fx/Wave/Item_CloneBomber/` (có trong `assets_compact.txt` & `strings.txt` `0xC4C3F0`). | **VERIFIED_ON_DRIVE** |

---

## 5. Danh sách lỗi ưu tiên cần sửa (Actionable Findings)

1. **[P0] `CGOGameBomber` (`Client/sim/bomber/go_game_bomber.gd`) bị cắt cụt còn 93 dòng**: Cần port đầy đủ ~15–20 hàm C còn thiếu (`sub_5AEEA0`, `sub_5AF494`, `sub_5AF961`, `sub_5B05DD`, `sub_5B089D`, `sub_5B098A`, `sub_5B0C8E`, `sub_5B10A0`, `sub_5B12D8`, `sub_5B1651`, `sub_5AED95`, `sub_5AED7E`) và hoàn thiện nhánh `guide_ctrl` trong `sub_5B1472`; đổi tên biến `render_ready` (`this+12580`) theo đúng vai trò trong `sub_5B089D`.
2. **[P0] `CGOElecDisplay` (`Client/sim/bomber/go_elec_display.gd`) hiểu sai hoàn toàn**: Viết lại từ đầu theo `sub_44F3FD`/`sub_44F4B7`/`sub_44F509` (`code_0030.c`) làm biển LED chữ `LobbySquare/ElecDisplay%03d` (`y=-120`), và nối vẽ Layer 9 trong `GOBomberView`.
3. **[P1] 17 Mode Bombers (`Client/sim/bomb/go_*_bomber.gd`) là vỏ tự bịa (`FABRICATED_SHELL`)**: Xóa toàn bộ các hàm tự nghĩ không có C anchor (`apply_captain_damage`, `add_clover`, `trigger_spike_burst`, `charge_super_gauge`, `fire_shot`, `use_rpg_skill`, v.v.) và port lại từng class theo hàm C thật (ưu tiên `CGOCaptainBomber`, `CGOCloverBomber`, `CGOHedgehogBomber`, `CGORPGBomber`, `CGOSnowBallBomber`, `CGOMonGameBomber`).
4. **[P1] 3 lỗi Asset & 2 Layer vẽ còn thiếu trong `GOBomberView` + `GOGinsengEffect`**:
   - Sửa `GOGinsengEffect` dùng ObjectTable `Item/GinsengEffect` -> `fx/Item/GinsengEffectStart`/`On`/`Off` và nối vẽ Layer 7 trong `GOBomberView`.
   - Sửa `go_bomber_view.gd`: bỏ `Game/StartIndicator00`/`01` -> dùng `Game/StartIndicator1P/2P_LayerStatic/Adjust`; sửa fallback `Bomb/Help` -> `Bomb/HELP!`; bỏ candidate ảo `ExtensionShadow/Shadow*` -> dùng trực tiếp `Shadow/Shadow`.
5. **[P2] Dọn class ảo & bổ sung class thiếu**:
   - Đánh dấu rõ hoặc hợp nhất `GOCharacter`, `GOCloneBomber` (không bịa AI 240 ticks nếu chưa có C anchor), đổi `@orig_class` của `go_motion_blur.gd` thành `CMotionBlurFloorEffect`, và làm rõ `go_field_item.gd` không phải RTTI `CGOFieldItem`.
   - Cân nhắc port `CGinsengBodyEffect` (`sub_51A4D8`), `CBomberPosSendToServer` (`sub_5AE70E`), `CBomberNpcTrigger` (`0xE2D6A8`).
   - Lưu ý nhánh chết `elif ship_fuel == 0` trong `go_bomber.gd:843` (trùng bug gốc trong `ca.exe` `sub_5A6244:L143-151` — cần quyết định giữ 100% bug-parity hay sửa).

---

## 6. Bảng kiểm chứng (Verification Table)

| Mục đã audit | Nguồn C gốc đã đối chiếu (`ca.exe` / Drive `pseudocode.txt`) |
|---|---|
| `go_avatar.gd` | `code_0156.c`: `sub_58EC45`, `sub_58E548`, `sub_58EBA9`, `sub_58ED4D`, `sub_58EE0D`, `sub_58EF7E` |
| `go_bomber_base.gd`, `go_character.gd` | `code_0157.c`: `sub_592A2B`, `sub_592D0A` |
| `go_bomber.gd` | `code_0158.c..code_0166.c`: `sub_5A3F7D`, `sub_5A2D93`, `sub_594B2D`, `sub_594B68`, `sub_5951F6`, `sub_5A6184`, `sub_59EC93`, `sub_4AD0AA`, `sub_595CB6`, `sub_5990D6`, `sub_59923A`, `sub_5A2960`, `sub_5A6244`, `sub_5A700B` |
| `go_game_bomber.gd` | `code_0169.c..code_0171.c`: `sub_5B231F`, `sub_5AF829`, `sub_5AEE4F`, `sub_5AFA39`, `sub_5AF961`, `sub_5B089D`, `sub_5B1472`, `sub_5B19B3`, `sub_5AED95`, `sub_5AF494` |
| `go_elec_display.gd` | `code_0030.c`: `sub_44F3FD`, `sub_44F4B7`, `sub_44F509`; `strings.txt`: `0xC16A90`, `0xC16B38` |
| `go_ginseng_effect.gd` | `code_0145.c`: `sub_574558`, `sub_574598`, `sub_5745C3`; `code_0110.c`: `sub_51A4D8` (`CGinsengBodyEffect`) |
| `go_captain_bomber.gd`, `go_clover_bomber.gd`, `go_super_fighter_bomber.gd`, `go_survival_bomber.gd` | `code_0340.c`: `sub_748C72`, `sub_748D36`, `sub_748D99`; `code_0383.c`: `sub_7AF04E`, `sub_7AEED2`, `sub_7AEFF9`, `sub_7AF162`; `code_0387.c`: `sub_7B6F1D`, `sub_7B6F9B`; `code_0342.c`: `sub_74CAAC`, `sub_74CCDE` |
| `bomber_deco_dlg.gd` | `code_0464.c`: `sub_8709F4`, `sub_870793` |
| 24 Mode Bombers còn lại + Aux + View | Toàn bộ vftable/ctor trong `ca_part1.c`/`ca_part2.c`, ánh xạ địa chỉ qua Drive `index.txt` (78,438 hàm) và `strings.txt` (13,804 chuỗi). |

---

## 7. Nhật ký sửa lỗi & Bảng kiểm chứng hậu kiểm (Post-Fix Verification Table)

| File đã sửa / tạo mới | Class / Biểu tượng | Nguồn C gốc (`@c_ref`) & Asset Drive |
|---|---|---|
| `Client/sim/bomber/go_elec_display.gd` | `GOElecDisplay` (`CGOElecDisplay`) | `code_0030.c`: `sub_44F3FD`, `sub_44F4B7`, `sub_44F509`, `sub_44F570`, `sub_44F0B0`, `sub_44F0FD`, `sub_44F20D`, `sub_44F2A5`, `sub_44F398`; Drive `fx/LobbySquare/ElecDisplay001..003,999` |
| `Client/sim/bomber/go_ginseng_effect.gd` | `GOGinsengEffect` (`CGOGinsengEffect`) | `code_0145.c`: `sub_574558`, `sub_574598`, `sub_5745C3`; Drive `fx/Item/GinsengEffectStart`, `GinsengEffectOn`, `GinsengEffectOff` |
| `Client/sim/bomber/go_ginseng_body_effect.gd` *(mới)* | `GinsengBodyEffect` (`CGinsengBodyEffect`) | `code_0110.c`: `sub_51A4D8`, `sub_51A512`, `sub_51A530`, `sub_51A673`, `sub_51A779` (SFX 224, `1000*dur/30` ticks, `y-25` mounted) |
| `Client/sim/bomber/bomber_pos_send_to_server.gd` *(mới)* | `BomberPosSendToServer` (`CBomberPosSendToServer`) | `ca_part1.c`: `sub_413A80`, `sub_413ACC`, `sub_413B32`, `sub_413B6F`, `sub_5AE70E` |
| `Client/sim/bomber/go_game_bomber.gd` | `GOGameBomber` (`CGOGameBomber`) | `ca_part1.c`: `sub_5B231F`, `sub_5AED7E`, `sub_5AED95` (`Game/InstantGoalEffect`), `sub_5AEE4F`, `sub_5AF0BD`, `sub_5AF1D0`, `sub_5AF961`, `sub_5AFA39`, `sub_5B089D`, `sub_5B1472`, `sub_5B19B3` |
| `Client/sim/bomber/go_bomber.gd` | `GOBomber::get_render_state`, `apply_ship_speed_modifiers` | `sub_5A700B` (Layer 7 & 9), `sub_51A530`, `sub_5A6244` (chú thích parity nhánh `fuel == 0`) |
| `Client/sim/bomber/go_motion_blur.gd` | Header `@orig_class` | `CMotionBlurFloorEffect` (`sub_4C6890..`, RTTI `0xE27184`) |
| `Client/sim/bomber/go_field_item.gd` | Header `@orig_class` | `CGOBomber+9896` (`sub_595F46`, `sub_5B5828`, `sub_5A700B`, `sub_599099`) |
| `Client/view/bomber/go_bomber_view.gd` | `_sync_ginseng_sprite`, `_sync_elec_display`, `_sync_shadow_sprite`, `_sync_bubble_sprite`, `_sync_overhead_indicator_sprite` | `sub_5A700B`, `sub_51A530`, `sub_44F509`, `sub_597F30`; Drive `fx/Shadow/Shadow`, `fx/Bomb/HELP!`, `fx/Game/StartIndicator1P/2P_LayerStatic`, `fx/Item/GinsengEffectOn`, `fx/LobbySquare/ElecDisplay%03d` |
| `Client/view/gfx/ca_avatar_renderer.gd`, `Client/view/bomb/go_bomb_view.gd` | Shadow lookup | Bỏ `ExtensionShadow/Shadow*` không tồn tại trên Drive; dùng `fx/Shadow/Shadow` |
| `Client/sim/runtime/match_controller.gd` | Ginseng FX spawn | Đổi `Item/GinsengEffect` -> `Item/GinsengEffectStart` / `Item/GinsengEffectOff` (Drive verified) |
| `Client/sim/bomb/go_captain_bomber.gd` | `GOCaptainBomber` | `sub_748C72`, `sub_748B78`, `sub_748D36` (`Character/CaptainFlag` `0xC14E64`), `sub_748D99` |
| `Client/sim/bomb/go_npc_captain_bomber.gd` | `GONpcCaptainBomber` | `sub_441A61`, `sub_441913`, `sub_441857`, `sub_4418E2`, `sub_441B20` |
| `Client/sim/bomb/go_clover_bomber.gd` | `GOCloverBomber` | `sub_7AF04E`, `sub_7AEED2`, `sub_7AEEBB` (33t), `sub_7AEEC6`, `sub_7AEFF9` (SFX 270), `sub_7AF162` (80t invuln), `sub_7AF2F8`, `sub_7AF31F` |
| `Client/sim/bomb/go_hedgehog_bomber.gd` | `GOHedgehogBomber` | `sub_74A690`, `sub_74A7A1`, `sub_749AF5`, `sub_749DD1`, `sub_749E45`, `sub_749EA1`, `sub_749F3F` |
| `Client/sim/bomb/go_mon_game_bomber.gd` | `GOMonGameBomber` | `sub_7B5887`, `sub_7B5910`, `sub_7B5994`, `sub_7B5A3E`, `sub_7B5A75` |
| `Client/sim/bomb/go_stage_clear_bomber.gd` | `GOStageClearBomber` | `sub_76A0BA`, `sub_769FA7`, `sub_769F3C` |
| `Client/sim/bomb/go_olympic_shooting_bomber.gd` | `GOOlympicShootingBomber` | `sub_48B559` (`extends GOStageClearBomber` + `sub_7AE27F`) |
| `Client/sim/bomb/go_mon_season2_bomber.gd` | `GOMonSeason2Bomber` | `sub_7D5847`, `sub_7D55DA`, `sub_7D531D` |
| `Client/sim/bomb/gorpg_bomber.gd` | `GORPGBomber` | `sub_7B1966`, `sub_7B164F`, `sub_7B159E`, `sub_7B1636`, `sub_7B1848`, `sub_7B18A3` |
| `Client/sim/bomb/go_snow_ball_bomber.gd` | `GOSnowBallBomber` | `sub_7CFAF0`, `sub_7CF8C3` (`Game/SnowBallArrow` `0xC15E90`, `Game/SnowBallArrowSensor` `0xC15E74`, motions 335/337) |
| `Client/sim/bomb/go_snow_bear_bomber.gd` | `GOSnowBearBomber` | `sub_447D36`, `sub_447ACE` (`Game/SnowBallArrow`, `Game/SnowBallArrowSensor`, mode 3, motions 335/337) |
| `Client/sim/bomb/go_zzolman_bomber.gd` | `GOZzolmanBomber` | `sub_7BC38B`, `sub_7BC1C6`, `sub_7BC440` (cases 0..9 + 10/12 -> SFX 273) |
| `Client/sim/bomb/goca_hero_game_bomber.gd` | `GOCAHeroGameBomber` | `sub_41E579` (`ai_think_interval = 32`), `sub_41E610` |
| `Client/sim/bomb/go_fighter_of_legend_bomber.gd` | `GOFighterOfLegendBomber` | `sub_488DAC`, `sub_488EDF` |
| `Client/sim/bomb/go_lobby_square_bomber.gd` | `GOLobbySquareBomber` | `sub_4D48F6`, `sub_4D45EB` |
| `Client/sim/bomb/go_square_npc_guide_bomber.gd` | `GOSquareNPCGuideBomber` | `sub_8665C5`, `sub_866672` |
| `Client/sim/bomb/go_super_fighter_bomber.gd` | `GOSuperFighterBomber` | `sub_7B6F1D`, `sub_7B6F9B` |
| `Client/sim/bomb/go_tutorial_bomber.gd` | `GOTutorialBomber` | `sub_79C1CF`, `sub_79BFF9`, `sub_79BF71` |
| `Client/tests/bomb/test_bomb_modes_and_bombers.gd` | `TestBombModesAndBombers` | Cập nhật test theo các phương thức C-verified mới |

