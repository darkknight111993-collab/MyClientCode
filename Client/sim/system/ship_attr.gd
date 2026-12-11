# @orig_class: CShipAttr
# @status: done
class_name ShipAttr
extends RefCounted

var ship_id: int = AssetEnums.EShipId.SHIP_AIRSHIP
var speed_bonus: int = 0
var bomb_bonus: int = 0
var range_bonus: int = 0
var duration_ms: int = -1


# @orig_method: 0x0089EDC2 CShipAttr::CShipAttr
func _init(p_ship_id: int = AssetEnums.EShipId.SHIP_AIRSHIP) -> void:
	ship_id = p_ship_id
	speed_bonus = 0
	bomb_bonus = 0
	range_bonus = 0
	duration_ms = -1


# @orig_method: 0x0089EC7A CShipAttr::~CShipAttr
func dispose() -> void:
	speed_bonus = 0
	bomb_bonus = 0
	range_bonus = 0
