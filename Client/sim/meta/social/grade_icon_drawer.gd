# @orig_class: CGradeIconDrawer
# @status: done
class_name GradeIconDrawer
extends RefCounted


# @orig_method: 0x0090418A CGradeIconDrawer::GetGradeKey
static func get_grade_key(tier_id: int) -> String:
	var clamped: int = clampi(tier_id, 1, 5)
	return "UI/GradeTier_%d" % clamped
