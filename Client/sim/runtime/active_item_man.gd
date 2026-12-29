# @c_ref: Godot runtime coordinator (no standalone C class); anchors sub_89CAC8 (normal), sub_89BDEA (special), sub_89EE86 (lookup), sub_89F3DE/sub_8C20A1 (drop LUT)
# @c_ref: DEFAULT_ITEM_ATTR_BASE_WEIGHTS verified 100% vs Drive fx/Attr/ItemAttr/item_attr.json (21 nonzero weights, sum=12925/32768)
class_name ActiveItemMan
extends RefCounted

const MAX_BELT_SLOTS: int = 6
const MAX_ITEM_BOX_SLOTS: int = 24
const PICKED_SLOT_IDX: int = -2

# Exact values[2] effect group codes from fx/Attr/ItemAttr (sub_89CAC8 / sub_89BDEA)
const GRP_STAT_PASSIVE: int = 1
const GRP_MOUNT: int = 2
const GRP_MONSTER_STOP: int = 3
const GRP_BASKET_SYS_MSG: int = 4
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
const GRP_COIN_97: int = 97
const GRP_COIN_99: int = 99
const GRP_COIN_103: int = 103
const GRP_SPECIAL_112: int = 112
const GRP_FAST_CAST: int = 113
const GRP_HC_HINT: int = 1000

# Group 11 deployable trap subtypes (values[3])
const TRAP_BOND_SLOW: int = 1     # Mạng nhện / keo dính làm chậm
const TRAP_CLAMP_LOCK: int = 2    # Bẫy kẹp trói chân / nhốt bóng
const TRAP_BANANA_SLIP: int = 3   # Vỏ chuối trượt
const TRAP_PUSHPIN_POP: int = 4   # Đinh bẫy chọc nổ / phá bóng

# Per-bomber item box: 24 slots matching CGOItemBox (0..7 cross, 8..23 four 2x2 corner blocks)
var slots: Array[Dictionary] = []
var unlocked_blocks: int = 0
var selected_slot: int = 0
# @c_ref: CGOBomber this[1776]/[1779]/[1782] (0x5975E8, 0x59AF45, 0x59C8C1, 0x5A3976)
# Separate 1-slot buffer for active items picked up on the map (replaces previous pickup).
var picked_item: Dictionary = {}
var display_suggested: bool = false

# Authentic ItemAttr values[0] base drop weights out of 32768 (0x8000) slots
# from fx/Attr/ItemAttr (sub_89F3DE / sub_8C20A1, sum = 12925 = 39.44% at item_drop_rate=100).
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
static var _enum_lookup_cache: Dictionary = {}


func _init() -> void:
	clear()


func get_max_slots() -> int:
	return 8 + clampi(unlocked_blocks, 0, 4) * 4


func clear() -> void:
	slots.clear()
	for _i in range(MAX_ITEM_BOX_SLOTS):
		slots.append({})
	selected_slot = 0
	picked_item = {}
	display_suggested = false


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
		var p7_v: int = int(vals[7]) if vals.size() >= 8 else 0
		_custom_specs[code] = {
			"code": code,
			"group": grp,
			"charges": int(vals[1]),
			"p3": int(vals[3]),
			"p4": int(vals[4]),
			"p5": int(vals[5]),
			"p6": int(vals[6]),
			"p7": p7_v,
			"template": tpl,
			"name_vn": _infer_vn_name(grp, int(vals[3]), int(vals[5]), tpl),
		}
		count += 1
	return count


static func _build_enum_item_lookup() -> Dictionary:
	if not _enum_lookup_cache.is_empty():
		return _enum_lookup_cache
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
		if norm_body.begins_with("item") and norm_body.length() > 4:
			var stripped_body: String = norm_body.substr(4)
			if not by_norm.has(stripped_body):
				by_norm[stripped_body] = cid
	_enum_lookup_cache = {"by_norm": by_norm, "idx_to_norm_key": idx_to_norm_key}
	return _enum_lookup_cache


static func _sync_from_resource_man(res_man: ItemResourceMan) -> Dictionary:
	_ship_specs.clear()
	_custom_specs.clear()
	_code_str_to_id.clear()
	_base_drop_weights.clear()
	_item_templates.clear()

	for sh: ShipAttr in res_man.ships:
		if sh == null or sh.ship_id <= 0:
			continue
		var def_vn: String = _get_ship_vn_name(sh.ship_id)
		var sdict: Dictionary = sh.to_dict(def_vn)
		sdict["type"] = sh.move_type
		_ship_specs[sh.ship_id] = sdict

	for it: ItemAttr in res_man.items:
		if it == null:
			continue
		var code: int = it.item_id
		var code_str: String = it.code.strip_edges()
		var tpl: String = it.template_name.strip_edges()
		var base_w: int = maxi(it.drop_rate, 0)
		if not code_str.is_empty():
			_code_str_to_id[code_str.to_lower()] = code
			var stripped: String = ItemResourceMan.strip_item_prefix(code_str).to_lower()
			if not stripped.is_empty() and not _code_str_to_id.has(stripped):
				_code_str_to_id[stripped] = code
		if not tpl.is_empty():
			_item_templates[code] = tpl
			var tpl_low: String = tpl.to_lower()
			if not _code_str_to_id.has(tpl_low):
				_code_str_to_id[tpl_low] = code
			var tpl_stripped: String = ItemResourceMan.strip_item_prefix(tpl).to_lower()
			if not tpl_stripped.is_empty() and not _code_str_to_id.has(tpl_stripped):
				_code_str_to_id[tpl_stripped] = code
		_base_drop_weights[code] = base_w
		_custom_specs[code] = {
			"code": code,
			"code_str": code_str,
			"weight": base_w,
			"group": it.group,
			"charges": it.charges,
			"p3": it.params[0],
			"p4": it.params[1],
			"p5": it.params[2],
			"p6": it.params[3],
			"p7": it.params[4],
			"params": it.params.duplicate(),
			"template": tpl,
			"name_vn": _infer_vn_name(it.group, it.params[0], it.params[2], tpl),
		}

	return {"ships": _ship_specs.size(), "items": _custom_specs.size()}


