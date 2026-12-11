# @orig_class: CGOPet
# @status: done
class_name GOPet
extends GameObject

const SFX_PET_SPAWN: int = 294
const TILE_SIZE: int = 40
const DIR_DX: Array[int] = [-1, 0, 1, 0]
const DIR_DY: Array[int] = [0, -1, 0, 1]

var pet_id: int = 0
var pet_flags: int = 0
var owner: GameObject = null
var behavior_proxy: Variant = null
var jump_target: int = 0
var jump_target_col: int = 0
var jump_target_row: int = 0
var perm_mask: Array[int] = [1, 1, 1, 1]
var sub_layer_1: GameObject = GameObject.new()
var fade_hide_pending: int = 0
var cooldown_a: int = 0
var cooldown_b: int = 0
var active_toggle: bool = true
var owner_slot: int = -1
var play_spawn_sfx: bool = false
var move_dir: int:
	get:
		return get_move_dir()

var _tile_grid_ref: TileGrid = null
var emitted_sounds: Array[int] = []


# @orig_method: 0x005BB471 CGOPet::CGOPet
func _init() -> void:
	pet_id = 0
	pet_flags = 0
	owner = null
	behavior_proxy = null
	jump_target = 0
	jump_target_col = 0
	jump_target_row = 0
	perm_mask = [1, 1, 1, 1]
	sub_layer_1 = GameObject.new()
	fade_hide_pending = 0
	cooldown_a = 0
	cooldown_b = 0
	active_toggle = true
	owner_slot = -1
	play_spawn_sfx = false


# @orig_method: 0x005BB5C5 CGOPet::BindMap
func bind_map(p_grid: TileGrid) -> void:
	_tile_grid_ref = p_grid
	if p_grid != null:
		perm_mask = [1, 1, 0, 1]


# @orig_method: 0x005BA45F CGOPet::Draw
func compute_draw_alpha(
	owner_visible: bool = true,
	owner_cloaked: bool = false,
	owner_ghost: bool = false,
	owner_ally_visible: bool = false
) -> int:
	if owner != null and not owner_visible:
		return 0
	var alpha: int = 255
	if state == 13:
		alpha = clampi(int((255 - 50 * anim_index) / 2) + 122, 0, 255)
	elif state == 14:
		alpha = clampi(int((50 * anim_index) / 2) + 122, 0, 255)
	if owner != null and (owner_cloaked or owner_ghost):
		if owner_ally_visible or owner_ghost:
			if alpha >= 128:
				alpha = 128
		else:
			alpha = 8
	return alpha


# @orig_method: 0x005B9B01 CGOPet::IsHiddenByPassableTile
func is_hidden_by_passable_tile(passable_a: Variant = null, passable_b: Variant = null) -> bool:
	for p in [passable_a, passable_b]:
		if p is Dictionary:
			var d: Dictionary = p as Dictionary
			if bool(d.get("valid", false)) and int(d.get("tpl_19", -1)) == 0:
				return true
		elif p is GameObject and (p as GameObject).is_valid:
			if p.get("tile_attr_19") != null and int(p.get("tile_attr_19")) == 0:
				return true
	return false


# @orig_method: 0x005B9977 CGOPet::TeleportToGrid
func teleport_to_grid(col: int, row: int) -> void:
	set_pos(s32(TILE_SIZE * col), s32(TILE_SIZE * row + 39))


# @orig_method: 0x005B9BF9 CGOPet::IsMountedOrActionState
func is_mounted_or_action_state() -> bool:
	var st: int = get_state()
	return (st >= 15 and st <= 18) or (st >= 19 and st <= 22)


# @orig_method: 0x005B9A1C CGOPet::GetMoveDir
func get_move_dir() -> int:
	var st: int = get_state()
	if st >= 9 and st <= 12:
		return st - 9
	if st >= 19 and st <= 22:
		return st - 19
	return -1


# @orig_method: 0x005B9E49 CGOPet::IsFacingOrMovingInDir
func is_facing_or_moving_in_dir(dir: int) -> bool:
	var st: int = get_state()
	if not is_mounted_or_action_state():
		if dir == -1:
			return st >= 9 and st <= 12
		return dir == st - 9
	if dir == -1:
		return st >= 19 and st <= 22
	return dir == st - 19


