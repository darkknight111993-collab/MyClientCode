class_name CharacterCatalog
extends RefCounted

# Official Boom Online character roster (mapped 1:1 with fx/Attr/BomberAttr/bomber_attr.json
# and fx/manifest.json sprite folders):
#   - Core playable      : 0..7   (C00..C07)
#   - Extended playable  : 8..18  (C08..C18)
#   - AI / NPC / Idol    : 20..38 (N01..N19)
#   - Zombie mode        : 41     (Z01)
#   - IamBoss mode       : 42     (B01)

const CHAR_C00: int = 0
const CHAR_C07: int = 7
const CHAR_C08: int = 8
const CHAR_C18: int = 18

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

const CHAR_Z01: int = 41
const CHAR_B01: int = 42

const GROUP_CORE: int = 0
const GROUP_EXTENDED: int = 1
const GROUP_NPC_SPECIAL: int = 2

const CORE_CHAR_IDS: Array[int] = [0, 1, 2, 3, 4, 5, 6, 7]
const EXTENDED_CHAR_IDS: Array[int] = [8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18]
const NPC_AI_CHAR_IDS: Array[int] = [
	20, 21, 22, 23, 24, 25, 26, 27, 28, 29,
	30, 31, 32, 33, 34, 35, 36, 37, 38
]
const SPECIAL_MODE_CHAR_IDS: Array[int] = [41, 42]

