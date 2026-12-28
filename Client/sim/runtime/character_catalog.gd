class_name CharacterCatalog
extends RefCounted

# Official Boom Online character roster (mapped 1:1 with fx/Attr/BomberAttr/bomber_attr.json
# and fx/manifest.json sprite folders):
#   - Core playable      : 0..7   (C00..C07)
#   - Extended playable  : 8..18  (C08..C18)
#   - AI Battle / Event / CAHero : 20..39 (N01..N19, C15 EventNpcSanta)
#   - Zombie mode                : 41     (Z01)
#   - IamBoss mode               : 42     (B01)

const CHAR_C00: int = 0
const CHAR_DAO: int = 0
const CHAR_DIZNI: int = 1
const CHAR_MOS: int = 2
const CHAR_ETHI: int = 3
const CHAR_MARID: int = 4
const CHAR_BAZZI: int = 5
const CHAR_UNI: int = 6
const CHAR_KEPHI: int = 7
const CHAR_SUE: int = 8
const CHAR_HOOU: int = 9
const CHAR_LUXURY_MARID: int = 10
const CHAR_LUXURY_KEPHI: int = 11
const CHAR_SUPER_UNI: int = 12
const CHAR_LUXURY_DAO: int = 13
const CHAR_SUPER_BAZZI: int = 14
const CHAR_SUPER_SUE: int = 15
const CHAR_LODUMANI: int = 16
const CHAR_SANTA: int = 17
const CHAR_C07: int = 7
const CHAR_C08: int = 8
const CHAR_C18: int = 15

const CHAR_N01: int = 20
const CHAR_N02: int = 21
const CHAR_N03: int = 22
const CHAR_N04: int = 23
const CHAR_N05: int = 24
const CHAR_N06: int = 25
const CHAR_N07: int = 26
const CHAR_N08: int = 27
const CHAR_N09: int = 28
const CHAR_N10: int = 29
const CHAR_N11: int = 30
const CHAR_N12: int = 31
const CHAR_N13: int = 32
const CHAR_N14: int = 33
const CHAR_N15: int = 34
const CHAR_N16: int = 35
const CHAR_N17: int = 36
const CHAR_N18: int = 37
const CHAR_N19: int = 38
const CHAR_C15_EVENT: int = 39

const CHAR_Z01: int = 41
const CHAR_B01: int = 42

const GROUP_CORE: int = 0
const GROUP_EXTENDED: int = 1
const GROUP_NPC_SPECIAL: int = 2

const CORE_CHAR_IDS: Array[int] = [0, 1, 2, 3, 4, 5, 6, 7]
const EXTENDED_CHAR_IDS: Array[int] = [8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18]
const NPC_AI_CHAR_IDS: Array[int] = [
	20, 21, 22, 23, 24, 25, 26, 27, 28, 29,
	30, 31, 32, 33, 34, 35, 36, 37, 38, 39,
]
const SPECIAL_MODE_CHAR_IDS: Array[int] = [41, 42]

# Exact ca.exe classifications:
# - Selectable AI Battle bots (sub_96F4AE / sub_5E86FC): 20..23, 28..31, 32..35
# - Server-spawned Event NPCs (sub_970EBC / CAIBattleComponent): 24, 25, 26, 27, 36, 37, 39
# - CAHero Bosses (sub_42083E / sub_420B41 / sub_420E2C): 16 (Lodumani), 21, 22, 26, 27, 29, 34, 36, 37, 38
const AI_BATTLE_SELECTABLE_IDS: Array[int] = [20, 21, 22, 23, 28, 29, 30, 31, 32, 33, 34, 35]
const ORIGINAL_EVENT_NPC_IDS: Array[int] = [24, 25]
const AI_BATTLE_STALKER_EVENT_IDS: Array[int] = [36, 39]
const CAHERO_BOSS_IDS: Array[int] = [16, 21, 22, 26, 27, 29, 34, 36, 37, 38]

