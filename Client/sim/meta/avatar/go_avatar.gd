# @orig_class: CGOAvatar
# @status: done
class_name GOAvatar
extends GameObject

const AVATAR_SLOT_COUNT: int = 13

# Bomber movement direction convention (0x00592D0A & 0x0059D894 dword_C7B88C/90).
const DIR_LEFT: int = 0
const DIR_UP: int = 1
const DIR_RIGHT: int = 2
const DIR_DOWN: int = 3

# 13-slot CGOAvatar slot indices (0x0058E281 / 0x0058ED4D / 0x0058EF7E)
const SLOT_BASE_A: int = 0       # Character/<Code>_A (body / base)
const SLOT_BACK_ACC: int = 1     # Code 10 (e.g. A02_10_0001)
const SLOT_HEAD_B: int = 2       # Character/<Code>_B (head / hair)
const SLOT_FACE_ACC: int = 3     # Code 30 (default for char 5 & 14)
const SLOT_BODY_C: int = 4       # Character/<Code>_C (arms / front body)
const SLOT_EYE_ACC: int = 5      # Code 50
const SLOT_CLOTH_ACC: int = 6    # Code 60 (default for char 10)
const SLOT_HAND_ACC: int = 7     # Code 70
const SLOT_FOOT_ACC: int = 8     # Code 80
const SLOT_EXTRA_ACC: int = 9    # Code 90
const SLOT_SET_HEAD: int = 10    # Code 21: overrides slots 2 & 3
const SLOT_SET_BODY: int = 11    # Code 41: overrides slots 4 & 6
const SLOT_SET_FULL: int = 12    # Code 22: overrides slots 2, 3, 4, 6

# CGOTAvatar team color skip list (0x005C9FF4)
const TEAM_COLOR_SKIP_STATES: Array[String] = ["Ghost", "Hedgehog", "Die", "Faint"]

# Characters that split into 3 composite base sprites (_A body, _B head, _C arms/legs).
# 1-part characters (C00, C01, C03, C04, C05, C07, N01..N19, Z01, B01) use SLOT_BASE_A only.
const THREE_PART_CHAR_CODES: Array[String] = [
	"C02", "C06", "C08", "C09", "C10", "C11", "C12", "C13", "C17", "C18",
]

var avatar_data: DataI16Avatar = null
var facing_dir: int = DIR_DOWN
var layer_templates: Array[String] = []

var avatar_slot_state: int = -1
var avatar_mode_state: int = -1
var avatar_layer_ids: Array[int] = []
var avatar_layer_flags: Array[int] = []
var avatar_layer_paths: Array[String] = []
var avatar_layer_anims: Array[String] = []
var avatar_base_paths: Array[String] = []
var avatar_equipped_paths: Array[String] = []
var avatar_equipped_flags: Array[int] = []
var avatar_prefix: String = ""
var avatar_variant: String = ""
var avatar_char_id: int = 0
var avatar_color_id: int = -1


# @orig_method: 0x0058E281 CGOAvatar::MapSlotCode
static func map_avatar_slot_code(slot: int) -> int:
	if slot >= 0 and slot <= 9:
		return 10 * slot
	if slot == 10:
		return 21
	if slot == 11:
		return 41
	if slot == 12:
		return 22
	return 0


# @orig_method: 0x0058E2DA CGOAvatar::FormatAvatarDecoName
static func format_avatar_deco_name(group_num: int, slot: int, item_num: int) -> String:
	var slot_code: int = map_avatar_slot_code(slot)
	return "A%02d_%2d_%04d" % [group_num, slot_code, item_num]


# @orig_method: 0x0058E4E0 CGOAvatar::FormatAvatarDecoPath
static func format_avatar_deco_path(group_num: int, slot: int, item_num: int) -> String:
	return "AvatarDeco/%s" % format_avatar_deco_name(group_num, slot, item_num)


