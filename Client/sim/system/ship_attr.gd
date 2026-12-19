# @orig_class: CShipAttr
# @status: done
class_name ShipAttr
extends RefCounted

const SPEED_COUNT: int = 2
const ABILITY_COUNT: int = 5

var ship_id: int = AssetEnums.EShipId.SHIP_AIRSHIP
var speed_bonus: int = 0
var bomb_bonus: int = 0
var range_bonus: int = 0
var duration_ms: int = -1

# Exact CShipAttr fields loaded by CItemResourceMan::Load (sub_89F3DE, ca_part2.c:70285-70336):
# - index (+8): sequential index in ship table
# - ship_id (+84): EShipId
# - template_name (+20, 64 bytes): sprite/template key (e.g. "Ship/Airship")
# - move_type (+96, values[0]): 2 == flying / double mode (CGOShip::Init sub_5BC88E)
# - speeds (+108..+120, values[1..2]): 2 speed stats copied into CGOShip.attr_speed
# - abilities (+132..+180, values[3..7]): 5 ability codes dispatched to sub_89B0D4 on mount/dismount
var index: int = 0
var template_name: String = ""
var move_type: int = 1
var speeds: Array[int] = [0, 0]
var abilities: Array[int] = [0, 0, 0, 0, 0]


# @orig_method: 0x0089EDC2 CShipAttr::CShipAttr
func _init(p_ship_id: int = AssetEnums.EShipId.SHIP_AIRSHIP) -> void:
	ship_id = p_ship_id
	speed_bonus = 0
	bomb_bonus = 0
	range_bonus = 0
	duration_ms = -1
	index = 0
	template_name = ""
	move_type = 1
	speeds = [0, 0]
	abilities = [0, 0, 0, 0, 0]


# @orig_method: 0x0089EC7A CShipAttr::~CShipAttr
func dispose() -> void:
	speed_bonus = 0
	bomb_bonus = 0
	range_bonus = 0
	speeds = [0, 0]
	abilities = [0, 0, 0, 0, 0]


func set_values(vals: Array) -> void:
	move_type = int(vals[0]) if vals.size() > 0 else 1
	speeds = [
		int(vals[1]) if vals.size() > 1 else 0,
		int(vals[2]) if vals.size() > 2 else 0,
	]
	abilities = [0, 0, 0, 0, 0]
	for i in range(ABILITY_COUNT):
		var vi: int = i + 3
		abilities[i] = int(vals[vi]) if vi < vals.size() else 0
	speed_bonus = speeds[0]


func can_fly() -> bool:
	return move_type == 2


func has_ability(ability_code: int) -> bool:
	return ability_code > 0 and abilities.has(ability_code)


func get_values() -> Array[int]:
	return [
		move_type,
		speeds[0],
		speeds[1],
		abilities[0],
		abilities[1],
		abilities[2],
		abilities[3],
		abilities[4],
	]


func to_dict(vn_name: String = "") -> Dictionary:
	var primary_ability: int = abilities[0] if not abilities.is_empty() else 0
	return {
		"index": index,
		"ship_id": ship_id,
		"move_type": move_type,
		"double_flag": move_type,
		"can_fly": can_fly(),
		"fly_over_boxes": can_fly(),
		"speed": speeds[0],
		"alt_speed": speeds[1],
		"speeds": speeds.duplicate(),
		"attr_speed": speeds.duplicate(),
		"special_type": primary_ability,
		"abilities": abilities.duplicate(),
		"attr_stats": abilities.duplicate(),
		"values": get_values(),
		"template": template_name,
		"name_vn": vn_name,
	}
