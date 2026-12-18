class_name ActiveItemMan
extends RefCounted

const MAX_BELT_SLOTS: int = 6

# Exact values[2] effect group codes from data/item_attr.json / AssetEnums.EItemCode
const GRP_STAT_PASSIVE: int = 1
const GRP_MOUNT: int = 2
const GRP_MONSTER_STOP: int = 3
const GRP_TRAP: int = 11
const GRP_SHIP_UPGRADE: int = 12
const GRP_SHIP_MOTOR: int = 13
const GRP_DART: int = 21
const GRP_OXYGEN: int = 22
const GRP_NEEDLE: int = 23
const GRP_SCANNER: int = 24
const GRP_POTION: int = 25
const GRP_SPRING: int = 26
const GRP_DRILL: int = 27
const GRP_RADIO_BOMB: int = 28
const GRP_SHIELD: int = 29
const GRP_SENSOR_MINE: int = 30
const GRP_NITRO: int = 31
const GRP_ENERGY: int = 32
const GRP_HOLLOW_BOMB: int = 33
const GRP_COOKIE_ROLLER: int = 34
const GRP_FAKE_HEDGEHOG: int = 41
const GRP_SUPER_HEDGEHOG: int = 42
const GRP_CP_NEEDLE: int = 45
const GRP_SJ_NEEDLE: int = 46
const GRP_RESCUE_COIN: int = 47
const GRP_GINSENG: int = 48
const GRP_RESURRECTION: int = 49
const GRP_RPG_STRENGTH: int = 50
const GRP_TEAM_SHIELD: int = 51
const GRP_SNOW_SENSOR: int = 52
const GRP_AUTO_SHIELD: int = 53
const GRP_COUPLE_AUTO_SHIELD: int = 54
const GRP_JAVELIN: int = 55
const GRP_SKILL_BOMB: int = 60
const GRP_FAST_CAST: int = 113
const GRP_HC_HINT: int = 1000

# Group 11 deployable trap subtypes (values[3])
const TRAP_BOND_SLOW: int = 1     # Mạng nhện / keo dính làm chậm
const TRAP_CLAMP_LOCK: int = 2    # Bẫy kẹp trói chân / nhốt bóng
const TRAP_BANANA_SLIP: int = 3   # Vỏ chuối trượt
const TRAP_PUSHPIN_POP: int = 4   # Đinh bẫy chọc nổ / phá bóng

const ITEM_ATTR_PATH: String = "res://Assets/fx/Attr/ItemAttr/item_attr.json"

# Per-bomber belt: Array of 6 Dictionaries {code, group, charges, p3, p4, p5, p6, name_vn, template} or {}
var slots: Array[Dictionary] = []
var selected_slot: int = 0

# Authentic ItemAttr values[0] base drop weights out of 32768 (0x8000) slots
# from fx/Attr/ItemAttr/item_attr.json (sub_89F3DE / sub_8C20A1, sum = 12925 = 39.44% at item_drop_rate=100).
const DEFAULT_ITEM_ATTR_BASE_WEIGHTS: Dictionary = {
	AssetEnums.EItemCode.ITEM_BOMB: 3650,
	AssetEnums.EItemCode.ITEM_FIRE: 2800,
	AssetEnums.EItemCode.ITEM_ROLLER: 2000,
	AssetEnums.EItemCode.ITEM_SHOE: 150,
	AssetEnums.EItemCode.ITEM_PUNCH: 300,
	AssetEnums.EItemCode.ITEM_MAX_POWER: 150,
	AssetEnums.EItemCode.ITEM_HOLLOW: 200,
	AssetEnums.EItemCode.ITEM_SKELETON0: 200,
	AssetEnums.EItemCode.ITEM_SKELETON1: 200,
	AssetEnums.EItemCode.ITEM_AIRSHIP: 150,
	AssetEnums.EItemCode.ITEM_OWL: 350,
	AssetEnums.EItemCode.ITEM_TURTLE0: 340,
	AssetEnums.EItemCode.ITEM_TURTLE1: 60,
	AssetEnums.EItemCode.ITEM_AIRSHIP_BROKEN: 70,
	AssetEnums.EItemCode.ITEM_COIN_BRONZE: 800,
	AssetEnums.EItemCode.ITEM_COIN_SILVER: 1100,
	AssetEnums.EItemCode.ITEM_COIN_GOLD: 250,
	AssetEnums.EItemCode.ITEM_COIN_POCKET_BRONZE: 30,
	AssetEnums.EItemCode.ITEM_COIN_POCKET_SILVER: 30,
	AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD: 15,
	AssetEnums.EItemCode.ITEM_RED_DEVIL: 80,
}

static var _custom_specs: Dictionary = {}
static var _ship_specs: Dictionary = {}
static var _code_str_to_id: Dictionary = {}
static var _base_drop_weights: Dictionary = {}
static var _item_templates: Dictionary = {}
static var _item_attr_loaded: bool = false


func _init() -> void:
	clear()


func clear() -> void:
	slots.clear()
	for _i in range(MAX_BELT_SLOTS):
		slots.append({})
	selected_slot = 0


static func register_from_item_attr_dict(raw_items: Dictionary) -> int:
	var count: int = 0
	for k in raw_items.keys():
		var val: Variant = raw_items[k]
		if not (val is Dictionary):
			continue
		var d: Dictionary = val as Dictionary
		var code: int = int(str(k))
		var vals_v: Variant = d.get("values", [])
		if not (vals_v is Array) or (vals_v as Array).size() < 7:
			continue
		var vals: Array = vals_v as Array
		var tpl: String = str(d.get("name", ""))
		var grp: int = int(vals[2])
		_custom_specs[code] = {
			"code": code,
			"group": grp,
			"charges": int(vals[1]),
			"p3": int(vals[3]),
			"p4": int(vals[4]),
			"p5": int(vals[5]),
			"p6": int(vals[6]),
			"template": tpl,
			"name_vn": _infer_vn_name(grp, int(vals[3]), int(vals[5]), tpl),
		}
		count += 1
	return count


static func _normalize_attr_token(raw: String) -> String:
	var s: String = raw.strip_edges()
	var slash: int = s.rfind("/")
	if slash >= 0:
		s = s.substr(slash + 1)
	return s.replace("_", "").to_lower()


static func _build_enum_item_lookup() -> Dictionary:
	var by_norm: Dictionary = {}
	var idx_to_norm_key: Dictionary = {}
	for k in AssetEnums.EItemCode.keys():
		var ks: String = str(k)
		var cid: int = int(AssetEnums.EItemCode[k])
		var body: String = ks.substr(5) if ks.begins_with("ITEM_") else ks
		var norm_body: String = body.replace("_", "").to_lower()
		var norm_full: String = ks.replace("_", "").to_lower()
		idx_to_norm_key[cid] = norm_full
		if not by_norm.has(norm_body):
			by_norm[norm_body] = cid
		if not by_norm.has(norm_full):
			by_norm[norm_full] = cid
	return {"by_norm": by_norm, "idx_to_norm_key": idx_to_norm_key}


static func _resolve_item_attr_entry_code(entry: Dictionary, idx: int, total_items: int, lookup: Dictionary) -> int:
	var code_str: String = str(entry.get("code", "")).strip_edges()
	var name_str: String = str(entry.get("name", "")).strip_edges()
	var norm_code: String = _normalize_attr_token(code_str)
	var norm_name: String = _normalize_attr_token(name_str)
	var norm_full_name: String = name_str.replace("/", "").replace("_", "").to_lower()
	var by_norm: Dictionary = lookup["by_norm"] as Dictionary
	var idx_to_norm_key: Dictionary = lookup["idx_to_norm_key"] as Dictionary

	if total_items == AssetEnums.EItemCode.size() and idx_to_norm_key.has(idx):
		var expected_key: String = str(idx_to_norm_key[idx])
		if (not norm_name.is_empty() and expected_key.find(norm_name) >= 0) \
			or (not norm_code.is_empty() and expected_key.find(norm_code) >= 0) \
			or (not norm_full_name.is_empty() and expected_key.find(norm_full_name) >= 0):
			return idx

	if not norm_code.is_empty() and by_norm.has(norm_code):
		return int(by_norm[norm_code])
	if not norm_full_name.is_empty() and by_norm.has(norm_full_name):
		return int(by_norm[norm_full_name])
	if not norm_name.is_empty() and by_norm.has(norm_name):
		return int(by_norm[norm_name])
	var fallback_code: int = resolve_code_from_string(code_str)
	if fallback_code >= 0:
		return fallback_code
	return resolve_code_from_string(name_str)