static func load_item_attr_dict(parsed: Dictionary) -> Dictionary:
	var res_man: ItemResourceMan = ItemResourceMan.get_singleton()
	res_man.load_json_dict(parsed, "dict")
	_item_attr_loaded = true
	return _sync_from_resource_man(res_man)


static func load_item_attr_binary(data: PackedByteArray) -> Dictionary:
	var res_man: ItemResourceMan = ItemResourceMan.get_singleton()
	res_man.load_binary(data, "binary")
	_item_attr_loaded = true
	return _sync_from_resource_man(res_man)


static func get_base_drop_weights() -> Dictionary:
	ensure_item_attr_loaded()
	if not _base_drop_weights.is_empty():
		return _base_drop_weights
	return DEFAULT_ITEM_ATTR_BASE_WEIGHTS


# @c_ref: sub_89EE86 (ca_part2.c:69928-69980)
static func lookup_item_code_by_attr_name(raw_name: String) -> int:
	ensure_item_attr_loaded()
	var res_man: ItemResourceMan = ItemResourceMan.get_singleton()
	var exact_id: int = res_man.find_item_id_by_name(raw_name)
	if exact_id >= 0:
		return exact_id
	var key: String = raw_name.strip_edges().to_lower()
	if key.is_empty():
		return -1
	if _code_str_to_id.has(key):
		return int(_code_str_to_id[key])
	var stripped: String = ItemResourceMan.strip_item_prefix(raw_name).to_lower()
	if not stripped.is_empty() and _code_str_to_id.has(stripped):
		return int(_code_str_to_id[stripped])
	return -1


static func get_item_pickup_template(item_code: int) -> String:
	ensure_item_attr_loaded()
	if _item_templates.has(item_code):
		return str(_item_templates[item_code])
	var spec: Dictionary = get_item_spec(item_code)
	return str(spec.get("template", ""))


static func ensure_item_attr_loaded() -> void:
	if _item_attr_loaded:
		return
	_item_attr_loaded = true
	var res_man: ItemResourceMan = ItemResourceMan.get_singleton()
	if res_man.is_loaded or res_man.load_from_default_paths():
		_sync_from_resource_man(res_man)


static func _get_ship_vn_name(ship_id: int) -> String:
	match ship_id:
		AssetEnums.EShipId.SHIP_AIRSHIP:
			return "Đĩa bay"
		AssetEnums.EShipId.SHIP_OWL:
			return "Cú mèo"
		AssetEnums.EShipId.SHIP_TURTLE0:
			return "Rùa chậm"
		AssetEnums.EShipId.SHIP_TURTLE1:
			return "Rùa siêu tốc"
		AssetEnums.EShipId.SHIP_AIRSHIP_BROKEN:
			return "Đĩa bay hỏng"
		AssetEnums.EShipId.SHIP_OCTOPUS0:
			return "Bạch tuộc chậm"
		AssetEnums.EShipId.SHIP_OCTOPUS1:
			return "Bạch tuộc nhanh"
		AssetEnums.EShipId.SHIP_RAIL_CAR:
			return "Xe ray"
		AssetEnums.EShipId.SHIP_CHICKEN:
			return "Gà bay"
		AssetEnums.EShipId.SHIP_KART, AssetEnums.EShipId.SHIP_KART_11:
			return "Xe Kart"
		AssetEnums.EShipId.SHIP_TANK:
			return "Xe tăng"
		AssetEnums.EShipId.SHIP_LARVA:
			return "Sâu Larva"
		AssetEnums.EShipId.SHIP_MON_S2_TANK:
			return "Xe tăng S2"
		AssetEnums.EShipId.SHIP_MON_S2_UPGRADE_TANK:
			return "Xe tăng nâng cấp"
		AssetEnums.EShipId.SHIP_SHARK:
			return "Cá mập"
		_:
			return "Thú cưỡi"


static func get_ship_spec(ship_id: int) -> Dictionary:
	ensure_item_attr_loaded()
	if _ship_specs.has(ship_id):
		return (_ship_specs[ship_id] as Dictionary).duplicate(true)
	push_error("ActiveItemMan.get_ship_spec: missing ship_id=%d in fx/Attr/ItemAttr/item_attr.json" % ship_id)
	return {}


