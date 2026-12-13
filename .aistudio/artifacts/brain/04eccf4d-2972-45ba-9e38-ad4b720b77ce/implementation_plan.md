# Kế Hoạch Nối Đủ 100% Assets & Hệ Thống Sự Kiện JSON

Lộ trình 4 giai đoạn đưa tỷ lệ gắn kết tài nguyên từ mức hiện tại (~17% / 22.612 entry trên 4 gói manifest) lên **100% khả dụng**, kết hợp một cơ chế **cấu hình sự kiện JSON tập trung** kèm bảng bật/tắt trực tiếp trong game để kích hoạt các sự kiện mùa, mini-game và nội dung đặc biệt bất cứ lúc nào.

---

## Quyết Định Đã Chốt & Phạm Vi Triển Khai

> [!IMPORTANT]
> Ba quyết định kiến trúc dưới đây đã được chốt ở bước làm rõ và sẽ chi phối toàn bộ quá trình triển khai:

- **Thứ tự ưu tiên giai đoạn**: Làm **Giao diện UI gốc** trước → **Kho Thời trang, Biểu cảm & Icon** → **Chế độ phụ, Boss, Quảng trường & Âm thanh** → **Hệ thống Sự kiện JSON & Kiểm định 100%**.
- **Chiến lược kho 9.165 đồ trang trí & icon**: Xây dựng bộ nạp tự động đọc trực tiếp toàn bộ 3 gói `charte`, `emote`, `fxasset` vào **Cửa hàng** và **Kho đồ** (có phân trang nhanh, lọc theo khe trang bị, tìm kiếm và mặc thử trực tiếp) thay vì nhập tay từng món.
- **Cơ chế kích hoạt sự kiện**: Gom toàn bộ sự kiện mùa, mini-game và giao diện đặc biệt vào **một file JSON tập trung** (`events_config.json`) đi kèm **bảng bật/tắt trực tiếp ngay trong game** để thử nghiệm và kích hoạt tức thì mà không cần sửa code.

---

## 1. Tổng Quan & Bức Tranh Toàn Bộ 22.612 Tài Nguyên

Mục tiêu không phải chỉ chèn đường dẫn hình thức, mà đảm bảo **mọi entry trong cả 4 manifest** (`fx`: 13.447, `emote`: 5.459, `charte`: 3.695, `fxasset`: 11) đều có điểm hiển thị, bộ nạp động hoặc cờ kích hoạt sự kiện thực tế khi người chơi mở đúng màn hình/chế độ tương ứng.

- **Đối tượng sử dụng**: Người chơi và quản trị nội dung muốn trải nghiệm trọn vẹn giao diện Boom Online nguyên bản 800×600, mặc thử đủ hàng nghìn vật phẩm thời trang, chơi đủ các chế độ phụ và bật/tắt các mùa sự kiện (Giáng Sinh, Olympic, Câu cá, CAHero, Trồng cây, Vòng quay...) theo ý muốn.
- **Giá trị cốt lõi**:
  - Xóa bỏ giao diện fallback vẽ tay, thay bằng sprite gốc đồng bộ từ màn hình Đăng nhập đến HUD trong trận.
  - Chuyển từ khai báo thủ công (37 món) sang kiến trúc **hướng dữ liệu (data-driven)** để tự động phủ 100% kho vật phẩm và biểu cảm.
  - Biến toàn bộ nội dung theo mùa/sự kiện thành cấu hình JSON dễ quản lý, mở rộng và bật/tắt ngay trong game.

---

## 2. Lộ Trình 4 Giai Đoạn & Trải Nghiệm Người Dùng

### Giai đoạn 1 — Hoàn thiện 100% Giao diện UI gốc (~2.900 entry)
Thay thế toàn bộ các panel, nút bấm, tab, thanh cuộn và hộp thoại fallback bằng sprite gốc chuẩn 800×600, giữ nguyên tính tương tác mượt mà:
- **Các màn hình chính**: Hoàn thiện bộ nút, khung phòng, nhãn trạng thái, tab bộ lọc và thanh cuộn của Đăng nhập, Chọn kênh, Sảnh chờ, Phòng chờ (gồm cả biến thể AI Battle, Boss, Đấu Đội), Cửa hàng, Hồ sơ cá nhân (`MyInfo`) và HUD trong trận (`Game` — khung nhân vật, bảng kỹ năng, thông báo Kill/Combo, thanh máu Boss, đồng hồ đếm ngược).
- **Hệ thống hộp thoại & tiện ích cộng đồng**: Gắn sprite gốc cho Hộp thoại xác nhận, Mật khẩu cấp 2, Ghép đồ, Cặp đôi, Bang hội, Giao dịch, Chợ người chơi, Chợ Sách Phép, Bảng xếp hạng, Loa lớn, Thì thầm, Hướng dẫn tân thủ, Thanh công cụ toàn cục (`GlobalUI`), ảnh xem trước chủ đề bản đồ (`Theme`) và toàn bộ thành phần dùng chung (`Etc`, `Level`, `Icon`, `OneClick`, `BnbNavi`, `Ladder`).
- **Phản hồi tương tác**: Mọi nút 4 trạng thái (bình thường / rê chuột / nhấn / vô hiệu hóa) đều ăn đúng khung sprite gốc, đi kèm âm thanh nút `Bt_*` và hộp thoại giữ hoạt ảnh bật mở mượt.

