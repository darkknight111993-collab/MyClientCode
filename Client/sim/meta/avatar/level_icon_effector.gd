# @orig_class: CLevelIconEffector
# @c_ref: game_slot_matrix.md (CLevelIconEffector)
# @status: done
class_name LevelIconEffector
extends RefCounted

# Draws level icon + aura effects at GameSlot (72, 60) and profile views.
const DEFAULT_SLOT_OFFSET: Vector2i = Vector2i(72, 60)

var level: int = 1
var sprite_key: String = ""
var frame_index: int = 0
var elapsed_ms: int = 0
var frame_duration_ms: int = 100
var enabled: bool = true


# @c_ref: CLevelIconEffector::CLevelIconEffector
func _init(p_level: int = 1) -> void:
	set_level(p_level)


# @c_ref: CLevelIconEffector::SetLevel
func set_level(p_level: int) -> String:
	level = clampi(p_level, 1, 999)
	sprite_key = "LevelIcons/LevelIcon_%03d" % level
	frame_index = 0
	elapsed_ms = 0
	return sprite_key


# @c_ref: CLevelIconEffector::Step
func step(delta_ms: int, total_frames: int = 1) -> int:
	if not enabled or delta_ms <= 0:
		return frame_index
	elapsed_ms += delta_ms
	if frame_duration_ms > 0 and total_frames > 1:
		frame_index = (elapsed_ms / frame_duration_ms) % total_frames
	return frame_index
