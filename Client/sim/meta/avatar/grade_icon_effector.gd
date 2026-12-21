# @orig_class: CGradeIconEffector
# @c_ref: shop_charte_matrix.md (CGradeIconEffector)
# @status: done
class_name GradeIconEffector
extends RefCounted

# Draws grade icon effect overlays (GradeDeco/*, fx/Ladder/*) in Shop, MyInfo, and GameSlot.
var grade_id: int = 0
var deco_id: int = 0
var sprite_path: String = ""
var frame_index: int = 0
var elapsed_ms: int = 0
var frame_duration_ms: int = 120
var active: bool = false


# @c_ref: CGradeIconEffector::CGradeIconEffector
func _init(p_grade_id: int = 0, p_deco_id: int = 0) -> void:
	grade_id = p_grade_id
	deco_id = p_deco_id
	if p_deco_id > 0:
		bind_grade_deco(p_grade_id, p_deco_id)


# @c_ref: CGradeIconEffector::BindGradeDeco
func bind_grade_deco(p_grade_id: int, p_deco_id: int) -> String:
	grade_id = p_grade_id
	deco_id = p_deco_id
	if p_deco_id <= 0:
		sprite_path = ""
		active = false
		return ""
	sprite_path = "GradeDeco/GradeDeco_S%03d_%02d" % [p_deco_id, maxi(1, p_grade_id)]
	frame_index = 0
	elapsed_ms = 0
	active = true
	return sprite_path


# @c_ref: CGradeIconEffector::Step
func step(delta_ms: int, total_frames: int = 1) -> int:
	if not active or delta_ms <= 0:
		return frame_index
	elapsed_ms += delta_ms
	if frame_duration_ms > 0 and total_frames > 1:
		frame_index = (elapsed_ms / frame_duration_ms) % total_frames
	return frame_index


func clear() -> void:
	grade_id = 0
	deco_id = 0
	sprite_path = ""
	frame_index = 0
	elapsed_ms = 0
	active = false