# @c_ref: sub_58E2DA & sub_970BBC (character_costume_matrix.md §6.1-6.2)
# Extracts the 2 digits [11..12] from real BomberAttr[char_id].name ("Character/Cxx"),
# inheriting base group ONLY for Super upgrades (12<-6, 14<-5, 15<-8);
# Luxury upgrades (10, 11, 13) use their own C10/C11/C13 prefixes.
static func get_avatar_deco_group_num(char_id: int) -> int:
	var mapped_id: int = char_id
	match char_id:
		12:
			mapped_id = 6  # Super Uni -> Character/C02 -> A02
		14:
			mapped_id = 5  # Super Bazzi -> Character/C06 -> A06
		15:
			mapped_id = 8  # Super Sue -> Character/C08 -> A08
	match mapped_id:
		0:
			return 0  # Character/C00 (Dao)
		1:
			return 1  # Character/C01 (Dizni)
		2:
			return 3  # Character/C03 (Mos)
		3:
			return 5  # Character/C05 (Ethi)
		4:
			return 4  # Character/C04 (Marid)
		5:
			return 6  # Character/C06 (Bazzi) -> A06
		6:
			return 2  # Character/C02 (Uni) -> A02
		7:
			return 7  # Character/C07 (Kephi)
		8:
			return 8  # Character/C08 (Sue)
		9:
			return 9  # Character/C09 (HooU)
		10:
			return 10 # Character/C10 (Luxury Marid) -> A10
		11:
			return 11 # Character/C11 (Luxury Kephi)
		13:
			return 13 # Character/C13 (Luxury Dao)
		16:
			return 14 # Character/C14 (Lodumani)
		17:
			return 15 # Character/C15 (Santa)
		18:
			return 16 # Character/C16
		_:
			return char_id


# @orig_method: 0x00970BBC IsAvatarGroupCompatible
static func is_avatar_group_compatible(item_char_id: int, current_char_id: int) -> bool:
	if item_char_id < 0:
		return true
	if item_char_id == current_char_id:
		return true
	if current_char_id == 12 and item_char_id == 6:
		return true
	if current_char_id == 14 and item_char_id == 5:
		return true
	if current_char_id == 15 and item_char_id == 8:
		return true
	return false


# @c_ref: sub_970B60
static func get_base_char_id(char_id: int) -> int:
	match char_id:
		10:
			return 4 # Luxury Marid -> Marid
		11:
			return 7 # Luxury Kephi -> Kephi
		12:
			return 6 # Super Uni -> Uni
		13:
			return 0 # Luxury Dao -> Dao
		14:
			return 5 # Super Bazzi -> Bazzi
		15:
			return 8 # Super Sue -> Sue
		_:
			return char_id


# @c_ref: sub_970B1D
static func get_upgrade_target_char_id(base_char_id: int) -> int:
	match base_char_id:
		0:
			return 13 # Dao -> Luxury Dao
		4:
			return 10 # Marid -> Luxury Marid
		5:
			return 14 # Bazzi -> Super Bazzi
		6:
			return 12 # Uni -> Super Uni
		7:
			return 11 # Kephi -> Luxury Kephi
		8:
			return 15 # Sue -> Super Sue
		9:
			return 9  # HooU self-unlock
		_:
			return -1


# @c_ref: sub_8BE9E1 (ca_part2.c:97653-97867)
static func get_mutual_exclusion_targets(item_type: int, slot: int) -> Dictionary:
	var avatar_slots: Array[int] = []
	var char_deco_slots: Array[int] = []
	if item_type == 12: # CharDeco
		match slot:
			0:
				avatar_slots = [4, 6, 11, 12]
				char_deco_slots = [1]
			1:
				avatar_slots = [6, 11, 12]
				char_deco_slots = [0]
			3:
				avatar_slots = [3, 10, 12]
				char_deco_slots = [4]
			4:
				char_deco_slots = [3]
	elif item_type == 19: # AvatarDeco
		match slot:
			2:
				avatar_slots = [10, 12]
			3:
				avatar_slots = [10, 12]
				char_deco_slots = [3]
			4:
				avatar_slots = [11, 12]
				char_deco_slots = [0]
			6:
				avatar_slots = [11, 12]
				char_deco_slots = [0, 1]
			10:
				avatar_slots = [2, 3, 12]
				char_deco_slots = [3]
			11:
				avatar_slots = [4, 6, 12]
				char_deco_slots = [0, 1]
			12:
				avatar_slots = [2, 3, 4, 6, 10, 11]
				char_deco_slots = [0, 1, 3]
	return {
		"avatar_slots": avatar_slots,
		"char_deco_slots": char_deco_slots,
	}


