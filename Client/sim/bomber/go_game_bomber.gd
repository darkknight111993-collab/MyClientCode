# @orig_class: CGOGameBomber
# @c_ref: ca_part1.c:sub_5B231F, sub_5AED7E, sub_5AED95, sub_5AEE4F, sub_5AF0BD, sub_5AF1D0, sub_5AF961, sub_5AFA39, sub_5B057D, sub_5B089D, sub_5B1472, sub_5B19B3
# @status: done
class_name GOGameBomber
extends GOBomber

const BOMB_DROP_COOLDOWN_TICKS: int = 26  # 0x1A in sub_5B19B3 (0x005B19B3)
const INSTANT_GOAL_EFFECT_TEMPLATE: String = "Game/InstantGoalEffect"  # 0x00C356B8 in sub_5AED95

var overhead_indicator: GameObject = null  # this+3107 (+12428): embedded CGameObject
var overhead_ttl_ticks: int = 0
var game_state_flags: int = 0              # this+3144.. alias compat
var last_bomb_drop_tick: int = 0           # this[3144] in sub_5B231F / sub_5B19B3
var bomb_drop_reentrant_guard: bool = false  # *((_BYTE*)this + 12580) in sub_5B231F / sub_5B089D
var render_ready: bool = false             # Legacy alias for external callers; C offset +12580 is bomb_drop_reentrant_guard
var hide_bomber: bool = false              # *((_BYTE*)this + 12581) in sub_5B231F / sub_5AFA39 / sub_5B1472
var pos_send_to_server: BomberPosSendToServer = null  # this[3146] -> CBomberPosSendToServer (sub_413A80)
var guide_ctrl: RefCounted = null          # this[3148] in sub_5B231F / sub_5AED7E / sub_5B1472
var last_guide_completed: bool = false


# @orig_method: 0x005B231F CGOGameBomber::CGOGameBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	overhead_indicator = GameObject.new()
	# sub_5AED95 binds "Game/InstantGoalEffect" (0x00C356B8) during Init when not headless.
	overhead_indicator.bind_template(INSTANT_GOAL_EFFECT_TEMPLATE, -1, [])
	overhead_indicator.set_valid(false)
	overhead_ttl_ticks = 0
	game_state_flags = 0
	last_bomb_drop_tick = 0
	bomb_drop_reentrant_guard = false
	render_ready = false
	hide_bomber = false
	pos_send_to_server = BomberPosSendToServer.new()
	guide_ctrl = null
	last_guide_completed = false


# @orig_method: 0x005AED95 CGOGameBomber::Init
func init_game_bomber(is_headless: bool = false) -> void:
	if not is_headless and overhead_indicator != null:
		overhead_indicator.bind_template(INSTANT_GOAL_EFFECT_TEMPLATE, -1, [])
		overhead_indicator.set_valid(false)


# @orig_method: 0x005AEE4F CGOGameBomber::SetOverheadIndicatorState
func set_overhead_indicator_state(variant_flag: int, is_headless: bool = false) -> void:
	if is_headless or overhead_indicator == null:
		return
	if variant_flag != 0:
		overhead_indicator.set_pos(-55, -170)
		overhead_indicator.set_state_and_reset(0)
	else:
		overhead_indicator.set_pos(-55, -160)
		overhead_indicator.set_state_and_reset(1)
	overhead_ttl_ticks = 90
	overhead_indicator.set_valid(true)


# @orig_method: 0x005AF961 CGOGameBomber::OnPositionSync
func on_position_sync(is_local_controlled: bool = true) -> bool:
	if not is_local_controlled or pos_send_to_server == null:
		return false
	return pos_send_to_server.push_pos(pos_x, pos_y)


# @orig_method: 0x005B19B3 CGOGameBomber::TryDropBomb (cooldown gate)
func is_bomb_drop_cooldown_ready(current_tick: int) -> bool:
	return (current_tick - last_bomb_drop_tick) >= BOMB_DROP_COOLDOWN_TICKS


# @orig_method: 0x005B19B3 CGOGameBomber::TryDropBomb (record timestamp)
func mark_bomb_dropped(current_tick: int) -> void:
	last_bomb_drop_tick = current_tick


# @orig_method: 0x005B089D CGOGameBomber::DropSpecialBomb
## Drops special bomb (type=10, arg1=4, arg2=1) when not in normal alive state,
## guarded by *((_BYTE*)this + 12580) = 1..0 re-entrancy lock.
func try_drop_special_bomb(spawn_callable: Callable = Callable()) -> bool:
	if is_normal_alive():
		return false
	if bomb_drop_reentrant_guard:
		return false
	bomb_drop_reentrant_guard = true
	var spawned: bool = false
	if spawn_callable.is_valid():
		var res: Variant = spawn_callable.call(self, 10, 4, 1)
		spawned = bool(res)
	bomb_drop_reentrant_guard = false
	return spawned


