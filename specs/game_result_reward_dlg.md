# Spec: `CGameResultRewardDlg` (`sub_6FEB99`, `sub_6FC976`, `sub_6FCA4C`, `sub_6FC015`, `sub_6FD60B`)

## Hàm gốc (IDA `AnalizeVNClient/ca_unpacked.exe.i64`)
- `0x006FEB99` `CGameResultRewardDlg::CGameResultRewardDlg` (`sub_6FEB99`)
- `0x006FC976` `CGameResultRewardDlg::OpenRewardDialog` (`sub_6FC976`)
- `0x006FCA4C` `CGameResultRewardDlg::SelectByResultCode` (`sub_6FCA4C`)
- `0x006FC015` / `0x006FC083` constructor/destructor phần tử 784 byte trong mảng **5** rương thưởng (`this + 117`).
- `0x006FD60B` `CGameResultRewardDlg::BuildUI` (`sub_6FD60B`).

## Hằng số & Luật [XÁC NHẬN]
- `DLG_SIZE = (560, 250)` (`0x6FC9F6..0x6FC9FD`).
- `AUTO_CLOSE_TIMER_MS = 9000` (`0x6FC9A6`).
- `DLG_PARAM_Z_OR_ID = 600` (`0x6FC9EF`).
- `REWARD_BOX_COUNT = 5` (`sub_9DC18E(this + 117, 784, 5, sub_6FC015, sub_6FC083)` tại `0x6FECA6`).
- Mỗi slot `RewardBoxSlot` (`784` byte, `0x006FC015`):
  - `item_id: int = -1` (`this[0] = -1`)
  - `state: int = 0` (`this[179] = 0`)
  - `flags: int = 0` (`this[180] = 0`)
  - `label_a: String = ""` (`this[181..187]`)
  - `label_b: String = ""` (`this[188..194]`)
  - `selected_flag: int = 0` (`this[195] = 0`)
- Chọn sprite rương theo `result_code` (`0x006FCA4C`, gọi từ `0x6FDDF0..0x6FDE40`):
  - `result_code == 0` → `"Item/LuckyReward01"`
  - `result_code == 1` → `"Item/LuckyReward02"`
  - `result_code == 2` → `"Item/LuckyReward03"`
  - `result_code == 3` → `"Item/LuckyReward03"`
  - khác (`-1`) → `""`
- Nút trong `sub_6FD60B`: `Game/BT_RewChallenge` (`_1P`/`_2P`) và `Game/BT_RewUpgrade` (`_1P`/`_2P`); vị trí `BT_RewChallenge` tại `(194, 141)` (`0xC2, 0x8D`, `0x6FE359..0x6FE363`). Không có `Game/BT_RewFinish_1P` trong `sub_6FD60B`.
- Frame nền dưới: `Game/RewResultDlg01_1p` (`560×161`, viền trong suốt + ô đồng hồ `:`).
- Asset phụ trong `sub_6FD60B`: `Game/RewTimer` (`10` frame `12×14`), `Game/RewResultBar` (`517×17`).

## Chưa xác nhận [UNKNOWN]
- Chi tiết tọa độ từng rương trong `ResultRewardBox` (cách tính spacing) và packet chọn/mở rương từ server.
