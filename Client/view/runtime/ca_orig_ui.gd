class_name CAOrigUI
extends RefCounted

# Authentic Crazy Arcade / Boom Online VN (800x600) UI skin & original sprite loader.
# Automatically uses real sprites from CatalogDB whenever unpacked PNGs exist in Assets/fx/,
# and falls back to authentic Boom Online glossy aquatic StyleBoxes + VN localization.

const LOCALE_PATH: String = "res://Assets/fx/CustomJson/vn_locale.json"
const MAPS_VI_PATH: String = "res://Assets/fx/CustomJson/maps_vi.json"
const MAPS_MODE_IDS_PATH: String = "res://data/maps_mode_ids.json"

const COL_BG_SKY_TOP: Color = Color(0.11, 0.56, 0.94, 1.0)
const COL_BG_SKY_BOT: Color = Color(0.05, 0.31, 0.68, 1.0)
const COL_FRAME_BLUE: Color = Color(0.18, 0.62, 0.96, 1.0)
const COL_FRAME_DARK: Color = Color(0.05, 0.25, 0.55, 1.0)
const COL_HEADER_BLUE: Color = Color(0.10, 0.48, 0.86, 1.0)
const COL_INNER_ICE: Color = Color(0.91, 0.97, 1.0, 0.98)
const COL_INNER_CARD: Color = Color(0.97, 0.99, 1.0, 1.0)
const COL_CARD_BORDER: Color = Color(0.42, 0.74, 0.96, 1.0)
const COL_TEXT_NAVY: Color = Color(0.06, 0.20, 0.42, 1.0)
const COL_TEXT_SUB: Color = Color(0.22, 0.38, 0.58, 1.0)
const COL_GOLD: Color = Color(1.0, 0.82, 0.14, 1.0)

const CHAR_COLORS: Array[Color] = [
	Color(0.92, 0.24, 0.24), # 0: C00 Dao / Nhanh Nhẩu (Red)
	Color(0.96, 0.46, 0.66), # 1: C01 Dizni / Mật Ngọt (Pink)
	Color(0.24, 0.72, 0.36), # 2: C03 Mos / Đầu Đinh (Green)
	Color(0.22, 0.64, 0.94), # 3: C05 Ethi / Mọt Sách (Sky Blue)
	Color(0.58, 0.42, 0.92), # 4: C04 Marid / Mắt Xanh (Violet)
	Color(0.16, 0.46, 0.88), # 5: C06 Bazzi / Khò Khò (Royal Blue)
	Color(0.98, 0.80, 0.18), # 6: C02 Uni / Bé Bỏng (Yellow)
	Color(0.95, 0.52, 0.18), # 7: C07 Kephi / Thịt Mỡ (Orange)
]

const DEFAULT_PREPARE_CHAR_SLOTS: Array[Dictionary] = [
	{"slot": 0, "char_id": 0, "code": "C00", "name_vn": "Nhanh Nhẩu", "button_sprite": "Shop/S_SelChara00", "banner_sprite": "Etc/ChaInfo_Char00"},
	{"slot": 1, "char_id": 1, "code": "C01", "name_vn": "Mật Ngọt", "button_sprite": "Shop/S_SelChara01", "banner_sprite": "Etc/ChaInfo_Char01"},
	{"slot": 2, "char_id": 2, "code": "C03", "name_vn": "Đầu Đinh", "button_sprite": "Shop/S_SelChara02", "banner_sprite": "Etc/ChaInfo_Char02"},
	{"slot": 3, "char_id": 3, "code": "C05", "name_vn": "Mọt Sách", "button_sprite": "Shop/S_SelChara03", "banner_sprite": "Etc/ChaInfo_Char03"},
	{"slot": 4, "char_id": 4, "code": "C04", "name_vn": "Mắt Xanh", "button_sprite": "Shop/S_SelChara04", "banner_sprite": "Etc/ChaInfo_Char04"},
	{"slot": 5, "char_id": 5, "code": "C06", "name_vn": "Khò Khò", "button_sprite": "Shop/S_SelChara05", "banner_sprite": "Etc/ChaInfo_Char05"},
	{"slot": 6, "char_id": 6, "code": "C02", "name_vn": "Bé Bỏng", "button_sprite": "Shop/S_SelChara06", "banner_sprite": "Etc/ChaInfo_Char06"},
	{"slot": 7, "char_id": 7, "code": "C07", "name_vn": "Thịt Mỡ", "button_sprite": "Shop/S_SelChara07", "banner_sprite": "Etc/ChaInfo_Char07"},
	{"slot": 8, "char_id": 8, "code": "C08", "name_vn": "Thiên Sứ", "button_sprite": "Shop/S_SelChara14", "banner_sprite": "Etc/ChaInfo_Char08"},
	{"slot": 9, "char_id": 9, "code": "C09", "name_vn": "Tí Điệu", "button_sprite": "Shop/S_SelChara15", "banner_sprite": "Etc/ChaInfo_Char09"},
	{"slot": 10, "char_id": -1, "code": "Random", "name_vn": "Ngẫu Nhiên", "button_sprite": "Prepare/S_Selrandom", "banner_sprite": "Etc/ChaInfo_Random"},
]

const CLASSIC_AI_NPC_VN_NAMES: Dictionary = {
	CharacterCatalog.CHAR_N01: "Tê Tê",
	CharacterCatalog.CHAR_N02: "Khỉ Đột",
	CharacterCatalog.CHAR_N03: "Yêu Quái",
	CharacterCatalog.CHAR_N04: "Hồn Ma",
}

static var _locale_loaded: bool = false
static var _vn_locale: Dictionary = {}
static var _maps_meta_by_name: Dictionary = {}
static var _maps_meta_lower: Dictionary = {}
static var _maps_catalog_order: Array[String] = []
static var _category_modes_exact: Dictionary = {}
static var _category_modes_folded: Dictionary = {}
static var _theme_modes_folded: Dictionary = {}
static var _shared_mode_groups_folded: Dictionary = {}


static func _parse_json_file(path: String) -> Variant:
	if path.is_empty() or not FileAccess.file_exists(path):
		return null
	var txt: String = FileAccess.get_file_as_string(path)
	if txt.begins_with("\ufeff"):
		txt = txt.substr(1)
	return JSON.parse_string(txt)


static func _resolve_custom_json_candidates(rel_under_assets: String, fallback_res: String = "") -> Array[String]:
	var cands: Array[String] = []
	var env_root: String = OS.get_environment("CA_ASSETS_ROOT").strip_edges()
	if not env_root.is_empty():
		cands.append(env_root.path_join(rel_under_assets))
	cands.append("res://Assets/" + rel_under_assets)
	if not OS.has_feature("editor"):
		cands.append(OS.get_executable_path().get_base_dir().path_join("Assets").path_join(rel_under_assets))
	if not fallback_res.is_empty():
		cands.append(fallback_res)
	return cands


static func _load_first_json(paths: Array[String]) -> Variant:
	for p: String in paths:
		var parsed: Variant = _parse_json_file(p)
		if parsed != null:
			return parsed
	return null


static func ensure_locale_loaded() -> void:
	if _locale_loaded:
		return
	reload_locale_from_files()


static func reload_locale_from_files() -> void:
	_locale_loaded = true
	_vn_locale = {}
	_maps_meta_by_name.clear()
	_maps_meta_lower.clear()
	_maps_catalog_order.clear()
	_reset_mode_rule_tables()
	var parsed_cfg: Variant = _parse_json_file(MAPS_MODE_IDS_PATH)
	if parsed_cfg is Dictionary:
		_ingest_mode_rule_tables(parsed_cfg as Dictionary)
	var parsed: Variant = _load_first_json(_resolve_custom_json_candidates("fx/CustomJson/vn_locale.json"))
	if parsed is Dictionary:
		_vn_locale = parsed as Dictionary
	var parsed_m: Variant = _load_first_json(_resolve_custom_json_candidates("fx/CustomJson/maps_vi.json", "res://data/maps_vi.json"))
	if parsed_m != null:
		_ingest_maps_vi_data(parsed_m)


static func override_locale_for_test(locale_dict: Dictionary, maps_data: Variant = null) -> void:
	_locale_loaded = true
	_vn_locale = locale_dict.duplicate(true)
	_reset_mode_rule_tables()
	var parsed_cfg: Variant = _parse_json_file(MAPS_MODE_IDS_PATH)
	if parsed_cfg is Dictionary:
		_ingest_mode_rule_tables(parsed_cfg as Dictionary)
	if maps_data != null:
		_ingest_maps_vi_data(maps_data)
	else:
		_maps_meta_by_name.clear()
		_maps_meta_lower.clear()
		_maps_catalog_order.clear()