# @c_ref: sub_58F557
func equip_from_tuple(item_char_id: int, slot: int, item_num: int) -> bool:
	if slot < 0 or slot >= AVATAR_SLOT_COUNT:
		return false
	if item_char_id >= 0 and not is_avatar_group_compatible(item_char_id, avatar_char_id):
		return false
	var resolved_cid: int = item_char_id if item_char_id >= 0 else avatar_char_id
	var path: String = format_avatar_deco_path(get_avatar_deco_group_num(resolved_cid), slot, item_num)
	set_avatar_deco_slot(slot, path, item_num)
	resolve_composite_layers()
	return true


static func parse_avatar_deco_char_id(tpl: String) -> int:
	if tpl.is_empty():
		return -1
	var clean: String = tpl.replace("\\", "/").strip_edges()
	var low: String = clean.to_lower()
	if not (low.begins_with("avatardeco/") or low.find("/avatardeco/") != -1):
		return -1
	var fname: String = clean.get_file()
	var us_idx: int = fname.find("_")
	if us_idx <= 1:
		return -1
	var head_tok: String = fname.substr(0, us_idx).to_upper()
	if head_tok.begins_with("A"):
		var num_str: String = head_tok.substr(1)
		if num_str.is_valid_int():
			var code_num: int = int(num_str)
			var mapped_cid: int = CharacterCatalog.get_char_id_for_code("C%02d" % code_num)
			if mapped_cid >= 0:
				return mapped_cid
			return code_num
	return -1


static func is_three_part_char_code(code: String) -> bool:
	return THREE_PART_CHAR_CODES.has(code.strip_edges().to_upper())


# @orig_method: 0x005C9FF4 CGOTAvatar::ShouldApplyTeamColor
static func should_apply_team_color_for_state(state_name: String) -> bool:
	if state_name.is_empty():
		return true
	for skip_tok: String in TEAM_COLOR_SKIP_STATES:
		if state_name.find(skip_tok) != -1:
			return false
	return true


# @orig_method: 0x0058E548 CGOAvatar::CGOAvatar
# @orig_method: 0x0058EC45 CGOAvatar::CGOAvatar (ctor with layer init)
func _init() -> void:
	super._init()
	avatar_data = DataI16Avatar.new(0)
	facing_dir = DIR_DOWN
	layer_templates = []
	reset_layers()
	set_valid(true)


# @orig_method: 0x0058EBA9 CGOAvatar::ResetLayers
func reset_layers() -> void:
	avatar_slot_state = -1
	avatar_mode_state = -1
	avatar_layer_ids.resize(AVATAR_SLOT_COUNT)
	avatar_layer_ids.fill(0)
	avatar_layer_flags.resize(AVATAR_SLOT_COUNT)
	avatar_layer_flags.fill(0)
	avatar_layer_paths.resize(AVATAR_SLOT_COUNT)
	avatar_layer_paths.fill("")
	avatar_layer_anims.resize(AVATAR_SLOT_COUNT)
	avatar_layer_anims.fill("")
	avatar_base_paths.resize(AVATAR_SLOT_COUNT)
	avatar_base_paths.fill("")
	avatar_equipped_paths.resize(AVATAR_SLOT_COUNT)
	avatar_equipped_paths.fill("")
	avatar_equipped_flags.resize(AVATAR_SLOT_COUNT)
	avatar_equipped_flags.fill(0)
	avatar_prefix = ""
	avatar_variant = ""
	layer_templates.clear()


# @orig_method: 0x0058ED4D CGOAvatar::SetCharacter
func set_character_prefix(prefix: String, p_char_id: int = -1) -> void:
	avatar_prefix = prefix
	if p_char_id >= 0:
		avatar_char_id = p_char_id
	elif not prefix.is_empty():
		var inferred_id: int = CharacterCatalog.get_char_id_for_code(prefix.get_file())
		if inferred_id >= 0:
			avatar_char_id = inferred_id
	avatar_base_paths.resize(AVATAR_SLOT_COUNT)
	avatar_base_paths.fill("")
	if not prefix.is_empty():
		avatar_base_paths[SLOT_BASE_A] = "%s_A" % prefix
		if is_three_part_char_code(prefix.get_file()):
			avatar_base_paths[SLOT_HEAD_B] = "%s_B" % prefix
			avatar_base_paths[SLOT_BODY_C] = "%s_C" % prefix
	resolve_composite_layers()


