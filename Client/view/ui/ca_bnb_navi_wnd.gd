# @orig_class: CBnbNaviWnd
# @c_ref: sub_4BBFC5, sub_4BC123, sub_4BBA11, sub_4BC270, sub_4BC29C, sub_4BC3AF
# @port_phase: P2_UI_CORE
class_name CABnbNaviWnd
extends CAWndView

# Direct port of CBnbNaviWnd (ca_part1.c:153713-154252).
# Verified C constants & fields (sub_4BBFC5 / sub_4BC270 / sub_4BC29C / sub_4BC3AF):
#   - Inherits CViewWnd (sub_A81611 / CAWndView), default pos (553, 30)
#   - Height clamp bounds: MIN_HEIGHT = 112 (this[63]), MAX_HEIGHT = 350 (this[64]), is_hidden = false
#   - Hide button ID = 140610000, Show button ID = 140610001, both at (141, 0)
#   - Vertical scrollbar ID = 140610002 at (229, 21), width 15, height = panel_h - 25, scroll step = 10
#   - 4 CNaviContentListWnd sections at x=6, start_y=21, width=218, init_h=20, gap_y=2, y = 21 - 10 * scroll_pos
# Verified assets in assets_compact.txt:
#   - BnbNavi/MainWnd_Img_BG
#   - BnbNavi/MainWnd_Bt_Hide
#   - BnbNavi/MainWnd_Bt_Show

signal panel_hidden_changed(hidden: bool)
signal navi_content_clicked(category_id: int, ctrl: CABnbNaviContentCtrl)

const SECTION_COUNT: int = 4
const DEFAULT_POS: Vector2 = Vector2(553.0, 30.0)
const MIN_HEIGHT: int = 112
const MAX_HEIGHT: int = 350
const METRIC_63_DEFAULT: int = MIN_HEIGHT
const METRIC_64_DEFAULT: int = MAX_HEIGHT

const CTRL_ID_HIDE: int = 140610000
const CTRL_ID_SHOW: int = 140610001
const CTRL_ID_VSCROLL: int = 140610002
const POS_BTN_HIDE_SHOW: Vector2 = Vector2(141.0, 0.0)

const VSCROLL_X: int = 229
const VSCROLL_Y: int = 21
const VSCROLL_W: int = 15
const VSCROLL_H_INSET: int = 25
const SCROLL_STEP: int = 10

const SECTION_X: int = 6
const SECTION_START_Y: int = 21
const SECTION_W: int = 218
const SECTION_INIT_H: int = 20
const SECTION_GAP_Y: int = 2

const ASSET_MAIN_BG: String = "BnbNavi/MainWnd_Img_BG"
const ASSET_BT_HIDE: String = "BnbNavi/MainWnd_Bt_Hide"
const ASSET_BT_SHOW: String = "BnbNavi/MainWnd_Bt_Show"

var is_panel_hidden: bool = false
var metric_63: int = MIN_HEIGHT
var metric_64: int = MAX_HEIGHT

var btn_hide: CACtrlButton = null
var btn_show: CACtrlButton = null
var scrollbar: CACtrlPosition = null
var sections: Array[CANaviContentListWnd] = []


# @c_ref: sub_4BBFC5, sub_4BC270 (ca_part1.c:153713-154252)
func _init(p_id: int = 0, p_pos: Vector2 = DEFAULT_POS) -> void:
	super._init(p_id, p_pos, Vector2.ZERO)
	metric_63 = MIN_HEIGHT
	metric_64 = MAX_HEIGHT
	is_panel_hidden = false
	_build_controls()


func _build_controls() -> void:
	btn_hide = CACtrlButton.new(CTRL_ID_HIDE, POS_BTN_HIDE_SHOW)
	btn_hide.no_fallback_draw = true
	register_ctrl(CTRL_ID_HIDE, btn_hide)

	btn_show = CACtrlButton.new(CTRL_ID_SHOW, POS_BTN_HIDE_SHOW)
	btn_show.no_fallback_draw = true
	register_ctrl(CTRL_ID_SHOW, btn_show)

	scrollbar = CACtrlPosition.new(
		CTRL_ID_VSCROLL,
		Vector2(float(VSCROLL_X), float(VSCROLL_Y)),
		Vector2(float(VSCROLL_W), float(maxi(0, MIN_HEIGHT - VSCROLL_H_INSET))),
		true,
		true
	)
	register_ctrl(CTRL_ID_VSCROLL, scrollbar)

	sections.clear()
	for i: int in range(SECTION_COUNT):
		var sec := CANaviContentListWnd.new(i, "", false)
		sec.size = Vector2(float(SECTION_W), float(SECTION_INIT_H))
		sec.content_item_clicked.connect(_on_section_item_clicked)
		sections.append(sec)
		add_child(sec)
	layout_sections(0)
	_sync_hidden_state()


# @c_ref: sub_4BC3AF (ca_part1.c:154190-154252)
func layout_sections(scroll_pos: int = 0) -> void:
	var cur_y: int = SECTION_START_Y - SCROLL_STEP * scroll_pos
	for sec: CANaviContentListWnd in sections:
		sec.set_orig_pos(float(SECTION_X), float(cur_y))
		var sec_h: int = maxi(SECTION_INIT_H, int(sec.size.y))
		cur_y += sec_h + SECTION_GAP_Y


func bind_assets(img_lib: CAImageLib) -> bool:
	if img_lib == null:
		return false
	var any_ok: bool = false
	var bg: CAImageResource = img_lib.load_sprite(ASSET_MAIN_BG)
	if bg != null and bg.is_valid():
		set_bg_image(bg, true)
		any_ok = true
	if btn_hide != null and btn_hide.bind_sprite(img_lib, [ASSET_BT_HIDE], POS_BTN_HIDE_SHOW, "", Vector2.ZERO, "blue", false):
		any_ok = true
	if btn_show != null and btn_show.bind_sprite(img_lib, [ASSET_BT_SHOW], POS_BTN_HIDE_SHOW, "", Vector2.ZERO, "blue", false):
		any_ok = true
	if scrollbar != null and scrollbar.bind_assets(img_lib, true):
		any_ok = true
	for sec: CANaviContentListWnd in sections:
		if sec.bind_assets(img_lib):
			any_ok = true
	return any_ok


func get_section(index: int) -> CANaviContentListWnd:
	if index < 0 or index >= sections.size():
		return null
	return sections[index]


func set_panel_hidden(hidden: bool) -> void:
	if is_panel_hidden == hidden:
		return
	is_panel_hidden = hidden
	_sync_hidden_state()
	panel_hidden_changed.emit(is_panel_hidden)


func _sync_hidden_state() -> void:
	if btn_hide != null:
		btn_hide.visible = not is_panel_hidden
	if btn_show != null:
		btn_show.visible = is_panel_hidden
	if scrollbar != null:
		scrollbar.visible = not is_panel_hidden
	for sec: CANaviContentListWnd in sections:
		sec.visible = not is_panel_hidden


func _on_section_item_clicked(category_id: int, ctrl: CABnbNaviContentCtrl) -> void:
	navi_content_clicked.emit(category_id, ctrl)


func _on_child_command(cid: int) -> void:
	super._on_child_command(cid)
	if cid == CTRL_ID_HIDE:
		set_panel_hidden(true)
	elif cid == CTRL_ID_SHOW:
		set_panel_hidden(false)