static func _reset_mode_rule_tables() -> void:
	_category_modes_exact.clear()
	_category_modes_folded.clear()
	_theme_modes_folded.clear()
	_shared_mode_groups_folded.clear()
	var pvp_classic: Array[int] = [
		GameplayEnums.EGameMode.MODE_NORMAL,
		GameplayEnums.EGameMode.MODE_SURVIVAL,
		GameplayEnums.EGameMode.MODE_CAPTAIN,
		GameplayEnums.EGameMode.MODE_HEDGEHOG,
		GameplayEnums.EGameMode.MODE_TIME_BOMB,
		GameplayEnums.EGameMode.MODE_AI_BATTLE,
		GameplayEnums.EGameMode.MODE_LADDER,
		GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT,
		GameplayEnums.EGameMode.MODE_GOLD_FLAG,
		GameplayEnums.EGameMode.MODE_PRACTICE,
	]
	_shared_mode_groups_folded["pvp_classic"] = pvp_classic
	_shared_mode_groups_folded["pvp_team"] = [
		GameplayEnums.EGameMode.MODE_NORMAL,
		GameplayEnums.EGameMode.MODE_SURVIVAL,
		GameplayEnums.EGameMode.MODE_CAPTAIN,
		GameplayEnums.EGameMode.MODE_HEDGEHOG,
		GameplayEnums.EGameMode.MODE_TIME_BOMB,
		GameplayEnums.EGameMode.MODE_AI_BATTLE,
		GameplayEnums.EGameMode.MODE_LADDER,
		GameplayEnums.EGameMode.MODE_GOLD_FLAG,
	]
	_category_modes_exact["thường"] = pvp_classic
	_category_modes_exact["thưởng"] = [GameplayEnums.EGameMode.MODE_BONUS]
	_category_modes_folded["thuong"] = pvp_classic
	_category_modes_folded["co dien"] = pvp_classic
	_category_modes_folded["dau thuong"] = pvp_classic
	_category_modes_folded["dau doi"] = _shared_mode_groups_folded["pvp_team"]
	_category_modes_folded["dai chien"] = [GameplayEnums.EGameMode.MODE_SURVIVAL]
	_category_modes_folded["sinh ton"] = [GameplayEnums.EGameMode.MODE_SURVIVAL]
	_category_modes_folded["doi truong"] = [GameplayEnums.EGameMode.MODE_CAPTAIN]
	_category_modes_folded["bao ve doi truong"] = [GameplayEnums.EGameMode.MODE_CAPTAIN]
	_category_modes_folded["hoa nhim"] = [GameplayEnums.EGameMode.MODE_HEDGEHOG]
	_category_modes_folded["nhim"] = [GameplayEnums.EGameMode.MODE_HEDGEHOG]
	_category_modes_folded["nhim xu long"] = [GameplayEnums.EGameMode.MODE_HEDGEHOG]
	_category_modes_folded["bom hen gio"] = [GameplayEnums.EGameMode.MODE_TIME_BOMB]
	_category_modes_folded["quai vat"] = [GameplayEnums.EGameMode.MODE_MONSTER]
	_category_modes_folded["san quai"] = [GameplayEnums.EGameMode.MODE_MONSTER]
	_category_modes_folded["san quai vat"] = [GameplayEnums.EGameMode.MODE_MONSTER]
	_category_modes_folded["boss"] = [GameplayEnums.EGameMode.MODE_MONSTER]
	_category_modes_folded["quai vat mua 2"] = [GameplayEnums.EGameMode.MODE_MONSTER_SEASON2]
	_category_modes_folded["quai vat 2"] = [GameplayEnums.EGameMode.MODE_MONSTER_SEASON2]
	_category_modes_folded["dau may"] = [GameplayEnums.EGameMode.MODE_AI_BATTLE]
	_category_modes_folded["dau may ai"] = [GameplayEnums.EGameMode.MODE_AI_BATTLE]
	_category_modes_folded["dau hang"] = [GameplayEnums.EGameMode.MODE_LADDER]
	_category_modes_folded["ladder"] = [GameplayEnums.EGameMode.MODE_LADDER]
	_category_modes_folded["rpg"] = [GameplayEnums.EGameMode.MODE_RPG]
	_category_modes_folded["dot kich"] = [GameplayEnums.EGameMode.MODE_RPG]
	_category_modes_folded["dot kich rpg"] = [GameplayEnums.EGameMode.MODE_RPG]
	_category_modes_folded["sieu anh hung"] = [GameplayEnums.EGameMode.MODE_CA_HERO]
	_category_modes_folded["ca hero"] = [GameplayEnums.EGameMode.MODE_CA_HERO]
	_category_modes_folded["ta la trum"] = [GameplayEnums.EGameMode.MODE_IAM_BOSS]
	_category_modes_folded["trum"] = [GameplayEnums.EGameMode.MODE_IAM_BOSS]
	_category_modes_folded["loan chien"] = [GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT]
	_category_modes_folded["superfighter"] = [GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT]
	_category_modes_folded["an so"] = [GameplayEnums.EGameMode.MODE_HIDDEN_CATCH, GameplayEnums.EGameMode.MODE_HIDDEN_CATCH_SINGLE]
	_category_modes_folded["tim diem khac"] = [GameplayEnums.EGameMode.MODE_HIDDEN_CATCH, GameplayEnums.EGameMode.MODE_HIDDEN_CATCH_SINGLE]
	_category_modes_folded["olympic"] = [GameplayEnums.EGameMode.MODE_OLYMPIC]
	_category_modes_folded["zombie"] = [GameplayEnums.EGameMode.MODE_ZOMBIE]
	_category_modes_folded["dai dich zombie"] = [GameplayEnums.EGameMode.MODE_ZOMBIE]
	_category_modes_folded["zzolman"] = [GameplayEnums.EGameMode.MODE_ZOMBIE]
	_category_modes_folded["bong tuyet"] = [GameplayEnums.EGameMode.MODE_SNOWBALL_FIGHT]
	_category_modes_folded["nem bong tuyet"] = [GameplayEnums.EGameMode.MODE_SNOWBALL_FIGHT]
	_category_modes_folded["cuop co"] = [GameplayEnums.EGameMode.MODE_GOLD_FLAG]
	_category_modes_folded["cuop co vang"] = [GameplayEnums.EGameMode.MODE_GOLD_FLAG]
	_category_modes_folded["ban do thuong"] = [GameplayEnums.EGameMode.MODE_BONUS]
	_category_modes_folded["tap luyen"] = [GameplayEnums.EGameMode.MODE_PRACTICE]
	_category_modes_folded["huong dan"] = [GameplayEnums.EGameMode.MODE_PRACTICE]
	_category_modes_folded["quang truong"] = [GameplayEnums.EGameMode.MODE_SQUARE]


static func _ingest_mode_rule_tables(root_d: Dictionary) -> void:
	if root_d.has("shared_mode_groups") and root_d["shared_mode_groups"] is Dictionary:
		for gk in (root_d["shared_mode_groups"] as Dictionary).keys():
			var ids: Array[int] = _parse_mode_id_list((root_d["shared_mode_groups"] as Dictionary)[gk])
			if not ids.is_empty():
				_shared_mode_groups_folded[_fold_vi_ascii(str(gk))] = ids
	if root_d.has("category_modes") and root_d["category_modes"] is Dictionary:
		for ck in (root_d["category_modes"] as Dictionary).keys():
			var ids: Array[int] = _parse_mode_id_list((root_d["category_modes"] as Dictionary)[ck])
			if not ids.is_empty():
				var exact_k: String = str(ck).strip_edges().to_lower()
				if not exact_k.is_empty():
					_category_modes_exact[exact_k] = ids
				var folded_k: String = _fold_vi_ascii(str(ck))
				if not folded_k.is_empty():
					_category_modes_folded[folded_k] = ids
	if root_d.has("theme_modes") and root_d["theme_modes"] is Dictionary:
		for tk in (root_d["theme_modes"] as Dictionary).keys():
			var ids: Array[int] = _parse_mode_id_list((root_d["theme_modes"] as Dictionary)[tk])
			if not ids.is_empty():
				_theme_modes_folded[_fold_vi_ascii(str(tk))] = ids


static func _ingest_maps_vi_data(parsed_m: Variant) -> void:
	_maps_meta_by_name.clear()
	_maps_meta_lower.clear()
	_maps_catalog_order.clear()
	if parsed_m is Array:
		for entry in (parsed_m as Array):
			if entry is Dictionary:
				_register_map_vi_entry(entry as Dictionary)
	elif parsed_m is Dictionary:
		var root_d: Dictionary = parsed_m as Dictionary
		_ingest_mode_rule_tables(root_d)
		if root_d.has("maps") and root_d["maps"] is Array:
			for entry in (root_d["maps"] as Array):
				if entry is Dictionary:
					_register_map_vi_entry(entry as Dictionary)
		elif root_d.has("maps") and root_d["maps"] is Dictionary:
			for mk in (root_d["maps"] as Dictionary).keys():
				var mv: Variant = (root_d["maps"] as Dictionary)[mk]
				if mv is Dictionary:
					var d_copy: Dictionary = (mv as Dictionary).duplicate(true)
					if not d_copy.has("map"):
						d_copy["map"] = str(mk)
					_register_map_vi_entry(d_copy)
		else:
			for mk in root_d.keys():
				if str(mk) in ["schema_note", "mode_ids", "shared_mode_groups", "category_modes", "theme_modes"]:
					continue
				var mv: Variant = root_d[mk]
				if mv is Dictionary:
					var d_copy: Dictionary = (mv as Dictionary).duplicate(true)
					if not d_copy.has("map"):
						d_copy["map"] = str(mk)
					_register_map_vi_entry(d_copy)


static func _register_map_vi_entry(d: Dictionary) -> void:
	var mname: String = str(d.get("map", d.get("map_name", d.get("id", d.get("code", ""))))).strip_edges()
	if mname.is_empty():
		return
	var norm: Dictionary = d.duplicate(true)
	norm["map"] = mname
	if not _maps_meta_by_name.has(mname):
		_maps_catalog_order.append(mname)
	_maps_meta_by_name[mname] = norm
	_maps_meta_lower[mname.to_lower()] = norm


static func get_all_catalog_maps() -> Array[String]:
	ensure_locale_loaded()
	return _maps_catalog_order.duplicate()


static func get_map_meta(map_name: String) -> Dictionary:
	ensure_locale_loaded()
	if _maps_meta_by_name.has(map_name):
		return _maps_meta_by_name[map_name] as Dictionary
	var low: String = map_name.to_lower()
	if _maps_meta_lower.has(low):
		return _maps_meta_lower[low] as Dictionary
	return {}


static func _get_locale_char_dict(char_id: int) -> Dictionary:
	ensure_locale_loaded()
	var chars: Dictionary = _vn_locale.get("characters", {}) as Dictionary
	var key_full: String = CharacterCatalog.get_bomber_attr_key(char_id)
	if chars.has(key_full) and chars[key_full] is Dictionary:
		return chars[key_full] as Dictionary
	var key_short: String = CharacterCatalog.get_char_code(char_id)
	if chars.has(key_short) and chars[key_short] is Dictionary:
		return chars[key_short] as Dictionary
	return {}


static func _normalize_prepare_slot_entry(raw: Dictionary, fallback_slot: int) -> Dictionary:
	var slot_idx: int = int(raw.get("slot", raw.get("index", fallback_slot)))
	var raw_code: String = str(raw.get("char", raw.get("code", raw.get("character", raw.get("id_code", ""))))).strip_edges()
	var clean_code: String = raw_code.trim_prefix("Character/")
	var cid: int = -1
	if raw.has("char_id"):
		cid = int(raw["char_id"])
	elif clean_code.to_lower() == "random" or bool(raw.get("is_random", false)):
		cid = -1
	elif not clean_code.is_empty():
		cid = CharacterCatalog.get_char_id_for_code(clean_code)
	if clean_code.is_empty():
		clean_code = "Random" if cid < 0 else CharacterCatalog.get_char_code(cid)
	var btn_spr: String = str(raw.get("button_sprite", raw.get("select_sprite", raw.get("sprite", "")))).strip_edges()
	var banner_spr: String = str(raw.get("banner_sprite", raw.get("char_info_sprite", raw.get("info_sprite", "")))).strip_edges()
	var name_vn: String = str(raw.get("name_vn", raw.get("name_vi", ""))).strip_edges()
	if cid >= 0:
		var cdict: Dictionary = _get_locale_char_dict(cid)
		if btn_spr.is_empty():
			btn_spr = str(cdict.get("button_sprite", cdict.get("select_sprite", ""))).strip_edges()
		if banner_spr.is_empty():
			banner_spr = str(cdict.get("banner_sprite", "")).strip_edges()
		if name_vn.is_empty():
			name_vn = str(cdict.get("name_vn", CharacterCatalog.get_char_name_vn(cid))).strip_edges()
	return {
		"slot": slot_idx,
		"char_id": cid,
		"code": clean_code,
		"name_vn": name_vn,
		"button_sprite": btn_spr,
		"banner_sprite": banner_spr,
	}