# @orig_method: 0x005B9DCE CGOPet::CanMove
func can_move() -> bool:
	var st: int = get_state()
	var state_ok: bool = st < 0 or (st > 1 and st != 4 and st != 13 and st != 14)
	return is_valid and state_ok and cooldown_a <= 0 and cooldown_b <= 0


# @orig_method: 0x005B9E07 CGOPet::SetIdleState
func set_idle_state() -> void:
	var d: int = get_move_dir()
	if d < 0 or d > 3:
		d = 3
	if not is_mounted_or_action_state():
		set_state_and_reset(d + 5)
	else:
		set_state_and_reset(d + 15)
		sub_layer_1.set_state_and_reset(d + 4)


# @orig_method: 0x005B9EAE CGOPet::SetMoveDir
func set_move_dir(dir: int) -> void:
	if not is_mounted_or_action_state():
		set_state_and_reset(dir + 9)
	else:
		sub_layer_1.set_state_and_reset(dir)
		set_state_and_reset(dir + 19)


# @orig_method: 0x005BA02D CGOPet::SetMountedOrHiddenMode
func set_mounted_or_hidden_mode(enable: Variant) -> int:
	var en: int = (1 if enable else 0) if enable is bool else int(enable)
	if fade_hide_pending != en:
		if en != 0:
			cooldown_a = 20
			set_state_and_reset(22)
			sub_layer_1.set_valid(true)
			sub_layer_1.set_state_and_reset(7)
			perm_mask = [0, 1, 0, 1]
		else:
			cooldown_b = 20
			set_state_and_reset(8)
			sub_layer_1.set_valid(false)
			perm_mask = [1, 1, 0, 1]
		fade_hide_pending = en
	return en


# @orig_method: 0x005BA436 CGOPet::StopMove
func stop_move() -> int:
	if not is_valid or not is_facing_or_moving_in_dir(-1):
		return 0
	set_idle_state()
	return 1


func _is_cell_blocked(col: int, row: int) -> bool:
	if _tile_grid_ref == null:
		return true
	return _tile_grid_ref.is_blocked(col, row, perm_mask.size() > 1 and perm_mask[1] != 0)


func _move_simple(dir: int, rem_dist: int) -> int:
	if _tile_grid_ref == null or rem_dist <= 0 or dir < 0 or dir > 3:
		return 0
	var x: int = pos_x
	var y: int = pos_y
	var top_y: int = y - 39
	if x < 0 or top_y < 0:
		return 0
	var sx: int = x - rem_dist if dir == 0 else x
	var sy: int = top_y - rem_dist if dir == 1 else top_y
	var sw: int = TILE_SIZE + rem_dist if (dir == 0 or dir == 2) else TILE_SIZE
	var sh: int = TILE_SIZE + rem_dist if (dir == 1 or dir == 3) else TILE_SIZE

	var cx1: int = maxi(sx, 0)
	var cy1: int = maxi(sy, 0)
	var cx2: int = mini(sx + sw, TILE_SIZE * _tile_grid_ref.cols)
	var cy2: int = mini(sy + sh, TILE_SIZE * _tile_grid_ref.rows)

	var left_col: int = int(x / TILE_SIZE)
	var top_row: int = int(top_y / TILE_SIZE)
	var right_col: int = int((x + 39) / TILE_SIZE)
	var bottom_row: int = int(y / TILE_SIZE)

	var s_left_col: int = int(cx1 / TILE_SIZE)
	var s_top_row: int = int(cy1 / TILE_SIZE)
	var s_right_col: int = int((cx2 - 1) / TILE_SIZE)
	var s_bottom_row: int = int((cy2 - 1) / TILE_SIZE)

	if dir == 0 and s_left_col != left_col:
		if _is_cell_blocked(s_left_col, s_top_row) or _is_cell_blocked(s_left_col, s_bottom_row):
			cx1 = TILE_SIZE * left_col
	elif dir == 1 and s_top_row != top_row:
		if _is_cell_blocked(s_left_col, s_top_row) or _is_cell_blocked(s_right_col, s_top_row):
			cy1 = TILE_SIZE * top_row
	elif dir == 2 and s_right_col != right_col:
		if _is_cell_blocked(s_right_col, s_top_row) or _is_cell_blocked(s_right_col, s_bottom_row):
			cx2 = TILE_SIZE * right_col + TILE_SIZE
	elif dir == 3 and s_bottom_row != bottom_row:
		if _is_cell_blocked(s_left_col, s_bottom_row) or _is_cell_blocked(s_right_col, s_bottom_row):
			cy2 = TILE_SIZE * bottom_row + TILE_SIZE

	var moved: int = (cx2 - cx1) + (cy2 - cy1) - 80
	if moved <= 0:
		return 0
	set_pos(s32(x + moved * DIR_DX[dir]), s32(y + moved * DIR_DY[dir]))
	return moved