### Giai đoạn 2 — Tự động hóa 100% Kho Thời trang, Biểu cảm, Nhân vật & Vật phẩm (~11.600 entry)
Đẩy tỷ lệ phủ từ ~30% lên **~75%** trong một bước nhờ cơ chế tự động lập chỉ mục trực tiếp từ manifest:
- **Bộ lập chỉ mục Thời trang tự động**: Tự động đọc toàn bộ `AvatarDeco`, `CharDeco`, `CharDecoAdj`, `BombDeco`, `GradeDeco`, `LadderDeco`, `IDDX`, `IDDeco`, `Slot`, `Fanfare`, `emote/Character` và tự ghép cặp với kho `Icon` tương ứng (`charte/Icon` + `emote/Icon`).
- **Cửa hàng & Kho đồ quy mô lớn**: Hỗ trợ phân trang nhẹ, lọc nhanh theo từng nhóm (Trang phục, Cánh/Phụ kiện, Khung ô chờ, Nền/Viền tên, Cờ hiệu, Bom trang trí, Biểu cảm nhân vật, Thú cưng, Thuyền/Phương tiện, Vật phẩm trận đấu), thanh tìm kiếm tức thì và xem thử trực tiếp đủ 9 lớp ngay trên nhân vật.
- **Mở rộng Nhân vật, Biểu cảm, Thú cưng & Vật phẩm trận**:
  - Mở khóa đủ dàn nhân vật mở rộng (`C08`–`C18`, `StaticChar`, hiệu ứng `MotionBlur`, `ExtensionShadow`) bên cạnh 8 nhân vật gốc `C00`–`C07`.
  - Gắn phím tắt & bảng chọn **Biểu cảm (`emote/Character`)** ngay trong Phòng chờ, Quảng trường và trong trận đấu.
  - Hoàn thiện đủ danh mục **Thú cưng (`Pet`)**, **Thuyền/Xe (`Ship`)** và toàn bộ **Vật phẩm chiến đấu (`Item` + `SItem`)** dùng được trong trận và mua được ở Cửa hàng.

### Giai đoạn 3 — Chế độ phụ, Boss/Quái, Quảng trường & 100% Âm thanh (~5.200 entry)
Phủ trọn các chế độ chơi mở rộng và toàn bộ thư viện âm thanh còn lại:
- **Hệ thống Quái & Boss**: Kết nối đầy đủ sprite & kịch bản hành động của `Monster`, `MonsterSeason2`, `MapScriptTemplate` (`MonAction` / `MonInfo`), `StageClear`, `IamBoss`, `ConfusedFight`, `Antarctic` và `NM` (chế độ Thường/Quái mở rộng).
- **Quảng trường & Chế độ phụ**:
  - Nối toàn bộ bộ tile & giao diện Quảng trường (`TileSquare`, `TileLobbySquare`, `Square`, `LobbySquare`) để người chơi có thể di chuyển, mở bản đồ thu nhỏ và tương tác NPC trong Quảng trường.
  - Nối đủ tài nguyên giao diện & gameplay cho **Ẩn Số (`HiddenCatch` + `Prepare_HC`)** và **Đột kích RPG (`RPG` + `RPGMyInfo`)**.
- **Âm thanh 100% (492 `Wave` + 124 `MP3` + 30 `emote/Wave`)**: Bổ sung trọn vẹn giọng nhân vật, SFX quái/Boss/Season 2, SFX Ẩn Số, SFX giao diện phụ (`Ui_*`), nhạc Boss chuyển pha (`Normal` → `Bridge` → `Warning` → `Boss`), nhạc CAHero và nhạc chế độ phụ.