static func load_item_attr_dict(parsed: Dictionary) -> Dictionary:
	var ship_count: int = 0
	var item_count: int = 0
	var ships_v: Variant = parsed.get("ships", [])
	if ships_v is Array:
		for s_v in (ships_v as Array):
			if not (s_v is Dictionary):
				continue
			var s: Dictionary = s_v as Dictionary
			var sid: int = int(s.get("id", 0))
			if sid <= 0:
				continue
			var base_spec: Dictionary = _get_default_ship_spec(sid)
			var sname: String = str(s.get("name", "")).strip_edges()
			if not sname.is_empty():
				base_spec["template"] = sname
			var svals_v: Variant = s.get("values", [])
			if svals_v is Array:
				var svals: Array = svals_v as Array
				if svals.size() >= 1:
					var mtype: int = int(svals[0])
					base_spec["type"] = mtype
					base_spec["move_type"] = mtype
					base_spec["can_fly"] = (mtype == 2)
					base_spec["fly_over_boxes"] = (mtype == 2)
				if svals.size() >= 2:
					base_spec["speed"] = int(svals[1])
				if svals.size() >= 4:
					base_spec["special_type"] = int(svals[3])
			_ship_specs[sid] = base_spec
			ship_count += 1

	var items_v: Variant = parsed.get("items", [])
	if items_v is Array:
		var items_arr: Array = items_v as Array
		var total_items: int = items_arr.size()
		var lookup: Dictionary = _build_enum_item_lookup()
		for i in range(total_items):
			var it_v: Variant = items_arr[i]
			if not (it_v is Dictionary):
				continue
			var d: Dictionary = it_v as Dictionary
			var vals_v: Variant = d.get("values", [])
			if not (vals_v is Array) or (vals_v as Array).size() < 7:
				continue
			var code: int = _resolve_item_attr_entry_code(d, i, total_items, lookup)
			if code < 0:
				continue
			var vals: Array = vals_v as Array
			var code_str: String = str(d.get("code", "")).strip_edges()
			var tpl: String = str(d.get("name", "")).strip_edges()
			var grp: int = int(vals[2])
			var base_w: int = maxi(int(vals[0]), 0)
			if not code_str.is_empty():
				_code_str_to_id[code_str.to_lower()] = code
			if not tpl.is_empty():
				_item_templates[code] = tpl
				if not _code_str_to_id.has(tpl.to_lower()):
					_code_str_to_id[tpl.to_lower()] = code
			_base_drop_weights[code] = base_w
			_custom_specs[code] = {
				"code": code,
				"weight": base_w,
				"group": grp,
				"charges": int(vals[1]),
				"p3": int(vals[3]),
				"p4": int(vals[4]),
				"p5": int(vals[5]),
				"p6": int(vals[6]),
				"template": tpl,
				"name_vn": _infer_vn_name(grp, int(vals[3]), int(vals[5]), tpl),
			}
			item_count += 1
	return {"ships": ship_count, "items": item_count}


static func get_base_drop_weights() -> Dictionary:
	ensure_item_attr_loaded()
	if not _base_drop_weights.is_empty():
		return _base_drop_weights
	return DEFAULT_ITEM_ATTR_BASE_WEIGHTS


static func lookup_item_code_by_attr_name(raw_name: String) -> int:
	ensure_item_attr_loaded()
	var key: String = raw_name.strip_edges().to_lower()
	if key.is_empty():
		return -1
	if _code_str_to_id.has(key):
		return int(_code_str_to_id[key])
	return -1


static func get_item_pickup_template(item_code: int) -> String:
	ensure_item_attr_loaded()
	if _item_templates.has(item_code):
		return str(_item_templates[item_code])
	return ""


static func ensure_item_attr_loaded() -> void:
	if _item_attr_loaded:
		return
	_item_attr_loaded = true
	if not FileAccess.file_exists(ITEM_ATTR_PATH):
		return
	var raw_txt: String = FileAccess.get_file_as_string(ITEM_ATTR_PATH)
	if raw_txt.is_empty():
		return
	var parsed: Variant = JSON.parse_string(raw_txt)
	if parsed is Dictionary:
		load_item_attr_dict(parsed as Dictionary)


static func _get_default_ship_spec(ship_id: int) -> Dictionary:
	match ship_id:
		AssetEnums.EShipId.SHIP_AIRSHIP:
			return {"ship_id": ship_id, "move_type": 2, "can_fly": true, "special_type": 1, "speed": 10, "fly_over_boxes": true, "template": "Ship/Airship", "name_vn": "Đĩa bay"}
		AssetEnums.EShipId.SHIP_OWL:
			return {"ship_id": ship_id, "move_type": 1, "can_fly": false, "special_type": 0, "speed": 5, "fly_over_boxes": false, "template": "Ship/Owl", "name_vn": "Cú mèo"}
		AssetEnums.EShipId.SHIP_TURTLE0:
			return {"ship_id": ship_id, "move_type": 1, "can_fly": false, "special_type": 0, "speed": 2, "fly_over_boxes": false, "template": "Ship/Turtle0", "name_vn": "Rùa chậm"}
		AssetEnums.EShipId.SHIP_TURTLE1:
			return {"ship_id": ship_id, "move_type": 1, "can_fly": false, "special_type": 0, "speed": 9, "fly_over_boxes": false, "template": "Ship/Turtle1", "name_vn": "Rùa siêu tốc"}
		AssetEnums.EShipId.SHIP_AIRSHIP_BROKEN:
			return {"ship_id": ship_id, "move_type": 2, "can_fly": true, "special_type": 1, "speed": 2, "fly_over_boxes": true, "template": "Ship/AirshipBroken", "name_vn": "Đĩa bay hỏng"}
		AssetEnums.EShipId.SHIP_OCTOPUS0:
			return {"ship_id": ship_id, "move_type": 1, "can_fly": false, "special_type": 0, "speed": 2, "fly_over_boxes": false, "template": "Ship/Octopus0", "name_vn": "Bạch tuộc chậm"}
		AssetEnums.EShipId.SHIP_OCTOPUS1:
			return {"ship_id": ship_id, "move_type": 1, "can_fly": false, "special_type": 0, "speed": 9, "fly_over_boxes": false, "template": "Ship/Octopus1", "name_vn": "Bạch tuộc nhanh"}
		AssetEnums.EShipId.SHIP_RAIL_CAR:
			return {"ship_id": ship_id, "move_type": 1, "can_fly": false, "special_type": 0, "speed": 2, "fly_over_boxes": false, "template": "Ship/RailCar", "name_vn": "Xe ray"}
		AssetEnums.EShipId.SHIP_CHICKEN:
			return {"ship_id": ship_id, "move_type": 2, "can_fly": true, "special_type": 1, "speed": 10, "fly_over_boxes": true, "template": "Ship/Chicken", "name_vn": "Gà bay"}
		AssetEnums.EShipId.SHIP_KART, AssetEnums.EShipId.SHIP_KART_11:
			return {"ship_id": ship_id, "move_type": 1, "can_fly": false, "special_type": 4, "speed": 5, "fly_over_boxes": false, "template": "Ship/Kart", "name_vn": "Xe Kart"}
		AssetEnums.EShipId.SHIP_TANK:
			return {"ship_id": ship_id, "move_type": 1, "can_fly": false, "special_type": 5, "speed": 5, "fly_over_boxes": false, "template": "Ship/Tank", "name_vn": "Xe tăng"}
		AssetEnums.EShipId.SHIP_LARVA:
			return {"ship_id": ship_id, "move_type": 1, "can_fly": false, "special_type": 0, "speed": 5, "fly_over_boxes": false, "template": "Ship/Larva", "name_vn": "Sâu Larva"}
		AssetEnums.EShipId.SHIP_MON_S2_TANK:
			return {"ship_id": ship_id, "move_type": 1, "can_fly": false, "special_type": 5, "speed": 2, "fly_over_boxes": false, "template": "Ship/MonS2Tank", "name_vn": "Xe tăng S2"}
		AssetEnums.EShipId.SHIP_MON_S2_UPGRADE_TANK:
			return {"ship_id": ship_id, "move_type": 1, "can_fly": false, "special_type": 5, "speed": 7, "fly_over_boxes": false, "template": "Ship/MonS2UpgradeTank", "name_vn": "Xe tăng nâng cấp"}
		AssetEnums.EShipId.SHIP_SHARK:
			return {"ship_id": ship_id, "move_type": 1, "can_fly": false, "special_type": 6, "speed": 7, "fly_over_boxes": false, "template": "Ship/Shark", "name_vn": "Cá mập"}
		_:
			return {"ship_id": ship_id, "move_type": 1, "can_fly": false, "special_type": 0, "speed": 5, "fly_over_boxes": false, "template": "Ship/Owl", "name_vn": "Thú cưỡi"}