# @orig_method: 0x0058EE0D CGOAvatar::SetAvatarDecoSlot
func set_avatar_deco_slot(slot: int, path: String, item_id: int = 0) -> void:
	if slot < 0 or slot >= AVATAR_SLOT_COUNT:
		return
	if avatar_equipped_paths.size() != AVATAR_SLOT_COUNT:
		avatar_equipped_paths.resize(AVATAR_SLOT_COUNT)
		avatar_equipped_paths.fill("")
	if avatar_equipped_flags.size() != AVATAR_SLOT_COUNT:
		avatar_equipped_flags.resize(AVATAR_SLOT_COUNT)
		avatar_equipped_flags.fill(0)
	if avatar_layer_ids.size() != AVATAR_SLOT_COUNT:
		avatar_layer_ids.resize(AVATAR_SLOT_COUNT)
		avatar_layer_ids.fill(0)
	avatar_equipped_paths[slot] = path
	avatar_equipped_flags[slot] = 1 if not path.is_empty() else 0
	avatar_layer_ids[slot] = item_id


func clear_avatar_deco_slots() -> void:
	if avatar_equipped_paths.size() != AVATAR_SLOT_COUNT:
		avatar_equipped_paths.resize(AVATAR_SLOT_COUNT)
	if avatar_equipped_flags.size() != AVATAR_SLOT_COUNT:
		avatar_equipped_flags.resize(AVATAR_SLOT_COUNT)
	if avatar_layer_ids.size() != AVATAR_SLOT_COUNT:
		avatar_layer_ids.resize(AVATAR_SLOT_COUNT)
	avatar_equipped_paths.fill("")
	avatar_equipped_flags.fill(0)
	avatar_layer_ids.fill(0)


