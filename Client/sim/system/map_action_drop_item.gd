# @orig_class: CMapActionDropItem
# @c_ref: code_0357.c sub_770EBA (ctor), sub_770E63 (dtor), sub_770F25 (Execute -> packet 125/28)
# @status: done
class_name MapActionDropItem
extends MapAction

# Exact CMapActionDropItem fields (code_0357.c sub_770EBA, sub_770F25):
var drop_table_key: String = ""            # this+7 (std::string)
var drop_radius: int = 0                   # this[14] (passed as range_min & range_max to sub_6ED146)
var drop_chance_pct: int = 0               # this[15] (checked as rand() % 100 < drop_chance_pct)
var drop_mode: int = 0                     # this[16] (passed to sub_6ED146)
var drop_param: int = 0                    # this[17] (v15[1] in packet 125/28 payload)
var dispatch_drop_cb: Callable = Callable() # hook for sub_770F25 packet 125/28 dispatch

# Compatibility fields for existing tests/callers
var item_id: int = AssetEnums.EItemCode.ITEM_BOMB
var drop_tile: Vector2i = Vector2i.ZERO
var dropped: bool = false


# @orig_method: 0x00770EBA CMapActionDropItem::CMapActionDropItem
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	drop_table_key = ""
	drop_radius = 0
	drop_chance_pct = 0
	drop_mode = 0
	drop_param = 0
	item_id = AssetEnums.EItemCode.ITEM_BOMB
	drop_tile = Vector2i.ZERO
	dropped = false


# @orig_method: 0x00770E63 CMapActionDropItem::~CMapActionDropItem
func dispose() -> void:
	drop_table_key = ""
	is_bound_state = 0


# @orig_method: 0x00770F25 CMapActionDropItem::Execute
func execute(delta_ms: int, p_rand_0_99: int = 0) -> bool:
	var _dt: int = delta_ms
	if dispatch_drop_cb.is_valid():
		if (p_rand_0_99 % 100) < drop_chance_pct:
			dropped = bool(dispatch_drop_cb.call(drop_table_key, drop_radius, drop_mode, drop_param))
		else:
			dropped = false
		is_bound_state = 2
		return dropped
	dropped = item_id > 0
	is_bound_state = 2
	return true
