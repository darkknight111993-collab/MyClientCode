# @orig_class: CGradeIconTab
# @c_ref: shop_charte_matrix.md (CGradeIconTab)
# @status: done
class_name GradeIconTab
extends RefCounted

# Manages grade icon tab entries and lookup mapping to GradeDeco/* and GradeIconEffector.
const MAX_GRADE_TABS: int = 8

var entries: Dictionary = {} # grade_id -> {path, deco_id, label}
var selected_grade: int = 0
var effector: GradeIconEffector = null


# @c_ref: CGradeIconTab::CGradeIconTab
func _init() -> void:
	entries = {}
	selected_grade = 0
	effector = GradeIconEffector.new()


# @c_ref: CGradeIconTab::RegisterGrade
func register_grade(grade_id: int, deco_id: int, label: String = "") -> void:
	entries[grade_id] = {
		"grade_id": grade_id,
		"deco_id": deco_id,
		"path": "GradeDeco/GradeDeco_S%03d_%02d" % [maxi(1, deco_id), maxi(1, grade_id)],
		"label": label,
	}


# @c_ref: CGradeIconTab::SelectGrade
func select_grade(grade_id: int) -> Dictionary:
	selected_grade = grade_id
	var entry: Dictionary = entries.get(grade_id, {})
	if not entry.is_empty():
		effector.bind_grade_deco(grade_id, int(entry.get("deco_id", 0)))
	else:
		effector.clear()
	return entry


func get_sprite_path(grade_id: int) -> String:
	var entry: Dictionary = entries.get(grade_id, {})
	return str(entry.get("path", ""))
