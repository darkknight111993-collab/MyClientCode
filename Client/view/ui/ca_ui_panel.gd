# @orig_class: CUIPanel, CWndSubclass, CDlgMoveNormal, CDlgMoveSpring
# @port_phase: P2_UI_CORE
class_name CAUIPanel
extends CAWndView

# Bridges Client/sim/ui/ui_panel.gd (CUIPanel) + CWndSubclass hook +
# dialog motion controllers CDlgMoveNormal (linear) and CDlgMoveSpring (damped spring).

signal move_finished

enum EMoveMode {
	MOVE_NONE = 0,
	MOVE_NORMAL = 1,
	MOVE_SPRING = 2,
}

var sim_panel: UIPanel = null
var subclass_hook: Callable = Callable()
var fallback_fill: Color = Color(0.08, 0.28, 0.62, 0.90)
var fallback_border: Color = Color(0.60, 0.86, 1.0, 0.95)
var draw_fallback_frame: bool = true

# Motion state (CDlgMoveNormal / CDlgMoveSpring)
var _move_mode: int = EMoveMode.MOVE_NONE
var _move_start: Vector2 = Vector2.ZERO
var _move_target: Vector2 = Vector2.ZERO
var _move_vel: Vector2 = Vector2.ZERO
var _move_elapsed: float = 0.0
var _move_duration: float = 0.25
var _spring_stiffness: float = 220.0
var _spring_damping: float = 18.0


func _init(p_id: int = 0, p_pos: Vector2 = Vector2.ZERO, p_size: Vector2 = Vector2(320.0, 220.0)) -> void:
	super._init(p_id, p_pos, p_size)


func set_bg_image(img: CAImageResource, resize_to_image: bool = false) -> void:
	super.set_bg_image(img, resize_to_image)
	var has_orig_bg: bool = (bg_image != null and bg_image.is_valid())
	_sync_child_frame_for_orig_bg(has_orig_bg)


func apply_dialog_bg_skin(img_lib: CAImageLib, skin_key_or_candidates: Variant) -> bool:
	if img_lib == null:
		return false
	var cands: Array = []
	if skin_key_or_candidates is String:
		cands = CAUISkinRegistry.get_dialog_backgrounds(str(skin_key_or_candidates))
	elif skin_key_or_candidates is Array:
		cands = skin_key_or_candidates as Array
	if cands.is_empty():
		return false
	var res: CAImageResource = img_lib.load_sprite_candidates(cands)
	if res == null or not res.is_valid():
		res = img_lib.load_static_bitmap_candidates(cands)
	if res != null and res.is_valid():
		set_bg_image(res)
		return true
	return false


func _sync_child_frame_for_orig_bg(has_orig_bg: bool) -> void:
	for child: Node in get_children():
		if child is PanelContainer:
			var pc: PanelContainer = child as PanelContainer
			var is_full_frame: bool = (
				pc.anchor_left <= 0.01
				and pc.anchor_top <= 0.01
				and pc.anchor_right >= 0.99
				and pc.anchor_bottom >= 0.99
			)
			if not is_full_frame:
				continue
			if has_orig_bg or not draw_fallback_frame:
				var sb := StyleBoxEmpty.new()
				sb.content_margin_left = 12.0 if has_orig_bg else 0.0
				sb.content_margin_right = 12.0 if has_orig_bg else 0.0
				sb.content_margin_top = 10.0 if has_orig_bg else 0.0
				sb.content_margin_bottom = 10.0 if has_orig_bg else 0.0
				pc.add_theme_stylebox_override("panel", sb)
			else:
				CAOrigUI.style_dialog_panel(pc)


func bind_sim_panel(p_sim: UIPanel, img_lib: CAImageLib = null) -> bool:
	sim_panel = p_sim
	if sim_panel == null:
		return false
	clip_contents = sim_panel.clip_children
	if img_lib != null and not sim_panel.background_key.is_empty():
		var res: CAImageResource = img_lib.load_sprite(sim_panel.background_key)
		if res == null or not res.is_valid():
			res = img_lib.load_static_bitmap(sim_panel.background_key)
		if res != null and res.is_valid():
			set_bg_image(res)
			return true
	queue_redraw()
	return false


func install_subclass_hook(hook: Callable) -> void:
	subclass_hook = hook


func _gui_input(event: InputEvent) -> void:
	if subclass_hook.is_valid():
		var handled: Variant = subclass_hook.call(self, event)
		if handled is bool and bool(handled):
			accept_event()


# Mirrors CDlgMoveNormal (linear slide between start and target)
func move_normal_to(target_pos: Vector2, duration_sec: float = 0.22, from_pos: Vector2 = Vector2(-9999.0, -9999.0)) -> void:
	if from_pos.x > -9000.0:
		position = from_pos
	_move_mode = EMoveMode.MOVE_NORMAL
	_move_start = position
	_move_target = target_pos
	_move_elapsed = 0.0
	_move_duration = maxf(0.01, duration_sec)


# Mirrors CDlgMoveSpring (damped harmonic bounce to target)
func move_spring_to(target_pos: Vector2, from_pos: Vector2 = Vector2(-9999.0, -9999.0), stiffness: float = 240.0, damping: float = 17.0) -> void:
	if from_pos.x > -9000.0:
		position = from_pos
	_move_mode = EMoveMode.MOVE_SPRING
	_move_target = target_pos
	_move_vel = Vector2.ZERO
	_spring_stiffness = maxf(20.0, stiffness)
	_spring_damping = maxf(2.0, damping)


func is_moving() -> bool:
	return _move_mode != EMoveMode.MOVE_NONE


func _process(delta: float) -> void:
	if _move_mode == EMoveMode.MOVE_NONE:
		return
	if _move_mode == EMoveMode.MOVE_NORMAL:
		_move_elapsed += delta
		var t: float = clampf(_move_elapsed / _move_duration, 0.0, 1.0)
		position = _move_start.lerp(_move_target, t)
		orig_pos = position
		if t >= 1.0:
			position = _move_target
			orig_pos = _move_target
			_move_mode = EMoveMode.MOVE_NONE
			move_finished.emit()
	elif _move_mode == EMoveMode.MOVE_SPRING:
		var dt: float = minf(delta, 0.05)
		var disp: Vector2 = _move_target - position
		var accel: Vector2 = disp * _spring_stiffness - _move_vel * _spring_damping
		_move_vel += accel * dt
		position += _move_vel * dt
		orig_pos = position
		if disp.length_squared() < 0.25 and _move_vel.length_squared() < 1.0:
			position = _move_target
			orig_pos = _move_target
			_move_vel = Vector2.ZERO
			_move_mode = EMoveMode.MOVE_NONE
			move_finished.emit()


func _draw() -> void:
	if bg_image != null and bg_image.is_valid():
		super._draw()
		return
	if draw_fallback_frame:
		var r := Rect2(Vector2.ZERO, size)
		draw_rect(r, fallback_fill, true)
		draw_rect(r, fallback_border, false, 2.0)