func _slide_align_x(next_row: int, rem_dist: int) -> int:
	var x: int = pos_x
	var col0: int = int(x / TILE_SIZE)
	var col1: int = int((x + TILE_SIZE) / TILE_SIZE)
	var b0: bool = _is_cell_blocked(col0, next_row)
	var b1: bool = _is_cell_blocked(col1, next_row)
	if b0 and b1:
		return 0
	if not b0:
		if not b1 and col0 == col1:
			return 0
		if x + 20 < TILE_SIZE * col1 + 14:
			var slide_l: int = mini(x % TILE_SIZE, rem_dist)
			return _move_simple(0, slide_l)
		if b1:
			return 0
	if x + 20 >= TILE_SIZE * col0 + 26:
		var slide_r: int = mini(TILE_SIZE * col1 - x, rem_dist)
		return _move_simple(2, slide_r)
	return 0


func _slide_align_y(next_col: int, rem_dist: int) -> int:
	var y_top: int = pos_y - 39
	var row0: int = int(y_top / TILE_SIZE)
	var row1: int = int(pos_y / TILE_SIZE)
	var b0: bool = _is_cell_blocked(next_col, row0)
	var b1: bool = _is_cell_blocked(next_col, row1)
	if b0 and b1:
		return 0
	if not b0:
		if not b1 and row0 == row1:
			return 0
		if y_top + 30 < TILE_SIZE * row1 + 14:
			var slide_u: int = mini(y_top % TILE_SIZE, rem_dist)
			return _move_simple(1, slide_u)
		if b1:
			return 0
	if y_top + 30 >= TILE_SIZE * row0 + 26:
		var slide_d: int = mini(TILE_SIZE * row1 - y_top, rem_dist)
		return _move_simple(3, slide_d)
	return 0


# @orig_method: 0x005BA356 CGOPet::MoveByController
func move_by_controller(dir: int, dist: int) -> int:
	if _tile_grid_ref == null or dist <= 0 or dir < 0 or dir > 3:
		return 0
	var rem: int = dist
	while rem > 0:
		rem -= _move_simple(dir, rem)
		if rem <= 0:
			break
		var aligned: bool = (pos_x % TILE_SIZE == 0) if (dir == 0 or dir == 2) else ((pos_y - 39) % TILE_SIZE == 0)
		if not aligned:
			break
		var next_col: int = int(pos_x / TILE_SIZE) + DIR_DX[dir]
		var next_row: int = int(pos_y / TILE_SIZE) + DIR_DY[dir]
		if not _tile_grid_ref.is_in_bounds(next_col, next_row):
			break
		var slid: int = _slide_align_x(next_row, rem) if (dir == 1 or dir == 3) else _slide_align_y(next_col, rem)
		if slid <= 0:
			break
		rem -= slid
	return dist - rem


# @orig_method: 0x005BAB69 CGOPet::MoveStep
func move_step(dir: int, dist: int) -> int:
	if not is_valid or not can_move():
		return 0
	if not is_facing_or_moving_in_dir(dir):
		set_move_dir(dir)
	move_by_controller(dir, dist)
	return 1


func _call_proxy(method_name: String) -> Variant:
	if behavior_proxy == null:
		return null
	if behavior_proxy is Dictionary:
		var d: Dictionary = behavior_proxy as Dictionary
		if not d.has(method_name):
			return null
		var entry: Variant = d[method_name]
		if entry is Callable:
			var cb: Callable = entry as Callable
			return cb.call(self) if cb.get_argument_count() >= 1 else cb.call()
		return entry
	if behavior_proxy is Object and (behavior_proxy as Object).has_method(method_name):
		var obj_cb := Callable(behavior_proxy as Object, method_name)
		return obj_cb.call(self) if obj_cb.get_argument_count() >= 1 else obj_cb.call()
	return null


