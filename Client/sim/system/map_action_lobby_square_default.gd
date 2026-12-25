# @orig_class: CMapActionLobbySquareDefault
# @c_ref: ca_part1.c:sub_4C3829 (L159958-159963 ctor), sub_4C3855 (L159966-159970 dtor), sub_4C3879 (L159973-159976 init), sub_4C38C5 (L160008-160106 button hover/tooltip), sub_4C3A40 (L160109-160117 execute)
# @status: verified
class_name MapActionLobbySquareDefault
extends MapAction

# Verified pixel constants from sub_4C38C5 (ca_part1.c:L160056-160103)
const TILE_PX: int = 40
const PROXIMITY_PAD_PX: int = 80
const PROXIMITY_EXTRA_TILES: int = 2
const TOOLTIP_SCREEN_FLIP_X: int = 400
const TOOLTIP_LEFT_OFFSET_X: int = -113
const TOOLTIP_OFFSET_Y: int = -170

# Exact C layout (sub_4C3829): no subclass member fields beyond CMapAction base
var last_tooltip_pos: Vector2i = Vector2i.ZERO
var tooltip_visible: bool = false

# Callbacks for sub_4C38C5 hover/tooltip interactions
var set_button_active_cb: Callable = Callable() # (*v6)[23](v6, 0/1)
var on_button_enter_cb: Callable = Callable()   # sub_5C16C0(v6)
var set_tooltip_pos_cb: Callable = Callable()   # sub_87886A(&v15)
var set_tooltip_visible_cb: Callable = Callable() # sub_878849(0/1)


# @orig_method: 0x004C3829 CMapActionLobbySquareDefault::CMapActionLobbySquareDefault
# @c_ref: ca_part1.c:sub_4C3829 (L159958-159963)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	last_tooltip_pos = Vector2i.ZERO
	tooltip_visible = false


# @orig_method: 0x004C3855 CMapActionLobbySquareDefault::~CMapActionLobbySquareDefault
# @c_ref: ca_part1.c:sub_4C3855 (L159966-159970)
func dispose() -> void:
	tooltip_visible = false
	is_bound_state = 0


# @orig_method: 0x004C38C5 CMapActionLobbySquareDefault::UpdateButtonHover
# @c_ref: ca_part1.c:sub_4C38C5 (L160008-160106)
func update_button_hover(player_pos: Vector2i, scroll_x: int, buttons: Array[Dictionary]) -> bool:
	for btn: Dictionary in buttons:
		var col: int = int(btn.get("col", 0))
		var row: int = int(btn.get("row", 0))
		var tile_w: int = int(btn.get("tile_w", 1))
		var tile_h: int = int(btn.get("tile_h", 1))
		var was_active: bool = bool(btn.get("active", false))

		var anchor_x: int = TILE_PX * col
		var anchor_y: int = TILE_PX * (row + 1)
		var in_x: bool = player_pos.x >= anchor_x - PROXIMITY_PAD_PX and player_pos.x <= anchor_x + TILE_PX * (tile_w + PROXIMITY_EXTRA_TILES)
		var in_y: bool = player_pos.y >= anchor_y - TILE_PX * (tile_h + PROXIMITY_EXTRA_TILES) and player_pos.y <= anchor_y + PROXIMITY_PAD_PX

		if in_x and in_y:
			if not was_active:
				btn["active"] = true
				if set_button_active_cb.is_valid():
					set_button_active_cb.call(btn, 1)
				if on_button_enter_cb.is_valid():
					on_button_enter_cb.call(btn)
				var tx: int = anchor_x + (TILE_PX * tile_w if (player_pos.x + scroll_x) < TOOLTIP_SCREEN_FLIP_X else TOOLTIP_LEFT_OFFSET_X)
				var ty: int = anchor_y + TOOLTIP_OFFSET_Y
				last_tooltip_pos = Vector2i(tx, ty)
				tooltip_visible = true
				if set_tooltip_pos_cb.is_valid():
					set_tooltip_pos_cb.call(last_tooltip_pos)
				if set_tooltip_visible_cb.is_valid():
					set_tooltip_visible_cb.call(1)
			return true

		if was_active:
			btn["active"] = false
			if set_button_active_cb.is_valid():
				set_button_active_cb.call(btn, 0)
			tooltip_visible = false
			if set_tooltip_visible_cb.is_valid():
				set_tooltip_visible_cb.call(0)
	return false


# @orig_method: 0x004C3A40 CMapActionLobbySquareDefault::Execute
# @c_ref: ca_part1.c:sub_4C3A40 (L160109-160117)
# Always returns false (0 in C) as a persistent loop action in CLobbySquareGameContext.
func execute(delta_ms: int, player_pos: Vector2i = Vector2i.ZERO, scroll_x: int = 0, buttons: Array[Dictionary] = []) -> bool:
	var _dt: int = delta_ms
	if not buttons.is_empty():
		update_button_hover(player_pos, scroll_x, buttons)
	is_bound_state = 1
	return false
