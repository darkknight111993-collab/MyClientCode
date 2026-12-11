# Lộ Trình Port Toàn Bộ UI / GFX / Stage Classes (Godot 4 View Layer)

- Nguồn đối chiếu: `Client/Assets/ca_class_registry_traced.json` (1684 class gốc)
- Tổng số class UI/GFX/Stage cần port View: **817**
- Đã có logic Sim (`Client/sim/`): **287**
- Đã port View (`Client/view/`): **817 / 817 (100%)**

## Bảng Tiến Độ Từng Giai Đoạn (G1 -> G5)

| Giai đoạn | Phase | Nội dung | Thư mục View | Tổng | Sim | View | Trạng thái |
|---|---|---|---|---:|---:|---:|---|
| `G1.1` | `P1_GFX` | Phần 1.1 — Nạp ảnh tĩnh, Sprite, WDA/Pack, Texture & Canvas/Render 2D | `Client/view/gfx/` | 20 | 2 | 20 | ✅ DONE |
| `G1.2` | `P1_GFX` | Phần 1.2 — Font, Icon, Avatar Renderer, Glyph HUD & Animation/ScrollView | `Client/view/gfx/` | 20 | 14 | 20 | ✅ DONE |
| `G2.1` | `P2_UI_CORE` | Phần 2.1 — Cửa sổ, Panel, Motion, Button, Edit/MultiEdit/ChatEdit, Image, Label & WindowMan | `Client/view/ui/` | 36 | 8 | 36 | ✅ DONE |
| `G2.2` | `P2_UI_CORE` | Phần 2.2 — Bar/Progress/Slider, List/Scroll/Combo, Tab, CheckBox/Radio & ItemSlot/Layout | `Client/view/ui/` | 14 | 9 | 14 | ✅ DONE |
| `G2.3` | `P2_UI_CORE` | Phần 2.3 — Tooltip, MsgView/AdminMsg, IME Chat & UIConfig | `Client/view/ui/` | 4 | 1 | 4 | ✅ DONE |
| `G3.0` | `P3_CORE_STAGES` | Phần 3.0 — Khung Stage lõi & điều phối chuyển cảnh (CStage/StageMan) | `Client/view/stage/` | 10 | 10 | 10 | ✅ DONE |
| `G3.1A` | `P3_1_LOGIN` | Phần 3.1A — Màn hình Đăng nhập 1P/2P (CLoginStage / China) | `Client/view/stage/` | 3 | 3 | 3 | ✅ DONE |
| `G3.1B` | `P3_1_LOGIN` | Phần 3.1B — Dialog Đăng ký, Quên MK, Bảo mật & Xác thực Login | `Client/view/stage/login/` | 25 | 5 | 25 | ✅ DONE |
| `G3.2` | `P3_2_SERVER_COMMON` | Phần 3.2 — Chọn Máy chủ/Kênh & Hộp thoại chung (Option/Help/Setting) | `Client/view/stage/server/` | 38 | 12 | 38 | ✅ DONE |
| `G3.3A` | `P3_3_LOBBY_PREPARE` | Phần 3.3A — Sảnh chờ (CLobbyStage), Danh sách phòng & Tạo phòng | `Client/view/stage/lobby/` | 44 | 23 | 44 | ✅ DONE |
| `G3.3B` | `P3_3_LOBBY_PREPARE` | Phần 3.3B — Phòng chuẩn bị (CPrepareStage), Chọn Map, Nhân vật & Đội | `Client/view/stage/prepare/` | 53 | 23 | 53 | ✅ DONE |
| `G3.4` | `P3_5_GAME_HUD_RESULT` | Phần 3.4 — Màn hình Trận đấu (CGameStage), HUD, Minimap & Thanh vật phẩm | `Client/view/stage/game/` | 22 | 12 | 22 | ✅ DONE |
| `G3.5` | `P3_5_GAME_HUD_RESULT` | Phần 3.5 — Bảng kết quả (Result), LevelUp, Chế độ Boss/Zombie/HiddenCatch | `Client/view/stage/result/` | 62 | 9 | 62 | ✅ DONE |
| `G4.1` | `P4_SHOP_ECONOMY` | Phần 4.1 — Cửa hàng (CShopStage), Xem thử, Mua/Tặng quà & Giỏ đồ | `Client/view/stage/shop/` | 55 | 32 | 55 | ✅ DONE |
| `G4.2` | `P4_SHOP_ECONOMY` | Phần 4.2 — Kho đồ (Inventory/MyRoom), Hộp quà, Đấu giá & Ghép đồ | `Client/view/stage/shop/` | 53 | 12 | 53 | ✅ DONE |
| `G5.1` | `P5_SOCIAL_MODES` | Phần 5.1 — Bạn bè, Chat, Tin nhắn, Hồ sơ nhân vật & Ghép đôi (Couple) | `Client/view/social/` | 30 | 8 | 30 | ✅ DONE |
| `G5.2` | `P5_SOCIAL_MODES` | Phần 5.2 — Bang hội (Guild), Xếp hạng (Ranking/Ladder) & Nhiệm vụ (Quest) | `Client/view/social/` | 64 | 41 | 64 | ✅ DONE |
| `G5.3A` | `P5_SOCIAL_MODES` | Phần 5.3A — Sự kiện, Navi thông báo, Nuôi Pet, Điểm danh, Bingo & Mini-game | `Client/view/social/` | 51 | 8 | 51 | ✅ DONE |
| `G5.3B` | `P5_SOCIAL_MODES` | Phần 5.3B — Dialog phụ trợ, Thông báo hệ thống & Tiện ích mở rộng | `Client/view/social/` | 99 | 13 | 99 | ✅ DONE |
| `G5.4A` | `P5_FX` | Phần 5.4A — Hiệu ứng Giao diện, Chuyển cảnh & Hoạt ảnh UI | `Client/view/fx/` | 90 | 32 | 90 | ✅ DONE |
| `G5.4B` | `P5_FX` | Phần 5.4B — Hiệu ứng Trận đấu, Particle, Nổ bóng & Kỹ năng | `Client/view/fx/` | 24 | 10 | 24 | ✅ DONE |
