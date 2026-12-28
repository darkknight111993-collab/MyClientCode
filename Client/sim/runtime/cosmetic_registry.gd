class_name CosmeticRegistry
extends RefCounted

# Canonical Boom Online / Crazy Arcade VN cosmetic equip slots (within DataI16Avatar 0..12)
const SLOT_HEAD: int = 1       # Non / Mu / Toc (AvatarDeco *_10_*)
const SLOT_ACCESSORY: int = 2  # Canh / Duoi dung chung (CharDeco 4-dir)
const SLOT_CLOTH: int = 3      # Ao / Trang phuc theo nhom nhan vat (AvatarDeco *_41_*)
const SLOT_FACE: int = 4       # Kinh / Mat / Phu kien mat (AvatarDeco *_21_*)
const SLOT_SLOT_BG: int = 5    # Hinh nen khung nhan vat (emote/Slot/Slot01..07_*)
const SLOT_EFFECT: int = 6     # Hao quang / Hieu ung dung chung (CharDeco Default)
const SLOT_FRAME: int = 7      # Khung nhan vat / Cap bac (GradeDeco)
const SLOT_BOMB: int = 8       # Trang tri bong nuoc (BombDeco)
const SLOT_FLAG: int = 9       # Co hieu / Huy hieu Dau Hang (LadderDeco)
const SLOT_PET: int = 10       # Thu cung (Pet)
const SLOT_MOTION_BLUR: int = 11 # Vet bong mo khi chay (MotionBlur/*)
const SLOT_ID_DECO: int = 12   # Trang tri khung ten / ID (emote/IDDeco/IDDeco_C*)
const SLOT_EMOTE: int = 13     # Bieu cam nhan vat (emote/Character/*)
const SLOT_SHIP: int = 14      # Phuong tien / Thuyen / Xe (fx/Ship/*)
const SLOT_EXPRESSION: int = 15 # Bieu hien khuon mat (CMyPageCharaWnd slot 0)
const SLOT_WIG: int = 16       # Toc gia (CMyPageCharaWnd slot 1)
const SLOT_BAG: int = 17       # Tui xach (CMyPageCharaWnd slot 5)
const SLOT_POWERUP_1: int = 18 # PowerUP 1 (CMyPageCharaWnd slot 10)
const SLOT_POWERUP_2: int = 19 # PowerUP 2 (CMyPageCharaWnd slot 11)
const SLOT_ADV_MOTION_BLUR: int = 20 # The Bong Mo Cao Cap (Item/AdvMotionBlur) - trang bi tai tab The
const SLOT_CARD_PRIVILEGE: int = 21 # Cac the dac quyen khac (Group 7) - trang bi song song tai tab The

# Authentic AvatarDeco prefixes on disk (character_costume_matrix.md §3 & §6.1)
const GROUP_SHARED: String = ""
const GROUP_AUTO: String = "AUTO"
const GROUP_A02: String = "A02" # Uni (id 6, C02) & Super Uni (id 12, C12)
const GROUP_A06: String = "A06" # Bazzi (id 5, C06) & Super Bazzi (id 14, C17)
const GROUP_A10: String = "A10" # Luxury Marid (id 10, C10)

const KIND_AVATAR_HEAD: String = "head"
const KIND_AVATAR_FACE: String = "face"
const KIND_AVATAR_CLOTH: String = "cloth"
const KIND_CHAR_DECO_WING: String = "accessory"
const KIND_CHAR_DECO_AURA: String = "effect"
const KIND_SLOT_BG: String = "slot_bg"
const KIND_FRAME: String = "frame"
const KIND_ID_DECO: String = "id_deco"
const KIND_FLAG: String = "flag"
const KIND_BOMB: String = "bomb"
const KIND_PET: String = "pet"
const KIND_MOTION_BLUR: String = "motion_blur"
const KIND_EMOTE: String = "emote"
const KIND_SHIP: String = "ship"

const EMOTE_DEFAULT_IDS: Array[int] = [6401, 6402, 6403, 6404, 6405, 6406, 6407, 6408]

# 12 paper-doll slots (4x3) for CMyPageCharaWnd (ca_part1.c:855843-855857)
const CHARA_SLOT_DEFS: Array[Dictionary] = [
	{"slot_idx": 0, "equip_slot": SLOT_EXPRESSION, "label": "Biểu hiện"},
	{"slot_idx": 1, "equip_slot": SLOT_WIG, "label": "Tóc giả"},
	{"slot_idx": 2, "equip_slot": SLOT_HEAD, "label": "Mũ"},
	{"slot_idx": 3, "equip_slot": SLOT_FACE, "label": "Mặt nạ"},
	{"slot_idx": 4, "equip_slot": SLOT_CLOTH, "label": "Y phục"},
	{"slot_idx": 5, "equip_slot": SLOT_BAG, "label": "Túi xách"},
	{"slot_idx": 6, "equip_slot": SLOT_ACCESSORY, "label": "Đôi cánh"},
	{"slot_idx": 7, "equip_slot": SLOT_EFFECT, "label": "Đặc biệt"},
	{"slot_idx": 8, "equip_slot": SLOT_BOMB, "label": "Bom nước"},
	{"slot_idx": 9, "equip_slot": SLOT_MOTION_BLUR, "label": "Bóng mờ"},
	{"slot_idx": 10, "equip_slot": SLOT_POWERUP_1, "label": "PowerUP 1"},
	{"slot_idx": 11, "equip_slot": SLOT_POWERUP_2, "label": "PowerUP 2"},
]

# 10 slot-decoration slots (5x2) for CSlotDecoWnd (IDA 0xE45EC0 + sub_894C22)
const DECO_SLOT_DEFS: Array[Dictionary] = [
	{"slot_idx": 0, "equip_slot": SLOT_SLOT_BG, "layer_idx": 1, "label": "Hình nền"},
	{"slot_idx": 1, "equip_slot": SLOT_SLOT_BG, "layer_idx": 4, "label": "Cờ"},
	{"slot_idx": 2, "equip_slot": SLOT_SLOT_BG, "layer_idx": 6, "label": "Trang trí"},
	{"slot_idx": 3, "equip_slot": SLOT_SLOT_BG, "layer_idx": 7, "label": "Viền"},
	{"slot_idx": 4, "equip_slot": SLOT_SLOT_BG, "layer_idx": 0, "label": "Kèn hiệu"},
	{"slot_idx": 5, "equip_slot": SLOT_ID_DECO, "layer_idx": -1, "label": "Nhãn"},
	{"slot_idx": 6, "equip_slot": SLOT_SLOT_BG, "layer_idx": 5, "label": "Hiệu ứng"},
	{"slot_idx": 7, "equip_slot": SLOT_SLOT_BG, "layer_idx": 2, "label": "Huy hiệu"},
	{"slot_idx": 8, "equip_slot": SLOT_FRAME, "layer_idx": -1, "label": "Cấp"},
	{"slot_idx": 9, "equip_slot": SLOT_FLAG, "layer_idx": -1, "label": "Nền cấp"},
]

static var _catalog: Dictionary = {}
static var _manifest_hydrated: bool = false
static var _manifest_items_cache: Array[Dictionary] = []


