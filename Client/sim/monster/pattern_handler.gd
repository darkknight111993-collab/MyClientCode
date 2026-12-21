# @orig_class: CPatternHandler
# @c_ref: sub_75E814 (game_screen_matrix.md game_unknown_13: all 21 sub-codes v3 resolved)
# @status: done
class_name PatternHandler
extends RefCounted

# All 21 resolved sub-codes v3 of CGONpcBasicMon::sub_75E814 (game_unknown_13)
const SUBCODE_HP_HIT: int = 2
const SUBCODE_HIT_FLASH: int = 3
const SUBCODE_ATTACK_HIT: int = 4
const SUBCODE_CHAT_BALLOON: int = 5
const SUBCODE_STATE_BYTE: int = 6
const SUBCODE_COORD_A: int = 11
const SUBCODE_COORD_B: int = 12
const SUBCODE_COORD_C: int = 13
const SUBCODE_CALL_75C940: int = 14
const SUBCODE_SHOW_HIDE: int = 17
const SUBCODE_VTABLE_320: int = 19
const SUBCODE_VANISH: int = 20
const SUBCODE_VTABLE_360: int = 21
const SUBCODE_KICKED_EFFECT: int = 23
const SUBCODE_POS: int = 26
const SUBCODE_FREEZE_TOGGLE: int = 27
const SUBCODE_VTABLE_376: int = 30
const SUBCODE_VTABLE_284: int = 31
const SUBCODE_VTABLE_364: int = 34
const SUBCODE_SFX_286: int = 35
const SUBCODE_MP3_SFX: int = 37

const SUBCODE_V3_TABLE: Dictionary = {
	2: "hp_or_hit",
	3: "hit_flash_16",
	4: "attack_or_hit",
	5: "chat_balloon",
	6: "state_byte",
	11: "int16_coord_11",
	12: "int16_coord_12",
	13: "int16_coord_13",
	14: "sub_75C940",
	17: "show_or_hide",
	19: "vtable_320",
	20: "vanish_sub_75D8AB",
	21: "vtable_360",
	23: "kicked_object_effect_sfx_232",
	26: "set_pos",
	27: "freeze_unfreeze_sub_75D1DE_75D2B8",
	30: "vtable_376",
	31: "vtable_284",
	34: "vtable_364",
	35: "sfx_286",
	37: "mp3_or_sfx",
}

var current_pattern_id: int = -1
var pattern_timer_ms: int = 0


static func is_known_subcode(subcode: int) -> bool:
	return SUBCODE_V3_TABLE.has(subcode)


static func describe_subcode(subcode: int) -> String:
	return String(SUBCODE_V3_TABLE.get(subcode, "unknown_subcode"))


func start_pattern(pattern_id: int, duration_ms: int = 2000) -> void:
	current_pattern_id = pattern_id
	pattern_timer_ms = maxi(0, duration_ms)


func step(delta_ms: int) -> bool:
	if current_pattern_id < 0:
		return false
	pattern_timer_ms = maxi(0, pattern_timer_ms - maxi(0, delta_ms))
	if pattern_timer_ms == 0:
		current_pattern_id = -1
		return false
	return true