const CHAR_META: Dictionary = {
	# Core 0..7 (exact C++ ca_part1.c:483431-483502 & BomberAttr)
	0: {
		"code": "C00",
		"name": "Dao (Nhanh Nhảu)",
		"desc": "Nhanh Nhảu / Dao — chỉ số cân bằng (tốc độ 5..7, bóng 1..10, lực 1..7).",
		"select": "Shop/S_SelChara00",
		"color": Color(0.92, 0.24, 0.24, 1.0),
	},
	1: {
		"code": "C01",
		"name": "Dizni (Mật Ngọt)",
		"desc": "Mật Ngọt / Dizni — khởi đầu 2 bóng nước, lực tối đa 9.",
		"select": "Shop/S_SelChara01",
		"color": Color(0.96, 0.46, 0.66, 1.0),
	},
	2: {
		"code": "C03",
		"name": "Mos (Đầu Đinh)",
		"desc": "Đầu Đinh / Mos — di chuyển nhanh, chỉ số cân bằng (5..8 / 1..8 / 1..5).",
		"select": "Shop/S_SelChara02",
		"color": Color(0.24, 0.72, 0.36, 1.0),
	},
	3: {
		"code": "C05",
		"name": "Ethi (Mọt Sách)",
		"desc": "Mọt Sách / Ethi — đặt tới 10 bóng nước, tầm nổ tối đa 8.",
		"select": "Shop/S_SelChara03",
		"color": Color(0.22, 0.64, 0.94, 1.0),
	},
	4: {
		"code": "C04",
		"name": "Marid (Mắt Xanh)",
		"desc": "Mắt Xanh / Marid — khởi đầu 2 bóng nước (4..8 / 2..9 / 1..6).",
		"select": "Shop/S_SelChara04",
		"color": Color(0.58, 0.42, 0.92, 1.0),
	},
	5: {
		"code": "C06",
		"name": "Bazzi (Khò Khò)",
		"desc": "Khò Khò / Bazzi — tốc độ cao nhất nhóm cơ bản (5..9 / 1..6 / 1..7).",
		"select": "Shop/S_SelChara05",
		"color": Color(0.16, 0.46, 0.88, 1.0),
	},
	6: {
		"code": "C02",
		"name": "Uni (Bé Bỏng)",
		"desc": "Bé Bỏng / Uni — tầm nổ khởi đầu 2 (5..8 / 1..6 / 2..7).",
		"select": "Shop/S_SelChara06",
		"color": Color(0.98, 0.80, 0.18, 1.0),
	},
	7: {
		"code": "C07",
		"name": "Kephi (Thịt Mỡ)",
		"desc": "Thịt Mỡ / Kephi — lực nổ khởi đầu 2, tối đa 9 bóng (4..8 / 1..9 / 2..8).",
		"select": "Shop/S_SelChara07",
		"color": Color(0.95, 0.52, 0.18, 1.0),
	},

	# Special & Extended Playable 8..18 (exact C++ BomberAttr & sub_970B1D)
	8: {
		"code": "C08",
		"name": "Sue (Thiên Sứ)",
		"desc": "Thiên Sứ / Sue — nhân vật đặc biệt (5..8 / 1..8 / 1..8).",
		"select": "Shop/S_SelChara14",
		"color": Color(0.76, 0.88, 1.0, 1.0),
	},
	9: {
		"code": "C09",
		"name": "HooU (Tí Điệu)",
		"desc": "Tí Điệu / HooU — nhân vật đặc biệt (5..8 / 1..8 / 1..7).",
		"select": "Shop/S_SelChara15",
		"color": Color(0.96, 0.56, 0.82, 1.0),
	},
	10: {
		"code": "C10",
		"name": "Luxury Marid",
		"desc": "Marid Quý Tộc (Luxury Marid) — nâng cấp từ Marid (4..8 / 2..9 / 2..8).",
		"select": "Shop/S_SelChara10",
		"color": Color(0.62, 0.44, 0.96, 1.0),
	},
	11: {
		"code": "C11",
		"name": "Luxury Kephi",
		"desc": "Kephi Quý Tộc (Luxury Kephi) — nâng cấp từ Kephi (5..9 / 1..8 / 1..7).",
		"select": "Shop/S_SelChara11",
		"color": Color(0.96, 0.62, 0.24, 1.0),
	},
	12: {
		"code": "C12",
		"name": "Super Uni",
		"desc": "Siêu Uni (Super Uni) — nâng cấp từ Uni, kế thừa AvatarDeco A02 (4..8 / 1..9 / 2..9).",
		"select": "Shop/S_SelChara06",
		"color": Color(0.98, 0.84, 0.26, 1.0),
	},
	13: {
		"code": "C13",
		"name": "Luxury Dao",
		"desc": "Dao Quý Tộc (Luxury Dao) — nâng cấp từ Dao (6..9 / 1..8 / 1..7).",
		"select": "Shop/S_SelChara13",
		"color": Color(0.98, 0.34, 0.26, 1.0),
	},
	14: {
		"code": "C17",
		"name": "Super Bazzi",
		"desc": "Siêu Bazzi (Super Bazzi) — nâng cấp từ Bazzi, kế thừa AvatarDeco A06 (5..8 / 1..8 / 2..7).",
		"select": "Shop/S_SelChara05",
		"color": Color(0.24, 0.56, 0.98, 1.0),
	},
	15: {
		"code": "C18",
		"name": "Super Sue",
		"desc": "Siêu Sue (Super Sue) — nâng cấp từ Sue, kế thừa AvatarDeco A08 (5..9 / 1..8 / 1..7).",
		"select": "Shop/S_SelChara14",
		"color": Color(0.46, 0.90, 0.74, 1.0),
	},
	16: {
		"code": "C14",
		"name": "Lodumani (Hải Tặc)",
		"desc": "Thuyền trưởng Hải Tặc Lodumani (4..8 / 1..9 / 2..8).",
		"select": "Character/C14-Portrait_ALayerStatic",
		"color": Color(0.86, 0.30, 0.24, 1.0),
	},
	17: {
		"code": "C15",
		"name": "Santa (Ông Già Noel)",
		"desc": "Ông Già Noel Santa bản chơi được (4..8 / 2..9 / 1..8).",
		"select": "Character/C15-Portrait_ALayerStatic",
		"color": Color(0.92, 0.18, 0.22, 1.0),
	},
	18: {
		"code": "C16",
		"name": "C16",
		"desc": "Nhân vật mở rộng C16 trong BomberAttr (5..8 / 2..8 / 1..8; tên bản địa hóa gốc: unknown).",
		"select": "Character/C16-Portrait_ALayerStatic",
		"color": Color(0.32, 0.72, 0.98, 1.0),
	},

	# NPC / AI Battle / Event NPC / CAHero N01..N19 + C15 (id 39)
	# Mapped 1:1 with ca.exe (sub_96F4AE, sub_96D11F, sub_970EBC, sub_42083E, dword_E34048)
	20: {
		"code": "N01",
		"name": "Tê Tê",
		"desc": "Đội Nightmare (Season 1, ★2–★4). Khởi đầu với 2 quả bóng nước nhưng tầm nổ ngắn hơn; ở mức khó cao (Lv.52) biết né bóng và tự mang sẵn Kim.",
		"select": "Prepare/AIBattle_SelChara00",
		"role": "ai_season1",
		"color": Color(0.34, 0.66, 0.96, 1.0),
	},
	21: {
		"code": "N02",
		"name": "Khỉ Đột",
		"desc": "Đội Nightmare (Season 1, ★1–★3, mở sẵn) kiêm Boss CAHero Gorill. Tầm nổ khởi đầu rộng hơn bình thường nhưng chỉ đặt được 1 quả bóng nước tại một thời điểm.",
		"select": "Prepare/AIBattle_SelChara01",
		"role": "ai_season1_cahero",
		"color": Color(0.42, 0.78, 0.98, 1.0),
	},
	22: {
		"code": "N03",
		"name": "Yêu Quái",
		"desc": "Đội Nightmare (Season 1, ★1–★2, mở sẵn) kiêm Boss CAHero KongKong. Cấp độ thấp nhất (Lv.3–Lv.10), di chuyển đơn giản và không biết dùng vật phẩm nhặt được.",
		"select": "Prepare/AIBattle_SelChara02",
		"role": "ai_season1_cahero",
		"color": Color(0.96, 0.56, 0.28, 1.0),
	},
	23: {
		"code": "N04",
		"name": "Hồn Ma",
		"desc": "Đội Nightmare (Season 1, ★3–★5). Mạnh nhất bản 2009 (tới Lv.109), tốc độ và AI né đòn cao; tự trang bị sẵn Kim và Khiên để tự cứu.",
		"select": "Prepare/AIBattle_SelChara03",
		"role": "ai_season1",
		"color": Color(0.92, 0.36, 0.42, 1.0),
	},
	24: {
		"code": "N05",
		"name": "N05 · NPC Sự Kiện I",
		"desc": "NPC Sự Kiện đặc biệt (AIBattleEventNpc / SpecialNPC, sub_970EBC) do server thả vào trận; không chọn được ở phòng chờ AI Battle.",
		"select": "Character/N05-Portrait_ALayerStatic",
		"role": "event_npc",
		"color": Color(0.96, 0.64, 0.24, 1.0),
	},
	25: {
		"code": "N06",
		"name": "N06 · NPC Sự Kiện II",
		"desc": "NPC Sự Kiện đặc biệt cùng nhóm N05 (AIBattleEventNpc / SpecialNPC, sub_970EBC) do server thả vào trận; không chọn được ở phòng chờ AI Battle.",
		"select": "Character/N06-Portrait_ALayerStatic",
		"role": "event_npc",
		"color": Color(0.92, 0.48, 0.32, 1.0),
	},
	26: {
		"code": "N07",
		"name": "N07 · DarkHero",
		"desc": "NPC Sự Kiện DarkHeroEventNpc (sub_970EBC) & Boss CAHero chỉ số tối đa 10/10/10.",
		"select": "Character/N07-Portrait_ALayerStatic",
		"role": "event_npc_cahero",
		"color": Color(0.58, 0.28, 0.90, 1.0),
	},
	27: {
		"code": "N08",
		"name": "N08 · FortuneStar",
		"desc": "NPC Sự Kiện FortuneStarEventNpc (sub_970EBC) & Boss CAHero (chỉ số 9/7/9).",
		"select": "Character/N08-Portrait_ALayerStatic",
		"role": "event_npc_cahero",
		"color": Color(1.0, 0.78, 0.20, 1.0),
	},
	28: {
		"code": "N09",
		"name": "Kelly",
		"desc": "Nhóm Hotgirl (Season 2, Dễ, ★1, mở sẵn; gốc: Tutor). Chỉ số và AI ở mức cơ bản để người chơi làm quen.",
		"select": "Prepare/AIBattleSeason2_SelChara_Girl01",
		"role": "ai_season2_girl",
		"color": Color(0.96, 0.42, 0.74, 1.0),
	},
	29: {
		"code": "N10",
		"name": "Pinky",
		"desc": "Nhóm Hotgirl (Season 2, Dễ, ★1–★2) kiêm Boss CAHero SexyGirl2. Bắt đầu biết nhặt và sử dụng các vật phẩm rơi trên bản đồ.",
		"select": "Prepare/AIBattleSeason2_SelChara_Girl02",
		"role": "ai_season2_girl_cahero",
		"color": Color(0.94, 0.52, 0.86, 1.0),
	},
	30: {
		"code": "N11",
		"name": "Jean",
		"desc": "Nhóm Hotgirl (Season 2, Dễ, ★1–★3). Trưởng nhóm Top Girls; chỉ số tốc độ và độ dài tia nước cân bằng hơn, AI né bóng tốt ở mức ★3.",
		"select": "Prepare/AIBattleSeason2_SelChara_Girl03",
		"role": "ai_season2_girl",
		"color": Color(0.98, 0.48, 0.62, 1.0),
	},
	31: {
		"code": "N12",
		"name": "Ruby",
		"desc": "Nhóm Hotgirl (Season 2, Dễ, ★2–★4; gốc: Reina). Thành viên mạnh nhất nhóm nữ (tới Lv.52), chủ động né vùng nổ và có sẵn Kim tự giải cứu.",
		"select": "Prepare/AIBattleSeason2_SelChara_Girl04",
		"role": "ai_season2_girl",
		"color": Color(0.88, 0.44, 0.96, 1.0),
	},
	32: {
		"code": "N13",
		"name": "Yugi",
		"desc": "Nhóm Hotboy (Season 2, Khó, ★1–★3, mở sẵn; gốc: Shai). Chỉ số khởi điểm cao hơn nhóm nữ ở cùng cấp sao.",
		"select": "Prepare/AIBattleSeason2_SelChara_Boy01",
		"role": "ai_season3_boy",
		"color": Color(0.28, 0.56, 0.96, 1.0),
	},
	33: {
		"code": "N14",
		"name": "June",
		"desc": "Nhóm Hotboy (Season 2, Khó, ★2–★4). Tốc độ di chuyển nhanh, biết phối hợp đặt bóng ép góc và có sẵn Kim ở mức ★4.",
		"select": "Prepare/AIBattleSeason2_SelChara_Boy02",
		"role": "ai_season3_boy",
		"color": Color(0.32, 0.76, 0.92, 1.0),
	},
	34: {
		"code": "N15",
		"name": "Hippy",
		"desc": "Nhóm Hotboy (Season 2, Khó, ★3–★5; gốc: Indie) kiêm Boss CAHero BadBoy3. Trưởng nhóm Top Guys (tới Lv.109), sở hữu sẵn cả Kim lẫn Khiên.",
		"select": "Prepare/AIBattleSeason2_SelChara_Boy03",
		"role": "ai_season3_boy_cahero",
		"color": Color(0.46, 0.62, 0.98, 1.0),
	},
	35: {
		"code": "N16",
		"name": "Leo",
		"desc": "Nhóm Hotboy (Season 2, Khó, ★4–★6; gốc: Khun). NPC mạnh nhất toàn chế độ (Lv.163 ở ★6), tự trang bị bộ 3 đạo cụ Kim, Khiên và Lò xo.",
		"select": "Prepare/AIBattleSeason2_SelChara_Boy04",
		"role": "ai_season3_boy",
		"color": Color(0.24, 0.80, 0.56, 1.0),
	},
	36: {
		"code": "N17",
		"name": "Tò Mò",
		"desc": "NPC ẩn / thợ săn ảnh (Season 2, gốc: Stalker / FatStalker). Xuất hiện ngẫu nhiên quanh mốc 02:43 còn lại; khi xuất hiện, các Idol đứng yên hoặc chạy ra góc và bất tử. Hạ gục Tò Mò sẽ thắng ngay ván đấu và nhận hộp quà.",
		"select": "Character/N17-Portrait_ALayerStatic",
		"role": "event_stalker_cahero",
		"color": Color(0.96, 0.66, 0.26, 1.0),
	},
	37: {
		"code": "N18",
		"name": "N18 · FighterOfLegend",
		"desc": "NPC Sự Kiện (sub_970EBC) & Boss CAHero FighterOfLegend với đòn tấn công đặc biệt riêng.",
		"select": "Character/N18-Portrait_ALayerStatic",
		"role": "event_npc_cahero",
		"color": Color(0.98, 0.32, 0.56, 1.0),
	},
	38: {
		"code": "N19",
		"name": "N19 · WhiteAngel",
		"desc": "Boss CAHero WhiteAngel với chỉ số tối đa 10/10/10.",
		"select": "Character/N19-Portrait_ALayerStatic",
		"role": "cahero_boss",
		"color": Color(1.0, 0.84, 0.16, 1.0),
	},
	39: {
		"code": "C15",
		"name": "C15 · Santa (Event AI)",
		"desc": "NPC Sự Kiện Ông Già Noel (EventNpcSanta) trong AI Battle Mùa 2, dùng chung cơ chế xuất hiện với Mèo Ú (N17).",
		"select": "Shop/S_SelChara15",
		"role": "event_santa",
		"color": Color(0.92, 0.18, 0.22, 1.0),
	},

	# Special Mode Characters Z01 & B01
	41: {
		"code": "Z01",
		"name": "Z01 · Xác Sống Zombie",
		"desc": "Nhân vật chế độ Zombie - lây nhiễm người chơi khác khi chạm vào.",
		"select": "Character/Z01-Portrait_ALayerStatic",
		"color": Color(0.42, 0.82, 0.26, 1.0),
	},
	42: {
		"code": "B01",
		"name": "B01 · Đại Ca Boss",
		"desc": "Nhân vật chế độ Ta Là Trùm - sở hữu đòn nhảy dậm và khóa mục tiêu.",
		"select": "Character/B01-Portrait_ALayerStatic",
		"color": Color(0.92, 0.22, 0.18, 1.0),
	},
}