static func get_ship_spec(ship_id: int) -> Dictionary:
	ensure_item_attr_loaded()
	if _ship_specs.has(ship_id):
		return (_ship_specs[ship_id] as Dictionary).duplicate()
	return _get_default_ship_spec(ship_id)


static func _make_spec(code: int, grp: int, charges: int, p3: int, p4: int, p5: int, p6: int, tpl: String, vn: String) -> Dictionary:
	return {
		"code": code,
		"group": grp,
		"charges": charges,
		"p3": p3,
		"p4": p4,
		"p5": p5,
		"p6": p6,
		"template": tpl,
		"name_vn": vn,
	}


static func _infer_vn_name(grp: int, p3: int, p5: int, tpl: String) -> String:
	match grp:
		GRP_MOUNT:
			return str(get_ship_spec(p3).get("name_vn", "Thú cưỡi"))
		GRP_MONSTER_STOP:
			return "Đóng băng quái"
		GRP_TRAP:
			match p3:
				TRAP_BOND_SLOW: return "Keo/Mạng nhện"
				TRAP_CLAMP_LOCK: return "Bẫy kẹp"
				TRAP_BANANA_SLIP: return "Vỏ chuối"
				TRAP_PUSHPIN_POP: return "Đinh bẫy"
				_: return "Bẫy"
		GRP_SHIP_UPGRADE:
			if p3 == AssetEnums.EShipId.SHIP_AIRSHIP:
				return "Sửa đĩa bay"
			if p3 == AssetEnums.EShipId.SHIP_TURTLE1:
				return "Sửa rùa (Lon)"
			if p3 == AssetEnums.EShipId.SHIP_MON_S2_UPGRADE_TANK:
				return "Sửa xe tăng"
			return "Nâng cấp thú"
		GRP_SHIP_MOTOR:
			return "Động cơ xe"
		GRP_DART:
			return "Phi tiêu"
		GRP_OXYGEN:
			return "Bình Oxy"
		GRP_NEEDLE, GRP_CP_NEEDLE, GRP_SJ_NEEDLE:
			return "Kim"
		GRP_SCANNER:
			return "Radar soi đồ"
		GRP_POTION:
			return "Thuốc giải"
		GRP_SPRING:
			return "Bàn nhảy"
		GRP_DRILL:
			return "Máy khoan"
		GRP_RADIO_BOMB:
			return "Bom điều khiển"
		GRP_SHIELD:
			return "Khiên"
		GRP_TEAM_SHIELD:
			return "Khiên đồng đội"
		GRP_AUTO_SHIELD, GRP_COUPLE_AUTO_SHIELD:
			return "Khiên tự động"
		GRP_SENSOR_MINE:
			return "Mìn cảm biến"
		GRP_SNOW_SENSOR:
			return "Mìn tuyết"
		GRP_NITRO:
			return "Nitro tăng tốc"
		GRP_ENERGY:
			return "Bình năng lượng"
		GRP_HOLLOW_BOMB:
			return "Bom tàng hình"
		GRP_COOKIE_ROLLER:
			return "Bánh trượt"
		GRP_FAKE_HEDGEHOG:
			return "Nhím giả"
		GRP_SUPER_HEDGEHOG:
			return "Siêu nhím"
		GRP_RESCUE_COIN:
			return "Xu cứu viện"
		GRP_GINSENG:
			return "Vạn niên sâm" if p5 >= 1 else "Nhân sâm"
		GRP_RESURRECTION:
			return "Hồi sinh"
		GRP_RPG_STRENGTH:
			return "Thuốc lực RPG"
		GRP_JAVELIN:
			return "Lao phóng"
		GRP_SKILL_BOMB:
			if p3 == 1 or p3 == 4:
				return "Bom hạt nhân"
			if p3 == 2:
				return "Bom chữ thập"
			if p3 == 3:
				return "Cầu tuyết lớn"
			return "Bom kỹ năng"
		GRP_FAST_CAST:
			return "Bom nổ nhanh"
		GRP_HC_HINT:
			return "Gợi ý soi đồ"
		_:
			return tpl.get_file() if not tpl.is_empty() else "Vật phẩm"