static func get_prepare_char_slots() -> Array[Dictionary]:
	ensure_locale_loaded()
	var raw_slots: Variant = _vn_locale.get("prepare_char_slots", null)
	var out: Array[Dictionary] = []
	if raw_slots is Array:
		var arr: Array = raw_slots as Array
		for idx: int in range(arr.size()):
			var entry: Variant = arr[idx]
			if entry is Dictionary:
				out.append(_normalize_prepare_slot_entry(entry as Dictionary, idx))
	elif raw_slots is Dictionary:
		var d: Dictionary = raw_slots as Dictionary
		var keys: Array = d.keys()
		keys.sort_custom(func(a: Variant, b: Variant) -> bool:
			var sa: String = str(a)
			var sb: String = str(b)
			if sa.is_valid_int() and sb.is_valid_int():
				return int(sa) < int(sb)
			return sa < sb
		)
		for idx: int in range(keys.size()):
			var k: Variant = keys[idx]
			var v: Variant = d[k]
			if v is Dictionary:
				var fb_slot: int = int(str(k)) if str(k).is_valid_int() else idx
				out.append(_normalize_prepare_slot_entry(v as Dictionary, fb_slot))
	if not out.is_empty():
		out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return int(a.get("slot", 0)) < int(b.get("slot", 0))
		)
		return out
	var defaults_copy: Array[Dictionary] = []
	for def_entry: Dictionary in DEFAULT_PREPARE_CHAR_SLOTS:
		defaults_copy.append(def_entry.duplicate(true))
	return defaults_copy


static func get_prepare_char_button_sprite(char_id: int) -> String:
	for s: Dictionary in get_prepare_char_slots():
		if int(s.get("char_id", -999)) == char_id:
			var bs: String = str(s.get("button_sprite", "")).strip_edges()
			if not bs.is_empty():
				return bs
	return ""


static func get_char_banner_sprite(char_id: int) -> String:
	ensure_locale_loaded()
	if char_id >= 0:
		var cdict: Dictionary = _get_locale_char_dict(char_id)
		var loc_banner: String = str(cdict.get("banner_sprite", "")).strip_edges()
		if not loc_banner.is_empty():
			return loc_banner
	for s: Dictionary in get_prepare_char_slots():
		if int(s.get("char_id", -999)) == char_id:
			var sb: String = str(s.get("banner_sprite", "")).strip_edges()
			if not sb.is_empty():
				return sb
	for def_s: Dictionary in DEFAULT_PREPARE_CHAR_SLOTS:
		if int(def_s.get("char_id", -999)) == char_id:
			return str(def_s.get("banner_sprite", "Etc/ChaInfo_Random"))
	if char_id < 0:
		return "Etc/ChaInfo_Random"
	match char_id:
		12:
			return "Etc/ChaInfo_Char06"
		14:
			return "Etc/ChaInfo_Char05"
		15:
			return "Etc/ChaInfo_Char08"
		16, 17, 18, 19, 99:
			return "Etc/ChaInfo_Random"
	if char_id <= 13:
		return "Etc/ChaInfo_Char%02d" % char_id
	return "Etc/ChaInfo_Random"


static func get_char_vn_name(char_id: int) -> String:
	var cdict: Dictionary = _get_locale_char_dict(char_id)
	if not cdict.is_empty():
		var loc_name: String = str(cdict.get("name_vn", "")).strip_edges()
		if not loc_name.is_empty():
			return loc_name
	if CLASSIC_AI_NPC_VN_NAMES.has(char_id):
		return str(CLASSIC_AI_NPC_VN_NAMES[char_id])
	return CharacterCatalog.get_char_name_vn(char_id)


static func get_char_vn_desc(char_id: int) -> String:
	var cdict: Dictionary = _get_locale_char_dict(char_id)
	if not cdict.is_empty():
		var loc_desc: String = str(cdict.get("desc_vn", ""))
		if not loc_desc.is_empty():
			return loc_desc
	return CharacterCatalog.get_char_desc_vn(char_id)


static func get_char_select_sprite(char_id: int) -> String:
	var cdict: Dictionary = _get_locale_char_dict(char_id)
	if not cdict.is_empty():
		var loc_sel: String = str(cdict.get("button_sprite", cdict.get("select_sprite", ""))).strip_edges()
		if not loc_sel.is_empty():
			return loc_sel
	var slot_btn: String = get_prepare_char_button_sprite(char_id)
	if not slot_btn.is_empty():
		return slot_btn
	return CharacterCatalog.get_char_select_sprite(char_id)


static func get_map_theme_key(map_name: String) -> String:
	ensure_locale_loaded()
	var meta: Dictionary = get_map_meta(map_name)
	if not meta.is_empty():
		var t: String = str(meta.get("theme", meta.get("theme_key", meta.get("category", "")))).strip_edges()
		if not t.is_empty():
			return t
	var maps_dict: Dictionary = _vn_locale.get("maps", {}) as Dictionary
	if maps_dict.has(map_name) and maps_dict[map_name] is Dictionary:
		var mt: String = str((maps_dict[map_name] as Dictionary).get("theme", (maps_dict[map_name] as Dictionary).get("theme_key", ""))).strip_edges()
		if not mt.is_empty():
			return mt
	var letters: String = ""
	for i in range(map_name.length()):
		var ch: String = map_name.substr(i, 1)
		if (ch >= "A" and ch <= "Z") or (ch >= "a" and ch <= "z"):
			letters += ch
		else:
			break
	return letters


static func get_map_vn_info(map_name: String) -> Dictionary:
	ensure_locale_loaded()
	var meta: Dictionary = get_map_meta(map_name)
	var maps_dict: Dictionary = _vn_locale.get("maps", {}) as Dictionary
	var md: Dictionary = {}
	if maps_dict.has(map_name) and maps_dict[map_name] is Dictionary:
		md = maps_dict[map_name] as Dictionary
	var themes_dict: Dictionary = _vn_locale.get("map_themes", {}) as Dictionary
	var theme_key: String = get_map_theme_key(map_name)

	var category_vi: String = str(meta.get("category_vi", md.get("category_vi", ""))).strip_edges()
	var sub_cat_raw: String = str(meta.get("sub_category_vi", md.get("sub_category_vi", ""))).strip_edges()
	var theme_vn: String = str(meta.get("theme_vn", meta.get("theme_vi", ""))).strip_edges()
	if theme_vn.is_empty() and not sub_cat_raw.is_empty():
		theme_vn = sub_cat_raw

	var desc_vn: String = str(meta.get("desc_vn", meta.get("desc_vi", meta.get("desc", meta.get("description", ""))))).strip_edges()
	if desc_vn.is_empty():
		desc_vn = "Bản đồ thi đấu Boom Online."
	if themes_dict.has(theme_key) and themes_dict[theme_key] is Dictionary:
		var td: Dictionary = themes_dict[theme_key] as Dictionary
		if theme_vn.is_empty():
			theme_vn = str(td.get("name_vn", td.get("name_vi", theme_key))).strip_edges()
		if desc_vn == "Bản đồ thi đấu Boom Online.":
			desc_vn = str(td.get("desc_vn", td.get("desc_vi", desc_vn)))
	if theme_vn.is_empty():
		theme_vn = theme_key if not theme_key.is_empty() else "Cổ điển"

	var sub_category_vi: String = sub_cat_raw if not sub_cat_raw.is_empty() else theme_vn

	var display_name: String = str(meta.get("name_vn", meta.get("name_vi", meta.get("title", meta.get("name", ""))))).strip_edges()
	if display_name.is_empty() and not md.is_empty():
		display_name = str(md.get("name_vn", md.get("name_vi", map_name))).strip_edges()
		var mdesc: String = str(md.get("desc_vn", md.get("desc_vi", ""))).strip_edges()
		if not mdesc.is_empty() and desc_vn == "Bản đồ thi đấu Boom Online.":
			desc_vn = mdesc
	if display_name.is_empty():
		display_name = map_name

	var max_players: int = int(meta.get("spawns", meta.get("max_players", md.get("spawns", md.get("max_players", 8)))))
	if max_players <= 0:
		max_players = 8
	var w1_teams: int = int(meta.get("w1_teams", md.get("w1_teams", 8)))
	var w2_teamsize: int = int(meta.get("w2_teamsize", md.get("w2_teamsize", 1)))

	return {
		"map": map_name,
		"name_vn": display_name,
		"theme_key": theme_key,
		"theme_vn": theme_vn,
		"category_vi": category_vi,
		"sub_category_vi": sub_category_vi,
		"desc_vn": desc_vn,
		"max_players": max_players,
		"w1_teams": w1_teams,
		"w2_teamsize": w2_teamsize,
		"preview": str(meta.get("preview", meta.get("thumbnail", md.get("preview", "")))),
	}


static func _fold_vi_ascii(raw: String) -> String:
	var s: String = raw.strip_edges().to_lower()
	if s.is_empty():
		return ""
	var out: String = ""
	for i: int in range(s.length()):
		var ch: String = s.substr(i, 1)
		match ch:
			"à", "á", "ạ", "ả", "ã", "â", "ầ", "ấ", "ậ", "ẩ", "ẫ", "ă", "ằ", "ắ", "ặ", "ẳ", "ẵ":
				out += "a"
			"è", "é", "ẹ", "ẻ", "ẽ", "ê", "ề", "ế", "ệ", "ể", "ễ":
				out += "e"
			"ì", "í", "ị", "ỉ", "ĩ":
				out += "i"
			"ò", "ó", "ọ", "ỏ", "õ", "ô", "ồ", "ố", "ộ", "ổ", "ỗ", "ơ", "ờ", "ớ", "ợ", "ở", "ỡ":
				out += "o"
			"ù", "ú", "ụ", "ủ", "ũ", "ư", "ừ", "ứ", "ự", "ử", "ữ":
				out += "u"
			"ỳ", "ý", "ỵ", "ỷ", "ỹ":
				out += "y"
			"đ":
				out += "d"
			_:
				out += ch
	return out


static func _mode_enum_name_to_id(token_folded: String) -> int:
	match token_folded:
		"mode_normal": return GameplayEnums.EGameMode.MODE_NORMAL
		"mode_survival": return GameplayEnums.EGameMode.MODE_SURVIVAL
		"mode_captain": return GameplayEnums.EGameMode.MODE_CAPTAIN
		"mode_hedgehog": return GameplayEnums.EGameMode.MODE_HEDGEHOG
		"mode_time_bomb", "mode_timebomb": return GameplayEnums.EGameMode.MODE_TIME_BOMB
		"mode_monster": return GameplayEnums.EGameMode.MODE_MONSTER
		"mode_monster_season2": return GameplayEnums.EGameMode.MODE_MONSTER_SEASON2
		"mode_ai_battle", "mode_aibattle": return GameplayEnums.EGameMode.MODE_AI_BATTLE
		"mode_ladder": return GameplayEnums.EGameMode.MODE_LADDER
		"mode_rpg": return GameplayEnums.EGameMode.MODE_RPG
		"mode_ca_hero", "mode_cahero": return GameplayEnums.EGameMode.MODE_CA_HERO
		"mode_iam_boss", "mode_iamboss": return GameplayEnums.EGameMode.MODE_IAM_BOSS
		"mode_confused_fight", "mode_superfighter": return GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT
		"mode_hidden_catch": return GameplayEnums.EGameMode.MODE_HIDDEN_CATCH
		"mode_hidden_catch_single": return GameplayEnums.EGameMode.MODE_HIDDEN_CATCH_SINGLE
		"mode_olympic": return GameplayEnums.EGameMode.MODE_OLYMPIC
		"mode_zombie": return GameplayEnums.EGameMode.MODE_ZOMBIE
		"mode_snowball_fight", "mode_snowball": return GameplayEnums.EGameMode.MODE_SNOWBALL_FIGHT
		"mode_gold_flag", "mode_goldflag": return GameplayEnums.EGameMode.MODE_GOLD_FLAG
		"mode_bonus": return GameplayEnums.EGameMode.MODE_BONUS
		"mode_practice": return GameplayEnums.EGameMode.MODE_PRACTICE
		"mode_square": return GameplayEnums.EGameMode.MODE_SQUARE
		_: return -1


