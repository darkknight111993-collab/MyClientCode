# @orig_class: CMapActionGround
# @c_ref: ca_part1.c:sub_752CC6 (L693431-693438 ctor), sub_752B86 (L693349-693354 dtor), sub_752BDD (L693366-693428 execute grid scan)
# @status: verified
class_name MapActionGround
extends MapAction

# Exact C layout (sub_752CC6): this[7..13] std::string target_key, this[14] int tile_state
var ground_key: String = "" # this[7..13]
var tile_state: int = 0     # this[14]
var matched_tiles: int = 0

# Verified callbacks for sub_752BDD grid scan (sub_729794 -> sub_58D719/sub_A67960 -> vtable+92)
var get_tile_key_cb: Callable = Callable()
var set_tile_state_cb: Callable = Callable()


# @orig_method: 0x00752CC6 CMapActionGround::CMapActionGround
# @c_ref: ca_part1.c:sub_752CC6 (L693431-693438)
func _init(p_action_id: int = -1, p_ground_key: String = "", p_tile_state: int = 0) -> void:
	super._init(p_action_id)
	ground_key = p_ground_key
	tile_state = p_tile_state
	matched_tiles = 0


# @orig_method: 0x00752B86 CMapActionGround::~CMapActionGround
# @c_ref: ca_part1.c:sub_752B86 (L693349-693354)
func dispose() -> void:
	ground_key = ""
	tile_state = 0
	is_bound_state = 0


# @orig_method: 0x00752BDD CMapActionGround::Execute
# @c_ref: ca_part1.c:sub_752BDD (L693366-693428)
func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	matched_tiles = 0
	if get_tile_key_cb.is_valid() and set_tile_state_cb.is_valid():
		var rows: int = map_rows
		var cols: int = map_cols
		if tile_grid != null:
			rows = tile_grid.get_rows()
			cols = tile_grid.get_cols()
		for y: int in range(rows):
			for x: int in range(cols):
				var key: String = str(get_tile_key_cb.call(y, x))
				if key == ground_key:
					set_tile_state_cb.call(y, x, tile_state)
					matched_tiles += 1
	is_bound_state = 2
	return true