# Resolves ANY of the 269 AssetEnums.EItemCode entries to its exact effect group & parameters.
static func get_item_spec(item_code: int) -> Dictionary:
	ensure_item_attr_loaded()
	if _custom_specs.has(item_code):
		return (_custom_specs[item_code] as Dictionary).duplicate()

	# Group 2: Rideable mounts (34..49)
	if item_code >= AssetEnums.EItemCode.ITEM_AIRSHIP and item_code <= AssetEnums.EItemCode.ITEM_SHARK:
		var ship_map: Dictionary = {
			AssetEnums.EItemCode.ITEM_AIRSHIP: AssetEnums.EShipId.SHIP_AIRSHIP,
			AssetEnums.EItemCode.ITEM_OWL: AssetEnums.EShipId.SHIP_OWL,
			AssetEnums.EItemCode.ITEM_TURTLE0: AssetEnums.EShipId.SHIP_TURTLE0,
			AssetEnums.EItemCode.ITEM_TURTLE1: AssetEnums.EShipId.SHIP_TURTLE1,
			AssetEnums.EItemCode.ITEM_AIRSHIP_BROKEN: AssetEnums.EShipId.SHIP_AIRSHIP_BROKEN,
			AssetEnums.EItemCode.ITEM_OCTOPUS0: AssetEnums.EShipId.SHIP_OCTOPUS0,
			AssetEnums.EItemCode.ITEM_OCTOPUS1: AssetEnums.EShipId.SHIP_OCTOPUS1,
			AssetEnums.EItemCode.ITEM_RAIL_CAR: AssetEnums.EShipId.SHIP_RAIL_CAR,
			AssetEnums.EItemCode.ITEM_CHICKEN: AssetEnums.EShipId.SHIP_CHICKEN,
			AssetEnums.EItemCode.ITEM_KART: AssetEnums.EShipId.SHIP_KART_11,
			AssetEnums.EItemCode.ITEM_KART_Item_ItemKart0: AssetEnums.EShipId.SHIP_KART_11,
			AssetEnums.EItemCode.ITEM_TANK: AssetEnums.EShipId.SHIP_TANK,
			AssetEnums.EItemCode.ITEM_LARVA: AssetEnums.EShipId.SHIP_LARVA,
			AssetEnums.EItemCode.ITEM_WATER_TANK1: AssetEnums.EShipId.SHIP_MON_S2_TANK,
			AssetEnums.EItemCode.ITEM_WATER_TANK2: AssetEnums.EShipId.SHIP_MON_S2_UPGRADE_TANK,
			AssetEnums.EItemCode.ITEM_SHARK: AssetEnums.EShipId.SHIP_SHARK,
		}
		var sid: int = int(ship_map.get(item_code, AssetEnums.EShipId.SHIP_OWL))
		var sspec: Dictionary = get_ship_spec(sid)
		return _make_spec(item_code, GRP_MOUNT, 0, sid, 0, 0, 0, str(sspec["template"]), str(sspec["name_vn"]))

	match item_code:
		# Group 3: Monster stop
		AssetEnums.EItemCode.ITEM_MONSTER_STOP:
			return _make_spec(item_code, GRP_MONSTER_STOP, 1, 1, 0, 0, 0, "Item/MonsterStop", "Đóng băng quái")

		# Group 11: Deployable Traps (Bond/Slow Web, Clamp Trap, Banana, Pushpin)
		AssetEnums.EItemCode.ITEM_BOND:
			return _make_spec(item_code, GRP_TRAP, 3, TRAP_BOND_SLOW, 0, 0, 1, "Item/Bond", "Keo/Mạng nhện")
		AssetEnums.EItemCode.ITEM_TRAP:
			return _make_spec(item_code, GRP_TRAP, 2, TRAP_CLAMP_LOCK, 1, 1, 0, "Item/Trap", "Bẫy kẹp")
		AssetEnums.EItemCode.ITEM_PUSHPIN:
			return _make_spec(item_code, GRP_TRAP, 3, TRAP_PUSHPIN_POP, 0, 1, 1, "Item/Pushpin", "Đinh bẫy")
		AssetEnums.EItemCode.ITEM_BANANA00:
			return _make_spec(item_code, GRP_TRAP, 1, TRAP_BANANA_SLIP, 0, 0, 1, "Item/Banana00", "Vỏ chuối")
		AssetEnums.EItemCode.ITEM_BANANA01:
			return _make_spec(item_code, GRP_TRAP, 2, TRAP_BANANA_SLIP, 0, 0, 1, "Item/Banana01", "Vỏ chuối")
		AssetEnums.EItemCode.ITEM_BANANA02:
			return _make_spec(item_code, GRP_TRAP, 3, TRAP_BANANA_SLIP, 0, 0, 1, "Item/Banana02", "Vỏ chuối")
		AssetEnums.EItemCode.ITEM_BANANA03:
			return _make_spec(item_code, GRP_TRAP, 8, TRAP_BANANA_SLIP, 0, 0, 1, "Item/Banana03", "Vỏ chuối")

		# Group 12: Mount Repair / Upgrade (Spanner -> Airship, Can -> Turtle/Octopus, MonS2Spanner -> Tank)
		AssetEnums.EItemCode.ITEM_SPANNER, AssetEnums.EItemCode.ITEM_SPANNER_FD:
			return _make_spec(item_code, GRP_SHIP_UPGRADE, 1, AssetEnums.EShipId.SHIP_AIRSHIP, AssetEnums.EShipId.SHIP_AIRSHIP_BROKEN, 0, 0, "Item/Spanner", "Sửa đĩa bay")
		AssetEnums.EItemCode.ITEM_MON_S2_SPANNER:
			return _make_spec(item_code, GRP_SHIP_UPGRADE, 3, AssetEnums.EShipId.SHIP_MON_S2_UPGRADE_TANK, AssetEnums.EShipId.SHIP_MON_S2_TANK, 0, 0, "Item/MonS2Spanner", "Sửa xe tăng")
		AssetEnums.EItemCode.ITEM_CAN, AssetEnums.EItemCode.ITEM_CAN_FD, AssetEnums.EItemCode.ITEM_CAN_G, AssetEnums.EItemCode.ITEM_CAN_C:
			return _make_spec(item_code, GRP_SHIP_UPGRADE, 1, AssetEnums.EShipId.SHIP_TURTLE1, AssetEnums.EShipId.SHIP_TURTLE0, AssetEnums.EShipId.SHIP_OCTOPUS1, AssetEnums.EShipId.SHIP_OCTOPUS0, "Item/Can", "Sửa rùa (Lon)")

		# Group 13: Engine Motor upgrade
		AssetEnums.EItemCode.ITEM_MOTOR, AssetEnums.EItemCode.ITEM_MOTOR_FD:
			return _make_spec(item_code, GRP_SHIP_MOTOR, 1, AssetEnums.EShipId.SHIP_RAIL_CAR, 9, 0, 0, "Item/Motor", "Động cơ xe")

		# Group 21: Dart
		AssetEnums.EItemCode.ITEM_DART, AssetEnums.EItemCode.ITEM_DART_C, AssetEnums.EItemCode.ITEM_DART_SP, AssetEnums.EItemCode.ITEM_DART_FD, AssetEnums.EItemCode.ITEM_WINNING_DART, AssetEnums.EItemCode.ITEM_WINNING_DART_C:
			return _make_spec(item_code, GRP_DART, 3, 0, 0, 0, 0, "Item/Dart", "Phi tiêu")

		# Group 22: Oxygen
		AssetEnums.EItemCode.ITEM_OXYGEN:
			return _make_spec(item_code, GRP_OXYGEN, 1, 0, 0, 0, 0, "Item/Oxygen", "Bình Oxy")

		# Group 23 / 45 / 46: All Needles
		AssetEnums.EItemCode.ITEM_NIDDLE, AssetEnums.EItemCode.ITEM_NEEDLE_G, AssetEnums.EItemCode.ITEM_NEEDLE_C, AssetEnums.EItemCode.ITEM_NEEDLE_SP, AssetEnums.EItemCode.ITEM_NEEDLE_FD, AssetEnums.EItemCode.ITEM_ITEM_NEEDLE_E, AssetEnums.EItemCode.ITEM_ITEM_NEEDLE_L, AssetEnums.EItemCode.ITEM_WINNING_NEEDLE, AssetEnums.EItemCode.ITEM_WINNING_NEEDLE_C, AssetEnums.EItemCode.ITEM_MON_S2_NIDDLE:
			return _make_spec(item_code, GRP_NEEDLE, 1, 0, 0, 0, 0, "Item/Niddle", "Kim")
		AssetEnums.EItemCode.ITEM_ITEM_NIDDLEPLUS:
			return _make_spec(item_code, GRP_NEEDLE, 2, 0, 0, 0, 1, "Item/ItemNiddleplus", "Kim x2")
		AssetEnums.EItemCode.ITEM_NEEDLE_RPG:
			return _make_spec(item_code, GRP_NEEDLE, 99, 0, 0, 0, 1000, "Item/NeedleRPG", "Kim RPG")
		AssetEnums.EItemCode.ITEM_ITEM_CP_NIDDLE:
			return _make_spec(item_code, GRP_CP_NEEDLE, 1, 0, 0, 0, 0, "Item/ItemCpNiddle", "Kim đôi")
		AssetEnums.EItemCode.ITEM_ITEM_SJNEEDLE1, AssetEnums.EItemCode.ITEM_ITEM_SJNEEDLE2, AssetEnums.EItemCode.ITEM_ITEM_SJNEEDLE3, AssetEnums.EItemCode.ITEM_ITEM_SJNEEDLE4, AssetEnums.EItemCode.ITEM_ITEM_SJNEEDLE5, AssetEnums.EItemCode.ITEM_ITEM_SJNEEDLE6, AssetEnums.EItemCode.ITEM_ITEM_SJNEEDLE7, AssetEnums.EItemCode.ITEM_ITEM_COKE_NEEDLE, AssetEnums.EItemCode.ITEM_ITEM_NEEDLE_BAZZI, AssetEnums.EItemCode.ITEM_ITEM_NEEDLE_MARID, AssetEnums.EItemCode.ITEM_ITEM_NEEDLE_UNI:
			return _make_spec(item_code, GRP_SJ_NEEDLE, 1, 0, 0, 0, 0, "Item/Niddle", "Kim đặc biệt")

		# Group 24: Scanner / Radar
		AssetEnums.EItemCode.ITEM_SCANNER, AssetEnums.EItemCode.ITEM_SCANNER_FD, AssetEnums.EItemCode.ITEM_WINNING_SCANNER, AssetEnums.EItemCode.ITEM_WINNING_SCANNER_C:
			return _make_spec(item_code, GRP_SCANNER, 1, 0, 0, 0, 0, "Item/Scanner", "Radar soi đồ")

		# Group 25: Potion (cleanse curses)
		AssetEnums.EItemCode.ITEM_POTION, AssetEnums.EItemCode.ITEM_POTION_FD:
			return _make_spec(item_code, GRP_POTION, 3, 0, 0, 0, 0, "Item/Potion", "Thuốc giải")

		# Group 26: Spring (Bàn nhảy)
		AssetEnums.EItemCode.ITEM_SPRING, AssetEnums.EItemCode.ITEM_SPRING_G, AssetEnums.EItemCode.ITEM_SPRING_C, AssetEnums.EItemCode.ITEM_SPRING_SP, AssetEnums.EItemCode.ITEM_SPRING_FD, AssetEnums.EItemCode.ITEM_WINNING_SPRING, AssetEnums.EItemCode.ITEM_WINNING_SPRING_C:
			return _make_spec(item_code, GRP_SPRING, 3, 0, 0, 0, 0, "Item/Spring", "Bàn nhảy")

		# Group 27: Drill (Máy khoan phá hộp)
		AssetEnums.EItemCode.ITEM_DRILL:
			return _make_spec(item_code, GRP_DRILL, 3, 0, 0, 0, 0, "Item/Drill", "Máy khoan")
		AssetEnums.EItemCode.ITEM_DRILL_RPG:
			return _make_spec(item_code, GRP_DRILL, 4, 0, 0, 0, 0, "Item/DrillRPG", "Máy khoan RPG")

		# Group 28: Radio / Remote Bomb (Bom điều khiển)
		AssetEnums.EItemCode.ITEM_RADIO_BOMB, AssetEnums.EItemCode.ITEM_RADIO_BOMB_G:
			return _make_spec(item_code, GRP_RADIO_BOMB, 3, 0, 0, 0, 0, "Item/RadioBomb", "Bom điều khiển")

		# Group 29 / 51 / 53 / 54: Shields
		AssetEnums.EItemCode.ITEM_SHIELD, AssetEnums.EItemCode.ITEM_SHIELD_C, AssetEnums.EItemCode.ITEM_SHIELD_SP, AssetEnums.EItemCode.ITEM_SHIELD_FD, AssetEnums.EItemCode.ITEM_SHIELD_E, AssetEnums.EItemCode.ITEM_SHIELD_L, AssetEnums.EItemCode.ITEM_WINNING_SHIELD, AssetEnums.EItemCode.ITEM_WINNING_SHIELD_C:
			return _make_spec(item_code, GRP_SHIELD, 2, 2000, 1000, 0, 0, "Item/Shield", "Khiên")
		AssetEnums.EItemCode.ITEM_SHIELDPLUS:
			return _make_spec(item_code, GRP_SHIELD, 3, 2000, 1000, 0, 1, "Item/Shieldplus", "Khiên x3")
		AssetEnums.EItemCode.ITEM_TEAM_SHIELD, AssetEnums.EItemCode.ITEM_TEAM_SHIELD_C:
			return _make_spec(item_code, GRP_TEAM_SHIELD, 1, 5000, 1000, 0, 0, "Item/TeamShield", "Khiên đồng đội")
		AssetEnums.EItemCode.ITEM_ITEM_AUTO_SHIELD, AssetEnums.EItemCode.ITEM_ITEM_AUTO_SHIELD_C:
			return _make_spec(item_code, GRP_AUTO_SHIELD, 2, 2000, 1000, 0, 0, "Item/ItemAutoShield", "Khiên tự động")
		AssetEnums.EItemCode.ITEM_ITEM_COUPLE_AUTO_SHIELD:
			return _make_spec(item_code, GRP_COUPLE_AUTO_SHIELD, 1, 2000, 1000, 0, 0, "Item/ItemCoupleAutoShield", "Khiên đôi tự động")

		# Group 30 / 52: Proximity Sensor Mines
		AssetEnums.EItemCode.ITEM_SENSOR, AssetEnums.EItemCode.ITEM_SENSOR_G, AssetEnums.EItemCode.ITEM_SENSOR_C, AssetEnums.EItemCode.ITEM_SENSOR_SP, AssetEnums.EItemCode.ITEM_SENSOR_FD, AssetEnums.EItemCode.ITEM_WINNING_SENSOR, AssetEnums.EItemCode.ITEM_WINNING_SENSOR_C:
			return _make_spec(item_code, GRP_SENSOR_MINE, 6, 30000, 5000, 0, 0, "Item/Sensor", "Mìn cảm biến")
		AssetEnums.EItemCode.ITEM_ITEM_SNOW_SENSOR, AssetEnums.EItemCode.ITEM_ITEM_SNOW_SENSOR_C:
			return _make_spec(item_code, GRP_SNOW_SENSOR, 6, 30000, 5000, 0, 0, "Item/ItemSnowSensor", "Mìn tuyết")

		# Group 31 / 34: Nitro / Cookie Roller speed burst
		AssetEnums.EItemCode.ITEM_NITRO, AssetEnums.EItemCode.ITEM_NITRO_FD:
			return _make_spec(item_code, GRP_NITRO, 3, 0, 0, 0, 0, "Item/Nitro", "Nitro tăng tốc")
		AssetEnums.EItemCode.ITEM_COOKIE_ROLLER:
			return _make_spec(item_code, GRP_COOKIE_ROLLER, 1, 0, 0, 0, 0, "Item/CookieRoller", "Bánh trượt")

		# Group 32: Energy
		AssetEnums.EItemCode.ITEM_ITEM_ENERGY, AssetEnums.EItemCode.ITEM_ITEM_ENERGY_FD:
			return _make_spec(item_code, GRP_ENERGY, 1, 0, 0, 0, 0, "Item/ItemEnergy", "Bình năng lượng")

		# Group 33: Hollow (Stealth) Bomb
		AssetEnums.EItemCode.ITEM_HOLLOW_BOMB:
			return _make_spec(item_code, GRP_HOLLOW_BOMB, 3, 16, 0, 0, 0, "Item/HollowBomb", "Bom tàng hình")

		# Group 41 / 42: Hedgehogs
		AssetEnums.EItemCode.ITEM_FAKE_HEDGEHOG, AssetEnums.EItemCode.ITEM_FAKE_HEDGEHOG_FD:
			return _make_spec(item_code, GRP_FAKE_HEDGEHOG, 10, 0, 0, 0, 0, "Item/FakeHedgehog", "Nhím giả")
		AssetEnums.EItemCode.ITEM_SUPER_HEDGEHOG, AssetEnums.EItemCode.ITEM_SUPER_HEDGEHOG_FD:
			return _make_spec(item_code, GRP_SUPER_HEDGEHOG, 1, 0, 0, 0, 0, "Item/SuperHedgehog", "Siêu nhím")

		# Group 47: Rescue Coin
		AssetEnums.EItemCode.ITEM_ITEM_RESCUE_COIN, AssetEnums.EItemCode.ITEM_ITEM_RESCUE_COIN_C, AssetEnums.EItemCode.ITEM_ITEM_RESCUE_COIN_SP, AssetEnums.EItemCode.ITEM_ITEM_RESCUE_COIN_RPG, AssetEnums.EItemCode.ITEM_ITEM_RESCUE_COIN_E, AssetEnums.EItemCode.ITEM_ITEM_RESCUE_COIN_L:
			return _make_spec(item_code, GRP_RESCUE_COIN, 1, 0, 0, 0, 0, "Item/ItemRescueCoin", "Xu cứu viện")

		# Group 48: Wild Ginseng (p5=0 -> 10s) & Myriad Ginseng (p5=1 -> 18s)
		AssetEnums.EItemCode.ITEM_ITEM_WILD_GINSENG, AssetEnums.EItemCode.ITEM_ITEM_WILD_GINSENG_C, AssetEnums.EItemCode.ITEM_ITEM_WILD_GINSENG_SP, AssetEnums.EItemCode.ITEM_ITEM_WILD_GINSENG_FD, AssetEnums.EItemCode.ITEM_ITEM_WILD_GINSENG_RPG, AssetEnums.EItemCode.ITEM_ITEM_WILD_GINSENG_E, AssetEnums.EItemCode.ITEM_ITEM_WILD_GINSENG_L:
			return _make_spec(item_code, GRP_GINSENG, 1, 0, 0, 0, 0, "Item/ItemWildGinseng", "Nhân sâm")
		AssetEnums.EItemCode.ITEM_ITEM_MYRIAD_GINSENG, AssetEnums.EItemCode.ITEM_ITEM_MYRIAD_GINSENG_C:
			return _make_spec(item_code, GRP_GINSENG, 1, 0, 0, 1, 0, "Item/ItemMyriadGinseng", "Vạn niên sâm")

		# Group 49: Resurrection
		AssetEnums.EItemCode.ITEM_RESURRECTION_ITEM, AssetEnums.EItemCode.ITEM_RESURRECTION_ITEM_AIBATTLE, AssetEnums.EItemCode.ITEM_RESURRECTION_ITEM_RPG:
			return _make_spec(item_code, GRP_RESURRECTION, 1, 0, 0, 0, 0, "Item/ResurrectionItem", "Hồi sinh")

		# Group 50: RPG Strength Potions
		AssetEnums.EItemCode.ITEM_ITEM_STRENGTH_POTION_RPGTYPE1_LV1:
			return _make_spec(item_code, GRP_RPG_STRENGTH, 3, 250, 0, 0, 17000, "Item/ItemStrengthPotionRPGType1Lv1", "Thuốc lực Lv1")
		AssetEnums.EItemCode.ITEM_ITEM_STRENGTH_POTION_RPGTYPE1_LV2:
			return _make_spec(item_code, GRP_RPG_STRENGTH, 3, 350, 0, 0, 17000, "Item/ItemStrengthPotionRPGType1Lv2", "Thuốc lực Lv2")
		AssetEnums.EItemCode.ITEM_ITEM_STRENGTH_POTION_RPGTYPE1_LV3:
			return _make_spec(item_code, GRP_RPG_STRENGTH, 3, 500, 0, 0, 17000, "Item/ItemStrengthPotionRPGType1Lv3", "Thuốc lực Lv3")
		AssetEnums.EItemCode.ITEM_ITEM_STRENGTH_POTION_RPGTYPE1_LV4:
			return _make_spec(item_code, GRP_RPG_STRENGTH, 3, 700, 0, 0, 17000, "Item/ItemStrengthPotionRPGType1Lv4", "Thuốc lực Lv4")
		AssetEnums.EItemCode.ITEM_ITEM_STRENGTH_POTION_RPGTYPE2_LV1:
			return _make_spec(item_code, GRP_RPG_STRENGTH, 3, 0, 50, 0, 100, "Item/ItemStrengthPotionRPGType2Lv1", "Thuốc lực II")

		# Group 55: Javelin
		AssetEnums.EItemCode.ITEM_ITEM_JAVELIN:
			return _make_spec(item_code, GRP_JAVELIN, 3, 50, 65, 0, 0, "Item/ItemJavelin", "Lao phóng")

		# Group 60: Skill Bombs
		AssetEnums.EItemCode.ITEM_SKILL_DIR_BOMB:
			return _make_spec(item_code, GRP_SKILL_BOMB, 1, 0, 0, 0, 0, "Item/SkillDirBomb", "Bom thẳng")
		AssetEnums.EItemCode.ITEM_SKILL_NUCLEAR, AssetEnums.EItemCode.ITEM_MON_S2_SKILL_NUCLEAR:
			return _make_spec(item_code, GRP_SKILL_BOMB, 2, 1, 0, 0, 0, "Item/SkillNuclear", "Bom hạt nhân")
		AssetEnums.EItemCode.ITEM_SKILL_CROSS_BOMB:
			return _make_spec(item_code, GRP_SKILL_BOMB, 3, 2, 0, 0, 0, "Item/SkillCrossBomb", "Bom chữ thập")
		AssetEnums.EItemCode.ITEM_ITEM_BIG_SNOW_BALL, AssetEnums.EItemCode.ITEM_ITEM_BIG_SNOW_BALL_Item_SnowBigBall:
			return _make_spec(item_code, GRP_SKILL_BOMB, 3, 3, 0, 0, 0, "Item/ItemBigSnowBall", "Cầu tuyết lớn")

		# Group 113: Fast Cast
		AssetEnums.EItemCode.ITEM_ITEM_FAST_CAST:
			return _make_spec(item_code, GRP_FAST_CAST, 1, 0, 0, 0, 0, "Item/ItemFastCast", "Bom nổ nhanh")

		# Group 1000: Hidden Catch Hint / Radar reveal
		AssetEnums.EItemCode.ITEM_HCHINT:
			return _make_spec(item_code, GRP_HC_HINT, 1, 0, 0, 0, 0, "Item/HCHint", "Gợi ý soi đồ")

		# Group 1: Passive stats, curses, and instant buffs (fallback when item_attr.json is absent)
		AssetEnums.EItemCode.ITEM_BOMB:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 1, 0, 0, 0, "Item/Bomb", "Bóng nước")
		AssetEnums.EItemCode.ITEM_FIRE:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 2, 0, 0, 0, "Item/Fire", "Thuốc nổ")
		AssetEnums.EItemCode.ITEM_ROLLER:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 3, 0, 0, 0, "Item/Roller", "Giày trượt")
		AssetEnums.EItemCode.ITEM_SHOE:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 4, 0, 0, 0, "Item/Shoe", "Giày đá bóng")
		AssetEnums.EItemCode.ITEM_PUNCH:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 5, 0, 0, 0, "Item/Punch", "Găng tay ném")
		AssetEnums.EItemCode.ITEM_MAX_POWER:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 6, 0, 0, 0, "Item/MaxPower", "Lửa tối đa")
		AssetEnums.EItemCode.ITEM_HOLLOW:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 7, 0, 0, 0, "Item/Hollow", "Tàng hình")
		AssetEnums.EItemCode.ITEM_SKELETON0:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 8, 0, 0, 0, "Item/Skeleton0", "Đầu lâu chậm")
		AssetEnums.EItemCode.ITEM_SKELETON1:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 9, 0, 0, 0, "Item/Skeleton1", "Đầu lâu khóa bom")
		AssetEnums.EItemCode.ITEM_MOON_WALK:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 10, 0, 0, 0, "Item/MoonWalk", "Đi giật lùi")
		AssetEnums.EItemCode.ITEM_SUPER_MAN:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 11, 0, 0, 0, "Item/SuperMan", "Siêu nhân")
		AssetEnums.EItemCode.ITEM_GREEN_DEVIL:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 12, 0, 0, 0, "Item/GreenDevil", "Mặt quỷ xanh")
		AssetEnums.EItemCode.ITEM_RANDOM_BOX:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 13, 0, 0, 0, "Item/RandomBox", "Hộp bí ẩn")
		AssetEnums.EItemCode.ITEM_LIFE_ITEM:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 14, 0, 0, 0, "Item/LifeItem", "Mạng sống")
		AssetEnums.EItemCode.ITEM_RED_DEVIL:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 4, 15, 0, 0, "Item/RedDevil", "Mặt quỷ đỏ")
		AssetEnums.EItemCode.ITEM_SKATE:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 15, 0, 0, 0, "Item/Skate", "Ván trượt")
		AssetEnums.EItemCode.ITEM_MASK:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 19, 0, 0, 0, "Item/Mask", "Mặt nạ tàng hình")
		AssetEnums.EItemCode.ITEM_BLACK_DEVIL:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 0, 0, 0, 0, "Item/BlackDevil", "Mặt quỷ tím")
		AssetEnums.EItemCode.ITEM_SUPER_STAR:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 0, 0, 0, 0, "Item/SuperStar", "Siêu sao")
		AssetEnums.EItemCode.ITEM_CLONE_BOMBER:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 28, 0, 0, 0, "Item/CloneBomber", "Phân thân")
		AssetEnums.EItemCode.ITEM_LIQUID_MEDICINE:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 25, 0, 0, 0, "Item/LiquidMedicine", "Thuốc giải")

		_:
			return {}