static func _cpp_game_type_to_mode_ids(cpp_gt: int) -> Array[int]:
	match cpp_gt:
		0: return [GameplayEnums.EGameMode.MODE_NORMAL]
		10: return [GameplayEnums.EGameMode.MODE_SURVIVAL]
		11: return [GameplayEnums.EGameMode.MODE_HEDGEHOG]
		12: return [GameplayEnums.EGameMode.MODE_CAPTAIN]
		13: return [GameplayEnums.EGameMode.MODE_TIME_BOMB]
		14: return [GameplayEnums.EGameMode.MODE_MONSTER]
		15: return [GameplayEnums.EGameMode.MODE_PRACTICE]
		16: return [GameplayEnums.EGameMode.MODE_AI_BATTLE]
		17: return [GameplayEnums.EGameMode.MODE_RPG]
		18, 21, 25: return [GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT]
		19: return [GameplayEnums.EGameMode.MODE_MONSTER_SEASON2]
		20: return [GameplayEnums.EGameMode.MODE_SNOWBALL_FIGHT]
		27: return [GameplayEnums.EGameMode.MODE_IAM_BOSS]
		28, 29: return [GameplayEnums.EGameMode.MODE_HIDDEN_CATCH, GameplayEnums.EGameMode.MODE_HIDDEN_CATCH_SINGLE]
		32: return [GameplayEnums.EGameMode.MODE_CA_HERO]
		_: return []


static func _parse_mode_id_list(val: Variant) -> Array[int]:
	var out: Array[int] = []
	var items: Array = []
	if val is Array:
		items = val as Array
	elif val != null:
		items = [val]
	for it: Variant in items:
		if it is int or it is float:
			var mid: int = int(it)
			if not out.has(mid):
				out.append(mid)
		else:
			var f: String = _fold_vi_ascii(str(it))
			if f.is_empty():
				continue
			if f.is_valid_int():
				var mid2: int = int(f)
				if not out.has(mid2):
					out.append(mid2)
			elif _shared_mode_groups_folded.has(f):
				for gid: Variant in (_shared_mode_groups_folded[f] as Array):
					var gi: int = int(gid)
					if not out.has(gi):
						out.append(gi)
			else:
				var eid: int = _mode_enum_name_to_id(f)
				if eid >= 0 and not out.has(eid):
					out.append(eid)
	return out


static func _mode_tokens_for_id(mode_id: int) -> Array[String]:
	match mode_id:
		GameplayEnums.EGameMode.MODE_NORMAL:
			return ["normal", "classic", "pvp", "thuong", "co dien", "dau thuong", "dau doi"]
		GameplayEnums.EGameMode.MODE_SURVIVAL:
			return ["survival", "war", "sinh ton", "dai chien"]
		GameplayEnums.EGameMode.MODE_CAPTAIN:
			return ["captain", "doi truong", "bao ve doi truong"]
		GameplayEnums.EGameMode.MODE_HEDGEHOG:
			return ["hedgehog", "nhim", "hoa nhim", "nhim xu long"]
		GameplayEnums.EGameMode.MODE_TIME_BOMB:
			return ["timebomb", "time_bomb", "bom hen gio"]
		GameplayEnums.EGameMode.MODE_MONSTER:
			return ["monster", "mon", "stageclear", "stage_clear", "boss", "san quai", "quai vat"]
		GameplayEnums.EGameMode.MODE_MONSTER_SEASON2:
			return ["monster2", "monster_season2", "mons2", "season2", "quai vat mua 2", "quai vat 2"]
		GameplayEnums.EGameMode.MODE_AI_BATTLE:
			return ["aibattle", "ai_battle", "battle", "dau may", "dau may ai"]
		GameplayEnums.EGameMode.MODE_LADDER:
			return ["ladder", "dau hang", "rank"]
		GameplayEnums.EGameMode.MODE_RPG:
			return ["rpg", "dungeon", "raid", "dot kich"]
		GameplayEnums.EGameMode.MODE_CA_HERO:
			return ["cahero", "ca_hero", "darkhero", "hero", "sieu anh hung"]
		GameplayEnums.EGameMode.MODE_IAM_BOSS:
			return ["iamboss", "iam_boss", "giant", "trum", "ta la trum"]
		GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT:
			return ["confused", "confused_fight", "superfighter", "sf", "loan chien"]
		GameplayEnums.EGameMode.MODE_HIDDEN_CATCH, GameplayEnums.EGameMode.MODE_HIDDEN_CATCH_SINGLE:
			return ["hiddencatch", "hidden_catch", "hc", "an so", "tim diem khac"]
		GameplayEnums.EGameMode.MODE_OLYMPIC:
			return ["olympic", "bnb_olympic"]
		GameplayEnums.EGameMode.MODE_ZOMBIE:
			return ["zombie", "zzolman", "dai dich"]
		GameplayEnums.EGameMode.MODE_SNOWBALL_FIGHT:
			return ["snowball", "snowball_fight", "snow", "bong tuyet", "nem bong tuyet"]
		GameplayEnums.EGameMode.MODE_GOLD_FLAG:
			return ["goldflag", "gold_flag", "flag", "cuop co"]
		GameplayEnums.EGameMode.MODE_BONUS:
			return ["bonus", "ban do thuong"]
		GameplayEnums.EGameMode.MODE_PRACTICE:
			return ["practice", "pratice", "tutorial", "tap luyen", "huong dan"]
		GameplayEnums.EGameMode.MODE_SQUARE:
			return ["square", "quang truong"]
		_:
			return ["normal"]


static func _meta_explicitly_matches_mode(meta: Dictionary, mode_id: int) -> int:
	# Returns: 1 = explicitly allowed, 0 = explicitly disallowed, -1 = no explicit mode field
	if meta.is_empty():
		return -1

	# 1. Explicit per-map mode_ids / modes / game_modes (supports EGameMode int IDs, enum names, shared group names, Vietnamese/English tokens)
	var raw_modes: Array = []
	for key: String in ["mode_ids", "modes", "game_modes", "mode", "game_mode", "mode_id"]:
		if meta.has(key):
			var v: Variant = meta[key]
			if v is Array:
				for it in (v as Array):
					raw_modes.append(it)
			elif v != null and str(v).strip_edges() != "":
				raw_modes.append(v)

	# 2. Explicit per-map C++ GameType IDs (cpp_game_types / game_type_ids / cpp_modes)
	var raw_cpp_types: Array = []
	for ckey: String in ["cpp_game_types", "game_type_ids", "cpp_modes", "cpp_game_type"]:
		if meta.has(ckey):
			var cv: Variant = meta[ckey]
			if cv is Array:
				for itc in (cv as Array):
					raw_cpp_types.append(itc)
			elif cv != null and str(cv).strip_edges() != "":
				raw_cpp_types.append(cv)

	if not raw_modes.is_empty() or not raw_cpp_types.is_empty():
		var tokens: Array[String] = _mode_tokens_for_id(mode_id)
		for entry in raw_modes:
			if entry is int or entry is float:
				if int(entry) == mode_id:
					return 1
			else:
				var s: String = _fold_vi_ascii(str(entry))
				if s == "all" or s == "*":
					return 1
				if s.is_valid_int() and int(s) == mode_id:
					return 1
				if _shared_mode_groups_folded.has(s) and (_shared_mode_groups_folded[s] as Array).has(mode_id):
					return 1
				var enum_id: int = _mode_enum_name_to_id(s)
				if enum_id >= 0:
					if enum_id == mode_id:
						return 1
					continue
				for tk: String in tokens:
					if s == tk or s.contains(tk):
						return 1
		for centry in raw_cpp_types:
			if centry is int or centry is float or str(centry).strip_edges().is_valid_int():
				var mapped: Array[int] = _cpp_game_type_to_mode_ids(int(centry))
				if mapped.has(mode_id):
					return 1
		return 0

	# 3. Theme-level or Category-level rules from maps_vi.json / data/maps_mode_ids.json
	var theme_f: String = _fold_vi_ascii(str(meta.get("theme", meta.get("theme_key", ""))))
	if not theme_f.is_empty() and _theme_modes_folded.has(theme_f):
		return 1 if (_theme_modes_folded[theme_f] as Array).has(mode_id) else 0

	var cat_raw: String = str(meta.get("category_vi", meta.get("category", ""))).strip_edges().to_lower()
	if not cat_raw.is_empty():
		if _category_modes_exact.has(cat_raw):
			return 1 if (_category_modes_exact[cat_raw] as Array).has(mode_id) else 0
		var cat_f: String = _fold_vi_ascii(cat_raw)
		if _category_modes_folded.has(cat_f):
			return 1 if (_category_modes_folded[cat_f] as Array).has(mode_id) else 0
		var best_rk: String = ""
		for rule_k: Variant in _category_modes_folded.keys():
			var rk: String = str(rule_k)
			if not rk.is_empty() and cat_f.contains(rk) and rk.length() > best_rk.length():
				best_rk = rk
		if not best_rk.is_empty():
			return 1 if (_category_modes_folded[best_rk] as Array).has(mode_id) else 0

	var sub_cat_raw: String = str(meta.get("sub_category_vi", "")).strip_edges().to_lower()
	if not sub_cat_raw.is_empty():
		if _category_modes_exact.has(sub_cat_raw):
			return 1 if (_category_modes_exact[sub_cat_raw] as Array).has(mode_id) else 0
		var sub_cat_f: String = _fold_vi_ascii(sub_cat_raw)
		if _category_modes_folded.has(sub_cat_f):
			return 1 if (_category_modes_folded[sub_cat_f] as Array).has(mode_id) else 0

	return -1


static func filter_maps_for_mode(maps: Array[String], mode_id: int) -> Array[String]:
	ensure_locale_loaded()
	var out: Array[String] = []
	for m: String in maps:
		if is_map_allowed_for_mode(m, mode_id):
			out.append(m)
	return out