# @orig_method: 0x0058EF7E CGOAvatar::Resolve13Slots
# @orig_method: 0x0058F471 CGOAvatar::BuildComposite
func resolve_composite_layers() -> Array[String]:
	if avatar_layer_paths.size() != AVATAR_SLOT_COUNT:
		avatar_layer_paths.resize(AVATAR_SLOT_COUNT)
	if avatar_layer_flags.size() != AVATAR_SLOT_COUNT:
		avatar_layer_flags.resize(AVATAR_SLOT_COUNT)
	if avatar_base_paths.size() != AVATAR_SLOT_COUNT:
		avatar_base_paths.resize(AVATAR_SLOT_COUNT)
		avatar_base_paths.fill("")
	if avatar_equipped_paths.size() != AVATAR_SLOT_COUNT:
		avatar_equipped_paths.resize(AVATAR_SLOT_COUNT)
		avatar_equipped_paths.fill("")
	if avatar_equipped_flags.size() != AVATAR_SLOT_COUNT:
		avatar_equipped_flags.resize(AVATAR_SLOT_COUNT)
		avatar_equipped_flags.fill(0)

	# 1. Start from base slots (0=_A, plus 2=_B, 4=_C for 3-part characters) and compatible equipped slot overrides.
	for i in range(AVATAR_SLOT_COUNT):
		var eq_path: String = avatar_equipped_paths[i]
		var item_cid: int = parse_avatar_deco_char_id(eq_path)
		var group_ok: bool = (item_cid < 0) or is_avatar_group_compatible(item_cid, avatar_char_id)
		var eq_active: bool = avatar_equipped_flags[i] != 0 and not eq_path.is_empty() and group_ok
		match i:
			SLOT_SET_HEAD:
				if eq_active:
					avatar_layer_paths[SLOT_HEAD_B] = eq_path
					avatar_layer_paths[SLOT_FACE_ACC] = avatar_base_paths[SLOT_FACE_ACC]
				avatar_layer_paths[SLOT_SET_HEAD] = avatar_base_paths[SLOT_SET_HEAD]
			SLOT_SET_BODY:
				if eq_active:
					avatar_layer_paths[SLOT_BODY_C] = eq_path
					avatar_layer_paths[SLOT_CLOTH_ACC] = avatar_base_paths[SLOT_CLOTH_ACC]
				avatar_layer_paths[SLOT_SET_BODY] = avatar_base_paths[SLOT_SET_BODY]
			SLOT_SET_FULL:
				if eq_active:
					avatar_layer_paths[SLOT_BODY_C] = eq_path
					avatar_layer_paths[SLOT_CLOTH_ACC] = avatar_base_paths[SLOT_CLOTH_ACC]
					avatar_layer_paths[SLOT_HEAD_B] = avatar_base_paths[SLOT_HEAD_B]
					avatar_layer_paths[SLOT_FACE_ACC] = avatar_base_paths[SLOT_FACE_ACC]
				avatar_layer_paths[SLOT_SET_FULL] = avatar_base_paths[SLOT_SET_FULL]
			_:
				if eq_active:
					avatar_layer_paths[i] = eq_path
				else:
					avatar_layer_paths[i] = avatar_base_paths[i]

	# 2. Authentic C character default AvatarDeco rules (0x0058EF7E lines 331235..331343).
	var _slot_has_compat := func(slot_idx: int) -> bool:
		var p: String = avatar_equipped_paths[slot_idx]
		if avatar_equipped_flags[slot_idx] == 0 or p.is_empty():
			return false
		var icid: int = parse_avatar_deco_char_id(p)
		return (icid < 0) or is_avatar_group_compatible(icid, avatar_char_id)

	var has_s3: bool = _slot_has_compat.call(SLOT_FACE_ACC)
	var has_s6: bool = _slot_has_compat.call(SLOT_CLOTH_ACC)
	var has_s10: bool = _slot_has_compat.call(SLOT_SET_HEAD)
	var has_s11: bool = _slot_has_compat.call(SLOT_SET_BODY)
	var has_s12: bool = _slot_has_compat.call(SLOT_SET_FULL)

	match avatar_char_id:
		5:
			if not has_s3 and not has_s10 and not has_s12:
				avatar_layer_paths[SLOT_FACE_ACC] = format_avatar_deco_path(get_avatar_deco_group_num(5), SLOT_FACE_ACC, 1)
		10:
			if not has_s6 and not has_s11 and not has_s12:
				avatar_layer_paths[SLOT_CLOTH_ACC] = format_avatar_deco_path(10, SLOT_CLOTH_ACC, 1)
		14:
			if not has_s3 and not has_s10 and not has_s12:
				avatar_layer_paths[SLOT_FACE_ACC] = format_avatar_deco_path(get_avatar_deco_group_num(get_base_char_id(14)), SLOT_FACE_ACC, 10)

	layer_templates.clear()
	for i in range(AVATAR_SLOT_COUNT):
		var p: String = avatar_layer_paths[i]
		avatar_layer_flags[i] = 1 if not p.is_empty() else 0
		if not p.is_empty():
			layer_templates.append(p)
	return avatar_layer_paths


static func slot_from_avatar_deco_template(tpl: String, default_slot: int) -> int:
	if tpl.is_empty():
		return default_slot
	var fname: String = tpl.get_file()
	var parts: PackedStringArray = fname.split("_", false)
	if parts.size() >= 2 and parts[1].is_valid_int():
		var code: int = int(parts[1])
		match code:
			0, 10, 20, 30, 40, 50, 60, 70, 80, 90:
				return int(code / 10)
			21:
				return SLOT_SET_HEAD
			41:
				return SLOT_SET_BODY
			22:
				return SLOT_SET_FULL
	return default_slot


static func _extract_loadout_template(loadout: Dictionary, nested_key: String, flat_key: String) -> String:
	var flat_val: String = str(loadout.get(flat_key, "")).strip_edges()
	if not flat_val.is_empty():
		return flat_val
	var nv: Variant = loadout.get(nested_key, null)
	if nv is Dictionary:
		var d: Dictionary = nv as Dictionary
		return str(d.get("resolved_template", d.get("template", ""))).strip_edges()
	return ""