static func is_active_group(grp: int) -> bool:
	match grp:
		GRP_MONSTER_STOP, GRP_TRAP, GRP_SHIP_UPGRADE, GRP_SHIP_MOTOR, \
		GRP_DART, GRP_OXYGEN, GRP_NEEDLE, GRP_SCANNER, GRP_POTION, GRP_SPRING, \
		GRP_DRILL, GRP_RADIO_BOMB, GRP_SHIELD, GRP_SENSOR_MINE, GRP_NITRO, \
		GRP_ENERGY, GRP_HOLLOW_BOMB, GRP_COOKIE_ROLLER, GRP_FAKE_HEDGEHOG, \
		GRP_SUPER_HEDGEHOG, GRP_CP_NEEDLE, GRP_SJ_NEEDLE, GRP_RESCUE_COIN, \
		GRP_GINSENG, GRP_RESURRECTION, GRP_RPG_STRENGTH, GRP_TEAM_SHIELD, \
		GRP_SNOW_SENSOR, GRP_AUTO_SHIELD, GRP_COUPLE_AUTO_SHIELD, GRP_JAVELIN, \
		GRP_SKILL_BOMB, GRP_FAST_CAST, GRP_HC_HINT:
			return true
		_:
			return false


static func is_active_usable_item(item_code: int) -> bool:
	var spec: Dictionary = get_item_spec(item_code)
	if spec.is_empty():
		return false
	return is_active_group(int(spec.get("group", 0)))


