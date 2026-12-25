# @orig_class: CMapActionSquareDefault
# @c_ref: ca_part2.c:sub_87630A (L35051-35058 ctor), sub_87633D (L35061-35065 dtor), sub_876361 (L35068-35073 parse), sub_87636F (L35076-35079 reset), sub_87639D (L35115-35213 guide NPC), sub_876528 (L35216-35314 buttons), sub_8766A5 (L35317-35359 NPC fade), sub_87673E (L35362-35376 execute)
# @status: verified
class_name MapActionSquareDefault
extends MapAction

# Verified proximity & tooltip constants from sub_87639D / sub_876528 / sub_8766A5 (ca_part2.c)
const NPC_BOX_MIN_X: int = -80
const NPC_BOX_MAX_X: int = 120
const NPC_BOX_MIN_Y: int = -120
const NPC_BOX_MAX_Y: int = 80
const NPC_POPUP_OFFSET_X: int = -80
const NPC_POPUP_OFFSET_Y: int = -180
const GUIDE_NPC_SOUND_ID: int = 5 # sub_6734D5(dword_E6083C, 5, 1, 0)

const TILE_PX: int = 40
const PROXIMITY_PAD_PX: int = 80
const PROXIMITY_EXTRA_TILES: int = 2
const TOOLTIP_SCREEN_FLIP_X: int = 400
const TOOLTIP_LEFT_OFFSET_X: int = -113
const TOOLTIP_OFFSET_Y: int = -170

const NPC_FADE_CMD_ACTIVE: int = 14
const NPC_FADE_ALPHA_ACTIVE: int = 221
const NPC_FADE_CMD_IDLE: int = 0
const NPC_FADE_ALPHA_IDLE: int = 229

# Exact C layout (sub_87630A): this[7] = 0, this[8] = 0
var state_flag: int = 0             # this[7] (cleared in sub_87630A/sub_876361/sub_87636F)
var guide_popup_active: int = 0     # this[8] (0/1 in sub_87639D, checked in sub_8766A5)
var last_popup_pos: Vector2i = Vector2i.ZERO

# Callbacks for CSquareGameContext side effects
var set_guide_active_cb: Callable = Callable()    # sub_866752(npc, 0/1)
var play_guide_sound_cb: Callable = Callable()    # sub_6734D5(sound_mgr, 5, 1, 0)
var set_button_active_cb: Callable = Callable()   # vtable+92(0/1)
var on_button_enter_cb: Callable = Callable()     # sub_5C16C0(btn)
var set_tooltip_pos_cb: Callable = Callable()     # sub_87886A(&pos)
var set_tooltip_visible_cb: Callable = Callable() # sub_878849(0/1)
var set_npc_fade_cb: Callable = Callable()        # vtable+424(cmd, alpha)


# @orig_method: 0x0087630A CMapActionSquareDefault::CMapActionSquareDefault
# @c_ref: ca_part2.c:sub_87630A (L35051-35058)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	state_flag = 0
	guide_popup_active = 0
	last_popup_pos = Vector2i.ZERO


# @orig_method: 0x0087633D CMapActionSquareDefault::~CMapActionSquareDefault
# @c_ref: ca_part2.c:sub_87633D (L35061-35065)
func dispose() -> void:
	state_flag = 0
	guide_popup_active = 0
	is_bound_state = 0


# @orig_method: 0x0087636F CMapActionSquareDefault::Reset
# @c_ref: ca_part2.c:sub_87636F (L35076-35079)
func reset() -> void:
	state_flag = 0