static func is_map_allowed_for_mode(map_name: String, mode_id: int) -> bool:
	ensure_locale_loaded()
	if map_name.is_empty():
		return false
	if map_name == "FallbackArena":
		return true
	var meta: Dictionary = get_map_meta(map_name)
	var explicit: int = _meta_explicitly_matches_mode(meta, mode_id)
	if explicit >= 0:
		return explicit == 1

	var low: String = map_name.to_lower()
	var theme_low: String = get_map_theme_key(map_name).to_lower()
	var combo: String = low + " " + theme_low

	match mode_id:
		GameplayEnums.EGameMode.MODE_RPG:
			return (combo.contains("rpg") or combo.contains("dungeon") or combo.contains("raid")) and not combo.contains("bonus")
		GameplayEnums.EGameMode.MODE_MONSTER:
			return (
				(combo.contains("monster") or combo.contains("mon") or combo.contains("boss") or combo.contains("stage") or combo.contains("octopus") or combo.contains("penguin") or combo.contains("seal"))
				and not combo.contains("iamboss")
				and not combo.contains("mons2")
				and not combo.contains("season2")
			)
		GameplayEnums.EGameMode.MODE_MONSTER_SEASON2:
			return (
				(combo.contains("mons2") or combo.contains("season2") or combo.contains("monster2"))
				and not combo.contains("iamboss")
			)
		GameplayEnums.EGameMode.MODE_AI_BATTLE:
			if combo.contains("aibattle") or combo.contains("ai_"):
				return true
			return _is_classic_pvp_combo(combo)
		GameplayEnums.EGameMode.MODE_ZOMBIE:
			return combo.contains("zombie") or combo.contains("zzolman")
		GameplayEnums.EGameMode.MODE_SNOWBALL_FIGHT:
			return combo.contains("snow") or combo.contains("ice") or combo.contains("xmas") or combo.contains("winter")
		GameplayEnums.EGameMode.MODE_GOLD_FLAG:
			return combo.contains("goldflag") or combo.contains("flag") or _is_classic_pvp_combo(combo)
		GameplayEnums.EGameMode.MODE_IAM_BOSS:
			return combo.contains("iamboss") or combo.contains("giant") or combo.contains("boss")
		GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT:
			return combo.contains("confused") or combo.contains("superf") or combo.contains("fight") or _is_classic_pvp_combo(combo)
		GameplayEnums.EGameMode.MODE_HIDDEN_CATCH, GameplayEnums.EGameMode.MODE_HIDDEN_CATCH_SINGLE:
			return combo.contains("hiddencatch") or combo.contains("hc_") or theme_low == "hc"
		GameplayEnums.EGameMode.MODE_PRACTICE:
			return combo.contains("practice") or combo.contains("pratice") or combo.contains("tutorial") or _is_classic_pvp_combo(combo)
		GameplayEnums.EGameMode.MODE_BONUS:
			return combo.contains("bonus")
		GameplayEnums.EGameMode.MODE_SQUARE:
			return combo.contains("square")
		GameplayEnums.EGameMode.MODE_CA_HERO:
			return combo.contains("cahero") or combo.contains("darkhero") or combo.contains("hero")
		GameplayEnums.EGameMode.MODE_OLYMPIC:
			return combo.contains("olympic")
		GameplayEnums.EGameMode.MODE_SURVIVAL, GameplayEnums.EGameMode.MODE_CAPTAIN, GameplayEnums.EGameMode.MODE_HEDGEHOG, GameplayEnums.EGameMode.MODE_TIME_BOMB, GameplayEnums.EGameMode.MODE_LADDER, GameplayEnums.EGameMode.MODE_NORMAL:
			return _is_classic_pvp_combo(combo)
		_:
			return true


static func _is_classic_pvp_combo(combo: String) -> bool:
	for excl: String in ["rpg", "monster", "mons2", "season2", "hiddencatch", "square", "bonus", "tutorial", "iamboss", "snowball", "zombie", "olympic", "cahero", "darkhero"]:
		if combo.contains(excl):
			return false
	return true


static func get_merged_map_catalog(disk_maps: Array[String] = []) -> Array[String]:
	ensure_locale_loaded()
	var merged: Array[String] = []
	var seen_lower: Dictionary = {}
	for dm: String in disk_maps:
		if dm.is_empty():
			continue
		var dlow: String = dm.to_lower()
		if not seen_lower.has(dlow):
			seen_lower[dlow] = true
			merged.append(dm)
	for cm: String in _maps_catalog_order:
		var clow: String = cm.to_lower()
		if not seen_lower.has(clow):
			seen_lower[clow] = true
			merged.append(cm)
	return merged


static func get_maps_for_mode(mode_id: int, disk_maps: Array[String] = [], only_available: bool = true) -> Array[String]:
	ensure_locale_loaded()
	var merged: Array[String] = get_merged_map_catalog(disk_maps)
	var disk_set_lower: Dictionary = {}
	for dm: String in disk_maps:
		if not dm.is_empty():
			disk_set_lower[dm.to_lower()] = true

	var matched_disk: Array[String] = []
	var matched_catalog: Array[String] = []
	for m: String in merged:
		if is_map_allowed_for_mode(m, mode_id):
			if disk_set_lower.is_empty() or disk_set_lower.has(m.to_lower()):
				matched_disk.append(m)
			else:
				matched_catalog.append(m)

	if only_available:
		if not matched_disk.is_empty():
			return matched_disk
		if not matched_catalog.is_empty():
			return matched_catalog
		return disk_maps.duplicate() if not disk_maps.is_empty() else merged

	# ListAll: mode-matched playable first, then mode-matched catalog, then remaining maps
	var out: Array[String] = []
	var added_lower: Dictionary = {}
	for m: String in matched_disk:
		var ml: String = m.to_lower()
		if not added_lower.has(ml):
			added_lower[ml] = true
			out.append(m)
	for m: String in matched_catalog:
		var ml: String = m.to_lower()
		if not added_lower.has(ml):
			added_lower[ml] = true
			out.append(m)
	for m: String in merged:
		var ml: String = m.to_lower()
		if not added_lower.has(ml):
			added_lower[ml] = true
			out.append(m)
	return out


static func get_default_map_for_mode(mode_id: int, disk_maps: Array[String] = []) -> String:
	var mode_maps: Array[String] = get_maps_for_mode(mode_id, disk_maps, true)
	if mode_id == GameplayEnums.EGameMode.MODE_MONSTER and (mode_maps.has("Monster01") or disk_maps.has("Monster01")):
		return "Monster01"
	if not mode_maps.is_empty():
		return mode_maps[0]
	if not disk_maps.is_empty():
		return disk_maps[0]
	return "Patrit01"


static func get_themes_for_maps(maps: Array[String]) -> Array[Dictionary]:
	ensure_locale_loaded()
	var out: Array[Dictionary] = []
	var by_key: Dictionary = {}
	var order: Array[String] = []
	for m: String in maps:
		var info: Dictionary = get_map_vn_info(m)
		var tk: String = str(info.get("theme_key", "")).strip_edges()
		if tk.is_empty():
			continue
		var tlow: String = tk.to_lower()
		if not by_key.has(tlow):
			var tvn: String = str(info.get("sub_category_vi", info.get("theme_vn", tk))).strip_edges()
			if tvn.is_empty():
				tvn = str(info.get("theme_vn", tk))
			var cat_vi: String = str(info.get("category_vi", "")).strip_edges()
			var lbl: String = tvn if tvn.to_lower() == tlow else "%s (%s)" % [tvn, tk]
			by_key[tlow] = {
				"theme_key": tk,
				"theme_vn": tvn,
				"category_vi": cat_vi,
				"sub_category_vi": tvn,
				"count": 1,
				"key": tk,
				"label": lbl,
			}
			order.append(tlow)
		else:
			var entry: Dictionary = by_key[tlow] as Dictionary
			entry["count"] = int(entry.get("count", 0)) + 1
	for k: String in order:
		out.append(by_key[k] as Dictionary)
	return out


static func get_mode_vn_name(mode_id: int) -> String:
	match mode_id:
		GameplayEnums.EGameMode.MODE_NORMAL: return "Thường (Cổ điển)"
		GameplayEnums.EGameMode.MODE_SURVIVAL: return "Sinh tồn"
		GameplayEnums.EGameMode.MODE_CAPTAIN: return "Bảo vệ Đội trưởng"
		GameplayEnums.EGameMode.MODE_HEDGEHOG: return "Nhím xù lông"
		GameplayEnums.EGameMode.MODE_TIME_BOMB: return "Bom Hẹn Giờ"
		GameplayEnums.EGameMode.MODE_MONSTER: return "Săn Quái vật (Boss)"
		GameplayEnums.EGameMode.MODE_MONSTER_SEASON2: return "Quái vật Mùa 2"
		GameplayEnums.EGameMode.MODE_AI_BATTLE: return "Đấu Máy AI"
		GameplayEnums.EGameMode.MODE_LADDER: return "Đấu Hạng (Ladder)"
		GameplayEnums.EGameMode.MODE_RPG: return "Đột kích RPG"
		GameplayEnums.EGameMode.MODE_CA_HERO: return "Siêu Anh Hùng"
		GameplayEnums.EGameMode.MODE_IAM_BOSS: return "Ta là Trùm (Boss)"
		GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT: return "Loạn chiến"
		GameplayEnums.EGameMode.MODE_HIDDEN_CATCH: return "Tìm điểm khác (4P)"
		GameplayEnums.EGameMode.MODE_HIDDEN_CATCH_SINGLE: return "Tìm điểm khác (1P)"
		GameplayEnums.EGameMode.MODE_OLYMPIC: return "BnB Olympic"
		GameplayEnums.EGameMode.MODE_ZOMBIE: return "Đại dịch Zombie"
		GameplayEnums.EGameMode.MODE_SNOWBALL_FIGHT: return "Ném bóng tuyết"
		GameplayEnums.EGameMode.MODE_GOLD_FLAG: return "Cướp Cờ Vàng"
		GameplayEnums.EGameMode.MODE_BONUS: return "Bản đồ Thưởng"
		GameplayEnums.EGameMode.MODE_PRACTICE: return "Tập luyện"
		GameplayEnums.EGameMode.MODE_SQUARE: return "Quảng trường"
		_: return "Chế độ %d" % mode_id


static func try_load_orig_visual(catalog: CatalogDB, obj_or_sprite: String, frame_idx: int = 0) -> Dictionary:
	if catalog == null or obj_or_sprite.is_empty():
		return {}
	var vis: Dictionary = catalog.get_sprite_frame_direct(obj_or_sprite, frame_idx)
	if vis.is_empty() or vis.get("texture", null) == null:
		vis = catalog.get_frame_visual(obj_or_sprite, 0, frame_idx)
	if (vis.is_empty() or vis.get("texture", null) == null) and frame_idx == 0:
		vis = catalog.get_default_visual(obj_or_sprite, "Default")
	if vis.get("texture", null) == null:
		return {}
	return vis


static func try_load_orig_visual_candidates(catalog: CatalogDB, candidates: Array[String], frame_idx: int = 0) -> Dictionary:
	if catalog == null:
		return {}
	for cand: String in candidates:
		if cand.is_empty():
			continue
		var vis: Dictionary = try_load_orig_visual(catalog, cand, frame_idx)
		if not vis.is_empty() and vis.get("texture", null) != null:
			var out: Dictionary = vis.duplicate()
			out["path"] = cand
			return out
	return {}


static func try_load_orig_texture(catalog: CatalogDB, obj_or_sprite: String, frame_idx: int = 0) -> Texture2D:
	var vis: Dictionary = try_load_orig_visual(catalog, obj_or_sprite, frame_idx)
	return vis.get("texture", null) as Texture2D


static func _make_sprite_stylebox(tex: Texture2D) -> StyleBoxTexture:
	var sbt := StyleBoxTexture.new()
	sbt.texture = tex
	sbt.content_margin_left = 0.0
	sbt.content_margin_right = 0.0
	sbt.content_margin_top = 0.0
	sbt.content_margin_bottom = 0.0
	return sbt