static func get_all_char_ids() -> Array[int]:
	var out: Array[int] = []
	out.append_array(CORE_CHAR_IDS)
	out.append_array(EXTENDED_CHAR_IDS)
	out.append_array(NPC_AI_CHAR_IDS)
	out.append_array(SPECIAL_MODE_CHAR_IDS)
	return out


static func get_group_char_ids(group_idx: int) -> Array[int]:
	match group_idx:
		GROUP_CORE:
			return CORE_CHAR_IDS.duplicate()
		GROUP_EXTENDED:
			return EXTENDED_CHAR_IDS.duplicate()
		GROUP_NPC_SPECIAL:
			var out: Array[int] = NPC_AI_CHAR_IDS.duplicate()
			out.append_array(SPECIAL_MODE_CHAR_IDS)
			return out
	return CORE_CHAR_IDS.duplicate()


static func get_group_for_char_id(char_id: int) -> int:
	if char_id >= 0 and char_id <= 7:
		return GROUP_CORE
	if char_id >= 8 and char_id <= 18:
		return GROUP_EXTENDED
	return GROUP_NPC_SPECIAL


static func is_valid_char_id(char_id: int) -> bool:
	return CHAR_META.has(char_id)


static func normalize_char_id(char_id: int) -> int:
	if CHAR_META.has(char_id):
		return char_id
	if char_id >= 0 and char_id <= 7:
		return char_id
	return CHAR_C00


