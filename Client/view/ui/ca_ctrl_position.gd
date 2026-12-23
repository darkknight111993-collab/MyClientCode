# @orig_class: CCtrlPosition
# @c_ref: sub_A7295C, sub_A7244B, sub_A72A2D, sub_A72B91, sub_A72C1B, sub_A72D82
# @port_phase: P2_UI_CORE
class_name CACtrlPosition
extends CAWndView

# Direct port of CCtrlPosition (ca_part2.c:468296-468990).
# Real C scrollbar/slider control embedded in CCtrlMsgView, CCtrlMultiEditORG,
# CScrollDropDownListDlg, CNaviContentListWnd, CTitleWordView (and parent of CCtrlBar).
# Verified assets from assets_compact.txt & ca_part2.c:469793-469836:
#   Normal vertical:   fx/Etc/VScroll_BtUp, fx/Etc/VScroll_BtDown, fx/Etc/VScroll_Ball
#   Small vertical:    fx/Etc/VScroll_BtSmallUp, fx/Etc/VScroll_BtSmallDown, fx/Etc/VScroll_SmallBall
#   Normal horizontal: fx/Etc/HScroll_BtLeft, fx/Etc/HScroll_BtRight, fx/Etc/HScroll_Ball

signal position_changed(new_pos: int)

const ASSET_VSCROLL_UP: String = "Etc/VScroll_BtUp"
const ASSET_VSCROLL_DOWN: String = "Etc/VScroll_BtDown"
const ASSET_VSCROLL_BALL: String = "Etc/VScroll_Ball"
const ASSET_VSCROLL_SMALL_UP: String = "Etc/VScroll_BtSmallUp"
const ASSET_VSCROLL_SMALL_DOWN: String = "Etc/VScroll_BtSmallDown"
const ASSET_VSCROLL_SMALL_BALL: String = "Etc/VScroll_SmallBall"
const ASSET_HSCROLL_UP: String = "Etc/HScroll_BtLeft"
const ASSET_HSCROLL_DOWN: String = "Etc/HScroll_BtRight"
const ASSET_HSCROLL_BALL: String = "Etc/HScroll_Ball"

var is_vertical: bool = true
var min_pos: int = 0
var max_pos: int = 0
var current_pos: int = 0
var page_size: int = 1
var step_size: int = 1
var use_small_skin: bool = false
var track_sprite_path: String = ""

var btn_prev: CACtrlButton = null
var btn_next: CACtrlButton = null
var thumb_img: CACtrlImage = null
var _dragging: bool = false


# @c_ref: sub_A7295C (ca_part2.c:468743-468769)
func _init(
	p_id: int = 0,
	p_pos: Vector2 = Vector2.ZERO,
	p_size: Vector2 = Vector2.ZERO,
	p_vertical: bool = true,
	p_small: bool = false
) -> void:
	super._init(p_id, p_pos, p_size)
	is_vertical = p_vertical
	use_small_skin = p_small
	_build_controls()


func _build_controls() -> void:
	btn_prev = CACtrlButton.new(control_id * 10 + 1, Vector2.ZERO)
	btn_prev.no_fallback_draw = true
	btn_prev.pressed.connect(step_prev)
	add_child(btn_prev)

	btn_next = CACtrlButton.new(control_id * 10 + 2, Vector2.ZERO)
	btn_next.no_fallback_draw = true
	btn_next.pressed.connect(step_next)
	add_child(btn_next)

	thumb_img = CACtrlImage.new(control_id * 10 + 3, Vector2.ZERO)
	add_child(thumb_img)
	_layout_parts()


func bind_assets(img_lib: CAImageLib, p_small: bool = false, p_track_sprite: String = "") -> bool:
	use_small_skin = p_small
	track_sprite_path = p_track_sprite
	if img_lib == null:
		return false
	var up_path: String = ""
	var dn_path: String = ""
	var ball_path: String = ""
	if is_vertical:
		up_path = ASSET_VSCROLL_SMALL_UP if use_small_skin else ASSET_VSCROLL_UP
		dn_path = ASSET_VSCROLL_SMALL_DOWN if use_small_skin else ASSET_VSCROLL_DOWN
		ball_path = ASSET_VSCROLL_SMALL_BALL if use_small_skin else ASSET_VSCROLL_BALL
	else:
		up_path = ASSET_HSCROLL_UP
		dn_path = ASSET_HSCROLL_DOWN
		ball_path = ASSET_HSCROLL_BALL
	var ok_up: bool = btn_prev.bind_sprite(img_lib, [up_path], Vector2.ZERO, "", Vector2.ZERO, "blue", true)
	var ok_dn: bool = btn_next.bind_sprite(img_lib, [dn_path], Vector2.ZERO, "", Vector2.ZERO, "blue", true)
	var ball_res: CAImageResource = img_lib.load_sprite(ball_path)
	var ok_ball: bool = false
	if ball_res != null and ball_res.is_valid():
		thumb_img.bind_image(ball_res, Vector2.ZERO, false, false)
		ok_ball = true
	if not track_sprite_path.is_empty():
		var tr_res: CAImageResource = img_lib.load_sprite(track_sprite_path)
		if tr_res != null and tr_res.is_valid():
			set_bg_image(tr_res, false)
	_layout_parts()
	return ok_up or ok_dn or ok_ball