static func _make_spec(code: int, grp: int, charges: int, p3: int, p4: int, p5: int, p6: int, tpl: String, vn: String, p7: int = 0) -> Dictionary:
	return {
		"code": code,
		"group": grp,
		"charges": charges,
		"p3": p3,
		"p4": p4,
		"p5": p5,
		"p6": p6,
		"p7": p7,
		"params": [p3, p4, p5, p6, p7],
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

		# Group 23 / 45 / 46: All Needles (exact values[3..7] from fx/Attr/ItemAttr)
		AssetEnums.EItemCode.ITEM_NIDDLE, AssetEnums.EItemCode.ITEM_NEEDLE_G, AssetEnums.EItemCode.ITEM_NEEDLE_C, AssetEnums.EItemCode.ITEM_NEEDLE_SP, AssetEnums.EItemCode.ITEM_NEEDLE_FD, AssetEnums.EItemCode.ITEM_ITEM_NEEDLE_E, AssetEnums.EItemCode.ITEM_ITEM_NEEDLE_L, AssetEnums.EItemCode.ITEM_WINNING_NEEDLE, AssetEnums.EItemCode.ITEM_WINNING_NEEDLE_C:
			return _make_spec(item_code, GRP_NEEDLE, 1, 0, 0, 0, 0, "Item/Niddle", "Kim")
		AssetEnums.EItemCode.ITEM_ITEM_NIDDLEPLUS:
			return _make_spec(item_code, GRP_NEEDLE, 2, 0, 0, 0, 1, "Item/ItemNiddleplus", "Kim x2", 1)
		AssetEnums.EItemCode.ITEM_NEEDLE_RPG:
			return _make_spec(item_code, GRP_NEEDLE, 9999, 0, 0, 0, 1000, "Item/NeedleRPG", "Kim RPG")
		AssetEnums.EItemCode.ITEM_ITEM_CP_NIDDLE:
			return _make_spec(item_code, GRP_CP_NEEDLE, 1, 0, 0, 0, 0, "Item/ItemCpNiddle", "Kim đôi")
		AssetEnums.EItemCode.ITEM_ITEM_SJNEEDLE1:
			return _make_spec(item_code, GRP_SJ_NEEDLE, 1, 0, 0, 0, 0, "Item/ItemSJNeedle1", "Kim đặc biệt")
		AssetEnums.EItemCode.ITEM_ITEM_SJNEEDLE2:
			return _make_spec(item_code, GRP_SJ_NEEDLE, 1, 1, 0, 0, 0, "Item/ItemSJNeedle2", "Kim đặc biệt")
		AssetEnums.EItemCode.ITEM_ITEM_SJNEEDLE3:
			return _make_spec(item_code, GRP_SJ_NEEDLE, 1, 2, 0, 0, 0, "Item/ItemSJNeedle3", "Kim đặc biệt")
		AssetEnums.EItemCode.ITEM_ITEM_SJNEEDLE4:
			return _make_spec(item_code, GRP_SJ_NEEDLE, 1, 3, 0, 0, 0, "Item/ItemSJNeedle4", "Kim đặc biệt")
		AssetEnums.EItemCode.ITEM_ITEM_SJNEEDLE5:
			return _make_spec(item_code, GRP_SJ_NEEDLE, 1, 4, 0, 0, 0, "Item/ItemSJNeedle5", "Kim đặc biệt")
		AssetEnums.EItemCode.ITEM_ITEM_SJNEEDLE6:
			return _make_spec(item_code, GRP_SJ_NEEDLE, 1, 5, 0, 0, 0, "Item/ItemSJNeedle6", "Kim đặc biệt")
		AssetEnums.EItemCode.ITEM_ITEM_SJNEEDLE7:
			return _make_spec(item_code, GRP_SJ_NEEDLE, 1, 6, 0, 0, 0, "Item/ItemSJNeedle7", "Kim đặc biệt")
		AssetEnums.EItemCode.ITEM_ITEM_COKE_NEEDLE:
			return _make_spec(item_code, GRP_SJ_NEEDLE, 1, 7, 0, 0, 0, "Item/ItemCokeNeedle", "Kim đặc biệt")
		AssetEnums.EItemCode.ITEM_ITEM_NEEDLE_BAZZI, AssetEnums.EItemCode.ITEM_ITEM_NEEDLE_MARID, AssetEnums.EItemCode.ITEM_ITEM_NEEDLE_UNI:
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
			return _make_spec(item_code, GRP_SHIELD, 3, 2000, 1000, 0, 1, "Item/Shieldplus", "Khiên x3", 1)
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
			return _make_spec(item_code, GRP_SNOW_SENSOR, 99, 0, 0, 0, 0, "Item/ItemSnowSensor", "Mìn tuyết")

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
		AssetEnums.EItemCode.ITEM_ITEM_RESCUE_COIN, AssetEnums.EItemCode.ITEM_ITEM_RESCUE_COIN_C, AssetEnums.EItemCode.ITEM_ITEM_RESCUE_COIN_SP, AssetEnums.EItemCode.ITEM_ITEM_RESCUE_COIN_E, AssetEnums.EItemCode.ITEM_ITEM_RESCUE_COIN_L:
			return _make_spec(item_code, GRP_RESCUE_COIN, 1, 0, 0, 0, 0, "Item/ItemRescueCoin", "Xu cứu viện")
		AssetEnums.EItemCode.ITEM_ITEM_RESCUE_COIN_RPG:
			return _make_spec(item_code, GRP_RESCUE_COIN, 9999, 0, 0, 0, 1000, "Item/ItemRescueCoinRPG", "Xu cứu viện RPG")

		# Group 48: Wild Ginseng (p5=0 -> 10s) & Myriad Ginseng (p5=1 -> 18s)
		AssetEnums.EItemCode.ITEM_ITEM_WILD_GINSENG, AssetEnums.EItemCode.ITEM_ITEM_WILD_GINSENG_C, AssetEnums.EItemCode.ITEM_ITEM_WILD_GINSENG_SP, AssetEnums.EItemCode.ITEM_ITEM_WILD_GINSENG_FD, AssetEnums.EItemCode.ITEM_ITEM_WILD_GINSENG_E, AssetEnums.EItemCode.ITEM_ITEM_WILD_GINSENG_L:
			return _make_spec(item_code, GRP_GINSENG, 1, 0, 0, 0, 0, "Item/ItemWildGinseng", "Nhân sâm")
		AssetEnums.EItemCode.ITEM_ITEM_WILD_GINSENG_RPG:
			return _make_spec(item_code, GRP_GINSENG, 9999, 0, 0, 0, 30000, "Item/ItemWildGinsengRPG", "Nhân sâm RPG")
		AssetEnums.EItemCode.ITEM_ITEM_MYRIAD_GINSENG, AssetEnums.EItemCode.ITEM_ITEM_MYRIAD_GINSENG_C:
			return _make_spec(item_code, GRP_GINSENG, 1, 0, 0, 1, 0, "Item/ItemMyriadGinseng", "Vạn niên sâm")

		# Group 49: Resurrection
		AssetEnums.EItemCode.ITEM_RESURRECTION_ITEM:
			return _make_spec(item_code, GRP_RESURRECTION, 1, 0, 0, 0, 0, "Item/ResurrectionItem", "Hồi sinh", 1)
		AssetEnums.EItemCode.ITEM_RESURRECTION_ITEM_AIBATTLE:
			return _make_spec(item_code, GRP_RESURRECTION, 1, 1, 0, 0, 0, "Item/ResurrectionItemAIBattle", "Hồi sinh", 1)
		AssetEnums.EItemCode.ITEM_RESURRECTION_ITEM_RPG:
			return _make_spec(item_code, GRP_RESURRECTION, 9999, 0, 0, 0, 0, "Item/ResurrectionItemRPG", "Hồi sinh RPG")

		# Group 50: RPG Strength Potions
		AssetEnums.EItemCode.ITEM_ITEM_STRENGTH_POTION_RPGTYPE1_LV1:
			return _make_spec(item_code, GRP_RPG_STRENGTH, 9999, 250, 0, 0, 17000, "Item/ItemStrengthPotionRPGType1Lv1", "Thuốc lực Lv1")
		AssetEnums.EItemCode.ITEM_ITEM_STRENGTH_POTION_RPGTYPE1_LV2:
			return _make_spec(item_code, GRP_RPG_STRENGTH, 9999, 350, 0, 0, 17000, "Item/ItemStrengthPotionRPGType1Lv2", "Thuốc lực Lv2")
		AssetEnums.EItemCode.ITEM_ITEM_STRENGTH_POTION_RPGTYPE1_LV3:
			return _make_spec(item_code, GRP_RPG_STRENGTH, 9999, 500, 0, 0, 17000, "Item/ItemStrengthPotionRPGType1Lv3", "Thuốc lực Lv3")
		AssetEnums.EItemCode.ITEM_ITEM_STRENGTH_POTION_RPGTYPE1_LV4:
			return _make_spec(item_code, GRP_RPG_STRENGTH, 9999, 700, 0, 0, 17000, "Item/ItemStrengthPotionRPGType1Lv4", "Thuốc lực Lv4")
		AssetEnums.EItemCode.ITEM_ITEM_STRENGTH_POTION_RPGTYPE2_LV1:
			return _make_spec(item_code, GRP_RPG_STRENGTH, 9999, 0, 50, 0, 100, "Item/ItemStrengthPotionRPGType2Lv1", "Thuốc lực II")

		# Group 55: Javelin
		AssetEnums.EItemCode.ITEM_ITEM_JAVELIN:
			return _make_spec(item_code, GRP_JAVELIN, 3, 50, 65, 0, 0, "Item/ItemJavelin", "Lao phóng")

		# Group 60: Skill Bombs
		AssetEnums.EItemCode.ITEM_SKILL_DIR_BOMB:
			return _make_spec(item_code, GRP_SKILL_BOMB, 1, 0, 0, 0, 0, "Item/SkillDirBomb", "Bom thẳng", 1)
		AssetEnums.EItemCode.ITEM_SKILL_NUCLEAR:
			return _make_spec(item_code, GRP_SKILL_BOMB, 2, 1, 0, 0, 0, "Item/SkillNuclear", "Bom hạt nhân", 1)
		AssetEnums.EItemCode.ITEM_SKILL_CROSS_BOMB:
			return _make_spec(item_code, GRP_SKILL_BOMB, 3, 2, 0, 0, 0, "Item/SkillCrossBomb", "Bom chữ thập", 1)
		AssetEnums.EItemCode.ITEM_ITEM_BIG_SNOW_BALL:
			return _make_spec(item_code, GRP_SKILL_BOMB, 99, 3, 0, 0, 0, "Item/ItemBigSnowBall", "Cầu tuyết lớn", 1)
		AssetEnums.EItemCode.ITEM_MON_S2_SKILL_NUCLEAR:
			return _make_spec(item_code, GRP_SKILL_BOMB, 1, 4, 0, 0, 0, "Item/MonS2SkillNuclear", "Bom hạt nhân", 1)
		AssetEnums.EItemCode.ITEM_ITEM_BIG_SNOW_BALL_Item_SnowBigBall:
			return _make_spec(item_code, GRP_SKILL_BOMB, 3, 0, 0, 0, 0, "Item/ItemBigSnowBall", "Cầu tuyết lớn", 1)

		# Group 113: Fast Cast
		AssetEnums.EItemCode.ITEM_ITEM_FAST_CAST:
			return _make_spec(item_code, GRP_FAST_CAST, 1, 0, 0, 0, 0, "Item/ItemFastCast", "Bom nổ nhanh", 1)

		# Group 1000: Hidden Catch Hint / Radar reveal
		AssetEnums.EItemCode.ITEM_HCHINT:
			return _make_spec(item_code, GRP_HC_HINT, 1, 0, 0, 0, 0, "Item/HCHint", "Gợi ý soi đồ", 1)

		# Group 4: Basket / Pot system messages (ca_part2.c:68396-68421)
		AssetEnums.EItemCode.ITEM_BASKET00:
			return _make_spec(item_code, GRP_BASKET_SYS_MSG, 0, 22, 99, 0, 0, "Item/Basket00", "Giỏ quà", 1)
		AssetEnums.EItemCode.ITEM_ITEM_POT:
			return _make_spec(item_code, GRP_BASKET_SYS_MSG, 0, 30, 999, 0, 0, "Item/ItemPot", "Hũ quà", 1)

		# Group 97 / 99 / 103: Coins / Lucci / CA Points (values[3] = amount, values[4] == -1 -> server-rolled random)
		AssetEnums.EItemCode.ITEM_COIN_BRONZE:
			return _make_spec(item_code, GRP_COIN_99, 0, 10, 0, 0, 0, "Item/CoinBronze", "Xu đồng", 1)
		AssetEnums.EItemCode.ITEM_COIN_SILVER:
			return _make_spec(item_code, GRP_COIN_99, 0, 20, 0, 0, 0, "Item/CoinSilver", "Xu bạc", 1)
		AssetEnums.EItemCode.ITEM_COIN_GOLD:
			return _make_spec(item_code, GRP_COIN_99, 0, 50, 0, 0, 0, "Item/CoinGold", "Xu vàng", 1)
		AssetEnums.EItemCode.ITEM_COIN_POCKET_BRONZE:
			return _make_spec(item_code, GRP_COIN_99, 0, 100, 0, 0, 0, "Item/CoinPocketBronze", "Túi đồng", 1)
		AssetEnums.EItemCode.ITEM_COIN_POCKET_SILVER:
			return _make_spec(item_code, GRP_COIN_99, 0, 200, 0, 0, 0, "Item/CoinPocketSilver", "Túi bạc", 1)
		AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD:
			return _make_spec(item_code, GRP_COIN_99, 0, 500, 0, 0, 0, "Item/CoinPocketGold", "Túi vàng", 1)
		AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD_EX:
			return _make_spec(item_code, GRP_COIN_99, 0, 500, -1, 0, 0, "Item/CoinPocketGoldEx", "Túi vàng EX", 1)
		AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD_SPECIAL:
			return _make_spec(item_code, GRP_COIN_99, 0, 333, 0, 0, 0, "Item/CoinPocketGoldSpecial", "Túi vàng đặc biệt", 1)
		AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD_XMAS:
			return _make_spec(item_code, GRP_COIN_99, 0, 500, 0, 0, 0, "Item/CoinPocketGoldXmas", "Túi vàng Noel", 1)
		AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD_SPECIAL_LucciPocketSpecial:
			return _make_spec(item_code, GRP_COIN_99, 0, 1000, 0, 0, 0, "Item/CoinPocketGoldSpecial", "Túi Lucci đặc biệt", 1)
		AssetEnums.EItemCode.ITEM_COIN_POCKET_RANDOM:
			return _make_spec(item_code, GRP_COIN_99, 0, 2000, -1, 0, 0, "Item/CoinPocketRandom", "Túi xu ngẫu nhiên", 1)
		AssetEnums.EItemCode.ITEM_COIN_SNOW_RANDOM:
			return _make_spec(item_code, GRP_COIN_99, 0, 2000, -1, 0, 0, "Item/CoinSnowRandom", "Túi xu tuyết", 1)
		AssetEnums.EItemCode.ITEM_COIN_BRONZE_TreasureBronze:
			return _make_spec(item_code, GRP_COIN_97, 0, 10, 0, 0, 0, "Item/CoinBronze", "Xu đồng", 1)
		AssetEnums.EItemCode.ITEM_COIN_SILVER_TreasureSilver:
			return _make_spec(item_code, GRP_COIN_97, 0, 20, 0, 0, 0, "Item/CoinSilver", "Xu bạc", 1)
		AssetEnums.EItemCode.ITEM_COIN_GOLD_TreasureGold:
			return _make_spec(item_code, GRP_COIN_97, 0, 50, 0, 0, 0, "Item/CoinGold", "Xu vàng", 1)
		AssetEnums.EItemCode.ITEM_COIN_POCKET_BRONZE_TreasurePocketBronze:
			return _make_spec(item_code, GRP_COIN_97, 0, 100, 0, 0, 0, "Item/CoinPocketBronze", "Túi đồng", 1)
		AssetEnums.EItemCode.ITEM_COIN_POCKET_SILVER_TreasurePocketSilver:
			return _make_spec(item_code, GRP_COIN_97, 0, 200, 0, 0, 0, "Item/CoinPocketSilver", "Túi bạc", 1)
		AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD_TreasurePocketGold:
			return _make_spec(item_code, GRP_COIN_97, 0, 500, 0, 0, 0, "Item/CoinPocketGold", "Túi vàng", 1)
		AssetEnums.EItemCode.ITEM_CAPOINT_ANI:
			return _make_spec(item_code, GRP_COIN_103, 0, 1, 0, 0, 0, "Item/CApointAni", "Điểm CA", 1)
		AssetEnums.EItemCode.ITEM_CAPOINT_POCKET:
			return _make_spec(item_code, GRP_COIN_103, 0, 3, 0, 0, 0, "Item/CApointPocket", "Túi điểm CA", 1)

		# Group 1: Passive stats, curses, and instant buffs (exact values[3..7] from fx/Attr/ItemAttr)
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
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 8, 0, 0, 0, "Item/Skeleton0", "Đầu lâu đảo hướng")
		AssetEnums.EItemCode.ITEM_SKELETON1:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 9, 0, 0, 0, "Item/Skeleton1", "Đầu lâu khóa bom")
		AssetEnums.EItemCode.ITEM_MOON_WALK:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 10, 0, 0, 0, "Item/MoonWalk", "Đi giật lùi")
		AssetEnums.EItemCode.ITEM_SUPER_MAN:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 11, 0, 0, 0, "Item/SuperMan", "Siêu nhân")
		AssetEnums.EItemCode.ITEM_GREEN_DEVIL:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 12, 0, 0, 0, "Item/GreenDevil", "Mặt quỷ xanh")
		AssetEnums.EItemCode.ITEM_RANDOM_BOX:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 13, 0, 0, 0, "Item/RandomBox", "Hộp bí ẩn", 1)
		AssetEnums.EItemCode.ITEM_LIFE_ITEM:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 14, 0, 0, 0, "Item/LifeItem", "Mạng sống", 1)
		AssetEnums.EItemCode.ITEM_RED_DEVIL:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 4, 15, 0, 0, "Item/RedDevil", "Mặt quỷ đỏ", 1)
		AssetEnums.EItemCode.ITEM_SKATE:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 15, 0, 0, 0, "Item/Skate", "Ván trượt")
		AssetEnums.EItemCode.ITEM_SWIMMING:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 17, 0, 0, 0, "Item/Swimming", "Kính lặn")
		AssetEnums.EItemCode.ITEM_ITEM_SNOW:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 18, 0, 0, 0, "Item/ItemSnow", "Cầu tuyết")
		AssetEnums.EItemCode.ITEM_MASK:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 19, 0, 0, 0, "Item/Mask", "Mặt nạ cải trang")
		AssetEnums.EItemCode.ITEM_QUESTION_MARK:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 21, 0, 0, 0, "Item/QuestionMark", "Dấu hỏi", 1)
		AssetEnums.EItemCode.ITEM_BONUS_MAP_KEY:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 24, 0, 0, 0, "Item/BonusMapKey", "Chìa khóa", 1)
		AssetEnums.EItemCode.ITEM_LIQUID_MEDICINE:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 25, 0, 0, 0, "Item/LiquidMedicine", "Thuốc giải", 1)
		AssetEnums.EItemCode.ITEM_ITEM_CLOVER:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 26, 0, 0, 0, "Item/ItemClover", "Cỏ bốn lá", 1)
		AssetEnums.EItemCode.ITEM_MON_S2_NIDDLE:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 27, 0, 0, 0, "Item/MonS2Niddle", "Kim S2", 1)
		AssetEnums.EItemCode.ITEM_CLONE_BOMBER:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 28, 0, 0, 0, "Item/CloneBomber", "Phân thân")
		AssetEnums.EItemCode.ITEM_BLACK_DEVIL:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 0, 0, 0, 0, "Item/BlackDevil", "Mặt quỷ tím")
		AssetEnums.EItemCode.ITEM_SUPER_STAR:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 0, 0, 0, 0, "Item/SuperStar", "Siêu sao")
		AssetEnums.EItemCode.ITEM_ITEM_GOLD_FLAG, AssetEnums.EItemCode.ITEM_RUINS_SLATE, \
		AssetEnums.EItemCode.ITEM_ICON_EVENT_ITEM00, AssetEnums.EItemCode.ITEM_ICON_EVENT_ITEM01, \
		AssetEnums.EItemCode.ITEM_ICON_EVENT_ITEM02, AssetEnums.EItemCode.ITEM_ICON_EVENT_ITEM03, \
		AssetEnums.EItemCode.ITEM_ICON_EVENT_ITEM04, AssetEnums.EItemCode.ITEM_ICON_EVENT_ITEM05, \
		AssetEnums.EItemCode.ITEM_ICON_EVENT_ITEM06, AssetEnums.EItemCode.ITEM_ICON_EVENT_ITEM07, \
		AssetEnums.EItemCode.ITEM_ICON_EVENT_ITEM08, AssetEnums.EItemCode.ITEM_ICON_EVENT_ITEM09, \
		AssetEnums.EItemCode.ITEM_ICON_EVENT_ITEM10, AssetEnums.EItemCode.ITEM_ICON_ITEM_COLLECT_REWARD:
			return _make_spec(item_code, GRP_STAT_PASSIVE, 0, 99, 0, 0, 0, "Item/EventItem", "Vật phẩm sự kiện", 1)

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
		GRP_SKILL_BOMB, GRP_SPECIAL_112, GRP_FAST_CAST, GRP_HC_HINT:
			return true
		_:
			return false