static func get_char_code(char_id: int) -> String:
	var meta: Variant = CHAR_META.get(char_id, null)
	if meta is Dictionary:
		return str((meta as Dictionary).get("code", "C00"))
	if char_id >= 0 and char_id <= 18:
		return "C%02d" % char_id
	if char_id >= CHAR_N01 and char_id <= CHAR_N19:
		return "N%02d" % (char_id - CHAR_N01 + 1)
	if char_id == CHAR_C15_EVENT:
		return "C15"
	if char_id == CHAR_Z01:
		return "Z01"
	if char_id == CHAR_B01:
		return "B01"
	return "C00"


static func get_template_name(char_id: int) -> String:
	return "Character/%s_A" % get_char_code(char_id)


# @orig_method: 0x0058ED4D CGOAvatar::SetCharacter (_A, _B, _C into slots 0, 2, 4)
static func get_template_layers(char_id: int) -> Dictionary:
	var code: String = get_char_code(char_id)
	return {
		GOAvatar.SLOT_BASE_A: "Character/%s_A" % code,
		GOAvatar.SLOT_HEAD_B: "Character/%s_B" % code,
		GOAvatar.SLOT_BODY_C: "Character/%s_C" % code,
	}


static func get_char_id_for_code(code: String) -> int:
	var clean: String = code.strip_edges()
	for cid in CHAR_META.keys():
		var meta: Variant = CHAR_META[cid]
		if meta is Dictionary and str((meta as Dictionary).get("code", "")) == clean:
			return int(cid)
	return -1