# @orig_method: 0x005AF0BD CGOGameBomber::OnNpcContact
## Returns true when bomber is vulnerable (not shield/invuln) and contact damage should trigger.
func check_npc_contact_vulnerable(is_shielded: bool = false, is_immune: bool = false) -> bool:
	if is_shielded or is_immune:
		return false
	return true


# @orig_method: 0x005AF1D0 CGOGameBomber::OnTrappedSnapToTile
## Computes bomber 40x40 bounding box [x, y-39, 40, 40] -> tile range; if any overlapped tile
## is blocked/solid (reported by is_tile_blocked_cb), snaps bomber to (40*tile_x, 40*tile_y + 39).
func snap_to_tile_if_blocked_on_trap(cur_tile_x: int, cur_tile_y: int, is_tile_blocked_cb: Callable) -> bool:
	if not is_tile_blocked_cb.is_valid():
		return false
	var min_tx: int = int(floor(float(pos_x) / 40.0))
	var max_tx: int = int(floor(float(pos_x + 40) / 40.0))
	var min_ty: int = int(floor(float(pos_y - 39) / 40.0))
	var max_ty: int = int(floor(float(pos_y + 1) / 40.0))
	var blocked: bool = false
	for ty: int in range(min_ty, max_ty + 1):
		for tx: int in range(min_tx, max_tx + 1):
			if bool(is_tile_blocked_cb.call(tx, ty)):
				blocked = true
				break
		if blocked:
			break
	if blocked:
		set_pos(40 * cur_tile_x, 40 * cur_tile_y + 39)
		return true
	return false


# @orig_method: 0x005AF1D0 CGOGameBomber::OnTrappedSharkDropCheck
## 50% roll (sub_654153(3) % 100 < 50) when carrying shark/item-16 during trap.
static func roll_shark_trap_drop(rng_value: int) -> bool:
	return (absi(rng_value) % 100) < 50


# @orig_method: 0x005AED7E CGOGameBomber::DrawGuideCtrl
func get_guide_render_state() -> Dictionary:
	if guide_ctrl == null:
		return {}
	if guide_ctrl.has_method("get_render_state"):
		var res: Variant = guide_ctrl.call("get_render_state")
		if res is Dictionary:
			return res as Dictionary
	return {"active": true}


# @orig_method: 0x005B1472 CGOGameBomber::StepAnim
func step_anim() -> int:
	last_guide_completed = false
	if hide_bomber:
		overlay_hidden = true
	if is_snapping and not is_normal_alive():
		is_snapping = false
	if overhead_indicator != null and overhead_indicator.is_valid:
		var oi_res: int = overhead_indicator.step_anim()
		if oi_res == 2 or oi_res == GameObject.ANIM_FINISHED:
			overhead_indicator.set_valid(false)
			overhead_ttl_ticks = 0
		elif overhead_indicator._template_states.is_empty():
			overhead_ttl_ticks -= 1
			if overhead_ttl_ticks <= 0:
				overhead_indicator.set_valid(false)
	if guide_ctrl != null:
		if guide_ctrl.has_method("get_guide_pos"):
			var pt: Variant = guide_ctrl.call("get_guide_pos", pos_x + 20, pos_y - 15)
			if pt is Vector2i:
				var v: Vector2i = pt as Vector2i
				set_pos(v.x - 20, v.y + 15)
			elif pt is Dictionary:
				var d: Dictionary = pt as Dictionary
				set_pos(int(d.get("x", pos_x + 20)) - 20, int(d.get("y", pos_y - 15)) + 15)
			elif pt is Array and (pt as Array).size() >= 2:
				var arr: Array = pt as Array
				set_pos(int(arr[0]) - 20, int(arr[1]) + 15)
		if guide_ctrl.has_method("step"):
			guide_ctrl.call("step", self)
		# sub_4AEF7F completion check in sub_5B1472: clear guide_ctrl on completion
		if guide_ctrl.has_method("is_finished") and bool(guide_ctrl.call("is_finished")):
			guide_ctrl = null
			last_guide_completed = true
	return super.step_anim()


# @orig_method: 0x005AFA39 CGOGameBomber::Draw
func get_render_state(elapsed_ms: int = 0) -> Dictionary:
	if hide_bomber:
		return {
			"visible": false,
			"pos": get_interpolated_pos(elapsed_ms),
			"overhead_indicator_visible": false,
			"overhead_indicator": {},
			"guide_ctrl": {},
		}
	var rs: Dictionary = super.get_render_state(elapsed_ms)
	var oi_vis: bool = overhead_indicator != null and overhead_indicator.is_valid
	rs["overhead_indicator_visible"] = oi_vis
	rs["overhead_indicator"] = {
		"visible": oi_vis,
		"template": overhead_indicator.template_name if oi_vis else "",
		"state": overhead_indicator.state if oi_vis else 0,
		"anim_index": overhead_indicator.anim_index if oi_vis else 0,
		"offset_x": overhead_indicator.pos_x if oi_vis else 0,
		"offset_y": overhead_indicator.pos_y if oi_vis else 0,
	}
	rs["guide_ctrl"] = get_guide_render_state()
	return rs