static func apply_orig_sprite_button(
	btn: Button,
	catalog: CatalogDB,
	candidates: Array[String],
	fallback_text: String,
	fallback_size: Vector2,
	fallback_variant: String = "blue",
	orig_pos: Vector2 = Vector2.ZERO,
	apply_pos: bool = false
) -> bool:
	var vis0: Dictionary = try_load_orig_visual_candidates(catalog, candidates, StageEnums.EUIButtonState.BTN_NORMAL)
	var tex0: Texture2D = vis0.get("texture", null) as Texture2D
	if tex0 != null:
		var matched_path: String = str(vis0.get("path", ""))
		var off0: Vector2 = vis0.get("offset", Vector2.ZERO) as Vector2
		var tex1: Texture2D = try_load_orig_texture(catalog, matched_path, StageEnums.EUIButtonState.BTN_HOVER)
		var tex2: Texture2D = try_load_orig_texture(catalog, matched_path, StageEnums.EUIButtonState.BTN_PRESSED)
		var tex3: Texture2D = try_load_orig_texture(catalog, matched_path, StageEnums.EUIButtonState.BTN_DISABLED)
		if tex1 == null:
			tex1 = tex0
		if tex2 == null:
			tex2 = tex1
		if tex3 == null:
			tex3 = tex2
		btn.text = ""
		btn.flat = false
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.add_theme_stylebox_override("normal", _make_sprite_stylebox(tex0))
		btn.add_theme_stylebox_override("hover", _make_sprite_stylebox(tex1))
		btn.add_theme_stylebox_override("pressed", _make_sprite_stylebox(tex2))
		btn.add_theme_stylebox_override("hover_pressed", _make_sprite_stylebox(tex2))
		btn.add_theme_stylebox_override("disabled", _make_sprite_stylebox(tex3))
		btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		var sz: Vector2 = tex0.get_size()
		btn.custom_minimum_size = sz
		btn.size = sz
		if apply_pos:
			btn.position = orig_pos + off0
		return true

	btn.text = fallback_text
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.custom_minimum_size = fallback_size
	btn.size = fallback_size
	style_button(btn, fallback_variant)
	if apply_pos:
		btn.position = orig_pos
	return false


static func style_orig_transparent_edit(le: LineEdit, use_transparent: bool = true, font_size: int = 10) -> void:
	var eff_fs: int = font_size
	var is_compact: bool = le.size.y > 0.0 and le.size.y <= 14.0
	if is_compact:
		eff_fs = mini(font_size, 9)
	le.expand_to_text_length = false
	le.clip_contents = true
	le.add_theme_constant_override("minimum_character_width", 0)
	le.add_theme_font_size_override("font_size", eff_fs)
	le.add_theme_color_override("font_color", Color(0.06, 0.10, 0.18, 1.0))
	le.add_theme_color_override("font_placeholder_color", Color(0.45, 0.54, 0.66, 0.85))
	le.add_theme_color_override("caret_color", Color(0.06, 0.16, 0.36, 1.0))
	le.add_theme_color_override("selection_color", Color(0.24, 0.62, 0.96, 0.45))
	if use_transparent:
		var empty_sb := StyleBoxEmpty.new()
		empty_sb.content_margin_left = 1.0
		empty_sb.content_margin_right = 1.0
		empty_sb.content_margin_top = 0.0
		empty_sb.content_margin_bottom = 0.0
		le.add_theme_stylebox_override("normal", empty_sb)
		le.add_theme_stylebox_override("focus", empty_sb)
		le.add_theme_stylebox_override("read_only", empty_sb)
	else:
		var pad_y: int = 0 if is_compact else 1
		var pad_x: int = 3 if is_compact else 4
		var rad: int = 2 if is_compact else 3
		le.add_theme_stylebox_override("normal", make_box(Color(1.0, 1.0, 1.0), COL_CARD_BORDER, rad, 1, pad_x, pad_y, 0))
		le.add_theme_stylebox_override("focus", make_box(Color(1.0, 1.0, 0.94), Color(1.0, 0.68, 0.12), rad, 1, pad_x, pad_y, 0))
		le.add_theme_stylebox_override("read_only", make_box(Color(0.92, 0.95, 0.98), COL_CARD_BORDER, rad, 1, pad_x, pad_y, 0))


