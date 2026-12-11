# @orig_class: CMapActionTileControl
# @status: done
class_name MapActionTileControl
extends MapAction

const PACKET_TILE_CONTROL: int = 125
const SUBCODE_TILE_CONTROL: int = 36

var tile_type: int = -1
var col: int = -1
var row: int = -1
var target_state: int = -1
var repeat: int = 0
var emitted_packets: Array[Dictionary] = []


# @orig_method: 0x00776DA9 CMapActionTileControl::CMapActionTileControl
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	tile_type = -1
	col = -1
	row = -1
	target_state = -1
	repeat = 0


static func _parse_attr_int(attrs: Dictionary, key: String) -> Array:
	if not attrs.has(key):
		return [false, -1]
	var raw: Variant = attrs[key]
	if raw is int:
		return [true, GameObject.s32(raw as int)]
	if raw is String:
		var s: String = (raw as String).strip_edges()
		if s.is_valid_int():
			return [true, GameObject.s32(s.to_int())]
	return [false, -1]


# @orig_method: 0x00776F14 CMapActionTileControl::ParseXML
func parse_attributes(attrs: Dictionary, p_grid: TileGrid = null, ctx: Variant = null) -> bool:
	if p_grid != null:
		bind_map(p_grid, ctx)
	if not attrs.has("tiletype"):
		return false
	var ttype_str: String = str(attrs["tiletype"])
	var col_res: Array = _parse_attr_int(attrs, "col")
	var row_res: Array = _parse_attr_int(attrs, "row")
	var state_res: Array = _parse_attr_int(attrs, "state")
	if not bool(col_res[0]) or not bool(row_res[0]) or not bool(state_res[0]):
		return false
	tile_type = MapEnums.ETileType.TILE_STATIC if ttype_str == "static" else -1
	col = int(col_res[1])
	row = int(row_res[1])
	target_state = int(state_res[1])
	var rep_res: Array = _parse_attr_int(attrs, "repeat")
	repeat = int(rep_res[1]) if bool(rep_res[0]) else 0
	return tile_type == MapEnums.ETileType.TILE_STATIC


# @orig_method: 0x00776E2D CMapActionTileControl::Execute
func execute(npc_id: int, is_host: bool = true) -> Variant:
	if not is_host or npc_id < 0:
		return null
	var pkt: Dictionary = {
		"opcode": PACKET_TILE_CONTROL,
		"subcode": SUBCODE_TILE_CONTROL,
		"npc_id": GameObject.s32(npc_id),
		"tile_type": tile_type,
		"col": col,
		"row": row,
		"target_state": target_state,
		"repeat": repeat,
	}
	emitted_packets.append(pkt)
	return pkt


# @orig_method: 0x00776E0B CMapActionTileControl::Update
func update() -> int:
	return 0