func _parse_move_step_result(res: Variant) -> Dictionary:
	if res is Dictionary:
		var rd: Dictionary = res as Dictionary
		if rd.is_empty() or (rd.has("ok") and not bool(rd["ok"])):
			return {"ok": false}
		return {"ok": true, "dir": int(rd.get("dir", -1)), "dist": int(rd.get("dist", 0))}
	if res is Array:
		var ra: Array = res as Array
		if ra.size() >= 3:
			if not bool(ra[0]):
				return {"ok": false}
			return {"ok": true, "dir": int(ra[1]), "dist": int(ra[2])}
		if ra.size() == 2:
			return {"ok": true, "dir": int(ra[0]), "dist": int(ra[1])}
	if res is Vector2i:
		var v: Vector2i = res as Vector2i
		return {"ok": true, "dir": v.x, "dist": v.y}
	if res is Vector3i:
		var v3: Vector3i = res as Vector3i
		if v3.x == 0:
			return {"ok": false}
		return {"ok": true, "dir": v3.y, "dist": v3.z}
	return {"ok": false}


func _parse_jump_target_result(res: Variant) -> Dictionary:
	if res is Dictionary:
		var rd: Dictionary = res as Dictionary
		if rd.is_empty() or (rd.has("ok") and not bool(rd["ok"])):
			return {"ok": false}
		return {
			"ok": true,
			"col": int(rd.get("col", rd.get("x", 0))),
			"row": int(rd.get("row", rd.get("y", 0))),
		}
	if res is Array:
		var ra: Array = res as Array
		if ra.size() >= 3:
			if not bool(ra[0]):
				return {"ok": false}
			return {"ok": true, "col": int(ra[1]), "row": int(ra[2])}
		if ra.size() == 2:
			return {"ok": true, "col": int(ra[0]), "row": int(ra[1])}
	if res is Vector2i:
		var v: Vector2i = res as Vector2i
		return {"ok": true, "col": v.x, "row": v.y}
	if res is Vector3i:
		var v3: Vector3i = res as Vector3i
		if v3.x == 0:
			return {"ok": false}
		return {"ok": true, "col": v3.y, "row": v3.z}
	return {"ok": false}


# @orig_method: 0x005BABB4 CGOPet::UpdateController
func update_controller() -> void:
	if behavior_proxy == null:
		return
	var raw_cmd: Variant = _call_proxy("get_pet_command")
	if raw_cmd == null:
		return
	var cmd: int = int(raw_cmd)
	var st: int = get_state()
	if st == 13 or st == 14:
		return
	if cmd == 0:
		stop_move()
	elif cmd == 1:
		var step_info: Dictionary = _parse_move_step_result(_call_proxy("get_pet_move_step"))
		if bool(step_info.get("ok", false)):
			move_step(int(step_info["dir"]), int(step_info["dist"]))
	elif cmd == 2:
		var jump_info: Dictionary = _parse_jump_target_result(_call_proxy("get_pet_jump_target"))
		if bool(jump_info.get("ok", false)):
			jump_target_col = int(jump_info["col"])
			jump_target_row = int(jump_info["row"])
			jump_target = jump_target_col
			if is_mounted_or_action_state():
				set_mounted_or_hidden_mode(0)
			set_state_and_reset(13)


# @orig_method: 0x005BBEA2 CGOPet::UpdateAnimationStates
func update_animation_states(anim_res: int, owner_dead: bool = false) -> void:
	if owner == null:
		return
	if cooldown_a > 0:
		cooldown_a = s32(cooldown_a - 1)
	elif cooldown_b > 0:
		cooldown_b = s32(cooldown_b - 1)
	var st: int = get_state()
	if st == 1:
		if anim_res == 2:
			set_valid(false)
	elif st >= 5 and st <= 8:
		if anim_res == 2:
			set_state_and_reset(2)
	elif st == 13:
		if anim_res == 2:
			reset_last_update_pos()
			teleport_to_grid(jump_target_col, jump_target_row)
			set_state_and_reset(14)
	elif st == 14:
		if anim_res == 2:
			if fade_hide_pending == 1:
				set_mounted_or_hidden_mode(0)
			set_state_and_reset(2)
	elif st == 0:
		if play_spawn_sfx:
			if not owner_dead:
				emitted_sounds.append(SFX_PET_SPAWN)
			play_spawn_sfx = false
		if anim_res == 2:
			set_state_and_reset(8)


# @orig_method: 0x005BC0AF CGOPet::StepAnim
func step_anim() -> int:
	var res: int = super.step_anim()
	if res != -1:
		update_controller()
		update_animation_states(res)
	return res