static func _extract_loadout_item_id(loadout: Dictionary, nested_key: String, flat_id_key: String) -> int:
	if loadout.has(flat_id_key):
		return int(loadout.get(flat_id_key, 0))
	var nv: Variant = loadout.get(nested_key, null)
	if nv is Dictionary:
		return int((nv as Dictionary).get("item_id", 0))
	return 0


func apply_cosmetic_loadout_to_avatar_slots(loadout: Dictionary, p_char_id: int = -1) -> void:
	if p_char_id >= 0:
		avatar_char_id = p_char_id
	clear_avatar_deco_slots()
	if not loadout.is_empty():
		var head_tpl: String = _extract_loadout_template(loadout, "head", "head_tpl")
		var face_tpl: String = _extract_loadout_template(loadout, "face", "face_tpl")
		var cloth_tpl: String = _extract_loadout_template(loadout, "cloth", "cloth_tpl")
		var acc_tpl: String = _extract_loadout_template(loadout, "accessory", "acc_tpl")
		var set_head_tpl: String = str(loadout.get("set_head_tpl", "")).strip_edges()
		var set_body_tpl: String = str(loadout.get("set_body_tpl", "")).strip_edges()
		var set_full_tpl: String = str(loadout.get("set_full_tpl", "")).strip_edges()
		# Only route AvatarDeco/* into the 13 CGOAvatar slots; CharDeco/* draws separately per 0x005A700B.
		if not acc_tpl.is_empty() and acc_tpl.begins_with("AvatarDeco/"):
			var acc_slot: int = slot_from_avatar_deco_template(acc_tpl, SLOT_BACK_ACC)
			set_avatar_deco_slot(acc_slot, acc_tpl, _extract_loadout_item_id(loadout, "accessory", "acc_id"))
		if not head_tpl.is_empty():
			var head_slot: int = slot_from_avatar_deco_template(head_tpl, SLOT_BACK_ACC)
			set_avatar_deco_slot(head_slot, head_tpl, _extract_loadout_item_id(loadout, "head", "head_id"))
		if not face_tpl.is_empty():
			var face_slot: int = slot_from_avatar_deco_template(face_tpl, SLOT_EYE_ACC)
			set_avatar_deco_slot(face_slot, face_tpl, _extract_loadout_item_id(loadout, "face", "face_id"))
		if not cloth_tpl.is_empty():
			var cloth_slot: int = slot_from_avatar_deco_template(cloth_tpl, SLOT_CLOTH_ACC)
			set_avatar_deco_slot(cloth_slot, cloth_tpl, _extract_loadout_item_id(loadout, "cloth", "cloth_id"))
		if not set_head_tpl.is_empty():
			set_avatar_deco_slot(SLOT_SET_HEAD, set_head_tpl, int(loadout.get("set_head_id", 0)))
		if not set_body_tpl.is_empty():
			set_avatar_deco_slot(SLOT_SET_BODY, set_body_tpl, int(loadout.get("set_body_id", 0)))
		if not set_full_tpl.is_empty():
			set_avatar_deco_slot(SLOT_SET_FULL, set_full_tpl, int(loadout.get("set_full_id", 0)))
		var explicit_slots: Variant = loadout.get("avatar_slots", null)
		if explicit_slots is Dictionary:
			for sk in (explicit_slots as Dictionary).keys():
				var slot_i: int = int(sk)
				var tpl_s: String = str((explicit_slots as Dictionary)[sk])
				if slot_i >= 0 and slot_i < AVATAR_SLOT_COUNT and not tpl_s.is_empty():
					set_avatar_deco_slot(slot_i, tpl_s, slot_i)
	resolve_composite_layers()


func bind_avatar(data: DataI16Avatar) -> void:
	avatar_data = data if data != null else DataI16Avatar.new(0)
	clear_avatar_deco_slots()
	var group_num: int = get_avatar_deco_group_num(avatar_char_id)
	for s in range(mini(DataI16Avatar.SLOT_COUNT, AVATAR_SLOT_COUNT)):
		var pid: int = avatar_data.get_part(s)
		if pid > 0:
			set_avatar_deco_slot(s, format_avatar_deco_path(group_num, s, pid), pid)
	resolve_composite_layers()
