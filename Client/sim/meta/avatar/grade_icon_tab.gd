# @orig_class: CGradeIconTab
# @c_ref: sub_904DEA, sub_904C61, sub_9048EE, shop_charte_matrix.md (CGradeIconTab)
# @status: done
class_name GradeIconTab
extends RefCounted

# Manages grade icon badge entries and lookup mapping to charte/LadderDeco/*, charte/GradeDeco/*,
# and GradeIconEffector.
# Verified C behavior (sub_904DEA, sub_9049A5, ca_part2.c:157501-157811):
#   - Passive badge renderer (not an interactive clickable tab; no OnMouse/hitbox in C).
#   - SetPos(x, y) stores this[15..16]; renders backdrop (alpha 127) + frame at (x, y)
#     and grade icon at OFFSET_GRADE_ICON = (-3, 6).
#   - Default ladder deco sprite: "LadderDeco/LadderDeco_A000" (charte/LadderDeco/LadderDeco_A000)
#   - Verified ladder icons in assets_compact.txt: charte/Icon/LadderDeco_A001icon .. A008icon
#   - Verified grade deco in assets_compact.txt: charte/GradeDeco/GradeDeco_S001_01 .. 08
const MAX_GRADE_TABS: int = 8
const OFFSET_GRADE_ICON: Vector2 = Vector2(-3.0, 6.0)
const BACKDROP_ALPHA: int = 127
const ASSET_DEFAULT_LADDER_DECO: String = "charte/LadderDeco/LadderDeco_A000"
const LADDER_ICON_PATHS: Dictionary = {
	1: "charte/Icon/LadderDeco_A001icon",
	2: "charte/Icon/LadderDeco_A002icon",
	3: "charte/Icon/LadderDeco_A003icon",
	4: "charte/Icon/LadderDeco_A004icon",
	5: "charte/Icon/LadderDeco_A005icon",
	6: "charte/Icon/LadderDeco_A006icon",
	7: "charte/Icon/LadderDeco_A007icon",
	8: "charte/Icon/LadderDeco_A008icon",
}

var entries: Dictionary = {} # grade_id -> {path, deco_id, label}
var selected_grade: int = 0
var default_sprite_path: String = ASSET_DEFAULT_LADDER_DECO
var is_enabled: bool = true
var effector: GradeIconEffector = null


# @c_ref: sub_904DEA (CGradeIconTab::CGradeIconTab)
func _init() -> void:
	entries = {}
	selected_grade = 0
	default_sprite_path = ASSET_DEFAULT_LADDER_DECO
	is_enabled = true
	effector = GradeIconEffector.new()


# @c_ref: CGradeIconTab::RegisterGrade
func register_grade(grade_id: int, deco_id: int, label: String = "") -> void:
	entries[grade_id] = {
		"grade_id": grade_id,
		"deco_id": deco_id,
		"path": "charte/GradeDeco/GradeDeco_S%03d_%02d" % [maxi(1, deco_id), maxi(1, grade_id)],
		"icon_path": str(LADDER_ICON_PATHS.get(grade_id, ASSET_DEFAULT_LADDER_DECO)),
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
	if entry.is_empty():
		return default_sprite_path
	return str(entry.get("path", default_sprite_path))


func get_ladder_icon_path(grade_id: int) -> String:
	return str(LADDER_ICON_PATHS.get(grade_id, ASSET_DEFAULT_LADDER_DECO))