static func is_coin_group(grp: int) -> bool:
	return grp == GRP_COIN_97 or grp == GRP_COIN_99 or grp == GRP_COIN_103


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


# Exact canonical aliases (after stripping "Item/Item", "Item/", "Icon/", "Ship/" and underscores)
const CANONICAL_NAME_ALIASES: Dictionary = {
	"needle": AssetEnums.EItemCode.ITEM_NIDDLE,
	"niddle": AssetEnums.EItemCode.ITEM_NIDDLE,
	"needleplus": AssetEnums.EItemCode.ITEM_ITEM_NIDDLEPLUS,
	"niddleplus": AssetEnums.EItemCode.ITEM_ITEM_NIDDLEPLUS,
	"itemarmor": AssetEnums.EItemCode.ITEM_SHIELD,
	"armor": AssetEnums.EItemCode.ITEM_SHIELD,
	"bubble": AssetEnums.EItemCode.ITEM_BOMB,
	"itembubble": AssetEnums.EItemCode.ITEM_BOMB,
	"fluid": AssetEnums.EItemCode.ITEM_FIRE,
	"ultra": AssetEnums.EItemCode.ITEM_MAX_POWER,
	"speed": AssetEnums.EItemCode.ITEM_ROLLER,
	"kick": AssetEnums.EItemCode.ITEM_SHOE,
	"glove": AssetEnums.EItemCode.ITEM_PUNCH,
	"banana": AssetEnums.EItemCode.ITEM_BANANA00,
	"web": AssetEnums.EItemCode.ITEM_BOND,
	"remotebomb": AssetEnums.EItemCode.ITEM_RADIO_BOMB,
	"turtle": AssetEnums.EItemCode.ITEM_TURTLE0,
	"octopus": AssetEnums.EItemCode.ITEM_OCTOPUS0,
	"skeleton": AssetEnums.EItemCode.ITEM_SKELETON0,
	"ginseng": AssetEnums.EItemCode.ITEM_ITEM_WILD_GINSENG,
	"wildginseng": AssetEnums.EItemCode.ITEM_ITEM_WILD_GINSENG,
	"myriadginseng": AssetEnums.EItemCode.ITEM_ITEM_MYRIAD_GINSENG,
	"rescuecoin": AssetEnums.EItemCode.ITEM_ITEM_RESCUE_COIN,
	"resurrection": AssetEnums.EItemCode.ITEM_RESURRECTION_ITEM,
	"resurrectioncard": AssetEnums.EItemCode.ITEM_RESURRECTION_ITEM,
	"resurrectionticket": AssetEnums.EItemCode.ITEM_RESURRECTION_ITEM,
	"snowbigball": AssetEnums.EItemCode.ITEM_ITEM_BIG_SNOW_BALL_Item_SnowBigBall,
	"purpledevil": AssetEnums.EItemCode.ITEM_BLACK_DEVIL,
	"goggles": AssetEnums.EItemCode.ITEM_SWIMMING,
	"clover": AssetEnums.EItemCode.ITEM_ITEM_CLOVER,
	"camouflage": AssetEnums.EItemCode.ITEM_MASK,
	"luccibronze": AssetEnums.EItemCode.ITEM_COIN_BRONZE,
	"luccisilver": AssetEnums.EItemCode.ITEM_COIN_SILVER,
	"luccigold": AssetEnums.EItemCode.ITEM_COIN_GOLD,
	"luccipocketbronze": AssetEnums.EItemCode.ITEM_COIN_POCKET_BRONZE,
	"luccipocketsilver": AssetEnums.EItemCode.ITEM_COIN_POCKET_SILVER,
	"luccipocketgold": AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD,
	"luccipocketgoldex": AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD_EX,
	"luccipocketgoldxmas": AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD_XMAS,
	"luccipocketspecial": AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD_SPECIAL_LucciPocketSpecial,
	"luccipocketrandom": AssetEnums.EItemCode.ITEM_COIN_POCKET_RANDOM,
	"treasurebronze": AssetEnums.EItemCode.ITEM_COIN_BRONZE_TreasureBronze,
	"treasuresilver": AssetEnums.EItemCode.ITEM_COIN_SILVER_TreasureSilver,
	"treasuregold": AssetEnums.EItemCode.ITEM_COIN_GOLD_TreasureGold,
	"treasurepocketbronze": AssetEnums.EItemCode.ITEM_COIN_POCKET_BRONZE_TreasurePocketBronze,
	"treasurepocketsilver": AssetEnums.EItemCode.ITEM_COIN_POCKET_SILVER_TreasurePocketSilver,
	"treasurepocketgold": AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD_TreasurePocketGold,
	"cppocket": AssetEnums.EItemCode.ITEM_CAPOINT_POCKET,
}


