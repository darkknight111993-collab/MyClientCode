# @orig_class: CGradeIconTab
# @c_ref: sub_904DEA, sub_904C61, sub_9048EE, sub_9049A5
# @port_phase: P2_UI_CORE
class_name CAGradeIconTab
extends CAWndView

# Direct view port of CGradeIconTab (ca_part2.c:157472-157828), paired with GradeIconTab sim.
# Verified C behavior (sub_904DEA, sub_9049A5):
#   - Passive badge renderer (no interactive tabs/hitboxes in C; positioned by caller via SetPos).
#   - Draws backdrop (alpha 127) + frame at (x, y) and grade icon at OFFSET_GRADE_ICON (-3, 6).
#   - Default sprite: charte/LadderDeco/LadderDeco_A000 (aLadderdecoA000)
#   - Verified ladder icon sprites: charte/Icon/LadderDeco_A001icon .. A008icon

signal grade_selected(grade_id: int, sprite_path: String)

const ASSET_DEFAULT_LADDER_DECO: String = "charte/LadderDeco/LadderDeco_A000"
const OFFSET_GRADE_ICON: Vector2 = Vector2(-3.0, 6.0)
const BACKDROP_ALPHA: int = 127

var sim_tab: GradeIconTab = null
var flag_img: CACtrlImage = null
var icon_img: CACtrlImage = null


# @c_ref: sub_904DEA, sub_9049A5 (ca_part2.c:157501-157811)
func _init(p_id: int = 0, p_pos: Vector2 = Vector2.ZERO) -> void:
	super._init(p_id, p_pos, Vector2.ZERO)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	sim_tab = GradeIconTab.new()
	flag_img = CACtrlImage.new(p_id * 10, Vector2.ZERO)
	flag_img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	register_ctrl(p_id * 10, flag_img)
	icon_img = CACtrlImage.new(p_id * 10 + 1, OFFSET_GRADE_ICON)
	icon_img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	register_ctrl(p_id * 10 + 1, icon_img)


func bind_slot_badge(flag_res: CAImageResource, grade_res: CAImageResource, pos: Vector2 = Vector2.ZERO) -> void:
	position = pos
	orig_pos = pos
	if flag_img != null:
		if flag_res != null and flag_res.is_valid():
			flag_img.bind_image(flag_res, flag_res.get_frame_offset_wrapped(0), false, false)
			flag_img.visible = true
		else:
			flag_img.visible = false
	if icon_img != null:
		if grade_res != null and grade_res.is_valid():
			icon_img.bind_image(grade_res, OFFSET_GRADE_ICON + grade_res.get_frame_offset_wrapped(0), false, false)
			icon_img.visible = true
		else:
			icon_img.visible = false
	visible = (flag_res != null and flag_res.is_valid()) or (grade_res != null and grade_res.is_valid())


func bind_sim_tab(p_sim: GradeIconTab) -> void:
	sim_tab = p_sim if p_sim != null else GradeIconTab.new()


func select_grade(grade_id: int, img_lib: CAImageLib = null) -> String:
	var entry: Dictionary = sim_tab.select_grade(grade_id)
	var path: String = str(entry.get("icon_path", sim_tab.get_ladder_icon_path(grade_id)))
	if path.is_empty():
		path = ASSET_DEFAULT_LADDER_DECO
	if img_lib != null:
		var res: CAImageResource = img_lib.load_sprite(path)
		if res != null and res.is_valid():
			icon_img.bind_image(res, OFFSET_GRADE_ICON, false, false)
	grade_selected.emit(grade_id, path)
	return path
