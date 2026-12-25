# @orig_class: CMapActionItem
# @c_ref: code_0345.c sub_752D9D (ctor), sub_752D46 (dtor), sub_752D09 (Execute -> sub_70EBE4)
# @status: done
class_name MapActionItem
extends MapAction

# Exact CMapActionItem fields (code_0345.c sub_752D9D):
var target_key: String = ""                # this+7 (std::string a2)
var param_14: int = 0                      # this[14] (a3)
var param_15: int = 0                      # this[15] (a4)
var param_16: int = 0                      # this[16] (a5)
var param_17: int = 0                      # this[17] (a6)
var param_18: int = 0                      # this[18] (a7)
var param_19: int = 0                      # this[19] (a8)
var param_20: int = 0                      # this[20] (a9)
var dispatch_item_action_cb: Callable = Callable() # hook for sub_70EBE4

# Compatibility fields for existing tests/callers
var item_type: int = AssetEnums.EItemCode.ITEM_BOMB
var tile_pos: Vector2i = Vector2i.ZERO
var spawned: bool = false


# @orig_method: 0x00752D9D CMapActionItem::CMapActionItem
func _init(
	p_action_id: int = -1,
	p_target_key: String = "",
	p_a3: int = 0,
	p_a4: int = 0,
	p_a5: int = 0,
	p_a6: int = 0,
	p_a7: int = 0,
	p_a8: int = 0,
	p_a9: int = 0
) -> void:
	super._init(p_action_id)
	target_key = p_target_key
	param_14 = p_a3
	param_15 = p_a4
	param_16 = p_a5
	param_17 = p_a6
	param_18 = p_a7
	param_19 = p_a8
	param_20 = p_a9
	item_type = AssetEnums.EItemCode.ITEM_BOMB
	tile_pos = Vector2i.ZERO
	spawned = false


# @orig_method: 0x00752D46 CMapActionItem::~CMapActionItem
func dispose() -> void:
	target_key = ""
	is_bound_state = 0


# @orig_method: 0x00752D09 CMapActionItem::Execute
func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	if dispatch_item_action_cb.is_valid():
		dispatch_item_action_cb.call(target_key, param_14, param_15, param_16, param_17, param_18, param_19, param_20)
	spawned = true
	is_bound_state = 2
	return true