const CHAR_META: Dictionary = {
	# Core C00..C07
	0: {
		"code": "C00",
		"name": "Khò Khò",
		"desc": "Cậu bé ngủ gật với chỉ số toàn diện nhất.",
		"select": "Shop/S_SelChara00",
		"color": Color(0.20, 0.55, 0.95, 1.0),
	},
	1: {
		"code": "C01",
		"name": "Nhanh Nhảu",
		"desc": "Cậu bé nhanh nhẹn, di chuyển tốc độ cao.",
		"select": "Shop/S_SelChara01",
		"color": Color(0.95, 0.25, 0.25, 1.0),
	},
	2: {
		"code": "C02",
		"name": "Bé Bỏng",
		"desc": "Cô bé dễ thương thích đặt nhiều bóng nước.",
		"select": "Shop/S_SelChara02",
		"color": Color(0.95, 0.45, 0.70, 1.0),
	},
	3: {
		"code": "C03",
		"name": "Mật Ngọt",
		"desc": "Cô bé ngọt ngào với tầm nổ bóng lớn.",
		"select": "Shop/S_SelChara03",
		"color": Color(0.95, 0.70, 0.15, 1.0),
	},
	4: {
		"code": "C04",
		"name": "Tí Bảnh",
		"desc": "Chàng trai sành điệu có sức công phá mạnh.",
		"select": "Shop/S_SelChara04",
		"color": Color(0.25, 0.80, 0.40, 1.0),
	},
	5: {
		"code": "C05",
		"name": "Thịt Mỡ",
		"desc": "Chú bé tròn trĩnh đặt bóng cực nhanh.",
		"select": "Shop/S_SelChara05",
		"color": Color(0.75, 0.40, 0.90, 1.0),
	},
	6: {
		"code": "C06",
		"name": "Đầu Đinh",
		"desc": "Cậu bé tinh nghịch, cân bằng mọi chỉ số.",
		"select": "Shop/S_SelChara06",
		"color": Color(0.95, 0.50, 0.15, 1.0),
	},
	7: {
		"code": "C07",
		"name": "Mắt Biếc",
		"desc": "Cô bé thông minh, phản xạ siêu nhanh.",
		"select": "Shop/S_SelChara07",
		"color": Color(0.20, 0.75, 0.80, 1.0),
	},

	# Extended Playable C08..C18
	8: {
		"code": "C08",
		"name": "Thiên Sứ",
		"desc": "Chiến binh mang đôi cánh công lý, cân bằng toàn diện.",
		"select": "Character/C08-Portrait_ALayerStatic",
		"color": Color(0.76, 0.88, 1.0, 1.0),
	},
	9: {
		"code": "C09",
		"name": "Tí Điệu",
		"desc": "Nhân vật thời thượng, khởi đầu linh hoạt và uyển chuyển.",
		"select": "Character/C09-Portrait_ALayerStatic",
		"color": Color(0.96, 0.56, 0.82, 1.0),
	},
	10: {
		"code": "C10",
		"name": "Mắt Biếc (Bản Đặc Biệt)",
		"desc": "Phiên bản đặc biệt với khả năng đặt nhiều bóng liên tiếp.",
		"select": "Shop/S_SelChara10",
		"color": Color(0.22, 0.82, 0.92, 1.0),
	},
	11: {
		"code": "C11",
		"name": "Tí Bảnh (Bản Đặc Biệt)",
		"desc": "Phiên bản tốc độ cao, chuyên bứt tốc áp sát đối thủ.",
		"select": "Shop/S_SelChara11",
		"color": Color(0.24, 0.86, 0.48, 1.0),
	},
	12: {
		"code": "C12",
		"name": "Su",
		"desc": "Nhân vật bí ẩn sở hữu giới hạn sức mạnh cực đại.",
		"select": "Character/C12-Portrait_ALayerStatic",
		"color": Color(0.62, 0.44, 0.96, 1.0),
	},
	13: {
		"code": "C13",
		"name": "Tia Chớp",
		"desc": "Tốc độ tia chớp, di chuyển vượt trội ngay từ đầu trận.",
		"select": "Shop/S_SelChara13",
		"color": Color(0.98, 0.84, 0.22, 1.0),
	},
	14: {
		"code": "C14",
		"name": "Hải Tặc",
		"desc": "Thuyền trưởng biển cả, sức công phá bóng nước dồi dào.",
		"select": "Shop/S_SelChara14",
		"color": Color(0.86, 0.30, 0.24, 1.0),
	},
	15: {
		"code": "C15",
		"name": "Ông Già Noel",
		"desc": "Nhân vật Giáng Sinh với túi bóng nước khổng lồ.",
		"select": "Shop/S_SelChara15",
		"color": Color(0.92, 0.18, 0.22, 1.0),
	},
	16: {
		"code": "C16",
		"name": "Ruci",
		"desc": "Chiến binh trẻ năng động với combo đặt bóng chuẩn xác.",
		"select": "Character/C16-Portrait_ALayerStatic",
		"color": Color(0.32, 0.72, 0.98, 1.0),
	},
	17: {
		"code": "C17",
		"name": "Tutu",
		"desc": "Tân binh nhanh nhẹn, chuyên áp chế khu vực trung tâm.",
		"select": "Character/C17-Portrait_ALayerStatic",
		"color": Color(0.98, 0.62, 0.26, 1.0),
	},
	18: {
		"code": "C18",
		"name": "Plopi",
		"desc": "Tinh linh nhỏ nhắn, khả năng bứt tốc ấn tượng.",
		"select": "Character/C18-Portrait_ALayerStatic",
		"color": Color(0.46, 0.90, 0.74, 1.0),
	},

	# NPC / AI Battle / Thần Tượng / CAHero N01..N19
	20: {
		"code": "N01",
		"name": "N01 · AI Tân Binh I",
		"desc": "Đấu sĩ AI Battle bậc 1 - phong cách đặt bóng cơ bản.",
		"select": "Prepare/AIBattle_SelChara00",
		"color": Color(0.34, 0.66, 0.96, 1.0),
	},
	21: {
		"code": "N02",
		"name": "N02 · AI Tân Binh II",
		"desc": "Đấu sĩ AI Battle bậc 1 - nhanh nhẹn và hay di chuyển.",
		"select": "Prepare/AIBattle_SelChara01",
		"color": Color(0.42, 0.78, 0.98, 1.0),
	},
	22: {
		"code": "N03",
		"name": "N03 · AI Chiến Binh I",
		"desc": "Đấu sĩ AI Battle bậc 1 - sức nổ bóng mạnh ngay đầu trận.",
		"select": "Prepare/AIBattle_SelChara02",
		"color": Color(0.96, 0.56, 0.28, 1.0),
	},
	23: {
		"code": "N04",
		"name": "N04 · AI Chiến Binh II",
		"desc": "Đấu sĩ AI Battle bậc 1 - đặt chuỗi bóng dồn ép góc.",
		"select": "Prepare/AIBattle_SelChara03",
		"color": Color(0.92, 0.36, 0.42, 1.0),
	},
	24: {
		"code": "N05",
		"name": "N05 · Nam Thần Tượng I",
		"desc": "Nhân vật Thần Tượng AI Battle Mùa 2 - tốc độ linh hoạt.",
		"select": "Prepare/AIBattleSeason2_SelChara_Boy01",
		"color": Color(0.28, 0.56, 0.96, 1.0),
	},
	25: {
		"code": "N06",
		"name": "N06 · Nữ Thần Tượng I",
		"desc": "Nhân vật Thần Tượng AI Battle Mùa 2 - uy lực bóng nước cao.",
		"select": "Prepare/AIBattleSeason2_SelChara_Girl01",
		"color": Color(0.96, 0.42, 0.74, 1.0),
	},
	26: {
		"code": "N07",
		"name": "N07 · Thần Tượng Siêu Cấp",
		"desc": "Thần Tượng tinh anh với giới hạn tốc độ, bóng và lực nổ cực đại.",
		"select": "Prepare/AIBattleSeason2_SelChara_Boy02",
		"color": Color(1.0, 0.78, 0.20, 1.0),
	},
	27: {
		"code": "N08",
		"name": "N08 · Nữ Thần Tượng II",
		"desc": "Thần Tượng AI Battle - di chuyển khéo léo, bẫy bóng chuẩn.",
		"select": "Prepare/AIBattleSeason2_SelChara_Girl02",
		"color": Color(0.94, 0.52, 0.86, 1.0),
	},
	28: {
		"code": "N09",
		"name": "N09 · Nam Thần Tượng II",
		"desc": "Đội hình Thần Tượng bậc 3 - áp sát tốc độ cao.",
		"select": "Prepare/AIBattleSeason2_SelChara_Boy03",
		"color": Color(0.32, 0.76, 0.92, 1.0),
	},
	29: {
		"code": "N10",
		"name": "N10 · Nữ Thần Tượng III",
		"desc": "Đội hình Thần Tượng bậc 3 - kiểm soát làn bóng chéo.",
		"select": "Prepare/AIBattleSeason2_SelChara_Girl03",
		"color": Color(0.98, 0.48, 0.62, 1.0),
	},
	30: {
		"code": "N11",
		"name": "N11 · Nam Thần Tượng III",
		"desc": "Đội hình Thần Tượng bậc 3 - phản xạ né nổ cực nhạy.",
		"select": "Prepare/AIBattleSeason2_SelChara_Boy04",
		"color": Color(0.46, 0.62, 0.98, 1.0),
	},
	31: {
		"code": "N12",
		"name": "N12 · Nữ Thần Tượng IV",
		"desc": "Đội hình Thần Tượng bậc 3 - đặt bóng liên hoàn.",
		"select": "Prepare/AIBattleSeason2_SelChara_Girl04",
		"color": Color(0.88, 0.44, 0.96, 1.0),
	},
	32: {
		"code": "N13",
		"name": "N13 · Đặc Vụ Mèo Ú I",
		"desc": "Đấu sĩ AI Battle bậc 4 - chỉ số tốc độ & tầm nổ vượt trội.",
		"select": "Character/N13-Portrait_ALayerStatic",
		"color": Color(0.96, 0.66, 0.26, 1.0),
	},
	33: {
		"code": "N14",
		"name": "N14 · Đặc Vụ Mèo Ú II",
		"desc": "Đấu sĩ AI Battle bậc 4 - chuyên phản công trong không gian hẹp.",
		"select": "Character/N14-Portrait_ALayerStatic",
		"color": Color(0.82, 0.56, 0.34, 1.0),
	},
	34: {
		"code": "N15",
		"name": "N15 · Chiến Binh Hùng Vương",
		"desc": "Đấu sĩ AI Battle bậc 4 - công thủ toàn diện, khó bị bao vây.",
		"select": "Character/N15-Portrait_ALayerStatic",
		"color": Color(0.90, 0.28, 0.28, 1.0),
	},
	35: {
		"code": "N16",
		"name": "N16 · Siêu Nhân Boom I",
		"desc": "Đấu sĩ AI Battle bậc 4 - tốc độ và sức công phá cao.",
		"select": "Character/N16-Portrait_ALayerStatic",
		"color": Color(0.24, 0.80, 0.56, 1.0),
	},
	36: {
		"code": "N17",
		"name": "N17 · Siêu Nhân Boom II",
		"desc": "Đấu sĩ AI Battle bậc 5 - thành viên đội tinh nhuệ cuối bảng.",
		"select": "Character/N17-Portrait_ALayerStatic",
		"color": Color(0.44, 0.52, 0.98, 1.0),
	},
	37: {
		"code": "N18",
		"name": "N18 · Thần Tượng Chiến Đấu",
		"desc": "Đấu sĩ AI Battle bậc 5 sở hữu đòn tấn công đặc biệt riêng.",
		"select": "Character/N18-Portrait_ALayerStatic",
		"color": Color(0.98, 0.32, 0.56, 1.0),
	},
	38: {
		"code": "N19",
		"name": "N19 · Huyền Thoại AI",
		"desc": "Trùm cuối AI Battle bậc 5 với chỉ số tối đa 10/10/10.",
		"select": "Character/N19-Portrait_ALayerStatic",
		"color": Color(1.0, 0.84, 0.16, 1.0),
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
	if char_id == CHAR_Z01:
		return "Z01"
	if char_id == CHAR_B01:
		return "B01"
	return "C00"


static func get_template_name(char_id: int) -> String:
	return "Character/%s_A" % get_char_code(char_id)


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


static func get_ai_battle_tier_roster(tier: int) -> Array[int]:
	var t: int = clampi(tier, 1, 5)
	match t:
		1:
			return [CHAR_N01, CHAR_N02, CHAR_N03, CHAR_N04]
		2:
			return [CHAR_N05, CHAR_N06, CHAR_N07, CHAR_N08]
		3:
			return [CHAR_N09, CHAR_N10, CHAR_N11, CHAR_N12]
		4:
			return [CHAR_N13, CHAR_N14, CHAR_N15, CHAR_N16]
		5:
			return [CHAR_N17, CHAR_N18, CHAR_N19, CHAR_N07]
	return [CHAR_N01, CHAR_N02, CHAR_N03, CHAR_N04]


static func get_ai_battle_opponent_char_id(tier: int, enemy_index: int) -> int:
	var roster: Array[int] = get_ai_battle_tier_roster(tier)
	if roster.is_empty():
		return CHAR_N01
	return roster[posmod(enemy_index, roster.size())]