static func is_mount_item(item_code: int) -> bool:
	var spec: Dictionary = get_item_spec(item_code)
	return not spec.is_empty() and int(spec.get("group", 0)) == GRP_MOUNT


static func is_needle_group(grp: int) -> bool:
	return grp == GRP_NEEDLE or grp == GRP_CP_NEEDLE or grp == GRP_SJ_NEEDLE


static func is_auto_shield_group(grp: int) -> bool:
	return grp == GRP_AUTO_SHIELD or grp == GRP_COUPLE_AUTO_SHIELD


static func resolve_code_from_string(item_name: String) -> int:
	var lower: String = item_name.strip_edges().to_lower()
	if lower.is_empty():
		return -1
	if "niddleplus" in lower or "needleplus" in lower:
		return AssetEnums.EItemCode.ITEM_ITEM_NIDDLEPLUS
	if "cokeneedle" in lower or "coke_needle" in lower:
		return AssetEnums.EItemCode.ITEM_ITEM_COKE_NEEDLE
	if "cpniddle" in lower or "cp_niddle" in lower:
		return AssetEnums.EItemCode.ITEM_ITEM_CP_NIDDLE
	if "shieldplus" in lower:
		return AssetEnums.EItemCode.ITEM_SHIELDPLUS
	if "coupleautoshield" in lower or "couple_auto_shield" in lower:
		return AssetEnums.EItemCode.ITEM_ITEM_COUPLE_AUTO_SHIELD
	if "autoshield" in lower or "auto_shield" in lower:
		return AssetEnums.EItemCode.ITEM_ITEM_AUTO_SHIELD
	if "teamshield" in lower or "team_shield" in lower:
		return AssetEnums.EItemCode.ITEM_TEAM_SHIELD
	if "shield" in lower or "itemarmor" in lower or "armor" in lower:
		return AssetEnums.EItemCode.ITEM_SHIELD
	if "myriad" in lower:
		return AssetEnums.EItemCode.ITEM_ITEM_MYRIAD_GINSENG
	if "ginseng" in lower:
		return AssetEnums.EItemCode.ITEM_ITEM_WILD_GINSENG
	if "spring" in lower:
		return AssetEnums.EItemCode.ITEM_SPRING
	if "javelin" in lower:
		return AssetEnums.EItemCode.ITEM_ITEM_JAVELIN
	if "dart" in lower:
		return AssetEnums.EItemCode.ITEM_DART
	if "bond" in lower or "web" in lower:
		return AssetEnums.EItemCode.ITEM_BOND
	if "banana" in lower:
		return AssetEnums.EItemCode.ITEM_BANANA00
	if "pushpin" in lower:
		return AssetEnums.EItemCode.ITEM_PUSHPIN
	if "trap" in lower:
		return AssetEnums.EItemCode.ITEM_TRAP
	if "radio" in lower or "remote" in lower:
		return AssetEnums.EItemCode.ITEM_RADIO_BOMB
	if "snowsensor" in lower or "snow_sensor" in lower:
		return AssetEnums.EItemCode.ITEM_ITEM_SNOW_SENSOR
	if "sensor" in lower:
		return AssetEnums.EItemCode.ITEM_SENSOR
	if "spanner" in lower:
		return AssetEnums.EItemCode.ITEM_SPANNER
	if "can" in lower and not "scanner" in lower:
		return AssetEnums.EItemCode.ITEM_CAN
	if "motor" in lower:
		return AssetEnums.EItemCode.ITEM_MOTOR
	if "drill" in lower:
		return AssetEnums.EItemCode.ITEM_DRILL
	if "scanner" in lower:
		return AssetEnums.EItemCode.ITEM_SCANNER
	if "nitro" in lower:
		return AssetEnums.EItemCode.ITEM_NITRO
	if "cookieroller" in lower or "cookie_roller" in lower:
		return AssetEnums.EItemCode.ITEM_COOKIE_ROLLER
	if "itemenergy" in lower or "energy" in lower:
		return AssetEnums.EItemCode.ITEM_ITEM_ENERGY
	if "fastcast" in lower or "fast_cast" in lower:
		return AssetEnums.EItemCode.ITEM_ITEM_FAST_CAST
	if "hollowbomb" in lower or "hollow_bomb" in lower:
		return AssetEnums.EItemCode.ITEM_HOLLOW_BOMB
	if "oxygen" in lower:
		return AssetEnums.EItemCode.ITEM_OXYGEN
	if "airshipbroken" in lower or "airship_broken" in lower:
		return AssetEnums.EItemCode.ITEM_AIRSHIP_BROKEN
	if "airship" in lower:
		return AssetEnums.EItemCode.ITEM_AIRSHIP
	if "turtle1" in lower:
		return AssetEnums.EItemCode.ITEM_TURTLE1
	if "turtle" in lower:
		return AssetEnums.EItemCode.ITEM_TURTLE0
	if "owl" in lower:
		return AssetEnums.EItemCode.ITEM_OWL
	if "octopus1" in lower:
		return AssetEnums.EItemCode.ITEM_OCTOPUS1
	if "octopus" in lower:
		return AssetEnums.EItemCode.ITEM_OCTOPUS0
	if "railcar" in lower or "rail_car" in lower:
		return AssetEnums.EItemCode.ITEM_RAIL_CAR
	if "shark" in lower:
		return AssetEnums.EItemCode.ITEM_SHARK
	if "niddle" in lower or "needle" in lower:
		return AssetEnums.EItemCode.ITEM_NIDDLE
	if "nuclear" in lower:
		return AssetEnums.EItemCode.ITEM_SKILL_NUCLEAR
	if "crossbomb" in lower or "cross_bomb" in lower:
		return AssetEnums.EItemCode.ITEM_SKILL_CROSS_BOMB
	if "dirbomb" in lower or "dir_bomb" in lower:
		return AssetEnums.EItemCode.ITEM_SKILL_DIR_BOMB
	if "bigsnowball" in lower or "big_snow_ball" in lower:
		return AssetEnums.EItemCode.ITEM_ITEM_BIG_SNOW_BALL
	if "superhedgehog" in lower or "super_hedgehog" in lower:
		return AssetEnums.EItemCode.ITEM_SUPER_HEDGEHOG
	if "fakehedgehog" in lower or "fake_hedgehog" in lower:
		return AssetEnums.EItemCode.ITEM_FAKE_HEDGEHOG
	if "resurrect" in lower:
		return AssetEnums.EItemCode.ITEM_RESURRECTION_ITEM
	if "rescue" in lower or "winningheart" in lower:
		return AssetEnums.EItemCode.ITEM_ITEM_RESCUE_COIN
	if "monsterstop" in lower or "monster_stop" in lower:
		return AssetEnums.EItemCode.ITEM_MONSTER_STOP
	if "potion" in lower and not "fluid" in lower and not "fire" in lower:
		return AssetEnums.EItemCode.ITEM_POTION
	if "superstar" in lower or "super_star" in lower:
		return AssetEnums.EItemCode.ITEM_SUPER_STAR
	if "super" in lower:
		return AssetEnums.EItemCode.ITEM_SUPER_MAN
	if "ultra" in lower or "max" in lower:
		return AssetEnums.EItemCode.ITEM_MAX_POWER
	if "fire" in lower or "fluid" in lower or "water" in lower:
		return AssetEnums.EItemCode.ITEM_FIRE
	if "skate" in lower:
		return AssetEnums.EItemCode.ITEM_SKATE
	if "roller" in lower or "speed" in lower:
		return AssetEnums.EItemCode.ITEM_ROLLER
	if "shoe" in lower or "kick" in lower:
		return AssetEnums.EItemCode.ITEM_SHOE
	if "punch" in lower or "glove" in lower:
		return AssetEnums.EItemCode.ITEM_PUNCH
	if "reddevil" in lower or "red_devil" in lower:
		return AssetEnums.EItemCode.ITEM_RED_DEVIL
	if "blackdevil" in lower or "black_devil" in lower or "purpledevil" in lower:
		return AssetEnums.EItemCode.ITEM_BLACK_DEVIL
	if "greendevil" in lower or "green_devil" in lower or "devil" in lower:
		return AssetEnums.EItemCode.ITEM_GREEN_DEVIL
	if "skeleton1" in lower:
		return AssetEnums.EItemCode.ITEM_SKELETON1
	if "skeleton" in lower:
		return AssetEnums.EItemCode.ITEM_SKELETON0
	if "moonwalk" in lower or "moon_walk" in lower:
		return AssetEnums.EItemCode.ITEM_MOON_WALK
	if "hollow" in lower:
		return AssetEnums.EItemCode.ITEM_HOLLOW
	if "mask" in lower or "camouflage" in lower:
		return AssetEnums.EItemCode.ITEM_MASK
	if "swimming" in lower or "goggle" in lower:
		return AssetEnums.EItemCode.ITEM_SWIMMING
	if "liquidmedicine" in lower or "medicine" in lower:
		return AssetEnums.EItemCode.ITEM_LIQUID_MEDICINE
	if "clover" in lower:
		return AssetEnums.EItemCode.ITEM_ITEM_CLOVER
	if "randombox" in lower or "random_box" in lower:
		return AssetEnums.EItemCode.ITEM_RANDOM_BOX
	if "clonebomber" in lower or "clone_bomber" in lower:
		return AssetEnums.EItemCode.ITEM_CLONE_BOMBER
	if "bomb" in lower or "ball" in lower or "bubble" in lower:
		return AssetEnums.EItemCode.ITEM_BOMB
	return -1


