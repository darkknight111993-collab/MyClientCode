# @orig_class: CNaviContentListWnd
# @c_ref: sub_4BB439, sub_4BB4FD, sub_4BBB61
# @port_phase: P2_UI_CORE
class_name CANaviContentListWnd
extends CAWndView

# Direct port of CNaviContentListWnd (ca_part1.c:153135-153629).
# Verified C constants & assets in assets_compact.txt (sub_4BBB61):
#   - Inherits CViewWnd (sub_A81611 / CAWndView)
#   - Fold button ID = 1407070001 at (6, 2), sprite "BnbNavi/ContentListWnd_Btn_TitleBarFold"
#   - Unfold button ID = 1407070002 at (6, 2), sprite "BnbNavi/ContentListWnd_Btn_TitleBarUnfold"
#   - Vertical scrollbar ID = 1407070003 at (203, 24), width 15, height = section_h - 24, step = 10
#   - Titlebar backdrop images: "BnbNavi/ContentListWnd_Img_TitleBarFold",
#                               "BnbNavi/ContentListWnd_Img_TitleBarUnfold"
#   - New icon: "BnbNavi/ContentListWnd_Img_NewIcon"
#   - Scrollbar track: "BnbNavi/ContentListWnd_Img_VScroll" + CACtrlPosition (small vscroll)

signal fold_changed(category_id: int, is_folded: bool)
signal content_item_clicked(category_id: int, ctrl: CABnbNaviContentCtrl)

const CTRL_ID_FOLD: int = 1407070001
const CTRL_ID_UNFOLD: int = 1407070002
const CTRL_ID_VSCROLL: int = 1407070003
const POS_BTN_FOLD: Vector2 = Vector2(6.0, 2.0)
const POS_BTN_UNFOLD: Vector2 = Vector2(6.0, 2.0)
const VSCROLL_X: int = 203
const VSCROLL_Y: int = 24
const VSCROLL_W: int = 15
const VSCROLL_H_INSET: int = 24
const SCROLL_STEP: int = 10

const ASSET_BTN_FOLD: String = "BnbNavi/ContentListWnd_Btn_TitleBarFold"
const ASSET_BTN_UNFOLD: String = "BnbNavi/ContentListWnd_Btn_TitleBarUnfold"
const ASSET_IMG_TITLE_FOLD: String = "BnbNavi/ContentListWnd_Img_TitleBarFold"
const ASSET_IMG_TITLE_UNFOLD: String = "BnbNavi/ContentListWnd_Img_TitleBarUnfold"
const ASSET_IMG_NEW_ICON: String = "BnbNavi/ContentListWnd_Img_NewIcon"
const ASSET_IMG_VSCROLL: String = "BnbNavi/ContentListWnd_Img_VScroll"

var category_id: int = 0
var category_title: String = ""
var is_folded: bool = false
var has_new_badge: bool = false

var btn_fold: CACtrlButton = null
var btn_unfold: CACtrlButton = null
var scrollbar: CACtrlPosition = null
var new_icon: CACtrlImage = null
var content_ctrls: Array[CABnbNaviContentCtrl] = []
var _bg_fold_res: CAImageResource = null
var _bg_unfold_res: CAImageResource = null


# @c_ref: sub_4BB439 (ca_part1.c:153135-153154)
func _init(p_category_id: int = 0, p_title: String = "", p_folded: bool = false) -> void:
	super._init(p_category_id, Vector2.ZERO, Vector2.ZERO)
	category_id = p_category_id
	category_title = p_title
	is_folded = p_folded
	_build_controls()


func _build_controls() -> void:
	btn_fold = CACtrlButton.new(CTRL_ID_FOLD, POS_BTN_FOLD)
	btn_fold.no_fallback_draw = true
	register_ctrl(CTRL_ID_FOLD, btn_fold)

	btn_unfold = CACtrlButton.new(CTRL_ID_UNFOLD, POS_BTN_UNFOLD)
	btn_unfold.no_fallback_draw = true
	register_ctrl(CTRL_ID_UNFOLD, btn_unfold)

	scrollbar = CACtrlPosition.new(
		CTRL_ID_VSCROLL,
		Vector2(float(VSCROLL_X), float(VSCROLL_Y)),
		Vector2(float(VSCROLL_W), 0.0),
		true,
		true
	)
	register_ctrl(CTRL_ID_VSCROLL, scrollbar)

	new_icon = CACtrlImage.new(1407070004, Vector2.ZERO)
	new_icon.visible = false
	register_ctrl(1407070004, new_icon)
	_sync_fold_state()