static func _ensure_catalog() -> void:
	if not _catalog.is_empty():
		return
	# --- 1. AvatarDeco: Bieu hien / Mat (IDA 0xE46040: Group 5 slot 1 = *_10_*, matches item_master_table.json) ---
	_reg(2001, "Biểu Hiện A02 (Uni)", UserItem.CATEGORY_AVATAR, SLOT_EXPRESSION, KIND_AVATAR_HEAD, GROUP_A02,
		"AvatarDeco/A02_10_0001", "hat_pirate", Color(0.16, 0.14, 0.22), Color(1.0, 0.82, 0.18))
	_reg(2003, "Biểu Hiện A06 (Bazzi)", UserItem.CATEGORY_AVATAR, SLOT_EXPRESSION, KIND_AVATAR_HEAD, GROUP_A06,
		"AvatarDeco/A06_10_0001", "hat_speed", Color(0.14, 0.62, 0.96), Color(1.0, 0.92, 0.28))
	_reg(2005, "Biểu Hiện A10 (Luxury Marid)", UserItem.CATEGORY_AVATAR, SLOT_EXPRESSION, KIND_AVATAR_HEAD, GROUP_A10,
		"AvatarDeco/A10_10_0001", "hat_knight", Color(0.76, 0.18, 0.18), Color(0.95, 0.80, 0.30))
	_reg(2007, "Biểu Hiện Hoàng Gia (A02/A06/A10)", UserItem.CATEGORY_AVATAR, SLOT_EXPRESSION, KIND_AVATAR_HEAD, GROUP_AUTO,
		"AvatarDeco/{GROUP}_10_0002", "hat_crown", Color(1.0, 0.82, 0.14), Color(0.92, 0.22, 0.32))

	# --- 2. AvatarDeco: Toc gia + Mu (IDA 0xE46040: Group 5 slot 11 = *_41_*, matches item_master_table.json) ---
	_reg(2101, "Tóc + Mũ A02 (Uni)", UserItem.CATEGORY_AVATAR, SLOT_WIG, KIND_AVATAR_CLOTH, GROUP_A02,
		"AvatarDeco/A02_41_0001", "cloth_pirate", Color(0.84, 0.16, 0.22), Color(1.0, 0.86, 0.26))
	_reg(2102, "Tóc + Mũ A06 (Bazzi)", UserItem.CATEGORY_AVATAR, SLOT_WIG, KIND_AVATAR_CLOTH, GROUP_A06,
		"AvatarDeco/A06_41_0001", "cloth_speed", Color(0.12, 0.56, 0.92), Color(0.96, 0.98, 1.0))
	_reg(2103, "Tóc + Mũ A10 (Luxury Marid)", UserItem.CATEGORY_AVATAR, SLOT_WIG, KIND_AVATAR_CLOTH, GROUP_A10,
		"AvatarDeco/A10_41_0001", "cloth_armor", Color(0.32, 0.36, 0.48), Color(1.0, 0.72, 0.18))

	# --- 3. AvatarDeco: Bo Ao 21 (IDA 0xE46040: Group 5 slot 10 = *_21_*, matches item_master_table.json) ---
	_reg(2201, "Bộ Mặt+Áo A02_21_0002", UserItem.CATEGORY_AVATAR, SLOT_CLOTH, KIND_AVATAR_FACE, GROUP_A02,
		"AvatarDeco/A02_21_0002", "glasses_star", Color(0.12, 0.14, 0.20), Color(1.0, 0.88, 0.22))
	_reg(2202, "Bộ Áo A06 (Bazzi)", UserItem.CATEGORY_AVATAR, SLOT_CLOTH, KIND_AVATAR_FACE, GROUP_A06,
		"AvatarDeco/A06_21_0003", "glasses_visor", Color(0.10, 0.86, 0.94), Color(0.08, 0.28, 0.52))

	# --- 4. CharDeco: Mu / Trang tri dau (IDA 0xE46340: Group 10 slot 0 = CharDeco_A*, matches item_master_table.json) ---
	_reg(2002, "Nón Phù Thủy Tím (Dùng chung)", UserItem.CATEGORY_DECO, SLOT_HEAD, KIND_CHAR_DECO_WING, GROUP_SHARED,
		"CharDeco/CharDeco_A0015", "wings_angel", Color(0.98, 0.99, 1.0), Color(0.68, 0.90, 1.0))
	_reg(5002, "Trang Trí Đầu A0018 (Dùng chung)", UserItem.CATEGORY_DECO, SLOT_HEAD, KIND_CHAR_DECO_WING, GROUP_SHARED,
		"CharDeco/CharDeco_A0018", "wings_fire", Color(1.0, 0.42, 0.12), Color(1.0, 0.88, 0.22))
	_reg(5001, "Trang Trí Đầu A0012 (Dùng chung)", UserItem.CATEGORY_DECO, SLOT_HEAD, KIND_CHAR_DECO_AURA, GROUP_SHARED,
		"CharDeco/CharDeco_A0012", "aura_star", Color(1.0, 0.88, 0.24), Color(0.46, 0.90, 1.0))
	_reg(5003, "Trang Trí Đầu A0016 (Dùng chung)", UserItem.CATEGORY_DECO, SLOT_HEAD, KIND_CHAR_DECO_AURA, GROUP_SHARED,
		"CharDeco/CharDeco_A0016", "aura_rainbow", Color(1.0, 0.44, 0.78), Color(0.36, 0.92, 0.72))

	# --- 5. GradeDeco & LadderDeco: Huy hieu cap 14x16 (SLOT_FRAME = 7) & Co hieu (SLOT_FLAG = 9) ---
	# Note: GradeDeco/* are 14x16 corner rank badges drawn 1:1 at (4,4); full-slot Slot/* items are 6201..6204.
	_reg(6001, "Huy Hiệu Hoàng Kim VIP", UserItem.CATEGORY_DECO, SLOT_FRAME, KIND_FRAME, GROUP_SHARED,
		"GradeDeco/GradeDeco_S001_01", "grade_badge_gold", Color(1.0, 0.82, 0.18), Color(0.72, 0.44, 0.04))
	_reg(6002, "Huy Hiệu Ngọc Bích Hải Dương", UserItem.CATEGORY_DECO, SLOT_FRAME, KIND_FRAME, GROUP_SHARED,
		"GradeDeco/GradeDeco_S002_01", "grade_badge_jade", Color(0.18, 0.88, 0.72), Color(0.06, 0.44, 0.56))
	_reg(6003, "Huy Hiệu Huyền Thoại Rực Lửa", UserItem.CATEGORY_DECO, SLOT_FRAME, KIND_FRAME, GROUP_SHARED,
		"GradeDeco/GradeDeco_S003_01", "grade_badge_flame", Color(1.0, 0.34, 0.16), Color(1.0, 0.82, 0.20))
	_reg(6004, "Huy Hiệu Ngân Hà Huyền Bí", UserItem.CATEGORY_DECO, SLOT_FRAME, KIND_FRAME, GROUP_SHARED,
		"GradeDeco/GradeDeco_S004_01", "grade_badge_galaxy", Color(0.58, 0.36, 0.98), Color(0.32, 0.90, 1.0))
	_reg(6101, "Cờ Đấu Hạng Cao Thủ", UserItem.CATEGORY_DECO, SLOT_FLAG, KIND_FLAG, GROUP_SHARED,
		"LadderDeco/LadderDeco_A001", "flag_master", Color(1.0, 0.78, 0.16), Color(0.84, 0.18, 0.22), 0, "", "emote/Wave/Fanfare001")
	_reg(6102, "Cờ Đấu Hạng Chiến Thần", UserItem.CATEGORY_DECO, SLOT_FLAG, KIND_FLAG, GROUP_SHARED,
		"LadderDeco/LadderDeco_A005", "flag_legend", Color(0.68, 0.26, 0.96), Color(1.0, 0.90, 0.28), 0, "", "emote/Wave/Fanfare005")
	_reg(6103, "Kèn Hiệu Chào Mừng", UserItem.CATEGORY_DECO, SLOT_SLOT_BG, KIND_SLOT_BG, GROUP_SHARED,
		"Fanfare/Fanfare000", "flag_fanfare", Color(1.0, 0.86, 0.22), Color(0.20, 0.72, 1.0), 0, "", "emote/Wave/Fanfare000")

	# --- 5b. Slot Backgrounds (emote/Slot/*) & ID Frame Decorations (emote/IDDeco/*) ---
	_reg(6201, "Hình Nền Bầu Trời Xanh", UserItem.CATEGORY_DECO, SLOT_SLOT_BG, KIND_SLOT_BG, GROUP_SHARED,
		"Slot/Slot01_0001", "slot_bg_sky", Color(0.32, 0.76, 1.0), Color(0.92, 0.98, 1.0))
	_reg(6202, "Hình Nền Lâu Đài Phép Thuật", UserItem.CATEGORY_DECO, SLOT_SLOT_BG, KIND_SLOT_BG, GROUP_SHARED,
		"Slot/Slot04_0001", "slot_bg_castle", Color(0.66, 0.42, 0.96), Color(1.0, 0.88, 0.46))
	_reg(6203, "Hình Nền Đấu Trường Rực Lửa", UserItem.CATEGORY_DECO, SLOT_SLOT_BG, KIND_SLOT_BG, GROUP_SHARED,
		"Slot/Slot06_0001", "slot_bg_arena", Color(0.96, 0.42, 0.20), Color(1.0, 0.88, 0.28))
	_reg(6204, "Hình Nền Lễ Hội Mùa Đông", UserItem.CATEGORY_DECO, SLOT_SLOT_BG, KIND_SLOT_BG, GROUP_SHARED,
		"Slot/Slot07_0001", "slot_bg_winter", Color(0.46, 0.86, 0.98), Color(1.0, 1.0, 1.0))
	_reg(6301, "Trang Trí Tên Sao Xanh", UserItem.CATEGORY_DECO, SLOT_ID_DECO, KIND_ID_DECO, GROUP_SHARED,
		"IDDeco/IDDeco_C001", "id_deco_star", Color(0.24, 0.72, 1.0), Color(1.0, 0.94, 0.36))
	_reg(6302, "Trang Trí Tên Kim Cương", UserItem.CATEGORY_DECO, SLOT_ID_DECO, KIND_ID_DECO, GROUP_SHARED,
		"IDDeco/IDDeco_C002", "id_deco_diamond", Color(0.56, 0.92, 1.0), Color(0.22, 0.56, 0.94))
	_reg(6303, "Trang Trí Tên Hoàng Gia", UserItem.CATEGORY_DECO, SLOT_ID_DECO, KIND_ID_DECO, GROUP_SHARED,
		"IDDeco/IDDeco_C005", "id_deco_royal", Color(1.0, 0.78, 0.16), Color(0.86, 0.24, 0.32))

	# --- 6. BombDeco: Trang tri bong nuoc (SLOT_BOMB = 8) ---
	_reg(7001, "Bóng Nước Sao Vàng", UserItem.CATEGORY_DECO, SLOT_BOMB, KIND_BOMB, GROUP_SHARED,
		"BombDeco/Bomb001", "bomb_star", Color(1.0, 0.80, 0.14), Color(1.0, 0.98, 0.72), 1, "Bomb/BombExplosion001")
	_reg(7002, "Bóng Nước Trái Tim Hồng", UserItem.CATEGORY_DECO, SLOT_BOMB, KIND_BOMB, GROUP_SHARED,
		"BombDeco/Bomb005", "bomb_heart", Color(1.0, 0.34, 0.62), Color(1.0, 0.82, 0.90), 5, "Bomb/BombExplosion002")
	_reg(7003, "Bóng Nước Đầu Lâu Hải Tặc", UserItem.CATEGORY_DECO, SLOT_BOMB, KIND_BOMB, GROUP_SHARED,
		"BombDeco/Bomb010", "bomb_skull", Color(0.22, 0.22, 0.30), Color(0.96, 0.94, 0.86), 10, "Bomb/BombExplosion003")
	_reg(7004, "Bóng Nước Rồng Lửa", UserItem.CATEGORY_DECO, SLOT_BOMB, KIND_BOMB, GROUP_SHARED,
		"BombDeco/Bomb018", "bomb_dragon", Color(0.96, 0.24, 0.12), Color(1.0, 0.84, 0.22), 18, "Bomb/BombExplosion004")
	_reg(7005, "Bóng Nước Pha Lê Băng", UserItem.CATEGORY_DECO, SLOT_BOMB, KIND_BOMB, GROUP_SHARED,
		"BombDeco/Bomb025", "bomb_ice", Color(0.24, 0.82, 1.0), Color(0.90, 0.98, 1.0), 25, "Bomb/BombExplosion001")

	# --- 7. Pet (SLOT_PET = 10, real assets Pet001..Pet027) ---
	_reg(4001, "Rescue Puppy Pet", UserItem.CATEGORY_PET, SLOT_PET, KIND_PET, GROUP_SHARED,
		get_pet_blink_sprite(1), "pet_puppy", Color(0.95, 0.76, 0.44), Color(1.0, 0.95, 0.85))
	_reg(4002, "Baby Dragon Pet", UserItem.CATEGORY_PET, SLOT_PET, KIND_PET, GROUP_SHARED,
		get_pet_blink_sprite(2), "pet_dragon", Color(0.24, 0.76, 0.42), Color(1.0, 0.82, 0.24))
	for pid: int in range(3, 28):
		_reg(4000 + pid, "Thú Cưng #%02d" % pid, UserItem.CATEGORY_PET, SLOT_PET, KIND_PET, GROUP_SHARED,
			get_pet_blink_sprite(pid), "pet_%03d" % pid, Color(0.68, 0.82, 0.96), Color(1.0, 0.95, 0.85))

	# --- 8. Emotes (SLOT_EMOTE = 13, routed via EmotionMan / EmoTEObjectTable) ---
	var emote_defs: Array[Array] = [
		[6401, "Biểu Cảm: Cười Vui Vẻ", 1, "Haha! Vui quá!", Color(1.0, 0.84, 0.20)],
		[6402, "Biểu Cảm: Khóc Nức Nở", 2, "Hu hu... Cứu với!", Color(0.36, 0.74, 1.0)],
		[6403, "Biểu Cảm: Tức Giận", 3, "Grrr! Coi chừng đó!", Color(1.0, 0.34, 0.22)],
		[6404, "Biểu Cảm: Trái Tim Yêu", 4, "Yêu thương quá đi~", Color(1.0, 0.42, 0.68)],
		[6405, "Biểu Cảm: Ngại Ngùng", 5, "Ngại quá à...", Color(1.0, 0.62, 0.72)],
		[6406, "Biểu Cảm: Chiến Thắng", 6, "Tuyệt vời! Thắng rồi!", Color(0.98, 0.86, 0.22)],
		[6407, "Biểu Cảm: Kinh Ngạc", 7, "Ối trời ơi?!", Color(0.64, 0.88, 1.0)],
		[6408, "Biểu Cảm: Ngủ Gật", 8, "Buồn ngủ quá...", Color(0.58, 0.66, 0.96)],
	]
	for edef: Array in emote_defs:
		var eid: int = int(edef[0])
		var ename: String = str(edef[1])
		var enum_id: int = int(edef[2])
		var ecode: String = "EmotionH%03d" % enum_id
		var emsg: String = str(edef[3])
		var ecol: Color = edef[4] as Color
		_reg(eid, ename, UserItem.CATEGORY_DECO, SLOT_EMOTE, KIND_EMOTE, GROUP_SHARED,
			"emote/Character/{EMOTE_CHAR}_%s" % ecode, ecode.to_lower(), ecol, Color(1.0, 0.98, 0.90))
		(_catalog[eid] as Dictionary)["emote_state"] = ecode
		(_catalog[eid] as Dictionary)["emotion_num"] = enum_id
		(_catalog[eid] as Dictionary)["emotion_sound"] = EmotionMan.format_emotion_sound_path(enum_id)
		(_catalog[eid] as Dictionary)["preset_text"] = emsg


