# @orig_class: CGOFallingNuclearBomb
# @status: done
class_name GOFallingNuclearBomb
extends GameObject

# TODO_VERIFY: sub_7B3DD6 (ca_part1.c:780425) passes off_E42A38[0] (unresolved .rdata pointer not in strings.txt); verify exact template string from IDA .i64.
const TEMPLATE_NAME: String = ""
const SHADOW_TEMPLATE: String = "Shadow/Shadow"
const TILE_SIZE: int = 40
const TARGET_Y_OFFSET: int = 25
const START_ROW_OFFSET: int = 5
const SKILL_TYPE_FALLING_NUCLEAR: int = 3
const PACKET_ID_RPG_SKILL: int = 188

var target_col: int = 0
var target_row: int = 0
var power: int = 0
var target_x: int = -1
var target_y: int = -1
var fall_speed: int = 0
var shadow_template: String = SHADOW_TEMPLATE
var owner_id: int = 0
var skill_level: int = 0
var aux_45: int = 0
var is_local_owner: bool = true

var emitted_impacts: Array[Dictionary] = []


# @orig_method: 0x007B3DD6 CGOFallingNuclearBomb::CGOFallingNuclearBomb
func _init(p_owner_id: int = 0, p_skill_level: int = 0, states: Array = [], p_template_override: String = TEMPLATE_NAME) -> void:
	owner_id = s32(p_owner_id)
	skill_level = s32(p_skill_level)
	target_col = 0
	target_row = 0
	power = 0
	target_x = -1
	target_y = -1
	fall_speed = 0
	shadow_template = SHADOW_TEMPLATE
	aux_45 = 0
	if not p_template_override.is_empty():
		bind_template(p_template_override, -1, states)
	set_state_and_reset(0)


# @orig_method: 0x007B3E86 CGOFallingNuclearBomb::InitTarget
func init_target(col: int, row: int, p_power: int) -> void:
	target_col = s32(col)
	target_row = s32(row)
	power = s32(p_power)
	target_x = s32(TILE_SIZE * target_col)
	target_y = s32(TILE_SIZE * target_row + TARGET_Y_OFFSET)
	set_pos(target_x, s32(TILE_SIZE * (target_row - START_ROW_OFFSET)))
	fall_speed = 0
	set_state_and_reset(0)
	set_valid(true)
	sync_last_update_pos()


# @orig_method: 0x007B3EF5 CGOFallingNuclearBomb::Tick
func step_anim() -> int:
	if state == 0:
		if pos_y < target_y:
			fall_speed = s32(fall_speed + 1)
			set_pos(pos_x, s32(pos_y + fall_speed))
			return super.step_anim()
		set_state_and_reset(1)
		set_pos(target_x, target_y)
		if is_local_owner:
			emitted_impacts.append({
				"packet_id": PACKET_ID_RPG_SKILL,
				"skill_type": SKILL_TYPE_FALLING_NUCLEAR,
				"owner_id": owner_id,
				"skill_level": skill_level,
				"col": target_col,
				"row": target_row,
				"power": power,
			})
		return super.step_anim()
	var r: int = super.step_anim()
	if state == 1 and r == 2:
		set_valid(false)
	return r


# @orig_method: 0x007B4055 CGOFallingNuclearBomb::Render
func get_render_state(cam_offset: Vector2i = Vector2i.ZERO) -> Dictionary:
	return {
		"visible": is_valid,
		"template": template_name,
		"state": state,
		"pos": Vector2i(s32(pos_x + cam_offset.x), s32(pos_y + cam_offset.y)),
		"draw_shadow": state == 0,
		"shadow_template": shadow_template,
		"shadow_pos": Vector2i(s32(pos_x + cam_offset.x), s32(target_y + cam_offset.y)),
	}