# @c_ref: sub_89EE86 (ca_part2.c:69928-69980) — exact prefix-stripped match (no fuzzy substring guessing)
static func resolve_code_from_string(item_name: String) -> int:
	var trimmed: String = item_name.strip_edges()
	if trimmed.is_empty():
		return -1
	var attr_hit: int = lookup_item_code_by_attr_name(trimmed)
	if attr_hit >= 0:
		return attr_hit
	var stripped: String = ItemResourceMan.strip_item_prefix(trimmed)
	var slash_pos: int = stripped.rfind("/")
	if slash_pos >= 0:
		stripped = stripped.substr(slash_pos + 1)
	var norm: String = stripped.replace("_", "").replace(" ", "").replace("-", "").to_lower()
	if norm.is_empty():
		return -1
	var lookup: Dictionary = _build_enum_item_lookup()
	var by_norm: Dictionary = lookup["by_norm"] as Dictionary
	if by_norm.has(norm):
		return int(by_norm[norm])
	if norm.begins_with("item") and norm.length() > 4:
		var no_item: String = norm.substr(4)
		if by_norm.has(no_item):
			return int(by_norm[no_item])
		if CANONICAL_NAME_ALIASES.has(no_item):
			return int(CANONICAL_NAME_ALIASES[no_item])
	if CANONICAL_NAME_ALIASES.has(norm):
		return int(CANONICAL_NAME_ALIASES[norm])
	return -1