static func _reg(
	item_id: int,
	name_vn: String,
	category: int,
	equip_slot: int,
	kind: String,
	body_group: String,
	template: String,
	visual_style: String,
	primary_color: Color,
	secondary_color: Color,
	bomb_deco_id: int = 0,
	explosion_tpl: String = "",
	fanfare_sound: String = ""
) -> void:
	var resolved_fanfare: String = fanfare_sound
	if resolved_fanfare.is_empty() and equip_slot == SLOT_FLAG:
		resolved_fanfare = _derive_flag_fanfare_sound(template)
	_catalog[item_id] = {
		"item_id": item_id,
		"name_vn": name_vn,
		"category": category,
		"equip_slot": equip_slot,
		"kind": kind,
		"body_group": body_group,
		"template": template,
		"visual_style": visual_style,
		"primary_color": primary_color,
		"secondary_color": secondary_color,
		"bomb_deco_id": bomb_deco_id,
		"explosion_tpl": explosion_tpl,
		"fanfare_sound": resolved_fanfare,
	}


const PET_BLINK_SPRITES: Dictionary = {
	1: "Pet/Pet001_blink",
	2: "Pet/Pet002_Blink",
	3: "Pet/Pet003_Blink",
	4: "Pet/Pet004_Blink",
	5: "Pet/Pet005_Blink",
	6: "Pet/Pet006_Blink",
	7: "Pet/Pet007_Blink",
	8: "Pet/Pet008_Blink",
	9: "Pet/Pet009_blink",
	10: "Pet/Pet010_TC_blinkLayerStatic",
	11: "Pet/Pet011_blink",
	12: "Pet/Pet012_blink",
	13: "Pet/Pet013_blink",
	14: "Pet/Pet014_Blink",
	15: "Pet/Pet015_TC_blinkLayerStatic",
	16: "Pet/Pet016_blink",
	17: "Pet/Pet017_Blink",
	18: "Pet/Pet018_Blink",
	19: "Pet/Pet019_Blink",
	20: "Pet/Pet020_Blink",
	21: "Pet/Pet021_Blink",
	22: "Pet/Pet022_blink",
	23: "Pet/Pet023_blink",
	24: "Pet/Pet024_blink",
	25: "Pet/Pet025_blink",
	26: "Pet/Pet026_Blink",
	27: "Pet/Pet027_Blink",
}


static func get_pet_blink_sprite(pet_id: int) -> String:
	return str(PET_BLINK_SPRITES.get(clampi(pet_id, 1, 27), "Pet/Pet001_blink"))


static func get_pet_template_for_item(item_id: int) -> String:
	if item_id >= 4001 and item_id <= 4027:
		return "Pet/Pet_%03d" % (item_id - 4000)
	if item_id >= 1 and item_id <= 27:
		return "Pet/Pet_%03d" % item_id
	return "Pet/Pet_001"


static func _derive_flag_fanfare_sound(tpl: String) -> String:
	var clean: String = tpl.replace("\\", "/").strip_edges()
	var low: String = clean.to_lower()
	var ff_pos: int = low.find("fanfare")
	if ff_pos >= 0:
		var digits: String = ""
		for i in range(ff_pos + 7, clean.length()):
			var ch: String = clean.substr(i, 1)
			if ch.is_valid_int():
				digits += ch
			else:
				break
		if not digits.is_empty():
			return "emote/Wave/Fanfare%s" % digits.pad_zeros(3)
	var ld_pos: int = low.find("ladderdeco_a")
	if ld_pos >= 0:
		var digits2: String = ""
		for i in range(ld_pos + 12, clean.length()):
			var ch2: String = clean.substr(i, 1)
			if ch2.is_valid_int():
				digits2 += ch2
			else:
				break
		if not digits2.is_empty():
			var n: int = clampi(int(digits2), 0, 28)
			return "emote/Wave/Fanfare%03d" % n
	return "emote/Wave/Fanfare000"


