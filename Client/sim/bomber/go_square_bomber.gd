# @orig_class: CGOSquareBomber
# @status: done
class_name GOSquareBomber
extends GOBomber

const CHAT_HOLD_MS: int = 1000
const CHAT_CHANNEL_DURATIONS_MS: Array[int] = [10000, 30000]

var active_chat_channel: int = -1
var chat_bubble_timer_a: int = 0
var chat_bubble_timer_b: int = 0
var chat_switch_ms: int = 0
var square_bubble_flag: bool = false
var chat_state_a: int = 0
var chat_state_b: int = 0
var chat_bubble_visible: bool = false
var chat_text: String = ""
var square_action_anim: int = 0


# @orig_method: 0x008651F6 CGOSquareBomber::CGOSquareBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	active_chat_channel = -1
	chat_bubble_timer_a = 0
	chat_bubble_timer_b = 0
	chat_switch_ms = 0
	square_bubble_flag = false
	chat_state_a = 0
	chat_state_b = 0
	chat_bubble_visible = false
	chat_text = ""
	square_action_anim = 0


# @orig_method: 0x00864751 CGOSquareBomber::GetSquareBubbleFlag
func get_square_bubble_flag() -> bool:
	return square_bubble_flag


# @orig_method: 0x00864E0D CGOSquareBomber::SquareMove
func square_move(dir: int, px_budget: int) -> int:
	return move_in_direction(dir, px_budget)


func _get_clock_ms(now_ms: int = -1) -> int:
	if now_ms >= 0:
		return u32(now_ms)
	if stage != null:
		if stage.has_method("get_clock_ms"):
			return u32(int(stage.call("get_clock_ms")))
		if stage is GameStage:
			return u32((stage as GameStage).match_clock.get_elapsed_ms())
		if stage.get("now_ms") != null:
			return u32(int(stage.get("now_ms")))
	return 0


# @orig_method: 0x00864956 CGOSquareBomber::UpdateChatBubble
func update_chat_bubble(now_ms: int = -1) -> void:
	var now_u32: int = _get_clock_ms(now_ms)
	if active_chat_channel != -1 and u32(now_u32 - u32(chat_switch_ms)) <= CHAT_HOLD_MS:
		chat_bubble_visible = true
		return
	var found: bool = false
	var timers: Array[int] = [chat_bubble_timer_a, chat_bubble_timer_b]
	for offset in range(1, 3):
		var ch: int = (offset + active_chat_channel) % 2
		if ch < 0:
			ch += 2
		var timeout_ms: int = CHAT_CHANNEL_DURATIONS_MS[ch]
		if ch == 1:
			if chat_state_b >= 5:
				timeout_ms = 60000 * chat_state_b
		elif ch == 0:
			timeout_ms = CHAT_CHANNEL_DURATIONS_MS[0] * chat_state_a
		var start_ms: int = timers[ch]
		if start_ms == 0:
			continue
		if u32(now_u32 - u32(start_ms)) > u32(timeout_ms):
			if ch == 0:
				chat_bubble_timer_a = 0
				chat_state_a = 0
			else:
				chat_bubble_timer_b = 0
				chat_state_b = 0
			continue
		active_chat_channel = ch
		chat_switch_ms = now_u32
		found = true
		break
	if not found:
		active_chat_channel = -1
		chat_switch_ms = now_u32
	chat_bubble_visible = (active_chat_channel != -1)


# @orig_method: 0x00865598 CGOSquareBomber::SquareStepLogic
func square_step_logic() -> int:
	var anim_res: int = _step_base_game_object_anim()
	if anim_res == -1:
		return -1
	_record_pos_history()

	var spd: int = apply_ship_speed_modifiers(get_effective_speed(in_slow_tile))
	if is_snapping:
		spd = maxi(0, spd - snap_to_tile_center(spd))

	if (state >= 1 and state <= 3) or (state >= 12 and state <= 15):
		if anim_res == 2:
			square_action_anim = 346 if state <= 3 else 333
			set_state_and_reset(0)
	elif state >= 20 and state <= 23:
		square_move(state - 20, spd)
	elif state == 24:
		if anim_index <= 20:
			move_dir = 3 - (anim_index % 4)
		if anim_res == 2:
			square_action_anim = 309
			set_state_and_reset(15)

	if _slow_tile_cb.is_valid():
		var cell: Vector2i = get_grid_cell()
		var now_slow: bool = bool(_slow_tile_cb.call(cell.x, cell.y))
		if now_slow != in_slow_tile:
			if not in_slow_tile:
				emitted_sounds.append(SFX_SLOW_TILE_ENTER)
			else:
				emitted_sounds.append(SFX_SLOW_TILE_EXIT)
			in_slow_tile = now_slow

	anim_tick = s32(anim_tick + 1)
	return anim_res


# @orig_method: 0x00864AEA CGOSquareBomber::StepAnim
func step_anim() -> int:
	var res: int = square_step_logic()
	update_chat_bubble()
	return res


# @orig_method: 0x008653AA CGOSquareBomber::Draw
func get_render_state(elapsed_ms: int = 0) -> Dictionary:
	var rs: Dictionary = super.get_render_state(elapsed_ms)
	rs["chat_bubble_visible"] = chat_bubble_visible
	rs["chat_text"] = chat_text
	return rs
