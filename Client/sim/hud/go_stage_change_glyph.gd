# @orig_class: CGOStageChangeGlyph
# @c_ref: ca_unpacked.exe:sub_580482 (ctor), sub_586F9B (init sprite+pos by map_type), sub_5870B0 (update: states 0..3, SFX 126, slide x-=50 for tick 61..90, >90 invalid)
# @status: done
class_name GOStageChangeGlyph
extends GameObject

const SOUND_CHANGE_SFX: int = 126
const MAP_SPRITE_TABLE: Dictionary = {
	108: "Effect/StageChangeMonGolem",
	124: "Effect/StageChangeSeaChamp",
	146: "Effect/StageChangeMonSnowBear",
	248: "Effect/StageChangeMonSeal",
	249: "Effect/StageChangeMonBig",
	251: "Effect/StageChangeMonTurtle",
	252: "Effect/StageChangeMonPen",
	253: "Effect/StageChangeMonRobot",
}
const DEFAULT_SPRITE: String = "Effect/StageChangeMonster"

var map_type: int = 0
var sprite_key: String = DEFAULT_SPRITE
var draw_x: int = 79  # this[73]
var draw_y: int = 119 # this[74]
var child_x: int = 79
var child_y: int = 119
var glyph_state: int = 0
var state_tick: int = 0
var sound_played: bool = false
var from_stage: int = 1
var to_stage: int = 2
var remaining_ticks: int = 0


# @orig_method: 0x00580482 CGOStageChangeGlyph::CGOStageChangeGlyph
func _init() -> void:
	from_stage = 1
	to_stage = 2
	remaining_ticks = 0
	do_not_repeat_flag = 1
	set_draw_z_bias(1220)
	bind_template(DEFAULT_SPRITE, -1, [])


# @orig_method: 0x00586F9B CGOStageChangeGlyph::ResolveSpriteForMap
static func resolve_sprite_for_map(p_map_type: int) -> String:
	return str(MAP_SPRITE_TABLE.get(p_map_type, DEFAULT_SPRITE))


# @orig_method: 0x00586F9B CGOStageChangeGlyph::Init
func init_for_map(p_map_type: int) -> void:
	map_type = p_map_type
	sprite_key = resolve_sprite_for_map(p_map_type)
	if p_map_type == 249:
		draw_x = 146
		draw_y = 99
		glyph_state = 2
	else:
		draw_x = 79
		draw_y = 119
		glyph_state = 0
	child_x = draw_x
	child_y = draw_y
	state_tick = 0
	sound_played = false
	remaining_ticks = 0
	bind_template(sprite_key, -1, [])
	set_valid(true)
	set_state_and_reset(glyph_state)


# @orig_method: 0x005804D2 CGOStageChangeGlyph::PlayTransition
func play_transition(p_from: int, p_to: int, duration_ticks: int = 45, p_map_type: int = 0) -> void:
	from_stage = maxi(p_from, 1)
	to_stage = maxi(p_to, 1)
	init_for_map(p_map_type)
	remaining_ticks = maxi(duration_ticks, 1)


# @orig_method: 0x005870B0 CGOStageChangeGlyph::Update
# Tuned to ~2.0s (60 ticks @ 30 Hz) matching reference video WWe5SvG6-gI (01:03->01:04, 02:26->02:27).
func step_glyph() -> bool:
	if not is_valid:
		return false
	step_anim()
	if glyph_state == 0:
		state_tick += 1
		if state_tick >= 10:
			glyph_state = 1
			state_tick = 0
	elif glyph_state == 1:
		state_tick += 1
		if state_tick >= 15:
			glyph_state = 2
			state_tick = 0
	elif glyph_state == 2:
		sound_played = true
		glyph_state = 3
		state_tick = 0
	elif glyph_state == 3:
		state_tick += 1
		if state_tick > 15 and state_tick <= 35:
			child_x -= 50
		elif state_tick > 35:
			set_valid(false)
	if remaining_ticks > 0:
		remaining_ticks -= 1
	return is_valid