static func get_bomber_attr_key(char_id: int) -> String:
	return "Character/%s" % get_char_code(char_id)


static func get_char_name_vn(char_id: int) -> String:
	var meta: Variant = CHAR_META.get(char_id, null)
	if meta is Dictionary:
		return str((meta as Dictionary).get("name", get_char_code(char_id)))
	return get_char_code(char_id)


static func get_char_desc_vn(char_id: int) -> String:
	var meta: Variant = CHAR_META.get(char_id, null)
	if meta is Dictionary:
		return str((meta as Dictionary).get("desc", ""))
	return ""


static func get_char_role_tag(char_id: int) -> String:
	var meta: Variant = CHAR_META.get(char_id, null)
	if meta is Dictionary:
		return str((meta as Dictionary).get("role", "playable"))
	return "playable"


static func get_char_select_sprite(char_id: int) -> String:
	var meta: Variant = CHAR_META.get(char_id, null)
	if meta is Dictionary:
		var sel: String = str((meta as Dictionary).get("select", ""))
		if not sel.is_empty():
			return sel
	return "Character/%s-Portrait_ALayerStatic" % get_char_code(char_id)


static func get_char_portrait_sprite(char_id: int) -> String:
	return "Character/%s-Portrait_ALayerStatic" % get_char_code(char_id)


