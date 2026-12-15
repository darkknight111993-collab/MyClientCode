# @orig_class: CGOSkillBombMissile
# @status: done
class_name GOSkillBombMissile
extends GameObject

const TEMPLATE_NAME: String = "Game/RPGBombMissile"
const TILE_SIZE: int = 40
const TILE_BOTTOM_OFFSET: int = 39
const CENTER_OFFSET_X: int = 8
const CENTER_OFFSET_Y: int = -10
const DEFAULT_SPEED: int = 7
const DEFAULT_DURATION_MS: int = 1000
const SKILL_TYPE_BOMB_MISSILE: int = 5
const PACKET_ID_RPG_SKILL: int = 188

var map_ref: RefCounted = null
var missile_id: int = -1
var owner_slot: int = 0
var skill_level: int = 0
var is_local_owner: bool = true
var speed: int = DEFAULT_SPEED
var power: int = 0
var dir: int = 3
var detonated: bool = false
var start_ms: int = 0
var duration_ms: int = DEFAULT_DURATION_MS
var expired: bool = false
var target_px_x: int = 0
var target_px_y: int = 0
var has_target: bool = false
var sub_state_83: int = 0

var emitted_impacts: Array[Dictionary] = []


static func u32(v: int) -> int:
	return v & 0xFFFFFFFF


# @orig_method: 0x007B46A2 CGOSkillBombMissile::CGOSkillBombMissile
func _init(p_owner_slot: int = 0, p_skill_level: int = 0, p_map: RefCounted = null) -> void:
	map_ref = p_map
	missile_id = -1
	owner_slot = s32(p_owner_slot)
	skill_level = s32(p_skill_level)
	is_local_owner = true
	speed = DEFAULT_SPEED
	power = 0
	dir = 3
	detonated = false
	start_ms = 0
	duration_ms = DEFAULT_DURATION_MS
	expired = false
	target_px_x = 0
	target_px_y = 0
	has_target = false
	sub_state_83 = 0


# @orig_method: 0x007B4A08 CGOSkillBombMissile::Spawn
func spawn(
	col: int,
	row: int,
	p_dir: int,
	p_power: int,
	p_target_x: int = 0,
	p_target_y: int = 0,
	now_ms: int = 0,
	states: Array = []
) -> void:
	dir = mini(maxi(p_dir, 0), 3)
	power = s32(p_power)
	target_px_x = s32(p_target_x)
	target_px_y = s32(p_target_y)
	has_target = true
	start_ms = u32(now_ms)
	detonated = false
	expired = false
	bind_template(TEMPLATE_NAME, -1, states)
	set_pos(s32(TILE_SIZE * col), s32(TILE_SIZE * row + TILE_BOTTOM_OFFSET))
	set_state_and_reset(dir)
	set_valid(true)
	sync_last_update_pos()


# @orig_method: 0x007B45F9 CGOSkillBombMissile::GetCenterTile
func get_center_tile() -> Vector2i:
	return Vector2i(int((pos_x + CENTER_OFFSET_X) / TILE_SIZE), int((pos_y + CENTER_OFFSET_Y) / TILE_SIZE))


# @orig_method: 0x007B462A CGOSkillBombMissile::GetCenterPos
func get_center_pos() -> Vector2i:
	return Vector2i(s32(pos_x + CENTER_OFFSET_X), s32(pos_y + CENTER_OFFSET_Y))


# @orig_method: 0x007B4134 CGOSkillBombMissile::StateToDir
static func state_to_dir(st: int) -> int:
	if st >= 0 and st <= 3:
		return st
	if st >= 5 and st <= 8:
		return st - 5
	if st >= 9 and st <= 12:
		return st - 9
	if st >= 14 and st <= 17:
		return st - 14
	if st >= 18 and st <= 21:
		return st - 18
	return 3


# @orig_method: 0x007B505C CGOSkillBombMissile::StepTowardTarget
func step_toward_target(step_dist: int = -1) -> int:
	var dist_in: int = speed if step_dist < 0 else step_dist
	var dx: int = absi(pos_x - target_px_x)
	var dy: int = absi(pos_y - target_px_y)
	if dx == 0 and dy == 0:
		has_target = false
		return 0
	var total: int = dx + dy
	var budget: int = int((5 * dist_in) / 4)
	var step_x: int = maxi(1, int((dx * budget) / total) + 1)
	var step_y: int = maxi(1, int((dy * budget) / total) + 1)
	var move_x: int = mini(step_x, dx)
	var move_y: int = mini(step_y, dy)
	var next_x: int = pos_x + move_x if target_px_x > pos_x else pos_x - move_x
	var next_y: int = pos_y + move_y if target_px_y > pos_y else pos_y - move_y
	set_pos(next_x, next_y)
	return 1


# @orig_method: 0x007B4AF6 CGOSkillBombMissile::EmitSkillImpact
func emit_skill_impact() -> void:
	if detonated:
		return
	detonated = true
	var cell: Vector2i = get_center_tile()
	if is_local_owner:
		emitted_impacts.append({
			"packet_id": PACKET_ID_RPG_SKILL,
			"skill_type": SKILL_TYPE_BOMB_MISSILE,
			"owner_slot": owner_slot,
			"skill_level": skill_level,
			"col": cell.x,
			"row": cell.y,
			"power": power,
			"dir": dir,
		})


# @orig_method: 0x007B489B CGOSkillBombMissile::AdvanceMissileState
func advance_missile_state(anim_res: int) -> void:
	if state == 4:
		set_valid(false)
		return
	if anim_res != 2:
		return
	if state >= 0 and state <= 3:
		set_state_and_reset(dir + 5)
	elif state >= 14 and state <= 17:
		set_state_and_reset(dir + 18)
	elif state >= 18 and state <= 20:
		set_state_and_reset(21)
	elif state == 21:
		set_valid(false)


# @orig_method: 0x007B56C3 CGOSkillBombMissile::Tick
func tick(now_ms: int) -> int:
	if not is_valid:
		return 0
	var elapsed: int = s32(u32(now_ms) - start_ms)
	if not expired and elapsed >= duration_ms:
		expired = true
		set_state_and_reset(dir + 14)
		emit_skill_impact()
	elif has_target and not expired:
		step_toward_target(speed)
		if not has_target:
			expired = true
			set_state_and_reset(dir + 14)
			emit_skill_impact()
	var anim_res: int = super.step_anim()
	advance_missile_state(anim_res)
	return anim_res


# @orig_method: 0x007B496A CGOSkillBombMissile::CanDraw
func can_draw() -> bool:
	return is_valid and has_template()


# @orig_method: 0x007B49EA CGOSkillBombMissile::Render
func get_render_state(elapsed_ms: int = 0) -> Dictionary:
	return {
		"visible": can_draw(),
		"template": template_name,
		"state": state,
		"pos": get_interpolated_pos(elapsed_ms),
		"center_tile": get_center_tile(),
	}
