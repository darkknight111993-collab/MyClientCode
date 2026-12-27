# @orig_class: CGOStageClearGlyph
# @c_ref: ca_unpacked.exe:sub_5875BF (ctor, 12 slots), sub_58772A (init Effect/StageEnd + Effect/StageNumberEnd + Effect/Clear), sub_587853 (update, SFX 173, states 0..6)
# @status: done
class_name GOStageClearGlyph
extends GameObject

const SPRITE_STAGE_END: String = "Effect/StageEnd"
const SPRITE_STAGE_NUM_END: String = "Effect/StageNumberEnd"
const SPRITE_CLEAR: String = "Effect/Clear"
const SLOT_COUNT: int = 12
const SOUND_CLEAR_SFX: int = 173

const TARGET_POSITIONS: Array[Vector2i] = [
	Vector2i(241, 32), Vector2i(290, 32), Vector2i(331, 32), Vector2i(388, 32),
	Vector2i(125, 87), Vector2i(175, 87), Vector2i(225, 87), Vector2i(275, 87),
	Vector2i(325, 87), Vector2i(375, 87), Vector2i(425, 87), Vector2i(475, 87),
]

var stage_index: int = 0 # 0-based this[722]
var stage_number: int = 1
var glyph_state: int = 0
var state_tick: int = 0
var sound_played: bool = false # this[723]
var remaining_ticks: int = 0
var child_slots: Array[Dictionary] = []


# @orig_method: 0x005875BF CGOStageClearGlyph::CGOStageClearGlyph
func _init(p_stage_idx: int = 0) -> void:
	stage_index = maxi(p_stage_idx, 0)
	stage_number = stage_index + 1
	remaining_ticks = 0
	do_not_repeat_flag = 1
	set_draw_z_bias(1220)
	bind_template(SPRITE_CLEAR, -1, [])
	_reset_slots()


func _reset_slots() -> void:
	child_slots.clear()
	for i: int in range(SLOT_COUNT):
		var target: Vector2i = TARGET_POSITIONS[i]
		if i < 3:
			child_slots.append({
				"sprite": SPRITE_STAGE_END, "frame": i,
				"x": target.x - 20, "y": target.y - 442,
				"target_x": target.x, "target_y": target.y, "active": true,
			})
		elif i == 3:
			child_slots.append({
				"sprite": SPRITE_STAGE_NUM_END, "frame": stage_index,
				"x": target.x - 20, "y": target.y - 42,
				"target_x": target.x, "target_y": target.y, "active": true,
			})
		else:
			child_slots.append({
				"sprite": SPRITE_CLEAR, "frame": i - 4,
				"x": target.x - 20, "y": target.y - 42,
				"target_x": target.x, "target_y": target.y, "active": false,
			})


# @orig_method: 0x0058772A CGOStageClearGlyph::Init
func play_stage_clear(p_stage: int, duration_ticks: int = 60) -> void:
	stage_number = maxi(p_stage, 1)
	stage_index = stage_number - 1
	glyph_state = 0
	state_tick = 0
	sound_played = false
	remaining_ticks = maxi(duration_ticks, 1)
	_reset_slots()
	set_valid(true)
	set_state_and_reset(0)


# @orig_method: 0x00587853 CGOStageClearGlyph::Update
func step_glyph() -> bool:
	if not is_valid:
		return false
	step_anim()
	if glyph_state < 3:
		if state_tick == 0 and not sound_played:
			sound_played = true
		child_slots[glyph_state]["y"] = int(child_slots[glyph_state]["y"]) + 100
		state_tick += 1
		if state_tick > 3:
			glyph_state += 1
			state_tick = 0
	elif glyph_state == 3:
		state_tick += 1
		if state_tick > 6:
			glyph_state = 4
			state_tick = 0
	elif glyph_state == 4:
		state_tick += 1
		if state_tick > 6:
			glyph_state = 5
			state_tick = 0
			for i: int in range(4, SLOT_COUNT):
				child_slots[i]["active"] = true
	elif glyph_state == 5:
		state_tick += 1
		if state_tick > 62:
			glyph_state = 6
			state_tick = 0
	else:
		set_valid(false)
	if remaining_ticks > 0:
		remaining_ticks -= 1
	return is_valid