# @orig_method: 0x0087639D CMapActionSquareDefault::UpdateGuideNpcProximity
# @c_ref: ca_part2.c:sub_87639D (L35115-35213)
func update_guide_npc(player_pos: Vector2i, npcs: Array[Dictionary], guide_npc: Dictionary = {}) -> bool:
	var hit: bool = false
	for npc: Dictionary in npcs:
		var pos: Vector2i = npc.get("pos", Vector2i.ZERO)
		if player_pos.x >= pos.x + NPC_BOX_MIN_X and player_pos.x <= pos.x + NPC_BOX_MAX_X and player_pos.y >= pos.y + NPC_BOX_MIN_Y and player_pos.y <= pos.y + NPC_BOX_MAX_Y:
			hit = true
			break

	if hit:
		if not guide_npc.is_empty() and not bool(guide_npc.get("active", false)):
			guide_npc["active"] = true
			if set_guide_active_cb.is_valid():
				set_guide_active_cb.call(guide_npc, 1)
			if play_guide_sound_cb.is_valid():
				play_guide_sound_cb.call(GUIDE_NPC_SOUND_ID, 1, 0)
		if guide_popup_active == 0:
			guide_popup_active = 1
			var gpos: Vector2i = guide_npc.get("pos", Vector2i.ZERO)
			last_popup_pos = Vector2i(gpos.x + NPC_POPUP_OFFSET_X, gpos.y + NPC_POPUP_OFFSET_Y)
			if set_tooltip_pos_cb.is_valid():
				set_tooltip_pos_cb.call(last_popup_pos)
			if set_tooltip_visible_cb.is_valid():
				set_tooltip_visible_cb.call(1)
	elif guide_popup_active == 1:
		if not guide_npc.is_empty():
			guide_npc["active"] = false
			if set_guide_active_cb.is_valid():
				set_guide_active_cb.call(guide_npc, 0)
		guide_popup_active = 0
		if set_tooltip_visible_cb.is_valid():
			set_tooltip_visible_cb.call(0)
	return hit


# @orig_method: 0x00876528 CMapActionSquareDefault::UpdateButtonHover
# @c_ref: ca_part2.c:sub_876528 (L35216-35314)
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
				last_popup_pos = Vector2i(tx, ty)
				if set_tooltip_pos_cb.is_valid():
					set_tooltip_pos_cb.call(last_popup_pos)
				if set_tooltip_visible_cb.is_valid():
					set_tooltip_visible_cb.call(1)
			return true

		if was_active:
			btn["active"] = false
			if set_button_active_cb.is_valid():
				set_button_active_cb.call(btn, 0)
			if set_tooltip_visible_cb.is_valid():
				set_tooltip_visible_cb.call(0)
	return false


# @orig_method: 0x008766A5 CMapActionSquareDefault::UpdateNpcFade
# @c_ref: ca_part2.c:sub_8766A5 (L35317-35359)
func update_npc_fade(npcs: Array[Dictionary], guide_npc_id: int) -> void:
	for npc: Dictionary in npcs:
		var npc_id: int = int(npc.get("id", -1))
		if guide_popup_active != 0:
			if npc_id != guide_npc_id and set_npc_fade_cb.is_valid():
				set_npc_fade_cb.call(npc, NPC_FADE_CMD_ACTIVE, NPC_FADE_ALPHA_ACTIVE)
		else:
			if bool(npc.get("is_faded", false)) and set_npc_fade_cb.is_valid():
				set_npc_fade_cb.call(npc, NPC_FADE_CMD_IDLE, NPC_FADE_ALPHA_IDLE)


# @orig_method: 0x0087673E CMapActionSquareDefault::Execute
# @c_ref: ca_part2.c:sub_87673E (L35362-35376)
# Always returns false (0 in C) as a persistent loop action in CSquareGameContext.
func execute(delta_ms: int, player_pos: Vector2i = Vector2i.ZERO, scroll_x: int = 0, npcs: Array[Dictionary] = [], buttons: Array[Dictionary] = [], guide_npc: Dictionary = {}) -> bool:
	var _dt: int = delta_ms
	if not npcs.is_empty():
		update_guide_npc(player_pos, npcs, guide_npc)
	if not buttons.is_empty():
		update_button_hover(player_pos, scroll_x, buttons)
	if not npcs.is_empty():
		update_npc_fade(npcs, int(guide_npc.get("id", -1)))
	is_bound_state = 1
	return false