static func get_char_accent_color(char_id: int) -> Color:
	var meta: Variant = CHAR_META.get(char_id, null)
	if meta is Dictionary:
		var col: Variant = (meta as Dictionary).get("color", null)
		if col is Color:
			return col as Color
	return Color(0.28, 0.56, 0.90, 1.0)


static func get_ai_battle_season_roster(season: int, score: int = 9999) -> Array[int]:
	return AIBattleUtil.get_season_unlock_lineup(season, score)


static func is_selectable_ai_battle_npc(char_id: int) -> bool:
	return AIBattleUtil.is_selectable_ai_battle_npc(char_id)


static func is_special_entrance_event_npc(char_id: int) -> bool:
	return AIBattleUtil.is_special_entrance_event_npc(char_id)


static func is_ai_battle_stalker_or_santa(char_id: int) -> bool:
	return AIBattleUtil.is_season2_stalker_or_santa(char_id)


static func get_cahero_boss_ids() -> Array[int]:
	return CAHERO_BOSS_IDS.duplicate()


static func is_cahero_boss(char_id: int) -> bool:
	return CAHERO_BOSS_IDS.has(char_id)


static func get_ai_battle_tier_label(tier: int) -> String:
	match clampi(tier, 1, 5):
		1:
			return "Mùa 1 Cổ Điển (N01–N04)"
		2:
			return "Nữ Thần Tượng (N09–N12)"
		3:
			return "Nam Thần Tượng (N13–N16)"
		4:
			return "Mùa 1 Tinh Anh (N01–N04)"
		5:
			return "Nữ Thần Tượng Tinh Anh (N09–N12)"
	return "Mùa 1 Cổ Điển (N01–N04)"