static func resolve_flag_sound_candidates(spec: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if not spec.is_empty():
		var fs: String = str(spec.get("fanfare_sound", "")).strip_edges()
		if fs.is_empty():
			fs = _derive_flag_fanfare_sound(str(spec.get("resolved_template", spec.get("template", ""))))
		if not fs.is_empty():
			out.append(fs)
	if not out.has("emote/Wave/Fanfare000"):
		out.append("emote/Wave/Fanfare000")
	return out


static func register_dynamic_spec(
	item_id: int,
	name_vn: String,
	category: int,
	equip_slot: int,
	body_group: String,
	template: String,
	bomb_deco_id: int = 0,
	blur_type: int = GOMotionBlur.BLUR_NONE
) -> void:
	_ensure_catalog()
	if _catalog.has(item_id):
		return
	var kind: String = KIND_FRAME
	var style: String = "frame_gold"
	var c1: Color = Color(0.28, 0.72, 1.0)
	var c2: Color = Color(0.95, 0.98, 1.0)
	match equip_slot:
		SLOT_HEAD, SLOT_EXPRESSION:
			kind = KIND_AVATAR_HEAD
			style = "hat_pirate"
			c1 = Color(0.24, 0.46, 0.86)
			c2 = Color(1.0, 0.84, 0.24)
		SLOT_FACE:
			kind = KIND_AVATAR_FACE
			style = "glasses_star"
			c1 = Color(0.14, 0.18, 0.28)
			c2 = Color(1.0, 0.86, 0.24)
		SLOT_CLOTH, SLOT_WIG:
			kind = KIND_AVATAR_CLOTH
			style = "cloth_speed"
			c1 = Color(0.20, 0.54, 0.90)
			c2 = Color(0.96, 0.98, 1.0)
		SLOT_BAG:
			kind = KIND_CHAR_DECO_WING if template.begins_with("CharDeco/") else KIND_AVATAR_CLOTH
			style = "wings_angel"
			c1 = Color(0.96, 0.98, 1.0)
			c2 = Color(0.62, 0.88, 1.0)
		SLOT_ACCESSORY:
			kind = KIND_CHAR_DECO_WING
			style = "wings_angel"
			c1 = Color(0.96, 0.98, 1.0)
			c2 = Color(0.62, 0.88, 1.0)
		SLOT_EFFECT, SLOT_POWERUP_1, SLOT_POWERUP_2:
			kind = KIND_CHAR_DECO_AURA
			style = "aura_star"
			c1 = Color(1.0, 0.86, 0.24)
			c2 = Color(0.46, 0.90, 1.0)
		SLOT_SLOT_BG:
			kind = KIND_SLOT_BG
			style = "slot_bg_sky"
			c1 = Color(0.32, 0.76, 1.0)
			c2 = Color(0.92, 0.98, 1.0)
		SLOT_FRAME:
			kind = KIND_FRAME
			style = "frame_gold"
			c1 = Color(0.96, 0.76, 0.16)
			c2 = Color(0.18, 0.60, 0.92)
		SLOT_ID_DECO:
			kind = KIND_ID_DECO
			style = "id_deco_star"
			c1 = Color(0.24, 0.72, 1.0)
			c2 = Color(1.0, 0.92, 0.34)
		SLOT_FLAG:
			kind = KIND_FLAG
			style = "flag_master"
			c1 = Color(1.0, 0.78, 0.16)
			c2 = Color(0.84, 0.18, 0.22)
		SLOT_BOMB:
			kind = KIND_BOMB
			style = "bomb_star"
			c1 = Color(0.24, 0.72, 1.0)
			c2 = Color(0.92, 0.98, 1.0)
		SLOT_PET:
			kind = KIND_PET
			style = "pet_puppy"
			c1 = Color(0.95, 0.76, 0.44)
			c2 = Color(1.0, 0.95, 0.85)
		SLOT_EMOTE:
			kind = KIND_EMOTE
			style = "emote_char"
			c1 = Color(1.0, 0.78, 0.24)
			c2 = Color(0.28, 0.72, 1.0)
		SLOT_SHIP:
			kind = KIND_SHIP
			style = "ship_ride"
			c1 = Color(0.18, 0.62, 0.94)
			c2 = Color(1.0, 0.88, 0.34)
		SLOT_MOTION_BLUR:
			kind = KIND_MOTION_BLUR
			var bid: int = blur_type if blur_type != GOMotionBlur.BLUR_NONE else GOMotionBlur.get_blur_id_from_code(template)
			var binfo: Dictionary = GOMotionBlur.get_blur_style_info(bid)
			style = str(binfo.get("shape", "spark"))
			c1 = binfo.get("c1", Color(0.42, 0.86, 1.0)) as Color
			c2 = binfo.get("c2", Color(0.95, 0.98, 1.0)) as Color
			_reg(item_id, name_vn, category, equip_slot, kind, body_group, template, style, c1, c2, bomb_deco_id)
			(_catalog[item_id] as Dictionary)["blur_type"] = bid
			return
	_reg(item_id, name_vn, category, equip_slot, kind, body_group, template, style, c1, c2, bomb_deco_id)


static func hydrate_from_manifest(indexer: ManifestAssetIndexer) -> Array[Dictionary]:
	_ensure_catalog()
	if _manifest_hydrated:
		return _manifest_items_cache
	if indexer == null:
		return []
	indexer.load_all_manifests()
	_manifest_items_cache.clear()
	var seen_bases: Dictionary = {}
	var next_id: int = 90000

	# Index existing template keys to avoid duplicates with handcrafted showcase entries
	for existing_v in _catalog.values():
		var ed: Dictionary = existing_v as Dictionary
		var etpl: String = str(ed.get("template", "")).to_lower()
		if not etpl.is_empty():
			seen_bases[etpl] = true

	var sources: Array = [
		["charte", "AvatarDeco"],
		["fxasset", "AvatarDeco"],
		["charte", "CharDeco"],
		["charte", "CharDecoAdj"],
		["charte", "BombDeco"],
		["charte", "GradeDeco"],
		["charte", "LadderDeco"],
		["charte", "IDDX"],
		["emote", "Slot"],
		["emote", "IDDeco"],
		["emote", "Fanfare"],
		["emote", "Character"],
		["fx", "Pet"],
		["fx", "Ship"],
		["fx", "MotionBlur"],
		["fx", "Item"],
		["fx", "SItem"],
	]

	for src in sources:
		var arch: String = str(src[0])
		var folder: String = str(src[1])
		var list: Array = indexer.get_folder_entries(arch, folder)
		for raw_rel in list:
			var rel: String = str(raw_rel)
			var norm_base: String = _normalize_manifest_base(folder, rel)
			if norm_base.is_empty():
				continue
			var key_low: String = norm_base.to_lower()
			if seen_bases.has(key_low):
				continue
			seen_bases[key_low] = true
			var meta: Dictionary = _classify_manifest_cosmetic(arch, folder, norm_base, rel, indexer)
			var iid: int = next_id
			next_id += 1
			var eq_slot: int = int(meta.get("equip_slot", UserItem.SLOT_NONE))
			var cat: int = int(meta.get("category", UserItem.CATEGORY_DECO))
			var bgroup: String = str(meta.get("body_group", GROUP_SHARED))
			var bdeco: int = int(meta.get("bomb_deco_id", 0))
			var nm: String = str(meta.get("name_vn", norm_base.get_file()))
			if eq_slot >= 0:
				register_dynamic_spec(iid, nm, cat, eq_slot, bgroup, norm_base, bdeco)
			meta["item_id"] = iid
			meta["template"] = norm_base
			meta["archive"] = arch
			_manifest_items_cache.append(meta)

	_manifest_hydrated = true
	return _manifest_items_cache


static func _normalize_manifest_base(folder: String, rel: String) -> String:
	var s: String = rel.replace("\\", "/").strip_edges()
	if folder == "AvatarDeco":
		for suf: String in ["_0LayerStatic", "_0LayerAdjust", "_1LayerStatic", "_1LayerAdjust", "LayerStatic", "LayerAdjust"]:
			if s.ends_with(suf):
				return s.substr(0, s.length() - suf.length())
		return s
	if folder == "CharDeco" or folder == "CharDecoAdj":
		for suf_d: String in ["Down", "Up", "Left", "Right"]:
			if s.ends_with(suf_d) and s.length() > suf_d.length() + 4:
				return s.substr(0, s.length() - suf_d.length())
		return s
	if folder == "GradeDeco" or folder == "IDDeco":
		if s.ends_with("G") and s.length() > 6:
			return s.substr(0, s.length() - 1)
		return s
	if folder == "Pet":
		# Collapse e.g. Pet/Pet010_WalkDown -> Pet/Pet010
		var fname: String = s.get_file()
		var us_i: int = fname.find("_")
		if us_i > 2:
			return "Pet/" + fname.substr(0, us_i)
		return s
	if folder == "Ship":
		var sf: String = s.get_file()
		var us2: int = sf.find("_")
		if us2 > 2:
			return "Ship/" + sf.substr(0, us2)
		return s
	if folder == "MotionBlur":
		var low_mb: String = s.to_lower()
		if low_mb.begins_with("motionblur/rainbowblur"):
			return "MotionBlur/RainbowBlur"
		if low_mb.begins_with("motionblur/stripeblur"):
			return "MotionBlur/StripeBlur"
		if low_mb.begins_with("motionblur/blur_footprint1"):
			return "MotionBlur/Blur_FootPrint1"
		if low_mb.begins_with("motionblur/blur_footprint2"):
			return "MotionBlur/Blur_FootPrint2"
		if low_mb.begins_with("motionblur/blur_shiningstar"):
			return "MotionBlur/Blur_ShiningStar"
		for d_suf: String in ["_Left", "_Up", "_Right", "_Down"]:
			if s.ends_with(d_suf):
				s = s.substr(0, s.length() - d_suf.length())
				break
		if s.length() >= 3:
			var tail2: String = s.substr(s.length() - 2)
			if tail2 == "01" or tail2 == "02" or tail2 == "03":
				s = s.substr(0, s.length() - 2)
		return s
	return s


static func _classify_manifest_cosmetic(
	arch: String,
	folder: String,
	norm_base: String,
	raw_rel: String,
	indexer: ManifestAssetIndexer
) -> Dictionary:
	var stem: String = norm_base.get_file()
	var cat: int = UserItem.CATEGORY_DECO
	var eq_slot: int = SLOT_EFFECT
	var bgroup: String = GROUP_SHARED
	var bdeco: int = 0
	var price: int = 650
	var tab_key: String = "deco"
	var sub_tab: String = "deco_all"
	var label_prefix: String = "Trang trí"

	match folder:
		"AvatarDeco":
			cat = UserItem.CATEGORY_AVATAR
			tab_key = "avatar"
			if stem.begins_with("A02_"):
				bgroup = GROUP_A02
			elif stem.begins_with("A06_"):
				bgroup = GROUP_A06
			elif stem.begins_with("A10_"):
				bgroup = GROUP_A10
			else:
				bgroup = GROUP_SHARED
			if stem.find("_10_") >= 0:
				eq_slot = SLOT_HEAD
				label_prefix = "Nón/Tóc"
				sub_tab = "avatar_hat"
			elif stem.find("_21_") >= 0 or stem.find("_20_") >= 0:
				eq_slot = SLOT_FACE
				label_prefix = "Kính/Mặt"
				sub_tab = "avatar_face"
			else:
				eq_slot = SLOT_CLOTH
				label_prefix = "Trang phục"
				sub_tab = "avatar_cloth"
			price = 900
		"CharDeco", "CharDecoAdj":
			cat = UserItem.CATEGORY_DECO
			tab_key = "deco"
			var low_s: String = raw_rel.to_lower()
			if low_s.ends_with("down") or low_s.ends_with("up") or low_s.ends_with("left") or low_s.ends_with("right"):
				eq_slot = SLOT_ACCESSORY
				label_prefix = "Cánh/Phụ kiện"
				sub_tab = "deco_wing"
			else:
				eq_slot = SLOT_EFFECT
				label_prefix = "Hào quang"
				sub_tab = "deco_aura"
			price = 1200
		"BombDeco":
			cat = UserItem.CATEGORY_DECO
			eq_slot = SLOT_BOMB
			tab_key = "deco"
			sub_tab = "deco_bomb"
			label_prefix = "Bóng nước"
			var digits: String = ""
			for i in range(stem.length()):
				var ch: String = stem.substr(i, 1)
				if ch.is_valid_int():
					digits += ch
			bdeco = maxi(1, int(digits)) if not digits.is_empty() else 1
			price = 1100
		"GradeDeco", "IDDX":
			cat = UserItem.CATEGORY_DECO
			eq_slot = SLOT_FRAME
			tab_key = "deco"
			sub_tab = "deco_frame"
			label_prefix = "Khung NV"
			price = 800
		"LadderDeco", "Fanfare":
			cat = UserItem.CATEGORY_DECO
			eq_slot = SLOT_FLAG
			tab_key = "deco"
			sub_tab = "deco_flag"
			label_prefix = "Cờ hiệu"
			price = 1000
		"Slot":
			cat = UserItem.CATEGORY_DECO
			eq_slot = SLOT_SLOT_BG
			tab_key = "deco"
			sub_tab = "deco_slot_bg"
			label_prefix = "Hình nền"
			price = 750
		"IDDeco":
			cat = UserItem.CATEGORY_DECO
			eq_slot = SLOT_ID_DECO
			tab_key = "deco"
			sub_tab = "deco_id"
			label_prefix = "Khung tên"
			price = 700
		"Character":
			cat = UserItem.CATEGORY_DECO
			eq_slot = SLOT_EMOTE
			tab_key = "deco"
			sub_tab = "deco_emote"
			label_prefix = "Biểu cảm"
			price = 500
		"Pet":
			cat = UserItem.CATEGORY_PET
			eq_slot = SLOT_PET
			tab_key = "pet"
			sub_tab = "pet_all"
			label_prefix = "Thú cưng"
			price = 1800
		"Ship":
			cat = UserItem.CATEGORY_DECO
			eq_slot = SLOT_SHIP
			tab_key = "deco"
			sub_tab = "deco_ship"
			label_prefix = "Phương tiện"
			price = 1500
		"MotionBlur":
			cat = UserItem.CATEGORY_DECO
			eq_slot = SLOT_MOTION_BLUR
			tab_key = "deco"
			sub_tab = "deco_blur"
			label_prefix = "Vệt chạy"
			price = 950
		"Item", "SItem":
			cat = UserItem.CATEGORY_CONSUME
			eq_slot = UserItem.SLOT_NONE
			tab_key = "consume"
			sub_tab = "consume_all"
			label_prefix = "Vật phẩm"
			price = 350

	var icon_path: String = indexer.find_icon_for_stem(stem)
	if icon_path.is_empty():
		icon_path = "%s/%s" % [arch, raw_rel]
	return {
		"name_vn": "%s %s" % [label_prefix, stem],
		"category": cat,
		"equip_slot": eq_slot,
		"body_group": bgroup,
		"bomb_deco_id": bdeco,
		"price": price,
		"tab_key": tab_key,
		"sub_tab_key": sub_tab,
		"icon_path": icon_path,
		"item_code": norm_base,
	}


static func get_spec(item_id: int) -> Dictionary:
	_ensure_catalog()
	if _catalog.has(item_id):
		return (_catalog[item_id] as Dictionary).duplicate(true)
	return {}


static func get_spec_by_bomb_deco_id(deco_id: int) -> Dictionary:
	_ensure_catalog()
	if deco_id <= 0:
		return {}
	for v in _catalog.values():
		var d: Dictionary = v as Dictionary
		if int(d.get("bomb_deco_id", 0)) == deco_id:
			return d.duplicate(true)
	return {
		"item_id": 0,
		"kind": KIND_BOMB,
		"template": BombDecoMan.format_bomb_deco_path(deco_id),
		"visual_style": "bomb_star",
		"primary_color": Color(0.28, 0.72, 1.0),
		"secondary_color": Color(0.92, 0.98, 1.0),
		"bomb_deco_id": deco_id,
		"explosion_tpl": "Bomb/BombExplosion001",
	}


static func resolve_exp_deco_id_for_bomb_deco(deco_id: int, loadout: Dictionary = {}) -> int:
	var eff_deco: int = deco_id
	if eff_deco <= 0 and loadout.has("bomb_deco_id"):
		eff_deco = int(loadout.get("bomb_deco_id", 0))
	if eff_deco <= 0:
		return 0
	var exp_tpl: String = ""
	var bspec: Variant = loadout.get("bomb_spec", loadout.get("bomb", {}))
	if bspec is Dictionary:
		var bd: Dictionary = bspec as Dictionary
		if int(bd.get("exp_deco_id", 0)) > 0:
			return int(bd.get("exp_deco_id", 0))
		exp_tpl = str(bd.get("explosion_tpl", ""))
	if exp_tpl.is_empty():
		var spec: Dictionary = get_spec_by_bomb_deco_id(eff_deco)
		exp_tpl = str(spec.get("explosion_tpl", ""))
	if not exp_tpl.is_empty():
		var digits: String = ""
		for i in range(exp_tpl.length() - 1, -1, -1):
			var ch: String = exp_tpl.substr(i, 1)
			if ch.is_valid_int():
				digits = ch + digits
			elif not digits.is_empty():
				break
		if not digits.is_empty():
			return maxi(1, int(digits))
	return 1


# @c_ref: sub_58E2DA & sub_970BBC
static func get_char_body_group(char_id: int) -> String:
	if char_id < 0:
		return ""
	return "A%02d" % GOAvatar.get_avatar_deco_group_num(char_id)


static func get_group_vn_label(body_group: String) -> String:
	match body_group:
		GROUP_A02:
			return "Nhóm A02 (Uni / Super Uni)"
		GROUP_A06:
			return "Nhóm A06 (Bazzi / Super Bazzi)"
		GROUP_A10:
			return "Nhóm A10 (Luxury Marid)"
		GROUP_AUTO:
			return "Tự khớp nhóm AvatarDeco (A02 / A06 / A10)"
		_:
			return "Dùng chung mọi NV" if body_group.is_empty() else ("Nhóm %s" % body_group)


static func get_slot_vn_label(equip_slot: int) -> String:
	match equip_slot:
		SLOT_HEAD:
			return "Nón/Mũ"
		SLOT_ACCESSORY:
			return "Cánh/Đuôi"
		SLOT_CLOTH:
			return "Áo/Đồ"
		SLOT_FACE:
			return "Kính/Mặt"
		SLOT_SLOT_BG:
			return "Hình nền"
		SLOT_EFFECT:
			return "Hào quang"
		SLOT_FRAME:
			return "Khung NV"
		SLOT_ID_DECO:
			return "Khung tên"
		SLOT_BOMB:
			return "Bóng nước"
		SLOT_FLAG:
			return "Cờ hiệu"
		SLOT_PET:
			return "Pet"
		SLOT_MOTION_BLUR:
			return "Vệt chạy"
		SLOT_EMOTE:
			return "Biểu cảm"
		SLOT_SHIP:
			return "Phương tiện"
		SLOT_EXPRESSION:
			return "Biểu hiện"
		SLOT_WIG:
			return "Tóc giả"
		SLOT_BAG:
			return "Túi xách"
		SLOT_POWERUP_1:
			return "PowerUP 1"
		SLOT_POWERUP_2:
			return "PowerUP 2"
		SLOT_ADV_MOTION_BLUR:
			return "Bóng mờ cao cấp"
		_:
			return "Tiêu hao"


# @c_ref: sub_970BBC (delegated to GOAvatar.is_avatar_group_compatible)
static func can_char_equip_item(item_id: int, char_id: int) -> Dictionary:
	var spec: Dictionary = get_spec(item_id)
	if spec.is_empty():
		return {"ok": true, "reason": ""}
	# First honor exact C++ AvatarDeco A<id>_* char compatibility via GOAvatar (sub_970BBC)
	var tpl: String = str(spec.get("template", ""))
	if "{GROUP}" not in tpl:
		var item_char_id: int = GOAvatar.parse_avatar_deco_char_id(tpl)
		if item_char_id >= 0:
			var compat_ok: bool = GOAvatar.is_avatar_group_compatible(item_char_id, char_id)
			if not compat_ok:
				return {
					"ok": false,
					"reason": "Vật phẩm AvatarDeco của %s không tương thích với %s (sub_970BBC)." % [
						CharacterCatalog.get_char_code(item_char_id),
						CharacterCatalog.get_char_code(char_id),
					],
				}
			return {"ok": true, "reason": ""}
	var req_group: String = str(spec.get("body_group", GROUP_SHARED))
	if req_group.is_empty():
		return {"ok": true, "reason": ""}
	var cur_group: String = get_char_body_group(char_id)
	if req_group == GROUP_AUTO:
		if cur_group == GROUP_A02 or cur_group == GROUP_A06 or cur_group == GROUP_A10:
			return {"ok": true, "reason": ""}
		return {
			"ok": false,
			"reason": "Vật phẩm AvatarDeco chỉ có gói tài nguyên cho A02 (Uni), A06 (Bazzi), A10 (Luxury Marid) — không hỗ trợ %s." % cur_group,
		}
	if cur_group != req_group:
		return {
			"ok": false,
			"reason": "Chỉ dùng cho %s (nhân vật hiện tại thuộc %s)." % [
				get_group_vn_label(req_group),
				get_group_vn_label(cur_group),
			],
		}
	return {"ok": true, "reason": ""}


# @c_ref: sub_970B60, CEmotionMan::FormatEmotionSpritePath
static func resolve_template_for_char(spec: Dictionary, char_id: int) -> String:
	var tpl: String = str(spec.get("template", ""))
	if "{GROUP}" in tpl:
		tpl = tpl.replace("{GROUP}", get_char_body_group(char_id))
	if "{EMOTE_CHAR}" in tpl:
		var mapped_id: int = EmotionMan.remap_char_id_for_render(char_id)
		tpl = tpl.replace("{EMOTE_CHAR}", "C%02d" % clampi(mapped_id, 0, 99))
	if "{CHAR}" in tpl:
		tpl = tpl.replace("{CHAR}", CharacterCatalog.get_char_code(char_id))
	return tpl


static func get_default_emote_ids() -> Array[int]:
	return EMOTE_DEFAULT_IDS.duplicate()


static func get_emote_preset_text(item_id: int) -> String:
	var spec: Dictionary = get_spec(item_id)
	return str(spec.get("preset_text", ""))


static func get_emote_custom_state_name(item_id: int) -> String:
	var spec: Dictionary = get_spec(item_id)
	if not spec.is_empty():
		var st: String = str(spec.get("emote_state", ""))
		if not st.is_empty():
			return st
		var tpl: String = str(spec.get("template", "")).get_file().get_basename()
		var us: int = tpl.find("_")
		if us >= 0 and us + 1 < tpl.length():
			return tpl.substr(us + 1)
		return tpl
	return ""


static func is_chara_subtab_slot(equip_slot: int) -> bool:
	return equip_slot in [
		SLOT_EXPRESSION,
		SLOT_WIG,
		SLOT_HEAD,
		SLOT_FACE,
		SLOT_CLOTH,
		SLOT_BAG,
		SLOT_ACCESSORY,
		SLOT_EFFECT,
		SLOT_BOMB,
		SLOT_MOTION_BLUR,
		SLOT_POWERUP_1,
		SLOT_POWERUP_2,
		SLOT_SHIP,
	]


# Maps a UserItem + optional item_master_table.json entry to C++ (GroupID, GroupSlot) (IDA sub_8C0D40 / sub_894C81 / sub_895875).
static func resolve_item_group_and_slot(ui: UserItem, master: Dictionary = {}) -> Vector2i:
	if not master.is_empty():
		var gid_v: Variant = master.get("GroupID", null)
		var gslot_v: Variant = master.get("GroupSlot", null)
		if gid_v != null and gslot_v != null:
			return Vector2i(int(gid_v), int(gslot_v))
	if ui == null:
		return Vector2i(-1, -1)
	var spec: Dictionary = get_spec(ui.item_id)
	var tpl: String = str(spec.get("template", ""))
	if "AvatarDeco/" in tpl:
		if "_10_" in tpl: return Vector2i(5, 1)
		if "_20_" in tpl: return Vector2i(5, 2)
		if "_21_" in tpl: return Vector2i(5, 10)
		if "_30_" in tpl: return Vector2i(5, 3)
		if "_40_" in tpl: return Vector2i(5, 4)
		if "_41_" in tpl: return Vector2i(5, 11)
		if "_50_" in tpl: return Vector2i(5, 5)
		if "_60_" in tpl: return Vector2i(5, 6)
	elif "CharDeco/" in tpl:
		if "CharDeco_A" in tpl: return Vector2i(10, 0)
		if "CharDeco_B" in tpl: return Vector2i(10, 1)
		if "CharDeco_D" in tpl: return Vector2i(10, 3)
		if "CharDeco_E" in tpl: return Vector2i(10, 4)
		if "CharDeco_G" in tpl: return Vector2i(10, 6)
	match ui.equip_slot:
		SLOT_EXPRESSION: return Vector2i(5, 1)
		SLOT_CLOTH: return Vector2i(5, 2)
		SLOT_BAG: return Vector2i(5, 3)
		SLOT_WIG: return Vector2i(5, 4)
		SLOT_FACE: return Vector2i(5, 5)
		SLOT_HEAD: return Vector2i(5, 6)
		SLOT_EFFECT: return Vector2i(10, 6) # IDA 0xE46340: (478, 196) Dac biet
		SLOT_ACCESSORY: return Vector2i(10, 4) # IDA 0xE46340: (403, 196) Doi canh
		SLOT_MOTION_BLUR: return Vector2i(10, 8)
		SLOT_POWERUP_1: return Vector2i(10, 10)
		SLOT_POWERUP_2: return Vector2i(10, 11)
	return Vector2i(-1, -1)


# Exact mutual-exclusion check from IDA sub_895F05 (0x895F05): returns true if equipping (new_g, new_s) unequips (cur_g, cur_s).
static func is_equip_mutually_excluded(new_g: int, new_s: int, cur_g: int, cur_s: int) -> bool:
	if new_g <= 0 or cur_g <= 0 or new_s < 0 or cur_s < 0:
		return false
	if new_g == cur_g and new_s == cur_s:
		return true
	# Group 5 (AvatarDeco) <-> Group 5 (0x8961a5..0x8961f8)
	if new_g == 5 and cur_g == 5:
		if (cur_s == 2 and (new_s == 10 or new_s == 12)) or (new_s == 2 and (cur_s == 10 or cur_s == 12)):
			return true
		if (cur_s == 4 and new_s == 11) or (new_s == 4 and cur_s == 11):
			return true
		if (cur_s == 12 and new_s == 10) or (new_s == 12 and cur_s == 10):
			return true
	# Group 10 (CharDeco) <-> Group 10 (0x895f93..0x895fc7, 0x896000: PowerUP 10<->11)
	elif new_g == 10 and cur_g == 10:
		if (cur_s == 0 and new_s == 1) or (cur_s == 1 and new_s == 0):
			return true
		if (cur_s == 10 and new_s == 11) or (cur_s == 11 and new_s == 10):
			return true
	# Cross Group 10 equipping -> unequips Group 5 (0x896009..0x896067)
	elif new_g == 10 and cur_g == 5:
		if new_s == 0 and (cur_s == 4 or cur_s == 11):
			return true
		if new_s == 3 and cur_s == 6:
			return true
	# Cross Group 5 equipping -> unequips Group 10 (0x896116..0x896175)
	elif new_g == 5 and cur_g == 10:
		if new_s == 6 and (cur_s == 0 or cur_s == 1):
			return true
		if new_s == 3 and cur_s == 3:
			return true
	return false


static func is_slot_deco_subtab_slot(equip_slot: int) -> bool:
	return equip_slot in [
		SLOT_SLOT_BG,
		SLOT_FRAME,
		SLOT_ID_DECO,
		SLOT_FLAG,
	]


static func get_slot_deco_layer_index(item_id: int, hint_name: String = "") -> int:
	if item_id == 6103 or (item_id >= 60000 and item_id < 61000):
		return 0
	if item_id >= 70000 and item_id < 80000:
		return 1
	if item_id >= 80000 and item_id < 90000:
		return 4
	if item_id >= 90000 and item_id < 100000:
		return 6
	if item_id >= 100000 and item_id < 110000:
		return 7
	var spec: Dictionary = get_spec(item_id)
	if not spec.is_empty():
		var tpl: String = str(spec.get("template", ""))
		if "fanfare" in tpl.to_lower():
			return 0
		var idx: int = _extract_slot_deco_index(tpl, -1)
		if idx >= 0:
			return idx
	if "fanfare" in hint_name.to_lower() or "kèn hiệu" in hint_name.to_lower():
		return 0
	var hint_idx: int = _extract_slot_deco_index(hint_name, -1)
	if hint_idx >= 0:
		return hint_idx
	return 1


# Expands logical CharTEObjectTable / CosmeticRegistry templates to real unpacked sprite folder names
# matching charte/manifest.json & emote/manifest.json (e.g. AvatarDeco/*_0LayerStatic, CharDeco/*Down).
static func expand_sprite_candidates(tpl: String, facing: String = "Down") -> Array[String]:
	var clean: String = tpl.replace("\\", "/").strip_edges()
	var out: Array[String] = []
	if clean.is_empty():
		return out
	var f_dir: String = facing if not facing.is_empty() else "Down"
	var low: String = clean.to_lower()

	if low.begins_with("avatardeco/"):
		if low.ends_with("layerstatic") or low.ends_with("layeradjust"):
			out.append(clean)
		else:
			out.append("%s_0LayerStatic" % clean)
			out.append("%s_0LayerAdjust" % clean)
			out.append("%s_1LayerStatic" % clean)
			out.append("%s_1LayerAdjust" % clean)
			out.append("%sLayerStatic" % clean)
			out.append("%sLayerAdjust" % clean)
			out.append(clean)
		return out

	if low.begins_with("chardeco/"):
		if low.ends_with("down") or low.ends_with("up") or low.ends_with("left") or low.ends_with("right"):
			out.append(clean)
		else:
			out.append(clean)
			out.append("%s%s" % [clean, f_dir])
			for d: String in ["Down", "Left", "Right", "Up"]:
				var cand: String = "%s%s" % [clean, d]
				if not out.has(cand):
					out.append(cand)
		return out

	if low.begins_with("gradedeco/"):
		out.append(clean)
		if not low.ends_with("g"):
			out.append("%sG" % clean)
		return out

	if low.begins_with("iddeco/"):
		out.append(clean)
		if not low.ends_with("g"):
			out.append("%sG" % clean)
		return out

	if low.begins_with("ladderdeco/"):
		out.append(clean)
		if low != "ladderdeco/ladderdeco_a":
			out.append("LadderDeco/LadderDeco_A")
		return out

	if low.begins_with("fanfare/"):
		out.append(clean)
		if low != "fanfare/fanfare000":
			out.append("Fanfare/Fanfare000")
		return out

	if low.begins_with("pet/"):
		out.append(clean)
		var p_idx: int = low.find("pet")
		var num_digits: String = ""
		if p_idx >= 0:
			var slash_p: int = low.find("pet/", 0)
			var scan_start: int = slash_p + 7 if slash_p >= 0 else p_idx + 3
			for i: int in range(scan_start, clean.length()):
				var ch: String = clean.substr(i, 1)
				if ch.is_valid_int():
					num_digits += ch
				elif not num_digits.is_empty():
					break
		var pid_num: int = int(num_digits) if not num_digits.is_empty() else 1
		if pid_num >= 1 and pid_num <= 27:
			var own_blink: String = get_pet_blink_sprite(pid_num)
			if not out.has(own_blink):
				out.append(own_blink)
			var own_walk: String = "Pet/Pet%03d_TC_WalkingDownLayerStatic" % pid_num if (pid_num == 10 or pid_num == 15) else "Pet/Pet%03d_WalkingDown" % pid_num
			if not out.has(own_walk):
				out.append(own_walk)
		for fb: String in ["Pet/Pet001_blink", "Pet/Pet001_AirshipDown"]:
			if not out.has(fb):
				out.append(fb)
		return out

	if low.begins_with("emote/character/") or low.begins_with("character/"):
		var rel_em: String = clean.substr(6) if low.begins_with("emote/") else clean
		out.append(clean)
		out.append(rel_em)
		var em_file: String = rel_em.get_file().get_basename()
		var us_pos: int = em_file.find("_")
		if us_pos > 0:
			var cc: String = em_file.substr(0, us_pos)
			var tail_em: String = em_file.substr(us_pos + 1)
			out.append("Character/%s-%sLayerStatic" % [cc, tail_em])
			out.append("Character/%s-%s" % [cc, tail_em])
			out.append("emote/Character/%s" % em_file)
		return out

	if low.begins_with("motionblur/"):
		var bid: int = GOMotionBlur.get_blur_id_from_code(clean)
		if bid != GOMotionBlur.BLUR_NONE:
			out.append("Icon/CharDeco_I%04dIcon" % bid)
			var real_tpl: String = GOMotionBlur.get_manifest_template(bid, 3, false, 6, 1)
			if not real_tpl.is_empty():
				out.append(real_tpl)
		if not out.has(clean):
			out.append(clean)
		if not out.has("Item/AdvMotionBlur"):
			out.append("Item/AdvMotionBlur")
		return out

	out.append(clean)
	return out


static func apply_preview_item_to_loadout(base_loadout: Dictionary, item_id: int, char_id: int) -> Dictionary:
	var preview: Dictionary = base_loadout.duplicate(true)
	if preview.is_empty():
		preview = build_bomber_loadout(null, char_id)
	if item_id > 0:
		_apply_spec_to_loadout(preview, item_id, char_id)
	return preview


static func format_item_badge(item_id: int, equip_slot: int) -> String:
	var spec: Dictionary = get_spec(item_id)
	var slot_txt: String = get_slot_vn_label(equip_slot)
	if spec.is_empty():
		return "[%s]" % slot_txt
	var bg: String = str(spec.get("body_group", ""))
	if bg == GROUP_A02 or bg == GROUP_A06 or bg == GROUP_A10:
		return "[%s • %s]" % [slot_txt, bg]
	return "[%s • Chung]" % slot_txt


static func build_bomber_loadout(inventory: ItemInventoryNew, char_id: int) -> Dictionary:
	var out: Dictionary = {
		"char_id": char_id,
		"body_group": get_char_body_group(char_id),
		"head": {},
		"face": {},
		"cloth": {},
		"accessory": {},
		"bag": {},
		"char_deco_head": {},
		"effect": {},
		"slot_bg": {},
		"frame": {},
		"grade_deco": {},
		"id_deco": {},
		"flag": {},
		"motion_blur": {},
		"blur_type": GOMotionBlur.BLUR_NONE,
		"adv_motion_blur": false,
		"bomb_deco_id": 0,
		"exp_deco_id": 0,
		"bomb_spec": {},
		"pet_id": 0,
	}
	if inventory == null:
		return out
	for it_all: UserItem in inventory.items:
		if it_all != null and not it_all.is_expired() and it_all.quantity > 0 and it_all.equipped:
			var nm_low: String = it_all.item_name.to_lower()
			if "bóng mờ cao cấp" in nm_low or "advmotionblur" in nm_low:
				out["adv_motion_blur"] = true
	for slot_key in inventory.equipped_sn_by_slot.keys():
		if int(slot_key) == SLOT_SLOT_BG and not inventory.equipped_slot_deco_sn_by_layer.is_empty():
			continue
		var it: UserItem = inventory.find_by_sn(int(inventory.equipped_sn_by_slot[slot_key]))
		if it == null or it.is_expired():
			continue
		var compat: Dictionary = can_char_equip_item(it.item_id, char_id)
		if not bool(compat.get("ok", true)):
			continue
		if get_spec(it.item_id).is_empty() and it.category == UserItem.CATEGORY_DECO:
			if (out.get("accessory", {}) as Dictionary).is_empty():
				out["accessory"] = {
					"item_id": it.item_id,
					"name_vn": it.item_name,
					"kind": KIND_CHAR_DECO_WING,
					"template": "",
					"resolved_template": "",
				}
		else:
			_apply_spec_to_loadout(out, it.item_id, char_id)

	var layer_keys: Array = inventory.equipped_slot_deco_sn_by_layer.keys()
	layer_keys.sort()
	for lkey in layer_keys:
		var lit: UserItem = inventory.find_by_sn(int(inventory.equipped_slot_deco_sn_by_layer[lkey]))
		if lit == null or lit.is_expired():
			continue
		_apply_spec_to_loadout(out, lit.item_id, char_id)
	return out


static func build_loadout_from_account_dict(acc: Dictionary, char_id: int) -> Dictionary:
	var out: Dictionary = {
		"char_id": char_id,
		"body_group": get_char_body_group(char_id),
		"head": {},
		"face": {},
		"cloth": {},
		"accessory": {},
		"bag": {},
		"char_deco_head": {},
		"effect": {},
		"slot_bg": {},
		"frame": {},
		"grade_deco": {},
		"id_deco": {},
		"flag": {},
		"motion_blur": {},
		"blur_type": GOMotionBlur.BLUR_NONE,
		"adv_motion_blur": false,
		"bomb_deco_id": 0,
		"exp_deco_id": 0,
		"bomb_spec": {},
		"pet_id": 0,
	}
	var raw_inv: Variant = acc.get("inventory", [])
	if raw_inv is Array:
		for raw_it in (raw_inv as Array):
			if not (raw_it is Dictionary):
				continue
			var d: Dictionary = raw_it as Dictionary
			var rem_days: int = int(d.get("remaining_days", -1))
			if d.has("remain_duration") and int(d.get("remain_duration", -1)) == 0:
				rem_days = 0
			elif d.has("expire_ole_date") and float(d.get("expire_ole_date", 73050.0)) <= 0.0:
				rem_days = 0
			if rem_days == 0:
				continue
			var iid: int = int(d.get("item_id", 0))
			var spec: Dictionary = get_spec(iid)
			var nm_low: String = str(d.get("item_name", spec.get("name_vn", ""))).to_lower()
			var slot_wire: int = int(d.get("slot_index", 255))
			var is_equipped: bool = bool(d.get("equipped", slot_wire != 255 and slot_wire >= 0))
			if not is_equipped:
				continue
			if "bóng mờ cao cấp" in nm_low or "advmotionblur" in nm_low:
				out["adv_motion_blur"] = true
			var compat: Dictionary = can_char_equip_item(iid, char_id)
			if not bool(compat.get("ok", true)):
				continue
			_apply_spec_to_loadout(out, iid, char_id)
	return out


static func _extract_slot_deco_index(tpl: String, default_idx: int = -1) -> int:
	var clean: String = tpl.replace("\\", "/").strip_edges().to_lower()
	var pos: int = clean.find("slot")
	while pos >= 0:
		var rest: String = clean.substr(pos + 4)
		if rest.length() >= 2 and rest.substr(0, 2).is_valid_int():
			var idx: int = int(rest.substr(0, 2))
			if idx >= 0 and idx <= 8:
				return idx
		pos = clean.find("slot", pos + 4)
	return default_idx


static func _apply_spec_to_loadout(out: Dictionary, item_id: int, char_id: int) -> void:
	var spec: Dictionary = get_spec(item_id)
	if spec.is_empty():
		return
	spec["resolved_template"] = resolve_template_for_char(spec, char_id)
	var kind: String = str(spec.get("kind", ""))
	var tpl_str: String = str(spec.get("resolved_template", spec.get("template", "")))
	if "CharDeco/CharDeco_A" in tpl_str or "CharDeco/CharDeco_B" in tpl_str:
		out["char_deco_head"] = spec
		return
	if "CharDeco/CharDeco_D" in tpl_str:
		out["bag"] = spec
		return
	if tpl_str.begins_with("AvatarDeco/"):
		out.erase("slot_deco_0") # sub_64FFE7 -> sub_64FADA: AvatarDeco resets Slot00
		var av_slot: int = GOAvatar.slot_from_avatar_deco_template(tpl_str, -1)
		if av_slot >= 0:
			if not (out.get("avatar_slots", null) is Dictionary):
				out["avatar_slots"] = {}
			(out["avatar_slots"] as Dictionary)[av_slot] = tpl_str
	match kind:
		KIND_AVATAR_HEAD:
			out["head"] = spec
		KIND_AVATAR_FACE:
			out["face"] = spec
		KIND_AVATAR_CLOTH:
			out["cloth"] = spec
		KIND_CHAR_DECO_WING:
			out["accessory"] = spec
		KIND_CHAR_DECO_AURA:
			out["effect"] = spec
		KIND_SLOT_BG:
			out["slot_bg"] = spec
			var bg_slot_idx: int = _extract_slot_deco_index(tpl_str, 1)
			if bg_slot_idx >= 0 and bg_slot_idx <= 8:
				_set_slot_deco_exclusive(out, bg_slot_idx, spec)
		KIND_FRAME:
			out["frame"] = spec
			var fr_low: String = tpl_str.replace("\\", "/").strip_edges().to_lower()
			if fr_low.begins_with("slot/") or fr_low.begins_with("emote/slot/"):
				var fr_slot_idx: int = _extract_slot_deco_index(tpl_str, 6)
				if fr_slot_idx >= 0 and fr_slot_idx <= 8:
					_set_slot_deco_exclusive(out, fr_slot_idx, spec)
			else:
				out["grade_deco"] = spec
		KIND_ID_DECO:
			out["id_deco"] = spec
		KIND_FLAG:
			out["flag"] = spec
		KIND_MOTION_BLUR:
			out["motion_blur"] = spec
			var bid: int = int(spec.get("blur_type", GOMotionBlur.BLUR_NONE))
			if bid == GOMotionBlur.BLUR_NONE:
				bid = GOMotionBlur.get_blur_id_from_code(str(spec.get("template", "")))
			out["blur_type"] = bid
		KIND_BOMB:
			var b_deco_id: int = int(spec.get("bomb_deco_id", 0))
			out["bomb_deco_id"] = b_deco_id
			out["exp_deco_id"] = resolve_exp_deco_id_for_bomb_deco(b_deco_id, {"bomb_spec": spec})
			out["bomb_spec"] = spec
		KIND_PET:
			out["pet_id"] = item_id
			out["pet"] = spec
		KIND_EMOTE:
			out["emote"] = spec
		KIND_SHIP:
			out["ship"] = spec


static func _set_slot_deco_exclusive(out: Dictionary, slot_idx: int, spec: Dictionary) -> void:
	if slot_idx == 0:
		for i: int in range(1, 9):
			out.erase("slot_deco_%d" % i)
	else:
		out.erase("slot_deco_0")
	out["slot_deco_%d" % slot_idx] = spec


static var _char_deco_front_loaded: bool = false
static var _char_deco_front_map: Dictionary = {} # key: "chardeco/chardeco_xxxx|dir" -> bool (ca.exe.c:378780 byte[2] == 'U')


static func is_char_deco_front(template: String, face_key: String) -> bool:
	if not _char_deco_front_loaded:
		_char_deco_front_loaded = true
		var f := FileAccess.open("res://Assets/charte/ObjectTable/CharTEObjectTable/objecttable.json", FileAccess.READ)
		if f != null:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			f.close()
			if parsed is Array:
				for obj in (parsed as Array):
					if not (obj is Dictionary):
						continue
					var nm: String = str((obj as Dictionary).get("name", "")).replace("\\", "/").strip_edges().to_lower()
					if not nm.begins_with("chardeco/"):
						continue
					var states: Variant = (obj as Dictionary).get("states", null)
					if not (states is Array):
						continue
					for st in (states as Array):
						if not (st is Dictionary):
							continue
						var st_name: String = str((st as Dictionary).get("state", ""))
						# 'U' (byte[2] == 85 -> +20 = 1 in sub_5C7F8E) means UNDER = back pass before avatar
						# (sub_5A9BE6 -> [vtable+0x9C] 0x00C11450 -> sub_5A96B1 checks == 1).
						# Absent (+20 = 0) = front pass after avatar (sub_5A9CCC -> [vtable+0xA4] 0x00C11458 -> sub_5A9601 checks == 0).
						var is_front: bool = not (st_name.length() >= 3 and st_name[2] == "U")
						var low: String = st_name.to_lower()
						var dk: String = "default"
						if "left" in low:
							dk = "left"
						elif "right" in low:
							dk = "right"
						elif "down" in low:
							dk = "down"
						elif "up" in low:
							dk = "up"
						_char_deco_front_map["%s|%s" % [nm, dk]] = is_front
	var clean_tpl: String = template.replace("\\", "/").strip_edges().to_lower()
	if clean_tpl.begins_with("charte/"):
		clean_tpl = clean_tpl.substr("charte/".length())
	if clean_tpl.begins_with("chardecoadj/"):
		var fname: String = clean_tpl.substr("chardecoadj/".length())
		for suf: String in ["layerstatic", "layeradjust"]:
			if fname.ends_with(suf):
				fname = fname.substr(0, fname.length() - suf.length())
				break
		fname = fname.replace("chardecoadj_", "chardeco_")
		clean_tpl = "chardeco/" + fname
	for suffix: String in ["left", "right", "down", "up"]:
		if clean_tpl.ends_with(suffix):
			clean_tpl = clean_tpl.substr(0, clean_tpl.length() - suffix.length())
			break
	var fk: String = face_key.strip_edges().to_lower()
	var k: String = "%s|%s" % [clean_tpl, fk]
	if _char_deco_front_map.has(k):
		return bool(_char_deco_front_map[k])
	return bool(_char_deco_front_map.get("%s|default" % clean_tpl, true))


static func count_active_cosmetics(loadout: Dictionary) -> int:
	var n: int = 0
	for k in ["head", "face", "cloth", "accessory", "effect", "slot_bg", "frame", "id_deco", "flag", "motion_blur", "emote", "ship"]:
		if not (loadout.get(k, {}) as Dictionary).is_empty():
			n += 1
	if int(loadout.get("bomb_deco_id", 0)) > 0:
		n += 1
	return n