func add_item(item_code: int, charges_override: int = -1) -> int:
	var spec: Dictionary = get_item_spec(item_code)
	if spec.is_empty() or not is_active_usable_item(item_code):
		return -1
	var add_charges: int = charges_override if charges_override > 0 else maxi(int(spec.get("charges", 1)), 1)
	var grp: int = int(spec["group"])

	# Stack onto existing slot with identical code (or identical needle/shield group & same subtype).
	for i in range(MAX_BELT_SLOTS):
		if slots[i].is_empty():
			continue
		var cur: Dictionary = slots[i]
		if int(cur["code"]) == item_code or (is_needle_group(grp) and is_needle_group(int(cur["group"]))):
			cur["charges"] = mini(int(cur["charges"]) + add_charges, 99)
			return i

	# Insert into first empty slot.
	for i in range(MAX_BELT_SLOTS):
		if slots[i].is_empty():
			var entry: Dictionary = spec.duplicate()
			entry["charges"] = mini(add_charges, 99)
			slots[i] = entry
			return i

	# Belt full: replace currently selected slot.
	var rep: Dictionary = spec.duplicate()
	rep["charges"] = mini(add_charges, 99)
	slots[selected_slot] = rep
	return selected_slot


func get_slot(slot_idx: int) -> Dictionary:
	if slot_idx < 0 or slot_idx >= MAX_BELT_SLOTS:
		return {}
	return slots[slot_idx]