### Giai đoạn 4 — Hệ thống Sự kiện JSON tập trung & Cổng Kiểm Định 100% (~1.900 entry sự kiện + kiểm định)
Hoàn tất những tài nguyên mang tính thời điểm/sự kiện và đảm bảo không bỏ sót một entry nào:
- **File cấu hình `events_config.json` tập trung**: Một bảng cấu hình duy nhất liệt kê đầy đủ các sự kiện, mỗi sự kiện khai báo: trạng thái bật/tắt (`enabled`), nhãn hiển thị, nhạc nền ghi đè (`bgm_override`), phông nền/trang trí sảnh (`stage_overlays`), mini-game/cửa sổ gắn kèm (`feature_widgets`), vật phẩm/quà thưởng mở khóa (`unlock_prefixes`), và tùy chọn khoảng ngày hoạt động (`schedule`).
- **Các nhóm sự kiện được đóng gói trong JSON**:
  - **Lễ hội & Mùa**: Giáng Sinh (`Xmas`, `Carol00`–`03`, `WinterMainTheme`, hiệu ứng tuyết rơi `EventSnow`), Băng giá / Golem (`Antarctic`, `EventGolem`), Đăng nhập đặc biệt (`SpecialLogin`).
  - **Mini-game & Sự kiện cộng đồng**: Thế vận hội Boom (`BnbOlympic`), Chăm sóc cây sự kiện (`TakeCareOfEvent` + `DlgPlantTree`), Câu cá & Đổi cá (`FishingObjects` + `FishTrade`), Đại chiến Anh hùng (`CAHero` + 11 bản nhạc anh hùng), Thiên thần trắng (`WhiteAngel`), Vòng quay & Khuyến mãi sảnh (`MarbleCoin`, `BingGo`, `BigLuckBox`, `CAQuiz`, `Alsong`, `Bonus`, `BonusPrepare`, `PraticePrepare`).
- **Bảng Quản lý Sự kiện ngay trong game (Event Control Center)**: Mở trực tiếp từ nút **Sự kiện** ở Sảnh chờ hoặc phím tắt quản trị, hiển thị danh sách sự kiện với công tắc **Bật / Tắt từng mục**, nút **Bật tất cả / Tắt tất cả**, xem trước ngay ảnh banner + nhạc nền + nút mini-game xuất hiện trên thanh công cụ Sảnh/Phòng chờ, và tự lưu trạng thái xuống `events_config.json`.

---

## 3. Các Quyết Định Kiến Trúc & Lý Do Lựa Chọn

- **Tự động lập chỉ mục từ manifest thay vì nhập cứng từng vật phẩm**
  - *Cách chọn*: Viết bộ nạp động phân tích tên thư mục và quy ước đặt tên trong `charte`/`emote`/`fxasset` lúc khởi động, chỉ giữ danh sách ghi đè cho các vật phẩm đặc biệt (như tên tiếng Việt đẹp, giá bán, hoặc tọa độ tinh chỉnh).
  - *Lý do*: Nối một lần phủ ngay hơn 9.100 entry mà không tạo ra file cấu hình khổng lồ khó bảo trì; khi bổ sung gói PNG mới vào thư mục `Assets` là game tự nhận diện.
  - *Phương án đã loại*: Khai báo tay từng item dễ gây sót hàng nghìn entry và tốn công bảo trì lặp lại.

- **Tải lười (Lazy Loading) kết hợp bộ đệm có giới hạn**
  - *Cách chọn*: Chỉ đọc danh mục tên và metadata ở bước khởi động; texture PNG và âm thanh chỉ nạp vào RAM khi người chơi mở trang Shop/Kho đồ, vào bản đồ hoặc bật sự kiện đó, kết hợp cơ chế giải phóng bộ đệm khi vượt ngưỡng.
  - *Lý do*: Giữ thời gian khởi động nhanh và tránh tràn bộ nhớ khi danh mục lên tới hơn 22.000 tài nguyên.
  - *Phương án đã loại*: Nạp trước toàn bộ texture lúc mở game sẽ gây đơ và tốn RAM nghiêm trọng.

- **Kiến trúc Event Registry chạy bằng một file JSON tập trung**
  - *Cách chọn*: Mọi màn hình (Đăng nhập, Sảnh, Phòng chờ, Cửa hàng, Trận đấu, Âm thanh) đều lắng nghe tín hiệu thay đổi từ một trình quản lý sự kiện đọc `events_config.json`.
  - *Lý do*: Bật/tắt một sự kiện trên giao diện lập tức đổi nhạc nền, hiện biểu tượng mini-game, gắn lớp tuyết/banner sảnh và mở hộp thoại sự kiện tương ứng — vừa dễ kiểm thử 100% tài nguyên, vừa dễ vận hành sự kiện sau này.

---

## 4. Kiến Trúc Tổng Thể & Dòng Chảy Dữ Liệu *(Tham chiếu kỹ thuật)*

### Sơ đồ Kiến trúc Nối 100% Tài nguyên & Sự kiện JSON