func add_item(item_code: int, charges_override: int = -1) -> int:
	var spec: Dictionary = get_item_spec(item_code)
	if spec.is_empty() or not is_active_usable_item(item_code):
		return -1
	var add_charges: int = charges_override if charges_override > 0 else maxi(int(spec.get("charges", 1)), 1)
	var grp: int = int(spec["group"])

	var cap: int = get_max_slots()
	# Stack onto existing slot with identical code (or identical needle/shield group & same subtype).
	for i in range(cap):
		if slots[i].is_empty():
			continue
		var cur: Dictionary = slots[i]
		if int(cur["code"]) == item_code or (is_needle_group(grp) and is_needle_group(int(cur["group"]))):
			cur["charges"] = mini(int(cur["charges"]) + add_charges, 99)
			return i

	# Insert into first empty slot.
	for i in range(cap):
		if slots[i].is_empty():
			var entry: Dictionary = spec.duplicate()
			entry["charges"] = mini(add_charges, 99)
			slots[i] = entry
			return i

	# Belt full: replace currently selected slot.
	var rep: Dictionary = spec.duplicate()
	rep["charges"] = mini(add_charges, 99)
	slots[clampi(selected_slot, 0, cap - 1)] = rep
	return selected_slot


func get_slot(slot_idx: int) -> Dictionary:
	if slot_idx < 0 or slot_idx >= slots.size():
		return {}
	return slots[slot_idx]