func find_slot_by_group(grp: int) -> int:
	for i in range(MAX_BELT_SLOTS):
		if not slots[i].is_empty() and int(slots[i]["group"]) == grp and int(slots[i]["charges"]) > 0:
			return i
	return -1


func find_needle_slot() -> int:
	for i in range(MAX_BELT_SLOTS):
		if not slots[i].is_empty() and is_needle_group(int(slots[i]["group"])) and int(slots[i]["charges"]) > 0:
			return i
	return -1


func find_auto_shield_slot() -> int:
	for i in range(MAX_BELT_SLOTS):
		if not slots[i].is_empty() and is_auto_shield_group(int(slots[i]["group"])) and int(slots[i]["charges"]) > 0:
			return i
	return -1


func count_charges_in_groups(groups: Array[int]) -> int:
	var total: int = 0
	for s: Dictionary in slots:
		if not s.is_empty() and groups.has(int(s["group"])):
			total += int(s["charges"])
	return total


func consume_slot(slot_idx: int, amount: int = 1) -> bool:
	if slot_idx < 0 or slot_idx >= MAX_BELT_SLOTS or slots[slot_idx].is_empty():
		return false
	var cur: int = int(slots[slot_idx]["charges"])
	if cur < amount:
		return false
	cur -= amount
	if cur <= 0:
		slots[slot_idx] = {}
	else:
		slots[slot_idx]["charges"] = cur
	return true


func format_belt_summary(key_labels: Array[String] = []) -> String:
	var parts: Array[String] = []
	for i in range(MAX_BELT_SLOTS):
		var klbl: String = key_labels[i] if i < key_labels.size() else str(i + 1)
		if slots[i].is_empty():
			parts.append("[%s] ---" % klbl)
		else:
			parts.append("[%s] %s x%d" % [klbl, str(slots[i]["name_vn"]), int(slots[i]["charges"])])
	return "  |  ".join(parts)


func format_belt_compact(key_labels: Array[String] = []) -> String:
	var parts: Array[String] = []
	for i in range(MAX_BELT_SLOTS):
		if slots[i].is_empty():
			continue
		var klbl: String = key_labels[i] if i < key_labels.size() else str(i + 1)
		parts.append("[%s]%s×%d" % [klbl, str(slots[i]["name_vn"]), int(slots[i]["charges"])])
	if parts.is_empty():
		return "(Chưa có đồ chủ động)"
	return "  ".join(parts)
