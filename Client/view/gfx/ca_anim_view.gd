# @orig_class: CScrollViewItemBmp, CScrollViewItemAnimation, CMapActionObjAnim
# @port_phase: P1_GFX
class_name CAAnimView
extends Control

# Reusable static BMP & multi-frame animation sprite controller mirroring:
#   - CScrollViewItemBmp       (static bitmap item inside scroll lists / grids)
#   - CScrollViewItemAnimation (looping animated sprite item inside scroll lists / shop / inventory)
#   - CMapActionObjAnim        (state-driven map prop/action object animation controller)

signal animation_finished(state_name: String)

enum EAnimMode {
	MODE_STATIC_BMP = 0,
	MODE_LOOP_ANIM = 1,
	MODE_MAP_ACTION = 2,
}

var anim_mode: int = EAnimMode.MODE_LOOP_ANIM
var resource: CAImageResource = null
var current_frame: int = 0
var playing: bool = true
var looping: bool = true
var speed_scale: float = 1.0
var use_frame_offset: bool = true
var stretch_to_size: bool = false
var modulate_tint: Color = Color(1.0, 1.0, 1.0, 1.0)

# CMapActionObjAnim state table: state_name -> {"res": CAImageResource, "loop": bool}
var _action_states: Dictionary = {}
var current_state: String = ""
var _frame_accum: float = 0.0


func _init(p_mode: int = EAnimMode.MODE_LOOP_ANIM) -> void:
	anim_mode = p_mode
	playing = (p_mode != EAnimMode.MODE_STATIC_BMP)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func bind_static_bmp(p_res: CAImageResource, p_stretch: bool = false) -> bool:
	anim_mode = EAnimMode.MODE_STATIC_BMP
	resource = p_res
	current_frame = 0
	playing = false
	stretch_to_size = p_stretch
	_sync_size()
	queue_redraw()
	return resource != null and resource.is_valid()


func bind_animation(p_res: CAImageResource, p_loop: bool = true, p_auto_play: bool = true) -> bool:
	anim_mode = EAnimMode.MODE_LOOP_ANIM
	resource = p_res
	current_frame = 0
	_frame_accum = 0.0
	looping = p_loop
	playing = p_auto_play
	_sync_size()
	queue_redraw()
	return resource != null and resource.is_valid()


func register_action_state(state_name: String, p_res: CAImageResource, p_loop: bool = true) -> void:
	anim_mode = EAnimMode.MODE_MAP_ACTION
	_action_states[state_name] = {"res": p_res, "loop": p_loop}
	if current_state.is_empty():
		play_action_state(state_name)


func play_action_state(state_name: String, restart: bool = true) -> bool:
	if not _action_states.has(state_name):
		return false
	var st: Dictionary = _action_states[state_name] as Dictionary
	var next_res: CAImageResource = st.get("res", null) as CAImageResource
	if restart or current_state != state_name:
		current_state = state_name
		resource = next_res
		current_frame = 0
		_frame_accum = 0.0
		looping = bool(st.get("loop", true))
		playing = true
		_sync_size()
		queue_redraw()
	return resource != null and resource.is_valid()


func step_animation(delta: float) -> void:
	if not playing or resource == null or not resource.is_valid():
		return
	var fcount: int = resource.get_frame_count()
	if fcount <= 1:
		return
	_frame_accum += delta * maxf(0.05, speed_scale)
	var delay: float = resource.get_frame_delay_sec(current_frame)
	while _frame_accum >= delay:
		_frame_accum -= delay
		if current_frame + 1 < fcount:
			current_frame += 1
		elif looping:
			current_frame = 0
		else:
			playing = false
			animation_finished.emit(current_state)
			break
		delay = resource.get_frame_delay_sec(current_frame)
	queue_redraw()


func _process(delta: float) -> void:
	if visible and playing:
		step_animation(delta)


func _sync_size() -> void:
	if resource != null and resource.is_valid():
		var sz: Vector2 = resource.get_frame_size(current_frame)
		if not stretch_to_size or size == Vector2.ZERO:
			size = sz
			custom_minimum_size = sz


func _draw() -> void:
	if resource == null or not resource.is_valid():
		return
	var tex: Texture2D = resource.get_frame_texture(current_frame)
	if tex == null:
		return
	var off: Vector2 = resource.get_frame_offset(current_frame) if (use_frame_offset and not stretch_to_size) else Vector2.ZERO
	var dst_sz: Vector2 = size if (stretch_to_size and size.x > 0.0 and size.y > 0.0) else tex.get_size()
	draw_texture_rect(tex, Rect2(off, dst_sz), false, modulate_tint)