```text
┌─────────────────────────────────────────────────────────────────────────┐
│                    NGUỒN DỮ LIỆU & MANIFEST (22.612)                    │
│  [fx: 13.447]  [emote: 5.459]  [charte: 3.695]  [fxasset: 11]           │
│                              +                                          │
│                   [ events_config.json (Sự kiện) ]                      │
└───────────────────┬───────────────────────────────┬─────────────────────┘
                    │                               │
                    ▼                               ▼
┌────────────────────────────────────┐   ┌────────────────────────────────┐
│     BỘ LẬP CHỈ MỤC & NẠP ĐỘNG      │   │     TRÌNH QUẢN LÝ SỰ KIỆN      │
│ • Catalog & ObjectTable Indexer    │   │ • Đọc / Lưu events_config.json │
│ • Manifest Cosmetic & Icon Indexer │   │ • Bật/Tắt từng sự kiện live    │
│ • Audio & Stage BGM Registry       │◄──┤ • Ghi đè BGM / Overlay / Quà   │
│ • Lazy Texture & Stream Cache      │   │ • Phát tín hiệu refresh UI     │
└─────────┬──────────────┬───────────┘   └───────────────┬────────────────┘
          │              │                               │
          ▼              ▼                               ▼
┌──────────────────┐ ┌──────────────────────┐ ┌───────────────────────────┐
│   UI GỐC 800×600 │ │ KHO ĐỒ & NHÂN VẬT    │ │ CHẾ ĐỘ CHƠI & SỰ KIỆN     │
│ • Login / Server │ │ • Shop phân trang    │ │ • PvP / Boss / Season 2   │
│ • Lobby / Prepare│ │ • Kho đồ & Mặc thử   │ │ • Quảng trường (Square)   │
│ • Shop / MyInfo  │ │ • 9 lớp Avatar       │ │ • Ẩn Số / RPG / Câu cá    │
│ • Dialogs / HUD  │ │ • C00–C18 / Emote    │ │ • Olympic / Trồng cây     │
│ • GlobalUI / Etc │ │ • Pet / Ship / Item  │ │ • Bảng Bật/Tắt Sự kiện    │
└──────────────────┘ └──────────────────────┘ └───────────────────────────┘
```

### Cấu trúc Dữ liệu `events_config.json`

Mỗi mục sự kiện trong file JSON tập trung theo một chuẩn thống nhất gồm các nhóm trường:
- **Định danh & Trạng thái**: `id`, `title`, `category` (`seasonal`, `minigame`, `boss`, `shop_promo`), `enabled` (`true`/`false`), `priority`.
- **Ghi đè Giao diện & Âm thanh**: `bgm_overrides` (ánh xạ theo từng màn hình), `stage_overlays` (lớp hiệu ứng/banner gắn lên Login/Lobby/Prepare), `global_ui_buttons` (nút lối tắt hiện trên thanh sự kiện).
- **Nội dung & Tài nguyên kích hoạt**: `asset_prefixes` (nhóm tài nguyên được mở hoạt động khi sự kiện bật), `dialog_type` (hộp thoại/mini-game mở ra khi người chơi bấm vào), `reward_items` (vật phẩm thưởng đưa vào kho đồ).

### Tương tác & Cổng Kiểm Định 100%

- **Luồng người chơi bật sự kiện**: Mở bảng Sự kiện → Bật công tắc (ví dụ: *Giáng Sinh* hoặc *Câu cá* hoặc *Olympic*) → Trình quản lý ghi trạng thái mới vào `events_config.json` → Phát tín hiệu cập nhật đồng loạt: thanh công cụ hiện nút sự kiện, Sảnh phủ hiệu ứng mùa, nhạc nền đổi sang bản tương ứng, và người chơi bấm nút để mở thẳng mini-game/cửa sổ sự kiện.
- **Luồng người chơi duyệt 9.165 đồ thời trang**: Mở Cửa hàng hoặc Kho đồ → Chọn danh mục (Trang phục / Khung / Nền tên / Cờ / Bom / Biểu cảm / Thú cưng) hoặc gõ từ khóa → Danh sách phân trang chỉ tải ảnh của các ô đang hiện trên màn hình → Bấm chọn để mặc thử 9 lớp trực tiếp hoặc phát thử fanfare/biểu cảm → Mua và trang bị lưu bền vững vào tài khoản.
- **Kiểm định cuối mỗi giai đoạn**: Chạy công cụ đối chiếu tự động giữa 4 file manifest và toàn bộ tập khóa tĩnh + bộ lập chỉ mục động + `events_config.json`, theo dõi tỷ lệ phủ tăng dần qua từng mốc (~17% → ~30% sau GĐ1 → ~75% sau GĐ2 → ~93% sau GĐ3 → **100% sau GĐ4**) kèm kiểm tra không còn lỗi kiểu dữ liệu hay đường dẫn sai chính tả.