func find_slot_by_group(grp: int) -> int:
	for i in range(get_max_slots()):
		if not slots[i].is_empty() and int(slots[i]["group"]) == grp and int(slots[i]["charges"]) > 0:
			return i
	return -1


# @c_ref: 0x007EB567 (sub_7EB567) + 0x007E8F98 (sub_7E8F98)
const BLINK_ITEM_IDS: Array[int] = [
	116, 117, 119, 126, 131,
	132, 133, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143,
	145, 157, 169, 198, 200, 202, 203, 225, 226, 251,
]

# @c_ref: 0x0059B51B (sub_59B51B) exact 18-needle priority list
const SUGGEST_NEEDLE_NAMES: Array[String] = [
	"Item/ItemNiddle", "Item/ItemSJNeedle1", "Item/ItemSJNeedle2", "Item/ItemSJNeedle3",
	"Item/ItemSJNeedle4", "Item/ItemSJNeedle5", "Item/ItemSJNeedle6", "Item/ItemSJNeedle7",
	"Item/ItemCokeNeedle", "Item/ItemNeedleG", "Item/ItemNeedleC", "Item/ItemNeedleSP",
	"Item/ItemNeedleE", "Item/ItemNeedleL", "Item/ItemNeedleF", "Item/ItemNiddleplus",
	"Item/WinningNeedle", "Item/WinningNeedleC",
]