# @c_ref: sub_4BBB61 (ca_part1.c:153519-153629)
func bind_assets(img_lib: CAImageLib) -> bool:
	if img_lib == null:
		return false
	var any_ok: bool = false
	_bg_fold_res = img_lib.load_sprite(ASSET_IMG_TITLE_FOLD)
	_bg_unfold_res = img_lib.load_sprite(ASSET_IMG_TITLE_UNFOLD)
	if btn_fold != null and btn_fold.bind_sprite(img_lib, [ASSET_BTN_FOLD], POS_BTN_FOLD, "", Vector2.ZERO, "blue", true):
		any_ok = true
	if btn_unfold != null and btn_unfold.bind_sprite(img_lib, [ASSET_BTN_UNFOLD], POS_BTN_UNFOLD, "", Vector2.ZERO, "blue", true):
		any_ok = true
	if scrollbar != null and scrollbar.bind_assets(img_lib, true, ASSET_IMG_VSCROLL):
		any_ok = true
	var ni_res: CAImageResource = img_lib.load_sprite(ASSET_IMG_NEW_ICON)
	if ni_res != null and ni_res.is_valid():
		new_icon.bind_image(ni_res, Vector2.ZERO, false, false)
		any_ok = true
	_sync_fold_state()
	return any_ok


func add_content(ctrl: CABnbNaviContentCtrl) -> int:
	if ctrl == null:
		return -1
	content_ctrls.append(ctrl)
	if ctrl.get_parent() != self:
		add_child(ctrl)
	if not ctrl.content_clicked.is_connected(_on_item_clicked):
		ctrl.content_clicked.connect(_on_item_clicked)
	ctrl.visible = not is_folded
	_recompute_new_badge()
	_sync_scroll_range()
	return content_ctrls.size() - 1


func clear_contents() -> void:
	for c: CABnbNaviContentCtrl in content_ctrls:
		if is_instance_valid(c):
			c.queue_free()
	content_ctrls.clear()
	has_new_badge = false
	if new_icon != null:
		new_icon.visible = false
	_sync_scroll_range()


func set_folded(folded: bool) -> void:
	if is_folded == folded:
		return
	is_folded = folded
	_sync_fold_state()
	fold_changed.emit(category_id, is_folded)


func _sync_fold_state() -> void:
	if btn_fold != null:
		btn_fold.visible = not is_folded
	if btn_unfold != null:
		btn_unfold.visible = is_folded
	if scrollbar != null:
		scrollbar.visible = not is_folded and content_ctrls.size() > 0
	for c: CABnbNaviContentCtrl in content_ctrls:
		if is_instance_valid(c):
			c.visible = not is_folded
	var bg_res: CAImageResource = _bg_fold_res if is_folded else _bg_unfold_res
	if bg_res != null and bg_res.is_valid():
		set_bg_image(bg_res, false)


func _recompute_new_badge() -> void:
	has_new_badge = false
	for c: CABnbNaviContentCtrl in content_ctrls:
		if is_instance_valid(c) and (c.is_new or c.is_unread):
			has_new_badge = true
			break
	if new_icon != null:
		new_icon.visible = has_new_badge


func _sync_scroll_range() -> void:
	if scrollbar != null:
		scrollbar.set_range(0, maxi(0, content_ctrls.size() - 1), 1, 1)


func _on_item_clicked(ctrl: CABnbNaviContentCtrl) -> void:
	_recompute_new_badge()
	content_item_clicked.emit(category_id, ctrl)


func _on_child_command(cid: int) -> void:
	super._on_child_command(cid)
	if cid == CTRL_ID_FOLD:
		set_folded(true)
	elif cid == CTRL_ID_UNFOLD:
		set_folded(false)
