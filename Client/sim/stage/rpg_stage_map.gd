# @orig_class: CRPGStageMap
# @c_ref: ca_part2.c:sub_9C34EC (0x009C34EC ctor, L317587-317597), sub_9C344A (0x009C344A dtor, L317535-317539), sub_9C349A (0x009C349A reset, L317551-317584), sub_9C3599 (0x009C3599 set_zone, L317623-317626)
# @status: partial
class_name RPGStageMap
extends RefCounted

# @c_ref: ca_part2.c:sub_9C34EC (L317590) — embedded 3x3 array of 60B zone structs (sub_9DC18E(this+1, 60, 9, ...))
const GRID_DIM: int = 3
const ZONE_COUNT: int = 9
const ZONE_STRUCT_BYTES: int = 60

var zones: Array[Dictionary] = []
var c_field_136: int = 0
var c_field_137: int = 0
var c_field_138: int = 0
var c_field_139: int = 0
var c_field_140: int = 0

# TODO_VERIFY: legacy sim fields kept for compatibility (NOT members of C CRPGStageMap)
var portal_tiles: Array[Dictionary] = []
var dungeon_stage_index: int = 0


# @orig_method: 0x009C34EC CRPGStageMap::CRPGStageMap
# @c_ref: ca_part2.c:sub_9C34EC (L317587-317597)
func _init() -> void:
	zones = []
	zones.resize(ZONE_COUNT)
	reset_zones()
	portal_tiles = []
	dungeon_stage_index = 0


# @orig_method: 0x009C344A CRPGStageMap::~CRPGStageMap
# @c_ref: ca_part2.c:sub_9C344A (L317535-317539)
func dispose() -> void:
	zones.clear()
	portal_tiles.clear()


# @orig_method: 0x009C349A CRPGStageMap::ResetZones
# @c_ref: ca_part2.c:sub_9C349A (L317551-317584)
func reset_zones() -> void:
	c_field_140 = 0
	for i in range(ZONE_COUNT):
		zones[i] = {}
	c_field_136 = 0
	c_field_137 = 0
	c_field_138 = 0
	c_field_139 = 0


# @orig_method: 0x009C3599 CRPGStageMap::SetZone
# @c_ref: ca_part2.c:sub_9C3599 (L317623-317626) — index = a2[1] * 3 + a2[0] (dword stride 15 = 60B)
func set_zone(col: int, row: int, zone_data: Dictionary) -> bool:
	if col < 0 or col >= GRID_DIM or row < 0 or row >= GRID_DIM:
		return false
	zones[row * GRID_DIM + col] = zone_data.duplicate(true)
	return true


# TODO_VERIFY: unanchored helper (not in CRPGStageMap C methods)
func add_portal(tile: Vector2i, target_stage: int) -> void:
	portal_tiles.append({"tile": tile, "target_stage": target_stage})