static func make_box(
	bg: Color,
	border: Color,
	radius: int = 10,
	border_w: int = 2,
	pad_x: int = 10,
	pad_y: int = 8,
	shadow_px: int = 0
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	if shadow_px > 0:
		sb.shadow_color = Color(0.02, 0.10, 0.25, 0.35)
		sb.shadow_size = shadow_px
		sb.shadow_offset = Vector2(0.0, 2.0)
	return sb


static func style_dialog_panel(panel: PanelContainer, catalog: CatalogDB = null, orig_sprite: String = "") -> void:
	var tex: Texture2D = try_load_orig_texture(catalog, orig_sprite)
	if tex != null:
		var sbt := StyleBoxTexture.new()
		sbt.texture = tex
		sbt.content_margin_left = 14
		sbt.content_margin_right = 14
		sbt.content_margin_top = 12
		sbt.content_margin_bottom = 12
		panel.add_theme_stylebox_override("panel", sbt)
		return
	var sb: StyleBoxFlat = make_box(COL_FRAME_BLUE, COL_FRAME_DARK, 14, 3, 12, 10, 6)
	sb.border_width_top = 4
	panel.add_theme_stylebox_override("panel", sb)


static func style_inner_panel(panel: PanelContainer, bg: Color = COL_INNER_ICE) -> void:
	panel.add_theme_stylebox_override("panel", make_box(bg, COL_CARD_BORDER, 10, 2, 10, 8, 0))


static func style_button(btn: Button, variant: String = "blue", catalog: CatalogDB = null, orig_sprite: String = "") -> void:
	var tex: Texture2D = try_load_orig_texture(catalog, orig_sprite, StageEnums.EUIButtonState.BTN_NORMAL)
	if tex != null:
		var s_norm := StyleBoxTexture.new()
		s_norm.texture = tex
		btn.add_theme_stylebox_override("normal", s_norm)
		var tex_h: Texture2D = try_load_orig_texture(catalog, orig_sprite, StageEnums.EUIButtonState.BTN_HOVER)
		if tex_h != null:
			var s_hov := StyleBoxTexture.new()
			s_hov.texture = tex_h
			btn.add_theme_stylebox_override("hover", s_hov)
		var tex_p: Texture2D = try_load_orig_texture(catalog, orig_sprite, StageEnums.EUIButtonState.BTN_PRESSED)
		if tex_p != null:
			var s_pre := StyleBoxTexture.new()
			s_pre.texture = tex_p
			btn.add_theme_stylebox_override("pressed", s_pre)
		var tex_d: Texture2D = try_load_orig_texture(catalog, orig_sprite, StageEnums.EUIButtonState.BTN_DISABLED)
		if tex_d != null:
			var s_dis := StyleBoxTexture.new()
			s_dis.texture = tex_d
			btn.add_theme_stylebox_override("disabled", s_dis)
		return

	var base_c: Color = Color(0.17, 0.60, 0.96)
	var hov_c: Color = Color(0.32, 0.72, 1.0)
	var pre_c: Color = Color(0.10, 0.44, 0.78)
	var brd_c: Color = Color(0.06, 0.28, 0.56)

	match variant:
		"gold", "orange":
			base_c = Color(1.0, 0.66, 0.08)
			hov_c = Color(1.0, 0.78, 0.24)
			pre_c = Color(0.86, 0.48, 0.02)
			brd_c = Color(0.56, 0.26, 0.0)
		"green":
			base_c = Color(0.22, 0.76, 0.30)
			hov_c = Color(0.34, 0.86, 0.42)
			pre_c = Color(0.14, 0.58, 0.20)
			brd_c = Color(0.07, 0.38, 0.12)
		"red":
			base_c = Color(0.94, 0.32, 0.28)
			hov_c = Color(1.0, 0.46, 0.42)
			pre_c = Color(0.76, 0.18, 0.15)
			brd_c = Color(0.48, 0.09, 0.08)
		"purple":
			base_c = Color(0.56, 0.38, 0.92)
			hov_c = Color(0.68, 0.52, 0.98)
			pre_c = Color(0.42, 0.24, 0.76)
			brd_c = Color(0.24, 0.12, 0.48)
		"card":
			base_c = Color(0.95, 0.98, 1.0)
			hov_c = Color(0.84, 0.94, 1.0)
			pre_c = Color(0.72, 0.88, 1.0)
			brd_c = Color(0.32, 0.66, 0.94)

	btn.add_theme_stylebox_override("normal", make_box(base_c, brd_c, 9, 2, 10, 6, 2))
	btn.add_theme_stylebox_override("hover", make_box(hov_c, brd_c, 9, 2, 10, 6, 3))
	btn.add_theme_stylebox_override("pressed", make_box(pre_c, brd_c, 9, 2, 10, 6, 0))
	btn.add_theme_stylebox_override("disabled", make_box(Color(0.55, 0.62, 0.70, 0.75), Color(0.35, 0.42, 0.50), 9, 2, 10, 6, 0))
	var txt_col: Color = COL_TEXT_NAVY if variant == "card" else Color(1.0, 1.0, 1.0)
	btn.add_theme_color_override("font_color", txt_col)
	btn.add_theme_color_override("font_hover_color", txt_col)
	btn.add_theme_color_override("font_pressed_color", txt_col)
	if variant != "card":
		btn.add_theme_color_override("font_outline_color", brd_c)
		btn.add_theme_constant_override("outline_size", 3)


static func style_line_edit(le: LineEdit) -> void:
	le.expand_to_text_length = false
	le.clip_contents = true
	le.add_theme_constant_override("minimum_character_width", 0)
	le.add_theme_font_size_override("font_size", 11)
	le.add_theme_stylebox_override("normal", make_box(Color(1.0, 1.0, 1.0), COL_CARD_BORDER, 5, 1, 6, 2, 0))
	le.add_theme_stylebox_override("focus", make_box(Color(1.0, 1.0, 0.96), Color(1.0, 0.68, 0.12), 5, 1, 6, 2, 0))
	le.add_theme_color_override("font_color", COL_TEXT_NAVY)
	le.add_theme_color_override("font_placeholder_color", Color(0.45, 0.58, 0.72))


static func style_item_list(il: ItemList) -> void:
	il.add_theme_stylebox_override("panel", make_box(Color(0.97, 0.99, 1.0), COL_CARD_BORDER, 8, 2, 6, 6, 0))
	il.add_theme_stylebox_override("selected", make_box(Color(0.24, 0.68, 0.98), COL_FRAME_DARK, 6, 1, 6, 4, 0))
	il.add_theme_color_override("font_color", COL_TEXT_NAVY)
	il.add_theme_color_override("font_selected_color", Color(1.0, 1.0, 1.0))


static func style_option_button(ob: OptionButton) -> void:
	style_button(ob, "card")


static func style_label_title(lbl: Label, size_px: int = 18, col: Color = Color(1.0, 1.0, 1.0)) -> void:
	lbl.add_theme_font_size_override("font_size", size_px)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_outline_color", COL_FRAME_DARK)
	lbl.add_theme_constant_override("outline_size", 3)


static func style_label_body(lbl: Label, size_px: int = 13, col: Color = COL_TEXT_NAVY) -> void:
	lbl.add_theme_font_size_override("font_size", size_px)
	lbl.add_theme_color_override("font_color", col)


static func make_dialog_header(title_text: String, on_close: Callable = Callable()) -> PanelContainer:
	var hdr := PanelContainer.new()
	hdr.add_theme_stylebox_override("panel", make_box(COL_HEADER_BLUE, COL_FRAME_DARK, 10, 2, 10, 5, 0))
	var row := HBoxContainer.new()
	hdr.add_child(row)
	var lbl := CACtrlLabel.new(9998, title_text)
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	style_label_title(lbl, 16, Color(1.0, 0.98, 0.85))
	row.add_child(lbl)
	if on_close.is_valid():
		var btn_x := CACtrlButton.new(9999)
		btn_x.bind_sprite(null, [], Vector2.ZERO, "X", Vector2(30.0, 26.0), "red", false)
		btn_x.pressed.connect(on_close)
		row.add_child(btn_x)
	return hdr


static func get_char_accent_color(char_id: int) -> Color:
	if char_id >= 0 and char_id < CHAR_COLORS.size():
		return CHAR_COLORS[char_id]
	return CharacterCatalog.get_char_accent_color(char_id)


static func create_aquatic_backdrop(size_px: Vector2 = Vector2(800.0, 600.0)) -> Control:
	var bg := Control.new()
	bg.position = Vector2.ZERO
	bg.size = size_px
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.draw.connect(func() -> void:
		# Classic Crazy Arcade sunny sky-blue vertical bands + glossy floating water bubbles
		var bands: int = 12
		var band_h: float = size_px.y / float(bands)
		for i in range(bands):
			var t: float = float(i) / float(bands - 1)
			var c: Color = COL_BG_SKY_TOP.lerp(COL_BG_SKY_BOT, t)
			bg.draw_rect(Rect2(Vector2(0.0, i * band_h), Vector2(size_px.x, band_h + 1.0)), c, true)
		var bubbles: Array[Vector3] = [
			Vector3(68.0, 96.0, 34.0),
			Vector3(730.0, 88.0, 44.0),
			Vector3(140.0, 520.0, 48.0),
			Vector3(690.0, 510.0, 38.0),
			Vector3(410.0, 68.0, 24.0),
			Vector3(260.0, 210.0, 18.0),
			Vector3(580.0, 190.0, 22.0),
		]
		for b: Vector3 in bubbles:
			var center := Vector2(b.x, b.y)
			var r: float = b.z
			bg.draw_circle(center, r, Color(0.55, 0.86, 1.0, 0.16))
			bg.draw_arc(center, r, 0.0, TAU, 24, Color(0.82, 0.96, 1.0, 0.35), 2.0)
			bg.draw_circle(center + Vector2(-r * 0.32, -r * 0.32), r * 0.22, Color(1.0, 1.0, 1.0, 0.40))
	)
	return bg


static func create_char_portrait(char_id: int, catalog: CatalogDB, box_size: Vector2 = Vector2(56.0, 56.0), loadout: Dictionary = {}) -> Control:
	var ccode: String = CharacterCatalog.get_char_code(char_id)
	var tex: Texture2D = null
	for portrait_path: String in [
		"Character/%s-Portrait_ALayerStatic" % ccode,
		"Character/%s-Blink_ALayerStatic" % ccode,
		"Character/%s-WalkDown_ALayerStatic" % ccode,
		"Character/%s-WalkingDown_ALayerStatic" % ccode,
		"Character/%s_Portrait_A" % ccode,
		get_char_select_sprite(char_id),
	]:
		tex = try_load_orig_texture(catalog, portrait_path)
		if tex != null:
			break
	var load_cosmetic_tex := func(spec: Dictionary) -> Texture2D:
		if spec.is_empty():
			return null
		var tpl: String = str(spec.get("resolved_template", spec.get("template", "")))
		for cand: String in CosmeticRegistry.expand_sprite_candidates(tpl, "Down"):
			var t: Texture2D = try_load_orig_texture(catalog, cand)
			if t != null:
				return t
		return null

	var bg_d: Dictionary = loadout.get("slot_bg", {}) as Dictionary
	var frame_d: Dictionary = loadout.get("frame", {}) as Dictionary
	var id_d: Dictionary = loadout.get("id_deco", {}) as Dictionary
	var flag_d: Dictionary = loadout.get("flag", {}) as Dictionary
	var eff_d: Dictionary = loadout.get("effect", {}) as Dictionary
	var wing_d: Dictionary = loadout.get("accessory", {}) as Dictionary
	var cloth_d: Dictionary = loadout.get("cloth", {}) as Dictionary
	var face_d: Dictionary = loadout.get("face", {}) as Dictionary
	var head_d: Dictionary = loadout.get("head", {}) as Dictionary
	var bg_tex: Texture2D = load_cosmetic_tex.call(bg_d) as Texture2D
	var frame_tex: Texture2D = load_cosmetic_tex.call(frame_d) as Texture2D
	var id_tex: Texture2D = load_cosmetic_tex.call(id_d) as Texture2D
	var flag_tex: Texture2D = load_cosmetic_tex.call(flag_d) as Texture2D
	var eff_tex: Texture2D = load_cosmetic_tex.call(eff_d) as Texture2D
	var wing_tex: Texture2D = load_cosmetic_tex.call(wing_d) as Texture2D
	var cloth_tex: Texture2D = load_cosmetic_tex.call(cloth_d) as Texture2D
	var face_tex: Texture2D = load_cosmetic_tex.call(face_d) as Texture2D
	var head_tex: Texture2D = load_cosmetic_tex.call(head_d) as Texture2D

	var holder := Control.new()
	holder.custom_minimum_size = box_size
	var cid: int = char_id
	var ld: Dictionary = loadout.duplicate(true)
	holder.draw.connect(func() -> void:
		var w: float = holder.size.x
		var h: float = holder.size.y
		var cx: float = w * 0.5
		var cy: float = h * 0.54
		var rad: float = minf(w, h) * 0.34
		var accent: Color = get_char_accent_color(cid)

		# 1. Slot Background (emote/Slot/*) & Character Frame (GradeDeco)
		var bg_col: Color = Color(0.84, 0.95, 1.0, 1.0)
		var border_col: Color = accent
		var border_w: float = 2.0
		var bg_spec: Dictionary = ld.get("slot_bg", {}) as Dictionary
		if not bg_spec.is_empty():
			var bc1: Color = bg_spec.get("primary_color", accent) as Color
			bg_col = Color(bc1.r * 0.35 + 0.65, bc1.g * 0.35 + 0.65, bc1.b * 0.35 + 0.65, 1.0)
		var f_spec: Dictionary = ld.get("frame", {}) as Dictionary
		if not f_spec.is_empty():
			var fc1: Color = f_spec.get("primary_color", accent) as Color
			var fc2: Color = f_spec.get("secondary_color", accent) as Color
			if bg_spec.is_empty():
				bg_col = Color(fc1.r * 0.25 + 0.74, fc1.g * 0.25 + 0.74, fc1.b * 0.25 + 0.74, 1.0)
			border_col = fc1
			border_w = 3.2
			holder.draw_rect(Rect2(Vector2.ZERO, Vector2(w, h)), bg_col, true)
			if bg_tex != null:
				holder.draw_texture_rect(bg_tex, Rect2(Vector2.ZERO, Vector2(w, h)), false)
			holder.draw_rect(Rect2(Vector2(2.0, 2.0), Vector2(w - 4.0, h - 4.0)), fc2, false, 4.0)
			holder.draw_rect(Rect2(Vector2(1.0, 1.0), Vector2(w - 2.0, h - 2.0)), fc1, false, border_w)
			for corner in [Vector2(4.0, 4.0), Vector2(w - 4.0, 4.0), Vector2(4.0, h - 4.0), Vector2(w - 4.0, h - 4.0)]:
				holder.draw_circle(corner, 3.0, fc1)
		else:
			holder.draw_rect(Rect2(Vector2.ZERO, Vector2(w, h)), bg_col, true)
			if bg_tex != null:
				holder.draw_texture_rect(bg_tex, Rect2(Vector2.ZERO, Vector2(w, h)), false)
			holder.draw_rect(Rect2(Vector2(1.0, 1.0), Vector2(w - 2.0, h - 2.0)), border_col, false, border_w)
		if frame_tex != null:
			holder.draw_texture_rect(frame_tex, Rect2(Vector2.ZERO, Vector2(w, h)), false)

		# 2. Shared CharDeco Aura & Wings behind character
		var e_spec: Dictionary = ld.get("effect", {}) as Dictionary
		if eff_tex != null:
			holder.draw_texture_rect(eff_tex, Rect2(Vector2(2.0, 2.0), Vector2(w - 4.0, h - 4.0)), false)
		elif not e_spec.is_empty():
			var ec1: Color = e_spec.get("primary_color", Color(1.0, 0.88, 0.24)) as Color
			var ec2: Color = e_spec.get("secondary_color", Color(0.46, 0.90, 1.0)) as Color
			holder.draw_arc(Vector2(cx, cy), rad * 1.18, 0.0, TAU, 24, Color(ec1.r, ec1.g, ec1.b, 0.80), 2.2)
			for si in range(4):
				var ang: float = float(si) * (TAU * 0.25) + 0.4
				holder.draw_circle(Vector2(cx + cos(ang) * rad * 1.15, cy + sin(ang) * rad * 1.02), 2.3, ec2)

		var w_spec: Dictionary = ld.get("accessory", {}) as Dictionary
		if wing_tex != null:
			holder.draw_texture_rect(wing_tex, Rect2(Vector2(2.0, 2.0), Vector2(w - 4.0, h - 4.0)), false)
		elif not w_spec.is_empty():
			var wc1: Color = w_spec.get("primary_color", Color(0.98, 0.99, 1.0)) as Color
			var wc2: Color = w_spec.get("secondary_color", Color(0.68, 0.90, 1.0)) as Color
			var lw := PackedVector2Array([Vector2(cx - rad * 0.4, cy + rad * 0.2), Vector2(cx - rad * 1.35, cy - rad * 0.35), Vector2(cx - rad * 1.15, cy + rad * 0.55)])
			var rw := PackedVector2Array([Vector2(cx + rad * 0.4, cy + rad * 0.2), Vector2(cx + rad * 1.35, cy - rad * 0.35), Vector2(cx + rad * 1.15, cy + rad * 0.55)])
			holder.draw_colored_polygon(lw, wc1)
			holder.draw_colored_polygon(rw, wc1)
			holder.draw_polyline(lw, wc2, 1.3)
			holder.draw_polyline(rw, wc2, 1.3)

		# 3. Character base (original portrait texture if unpacked, otherwise stylized mascot)
		if tex != null:
			holder.draw_texture_rect(tex, Rect2(Vector2(3.0, 3.0), Vector2(w - 6.0, h - 6.0)), false)
			if cloth_tex != null:
				holder.draw_texture_rect(cloth_tex, Rect2(Vector2(3.0, 3.0), Vector2(w - 6.0, h - 6.0)), false)
		else:
			var cl_spec: Dictionary = ld.get("cloth", {}) as Dictionary
			var cl_col: Color = cl_spec.get("primary_color", accent) as Color if not cl_spec.is_empty() else accent
			var cl_trim: Color = cl_spec.get("secondary_color", Color(1.0, 1.0, 1.0)) as Color if not cl_spec.is_empty() else Color(1.0, 1.0, 1.0, 0.5)
			holder.draw_rect(Rect2(Vector2(cx - rad * 0.65, cy + rad * 0.52), Vector2(rad * 1.3, rad * 0.65)), cl_col, true)
			if not cl_spec.is_empty():
				holder.draw_rect(Rect2(Vector2(cx - rad * 0.65, cy + rad * 0.52), Vector2(rad * 1.3, rad * 0.65)), cl_trim, false, 1.6)
				holder.draw_line(Vector2(cx, cy + rad * 0.52), Vector2(cx, cy + rad * 1.15), cl_trim, 1.6)
			holder.draw_circle(Vector2(cx, cy - rad * 0.22), rad * 0.88, accent)
			holder.draw_circle(Vector2(cx, cy + rad * 0.08), rad * 0.68, Color(1.0, 0.89, 0.76))
			holder.draw_circle(Vector2(cx - rad * 0.24, cy + rad * 0.04), maxf(rad * 0.12, 2.0), Color(0.10, 0.14, 0.22))
			holder.draw_circle(Vector2(cx + rad * 0.24, cy + rad * 0.04), maxf(rad * 0.12, 2.0), Color(0.10, 0.14, 0.22))
			holder.draw_circle(Vector2(cx - rad * 0.40, cy + rad * 0.22), maxf(rad * 0.11, 1.5), Color(1.0, 0.56, 0.62, 0.65))
			holder.draw_circle(Vector2(cx + rad * 0.40, cy + rad * 0.22), maxf(rad * 0.11, 1.5), Color(1.0, 0.56, 0.62, 0.65))
			if cloth_tex != null:
				holder.draw_texture_rect(cloth_tex, Rect2(Vector2(3.0, 3.0), Vector2(w - 6.0, h - 6.0)), false)

		# 4. AvatarDeco Glasses / Face
		var fa_spec: Dictionary = ld.get("face", {}) as Dictionary
		if face_tex != null:
			holder.draw_texture_rect(face_tex, Rect2(Vector2(3.0, 3.0), Vector2(w - 6.0, h - 6.0)), false)
		elif not fa_spec.is_empty():
			var fac1: Color = fa_spec.get("primary_color", Color(0.12, 0.14, 0.20)) as Color
			var fac2: Color = fa_spec.get("secondary_color", Color(1.0, 0.88, 0.22)) as Color
			var gw: float = rad * 0.48
			var gh: float = rad * 0.30
			var gy: float = cy - rad * 0.10
			holder.draw_rect(Rect2(Vector2(cx - gw - 1.5, gy), Vector2(gw, gh)), fac1, true)
			holder.draw_rect(Rect2(Vector2(cx + 1.5, gy), Vector2(gw, gh)), fac1, true)
			holder.draw_rect(Rect2(Vector2(cx - gw - 1.5, gy), Vector2(gw, gh)), fac2, false, 1.2)
			holder.draw_rect(Rect2(Vector2(cx + 1.5, gy), Vector2(gw, gh)), fac2, false, 1.2)
			holder.draw_line(Vector2(cx - 1.5, gy + gh * 0.45), Vector2(cx + 1.5, gy + gh * 0.45), fac2, 1.4)

		# 5. AvatarDeco Hat / Crown
		var h_spec: Dictionary = ld.get("head", {}) as Dictionary
		if head_tex != null:
			holder.draw_texture_rect(head_tex, Rect2(Vector2(3.0, 3.0), Vector2(w - 6.0, h - 6.0)), false)
		elif not h_spec.is_empty():
			var hstyle: String = str(h_spec.get("visual_style", "hat_pirate"))
			var hc1: Color = h_spec.get("primary_color", Color(0.16, 0.14, 0.22)) as Color
			var hc2: Color = h_spec.get("secondary_color", Color(1.0, 0.82, 0.18)) as Color
			var hy: float = cy - rad * 0.78
			if hstyle == "hat_crown":
				var pts := PackedVector2Array([
					Vector2(cx - rad * 0.55, hy + 2.0),
					Vector2(cx - rad * 0.62, hy - rad * 0.48),
					Vector2(cx - rad * 0.20, hy - rad * 0.14),
					Vector2(cx, hy - rad * 0.58),
					Vector2(cx + rad * 0.20, hy - rad * 0.14),
					Vector2(cx + rad * 0.62, hy - rad * 0.48),
					Vector2(cx + rad * 0.55, hy + 2.0),
				])
				holder.draw_colored_polygon(pts, hc1)
				holder.draw_circle(Vector2(cx, hy - rad * 0.14), 2.2, hc2)
			elif hstyle == "hat_knight":
				holder.draw_circle(Vector2(cx, hy - rad * 0.08), rad * 0.56, hc1)
				holder.draw_rect(Rect2(Vector2(cx - 2.0, hy - rad * 0.72), Vector2(4.0, rad * 0.42)), hc2, true)
			elif hstyle == "hat_speed":
				holder.draw_rect(Rect2(Vector2(cx - rad * 0.68, hy - rad * 0.28), Vector2(rad * 1.36, rad * 0.36)), hc1, true)
				holder.draw_line(Vector2(cx - rad * 0.60, hy - rad * 0.10), Vector2(cx + rad * 0.60, hy - rad * 0.10), hc2, 2.0)
			else:
				var brim := PackedVector2Array([
					Vector2(cx - rad * 0.88, hy + 2.0),
					Vector2(cx - rad * 0.58, hy - rad * 0.48),
					Vector2(cx, hy - rad * 0.64),
					Vector2(cx + rad * 0.58, hy - rad * 0.48),
					Vector2(cx + rad * 0.88, hy + 2.0),
				])
				holder.draw_colored_polygon(brim, hc1)
				holder.draw_polyline(brim, hc2, 1.5)
				holder.draw_circle(Vector2(cx, hy - rad * 0.22), 2.4, hc2)

		# 6. IDDeco Nameplate Banner at bottom (emote/IDDeco/*)
		var id_spec: Dictionary = ld.get("id_deco", {}) as Dictionary
		if id_tex != null:
			var ih: float = clampf(h * 0.22, 12.0, 20.0)
			holder.draw_texture_rect(id_tex, Rect2(Vector2(3.0, h - ih - 2.0), Vector2(w - 6.0, ih)), false)
		elif not id_spec.is_empty():
			var ic1: Color = id_spec.get("primary_color", Color(0.24, 0.72, 1.0)) as Color
			var ic2: Color = id_spec.get("secondary_color", Color(1.0, 0.94, 0.36)) as Color
			var srect := Rect2(Vector2(3.0, h - 13.0), Vector2(w - 6.0, 10.0))
			holder.draw_rect(srect, Color(ic1.r, ic1.g, ic1.b, 0.84), true)
			holder.draw_rect(srect, ic2, false, 1.2)

		# 7. LadderDeco Rank Flag at top-right corner
		var fl_spec: Dictionary = ld.get("flag", {}) as Dictionary
		if not fl_spec.is_empty():
			if flag_tex != null:
				holder.draw_texture_rect(flag_tex, Rect2(Vector2(w - 18.0, 2.0), Vector2(16.0, 16.0)), false)
			else:
				var lc1: Color = fl_spec.get("primary_color", Color(1.0, 0.78, 0.16)) as Color
				var lc2: Color = fl_spec.get("secondary_color", Color(0.84, 0.18, 0.22)) as Color
				var fx: float = w - 14.0
				var fy: float = 4.0
				holder.draw_line(Vector2(fx, fy), Vector2(fx, fy + 13.0), Color(0.95, 0.92, 0.80), 1.6)
				holder.draw_colored_polygon(PackedVector2Array([Vector2(fx, fy), Vector2(fx + 10.0, fy + 4.0), Vector2(fx, fy + 8.0)]), lc2)
				holder.draw_circle(Vector2(fx + 3.5, fy + 4.0), 1.6, lc1)
	)
	return holder


static func create_bomb_preview(deco_id: int, catalog: CatalogDB, box_size: Vector2 = Vector2(44.0, 44.0)) -> Control:
	var tpl: String = BombDecoMan.format_bomb_deco_path(deco_id) if deco_id > 0 else "Bomb/BasicBomb"
	var btex: Texture2D = try_load_orig_texture(catalog, tpl)
	var holder := Control.new()
	holder.custom_minimum_size = box_size
	var did: int = deco_id
	holder.draw.connect(func() -> void:
		var w: float = holder.size.x
		var h: float = holder.size.y
		holder.draw_rect(Rect2(Vector2.ZERO, Vector2(w, h)), Color(0.90, 0.96, 1.0), true)
		holder.draw_rect(Rect2(Vector2(1.0, 1.0), Vector2(w - 2.0, h - 2.0)), Color(0.26, 0.56, 0.86), false, 1.8)
		if btex != null:
			holder.draw_texture_rect(btex, Rect2(Vector2(4.0, 4.0), Vector2(w - 8.0, h - 8.0)), false)
			return
		var center := Vector2(w * 0.5, h * 0.52)
		var r: float = minf(w, h) * 0.34
		if did <= 0:
			holder.draw_circle(center, r, Color(0.16, 0.58, 0.98))
			holder.draw_arc(center, r, 0.0, TAU, 20, Color(0.84, 0.96, 1.0), 1.8)
			holder.draw_circle(center + Vector2(-r * 0.32, -r * 0.32), r * 0.24, Color(1.0, 1.0, 1.0, 0.7))
			return
		var spec: Dictionary = CosmeticRegistry.get_spec_by_bomb_deco_id(did)
		var c1: Color = spec.get("primary_color", Color(1.0, 0.80, 0.14)) as Color
		var c2: Color = spec.get("secondary_color", Color(1.0, 0.98, 0.72)) as Color
		var style: String = str(spec.get("visual_style", "bomb_star"))
		holder.draw_circle(center, r, c1)
		holder.draw_arc(center, r, 0.0, TAU, 20, c2, 2.0)
		if style == "bomb_heart":
			holder.draw_circle(center + Vector2(-3.5, -1.5), 4.0, c2)
			holder.draw_circle(center + Vector2(3.5, -1.5), 4.0, c2)
		elif style == "bomb_skull":
			holder.draw_circle(center, r * 0.45, c2)
			holder.draw_circle(center + Vector2(-2.2, -1.0), 1.4, Color(0.1, 0.1, 0.15))
			holder.draw_circle(center + Vector2(2.2, -1.0), 1.4, Color(0.1, 0.1, 0.15))
		elif style == "bomb_ice":
			holder.draw_colored_polygon(PackedVector2Array([center + Vector2(0, -r * 0.6), center + Vector2(r * 0.5, 0), center + Vector2(0, r * 0.6), center + Vector2(-r * 0.5, 0)]), c2)
		else:
			holder.draw_circle(center, r * 0.36, c2)
	)
	return holder