# @c_ref: 0x007EB567 / 0x007E8F98 — items that trigger the 100-tick blink (sub_7EB1CB)
static func should_blink_item(item_code: int, game_mode: int = 0) -> bool:
	if BLINK_ITEM_IDS.has(item_code):
		return true
	return game_mode == 20 and item_code == 237


func find_needle_slot() -> int:
	for i in range(get_max_slots()):
		if not slots[i].is_empty() and is_needle_group(int(slots[i]["group"])) and int(slots[i]["charges"]) > 0:
			return i
	return -1


func set_picked_item(item_code: int, charges_override: int = -1) -> bool:
	var spec: Dictionary = get_item_spec(item_code)
	if spec.is_empty() or not is_active_usable_item(item_code):
		return false
	var add_charges: int = charges_override if charges_override > 0 else maxi(int(spec.get("charges", 1)), 1)
	if not picked_item.is_empty() and int(picked_item.get("code", -1)) == item_code:
		picked_item["charges"] = mini(int(picked_item.get("charges", 0)) + add_charges, 99)
	else:
		picked_item = spec.duplicate()
		picked_item["charges"] = mini(add_charges, 99)
	display_suggested = false
	return true


func consume_picked_item(amount: int = 1) -> bool:
	if picked_item.is_empty():
		return false
	var rem: int = int(picked_item.get("charges", 0)) - amount
	if rem <= 0:
		picked_item = {} # @c_ref: 0x005975E8 (sub_5975E8)
	else:
		picked_item["charges"] = rem
	return true


# @c_ref: 0x0059C8C1 (sub_59C8C1) — v5==2 returns suggested CItemBox slot, v5==1 returns picked_item (this[1782])
func get_display_item() -> Dictionary:
	if display_suggested:
		var sug: Dictionary = get_slot(selected_slot)
		if not sug.is_empty() and int(sug.get("charges", 0)) > 0:
			return sug
		display_suggested = false
	if not picked_item.is_empty() and int(picked_item.get("charges", 0)) > 0:
		return picked_item
	return get_slot(selected_slot)


func suggest_slot_for_item_names(names: Array[String]) -> int:
	for raw_name: String in names:
		var cid: int = lookup_item_code_by_attr_name(raw_name)
		if cid < 0:
			continue
		for i in range(MAX_BELT_SLOTS):
			if not slots[i].is_empty() and int(slots[i]["code"]) == cid and int(slots[i]["charges"]) > 0:
				selected_slot = i
				display_suggested = true
				return i
	return -1


# @c_ref: 0x0059B51B + 0x0059E53F (0x59E59F fallback to Item/ItemOxygen)
func suggest_needle_or_oxygen() -> int:
	var n_idx: int = suggest_slot_for_item_names(SUGGEST_NEEDLE_NAMES)
	if n_idx >= 0:
		return n_idx
	var grp_idx: int = find_needle_slot()
	if grp_idx >= 0:
		selected_slot = grp_idx
		display_suggested = true
		return grp_idx
	return suggest_slot_for_item_names(["Item/ItemOxygen"])


# @c_ref: 0x0059B81C (sub_59B81C) — auto-suggest upgrade/consumable when riding a mount
func suggest_for_ship_id(ship_id: int) -> int:
	match ship_id:
		AssetEnums.EShipId.SHIP_TURTLE0, AssetEnums.EShipId.SHIP_OCTOPUS0:
			return suggest_slot_for_item_names(["Item/ItemCanC", "Item/ItemCan", "Item/ItemCanG"])
		AssetEnums.EShipId.SHIP_AIRSHIP_BROKEN:
			return suggest_slot_for_item_names(["Item/ItemSpanner"])
		AssetEnums.EShipId.SHIP_RAIL_CAR:
			return suggest_slot_for_item_names(["Item/ItemMotor"])
		AssetEnums.EShipId.SHIP_TANK:
			return suggest_slot_for_item_names(["Item/ItemMonS2Spanner"])
		AssetEnums.EShipId.SHIP_KART, AssetEnums.EShipId.SHIP_KART_11:
			return suggest_slot_for_item_names(["Item/Nitro"])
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
	if slot_idx == PICKED_SLOT_IDX:
		return consume_picked_item(amount)
	if slot_idx < 0 or slot_idx >= get_max_slots() or slots[slot_idx].is_empty():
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