# 5-tier AI Battle preset squads grounded 100% in selectable AI Battle NPCs (AIBattleUtil.SEASON_SELECTABLE_NPCS):
#   Tier 1 & 4: AI Battle Season 1 Classic (N01, N02 Gorill, N03 KongKong, N04)
#   Tier 2 & 5: AI Battle Season 2 — Girl Idols (N09..N12)
#   Tier 3    : AI Battle Season 3 — Boy Idols (N13..N16)
# NEVER place Event/Boss NPCs (N05..N08, N17..N19, C15 Santa) in Prepare AI opponent slots.
static func get_ai_battle_tier_roster(tier: int) -> Array[int]:
	var t: int = clampi(tier, 1, 5)
	match t:
		1, 4:
			return [CHAR_N01, CHAR_N02, CHAR_N03, CHAR_N04]
		2, 5:
			return [CHAR_N09, CHAR_N10, CHAR_N11, CHAR_N12]
		3:
			return [CHAR_N13, CHAR_N14, CHAR_N15, CHAR_N16]
	return [CHAR_N01, CHAR_N02, CHAR_N03, CHAR_N04]


static func get_ai_battle_opponent_char_id(tier: int, enemy_index: int) -> int:
	var roster: Array[int] = get_ai_battle_tier_roster(tier)
	if roster.is_empty():
		return CHAR_N01
	var cid: int = roster[posmod(enemy_index, roster.size())]
	if not AIBattleUtil.is_selectable_ai_battle_npc(cid):
		return CHAR_N01 + posmod(enemy_index, 4)
	return cid
