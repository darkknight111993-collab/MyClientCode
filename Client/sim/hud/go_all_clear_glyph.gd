# @orig_class: CGOAllClearGlyph
# @c_ref: ca_unpacked.exe:sub_587987 (ctor, 13 slots), sub_587AF8 (init Effect/All + Effect/ClearAll), sub_587BE4 (update, SFX 173, states 0..8)
# @status: done
class_name GOAllClearGlyph
extends GameObject

const SPRITE_ALL: String = "Effect/All"
const SPRITE_CLEAR_ALL: String = "Effect/ClearAll"
const SLOT_COUNT: int = 13
const ALL_SLOT_COUNT: int = 5
const SOUND_CLEAR_SFX: int = 173

const TARGET_POSITIONS: Array[Vector2i] = [
	Vector2i(220, 32), Vector2i(252, 32), Vector2i(290, 32), Vector2i(336, 32), Vector2i(376, 32),
	Vector2i(125, 87), Vector2i(175, 87), Vector2i(225, 87), Vector2i(275, 87),
	Vector2i(325, 87), Vector2i(375, 87), Vector2i(425, 87), Vector2i(475, 87),
]

var glyph_state: int = 0
var state_tick: int = 0
var sound_played: bool = false # this[532]
var offset_x: int = 0          # this[533]
var offset_y: int = 0          # this[534]
var child_slots: Array[Dictionary] = []


# @orig_method: 0x00587987 CGOAllClearGlyph::CGOAllClearGlyph
func _init() -> void:
	do_not_repeat_flag = 1
	set_draw_z_bias(1220)
	bind_template(SPRITE_CLEAR_ALL, -1, [])
	_reset_slots()


func _reset_slots() -> void:
	child_slots.clear()
	for i: int in range(SLOT_COUNT):
		var target: Vector2i = TARGET_POSITIONS[i]
		var is_top: bool = i < ALL_SLOT_COUNT
		child_slots.append({
			"sprite": SPRITE_ALL if is_top else SPRITE_CLEAR_ALL,
			"frame": i if is_top else (i - ALL_SLOT_COUNT),
			"x": target.x + offset_x - 20,
			"y": target.y + offset_y - (642 if is_top else 42),
			"target_x": target.x + offset_x,
			"target_y": target.y + offset_y,
			"active": is_top,
		})


# @orig_method: 0x00587AF8 CGOAllClearGlyph::Init
func play_all_clear() -> void:
	glyph_state = 0
	state_tick = 0
	sound_played = false
	_reset_slots()
	set_valid(true)
	set_state_and_reset(0)


# @orig_method: 0x00587BE4 CGOAllClearGlyph::Update
func step_glyph() -> bool:
	if not is_valid:
		return false
	step_anim()
	if glyph_state < ALL_SLOT_COUNT:
		if state_tick == 0 and not sound_played:
			sound_played = true
		child_slots[glyph_state]["y"] = int(child_slots[glyph_state]["y"]) + 100
		state_tick += 1
		if state_tick > 5:
			glyph_state += 1
			state_tick = 0
	elif glyph_state == 5:
		state_tick += 1
		if state_tick > 6:
			glyph_state = 6
			state_tick = 0
	elif glyph_state == 6:
		state_tick += 1
		if state_tick > 6:
			glyph_state = 7
			state_tick = 0
			for i: int in range(ALL_SLOT_COUNT, SLOT_COUNT):
				child_slots[i]["active"] = true
	elif glyph_state == 7:
		state_tick += 1
		if state_tick > 62:
			glyph_state = 8
			state_tick = 0
	else:
		set_valid(false)
	return is_valid
