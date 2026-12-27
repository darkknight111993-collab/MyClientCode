# @orig_class: CGOStageStartGlyph
# @c_ref: ca_unpacked.exe:sub_587178 (ctor, 11 slots), sub_5872E6 (init Effect/StageStart + Effect/StageNumberStart + Effect/StartGame), sub_587412 (update, states 0..11)
# @status: done
class_name GOStageStartGlyph
extends GameObject

const SPRITE_STAGE_START: String = "Effect/StageStart"
const SPRITE_STAGE_NUM_START: String = "Effect/StageNumberStart"
const SPRITE_START_GAME: String = "Effect/StartGame"
const SLOT_COUNT: int = 11

const TARGET_POSITIONS: Array[Vector2i] = [
	Vector2i(3000, 218), Vector2i(3000, 218), Vector2i(3000, 218), Vector2i(396, 218),
	Vector2i(146, 285), Vector2i(192, 285), Vector2i(239, 285), Vector2i(295, 285),
	Vector2i(349, 285), Vector2i(401, 285), Vector2i(464, 285),
]

var stage_index: int = 0 # 0-based this[541]
var stage_number: int = 1
var offset_x: int = 0
var offset_y: int = 0
var glyph_state: int = 0
var state_tick: int = 0
var remaining_ticks: int = 0
var child_slots: Array[Dictionary] = []


# @orig_method: 0x00587178 CGOStageStartGlyph::CGOStageStartGlyph
func _init(p_stage_idx: int = 0, p_offset_x: int = 0, p_offset_y: int = 0) -> void:
	stage_index = maxi(p_stage_idx, 0)
	stage_number = stage_index + 1
	offset_x = p_offset_x
	offset_y = p_offset_y
	remaining_ticks = 0
	do_not_repeat_flag = 1
	set_draw_z_bias(1220)
	bind_template(SPRITE_START_GAME, -1, [])
	_reset_slots()


func _reset_slots() -> void:
	child_slots.clear()
	for i: int in range(SLOT_COUNT):
		var target: Vector2i = TARGET_POSITIONS[i] + Vector2i(offset_x, offset_y)
		if i < 3:
			child_slots.append({
				"sprite": SPRITE_STAGE_START, "frame": i,
				"x": target.x - 20, "y": target.y - 342,
				"target_x": target.x, "target_y": target.y, "active": true,
			})
		elif i == 3:
			child_slots.append({
				"sprite": SPRITE_STAGE_NUM_START, "frame": stage_index,
				"x": target.x - 20, "y": target.y - 342,
				"target_x": target.x, "target_y": target.y, "active": true,
			})
		else:
			child_slots.append({
				"sprite": SPRITE_START_GAME, "frame": i - 4,
				"x": target.x - 20, "y": target.y - 42,
				"target_x": target.x, "target_y": target.y, "active": false,
			})


# @orig_method: 0x005872E6 CGOStageStartGlyph::Init
func play_stage_start(p_stage: int, duration_ticks: int = 50) -> void:
	stage_number = maxi(p_stage, 1)
	stage_index = stage_number - 1
	glyph_state = 0
	state_tick = 0
	remaining_ticks = maxi(duration_ticks, 1)
	_reset_slots()
	set_valid(true)
	set_state_and_reset(0)


# @orig_method: 0x00587412 CGOStageStartGlyph::Update
func step_glyph() -> bool:
	if not is_valid:
		return false
	step_anim()
	if glyph_state < 3:
		child_slots[glyph_state]["y"] = int(child_slots[glyph_state]["y"]) + 100
		state_tick += 1
		if state_tick >= 3:
			glyph_state += 1
			state_tick = 0
	elif glyph_state == 3:
		state_tick += 1
		if state_tick > 3:
			glyph_state = 4
			state_tick = 0
	elif glyph_state == 4:
		state_tick += 1
		if state_tick > 3:
			glyph_state = 5
			state_tick = 0
			for i: int in range(4, SLOT_COUNT):
				child_slots[i]["active"] = true
	elif glyph_state == 5:
		state_tick += 1
		if state_tick > 62:
			glyph_state = 6
			state_tick = 0
	elif glyph_state < 11:
		var idx_a: int = glyph_state - 6
		var idx_b: int = glyph_state - 3
		state_tick += 1
		if state_tick <= 6:
			if idx_a >= 0 and idx_a < SLOT_COUNT:
				child_slots[idx_a]["y"] = int(child_slots[idx_a]["y"]) - 80
			if idx_b >= 0 and idx_b < SLOT_COUNT:
				child_slots[idx_b]["y"] = int(child_slots[idx_b]["y"]) + 80
		else:
			if idx_a >= 0 and idx_a < SLOT_COUNT:
				child_slots[idx_a]["active"] = false
			if idx_b >= 0 and idx_b < SLOT_COUNT:
				child_slots[idx_b]["active"] = false
			glyph_state += 1
			state_tick = 0
	else:
		set_valid(false)
	if remaining_ticks > 0:
		remaining_ticks -= 1
	return is_valid