func set_range(p_min: int, p_max: int, p_page: int = 1, p_step: int = 1) -> void:
	min_pos = p_min
	max_pos = maxi(p_min, p_max)
	page_size = maxi(1, p_page)
	step_size = maxi(1, p_step)
	current_pos = clampi(current_pos, min_pos, max_pos)
	_layout_parts()


func set_pos(p_pos: int, emit_sig: bool = true) -> int:
	var clamped: int = clampi(p_pos, min_pos, max_pos)
	if clamped != current_pos:
		current_pos = clamped
		_layout_parts()
		if emit_sig:
			position_changed.emit(current_pos)
	return current_pos


func get_ratio() -> float:
	if max_pos <= min_pos:
		return 0.0
	return float(current_pos - min_pos) / float(max_pos - min_pos)


func step_prev() -> void:
	set_pos(current_pos - step_size, true)


func step_next() -> void:
	set_pos(current_pos + step_size, true)


func page_prev() -> void:
	set_pos(current_pos - page_size, true)


func page_next() -> void:
	set_pos(current_pos + page_size, true)


func _layout_parts() -> void:
	if btn_prev == null or btn_next == null or thumb_img == null:
		return
	var up_h: float = btn_prev.size.y if btn_prev.size.y > 0.0 else 0.0
	var dn_h: float = btn_next.size.y if btn_next.size.y > 0.0 else 0.0
	var thumb_h: float = thumb_img.size.y if thumb_img.size.y > 0.0 else 0.0
	if is_vertical:
		btn_prev.position = Vector2.ZERO
		btn_next.position = Vector2(0.0, maxf(0.0, size.y - dn_h))
		var travel: float = maxf(0.0, size.y - up_h - dn_h - thumb_h)
		thumb_img.position = Vector2(0.0, up_h + travel * get_ratio())
	else:
		var up_w: float = btn_prev.size.x if btn_prev.size.x > 0.0 else 0.0
		var dn_w: float = btn_next.size.x if btn_next.size.x > 0.0 else 0.0
		var thumb_w: float = thumb_img.size.x if thumb_img.size.x > 0.0 else 0.0
		btn_prev.position = Vector2.ZERO
		btn_next.position = Vector2(maxf(0.0, size.x - dn_w), 0.0)
		var travel_x: float = maxf(0.0, size.x - up_w - dn_w - thumb_w)
		thumb_img.position = Vector2(up_w + travel_x * get_ratio(), 0.0)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_dragging = mb.pressed
			if mb.pressed:
				_update_from_local_pos(mb.position)
				accept_event()
	elif event is InputEventMouseMotion and _dragging:
		_update_from_local_pos((event as InputEventMouseMotion).position)
		accept_event()


func _update_from_local_pos(local_p: Vector2) -> void:
	if max_pos <= min_pos:
		return
	var ratio: float = 0.0
	if is_vertical:
		var up_h: float = btn_prev.size.y if btn_prev != null else 0.0
		var dn_h: float = btn_next.size.y if btn_next != null else 0.0
		var track_h: float = maxf(1.0, size.y - up_h - dn_h)
		ratio = clampf((local_p.y - up_h) / track_h, 0.0, 1.0)
	else:
		var up_w: float = btn_prev.size.x if btn_prev != null else 0.0
		var dn_w: float = btn_next.size.x if btn_next != null else 0.0
		var track_w: float = maxf(1.0, size.x - up_w - dn_w)
		ratio = clampf((local_p.x - up_w) / track_w, 0.0, 1.0)
	set_pos(min_pos + int(round(ratio * float(max_pos - min_pos))), true)
