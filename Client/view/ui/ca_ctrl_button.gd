# @orig_class: CCtrlButton, CCtrlButton2, CCtrlButtonWithImage, CCtrlButtonWithText, CUIButton
# @port_phase: P2_UI_CORE
class_name CACtrlButton
extends Button

# Crazy Arcade sprite button mirroring CCtrlButton (sub_A7BFDD / sub_A7B3A6 / sub_A7A804 / sub_A7ADEF).
# Supports both legacy 4-state StyleBoxTexture mode (default for existing callers) and exact C++
# CCtrlButton frame modes (MODE_CA_PUSH, MODE_CA_RADIO_TAB, MODE_CA_TOGGLE_BANNER) with native
# per-frame sizes, per-frame hotspot offsets, and animated hover/idle frames.

signal command_triggered(ctrl_id: int)

enum ECAButtonFrameMode {
	MODE_LEGACY_4STATE = 0,     # Legacy: 0=Normal, 1=Hover, 2=Pressed, 3=Disabled
	MODE_CA_PUSH = 1,           # C++ (flags & 0xD0) == 0: 0=Idle, 1=Pressed, 2=Disabled, 3..N-1=Hover
	MODE_CA_RADIO_TAB = 2,      # C++ (flags & 0x40) != 0: 0=Idle, 1=Pressed, 2=Disabled, 3=Selected, 4..N-1=Hover
	MODE_CA_TOGGLE_BANNER = 3,  # C++ (flags & 0x10) != 0: 0=Idle, 1=Pressed, 2=SelPressed, 3=Selected, 4=Disabled
}

var control_id: int = 0
var orig_pos: Vector2 = Vector2.ZERO
var sprite_res: CAImageResource = null
var idle_anim_sprite: CAImageResource = null
var has_orig_sprite: bool = false
var _frame0_offset: Vector2 = Vector2.ZERO
var click_sound_wave: String = "Bt_p_Default"
var hover_sound_wave: String = "Bt_r_Default"
var fallback_variant: String = "blue"
var fallback_label: String = ""
var no_fallback_draw: bool = false

# Authentic C++ CCtrlButton mode & state (ca_part2.c: sub_A7A804, sub_A7ADEF, sub_A854D6)
var ca_frame_mode: int = ECAButtonFrameMode.MODE_LEGACY_4STATE
var is_selected: bool = false
var hover_hold_last_frame: bool = false
var fixed_hitbox_size: Vector2 = Vector2.ZERO

var _is_hovered: bool = false
var _is_pressed_down: bool = false
var _anim_frame: int = 0
var _anim_timer: float = 0.0
var _idle_anim_frame: int = 0
var _idle_anim_timer: float = 0.0


func _init(p_id: int = 0, p_pos: Vector2 = Vector2.ZERO) -> void:
	control_id = p_id
	orig_pos = p_pos
	position = p_pos
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	pressed.connect(_on_self_pressed)
	mouse_entered.connect(_on_self_mouse_entered)
	mouse_exited.connect(_on_self_mouse_exited)
	button_down.connect(_on_self_button_down)
	button_up.connect(_on_self_button_up)


func _on_self_mouse_entered() -> void:
	_is_hovered = true
	if ca_frame_mode != ECAButtonFrameMode.MODE_LEGACY_4STATE:
		var hover_start: int = _get_hover_start_frame()
		_anim_frame = hover_start
		_anim_timer = 0.0
		queue_redraw()
	var suppress_selected: bool = (
		(ca_frame_mode == ECAButtonFrameMode.MODE_CA_RADIO_TAB or ca_frame_mode == ECAButtonFrameMode.MODE_CA_TOGGLE_BANNER)
		and is_selected
	)
	if not disabled and not suppress_selected and AppContext.active_instance != null and not hover_sound_wave.is_empty():
		AppContext.active_instance.emit_ui_sound(hover_sound_wave)


func _on_self_mouse_exited() -> void:
	_is_hovered = false
	_is_pressed_down = false
	_anim_timer = 0.0
	if ca_frame_mode != ECAButtonFrameMode.MODE_LEGACY_4STATE:
		queue_redraw()


func _on_self_button_down() -> void:
	_is_pressed_down = true
	if ca_frame_mode != ECAButtonFrameMode.MODE_LEGACY_4STATE:
		queue_redraw()


func _on_self_button_up() -> void:
	_is_pressed_down = false
	if ca_frame_mode != ECAButtonFrameMode.MODE_LEGACY_4STATE:
		queue_redraw()


func _on_self_pressed() -> void:
	var suppress_selected: bool = (
		(ca_frame_mode == ECAButtonFrameMode.MODE_CA_RADIO_TAB or ca_frame_mode == ECAButtonFrameMode.MODE_CA_TOGGLE_BANNER)
		and is_selected
	)
	if not disabled and not suppress_selected and AppContext.active_instance != null and not click_sound_wave.is_empty():
		AppContext.active_instance.emit_ui_sound(click_sound_wave)
	if control_id != 0:
		command_triggered.emit(control_id)


func set_selected(selected_val: bool) -> void:
	if is_selected == selected_val:
		if ca_frame_mode != ECAButtonFrameMode.MODE_LEGACY_4STATE:
			queue_redraw()
		return
	is_selected = selected_val
	if is_selected:
		_anim_timer = 0.0
	if ca_frame_mode != ECAButtonFrameMode.MODE_LEGACY_4STATE:
		queue_redraw()


func set_idle_anim_sprite(p_idle_spr: CAImageResource) -> void:
	idle_anim_sprite = p_idle_spr
	_idle_anim_frame = 0
	_idle_anim_timer = 0.0
	if ca_frame_mode != ECAButtonFrameMode.MODE_LEGACY_4STATE:
		queue_redraw()


func set_orig_pos(x: float, y: float) -> void:
	orig_pos = Vector2(x, y)
	if ca_frame_mode != ECAButtonFrameMode.MODE_LEGACY_4STATE:
		position = orig_pos
	else:
		position = orig_pos + (_frame0_offset if has_orig_sprite else Vector2.ZERO)


func enable_btn(enabled: bool) -> void:
	disabled = not enabled
	if disabled:
		_is_pressed_down = false
	if ca_frame_mode != ECAButtonFrameMode.MODE_LEGACY_4STATE:
		queue_redraw()


func _get_hover_start_frame() -> int:
	if ca_frame_mode == ECAButtonFrameMode.MODE_CA_RADIO_TAB:
		return 4
	if ca_frame_mode == ECAButtonFrameMode.MODE_CA_PUSH:
		return 3
	return 0


func _resolve_ca_frame(fcnt: int) -> int:
	if fcnt <= 1:
		return 0
	match ca_frame_mode:
		ECAButtonFrameMode.MODE_CA_PUSH:
			# sub_A7A804 (ca_part2.c:476440-476560): 0=Idle, 1=Pressed, 2=Disabled, 3..N-1=Hover
			if disabled:
				return 2 if fcnt > 2 else 0
			if _is_pressed_down:
				return 1
			if _is_hovered:
				if fcnt > 3:
					return clampi(_anim_frame, 3, fcnt - 1)
				return 1 if fcnt == 2 else 0
			return 0
		ECAButtonFrameMode.MODE_CA_RADIO_TAB:
			# sub_A7A804 (ca_part2.c:476561-476640): 0=Idle, 1=Pressed, 2=Disabled, 3=Selected, 4..N-1=Hover
			if disabled:
				return 2 if fcnt > 2 else 0
			if is_selected:
				return mini(3, fcnt - 1)
			if _is_pressed_down:
				return 1
			if _is_hovered:
				if fcnt > 4:
					return clampi(_anim_frame, 4, fcnt - 1)
				return mini(3, fcnt - 1) if fcnt > 3 else 0
			return 0
		ECAButtonFrameMode.MODE_CA_TOGGLE_BANNER:
			# sub_A7A804 (ca_part2.c:476641-476688): 0=Idle, 1=Pressed, 2=SelPressed, 3=Selected, 4=Disabled
			if disabled:
				return 4 if fcnt > 4 else (2 if fcnt > 2 else 0)
			if is_selected:
				if _is_pressed_down:
					return mini(2, fcnt - 1)
				return mini(3, fcnt - 1)
			if _is_pressed_down:
				return 1
			return 0
	return 0


func _process(delta: float) -> void:
	if ca_frame_mode == ECAButtonFrameMode.MODE_LEGACY_4STATE or not visible:
		return
	var has_idle_anim: bool = (
		idle_anim_sprite != null
		and idle_anim_sprite.is_valid()
		and not _is_hovered
		and not _is_pressed_down
		and not disabled
	)
	if has_idle_anim:
		var icnt: int = idle_anim_sprite.get_frame_count()
		if icnt > 1:
			_idle_anim_timer += delta
			var idelay: float = idle_anim_sprite.get_frame_delay_sec(_idle_anim_frame)
			if _idle_anim_timer >= idelay:
				_idle_anim_timer = fmod(_idle_anim_timer, idelay)
				_idle_anim_frame = (_idle_anim_frame + 1) % icnt
				queue_redraw()
		return

	if not has_orig_sprite or sprite_res == null or not sprite_res.is_valid():
		return
	if disabled or _is_pressed_down or not _is_hovered:
		return
	if ca_frame_mode == ECAButtonFrameMode.MODE_CA_RADIO_TAB and is_selected:
		return
	if ca_frame_mode == ECAButtonFrameMode.MODE_CA_TOGGLE_BANNER:
		return

	var hover_start: int = _get_hover_start_frame()
	var fcnt: int = sprite_res.get_frame_count()
	if fcnt <= hover_start + 1:
		return
	if _anim_frame < hover_start:
		_anim_frame = hover_start
	if hover_hold_last_frame and _anim_frame >= fcnt - 1:
		return
	_anim_timer += delta
	var hdelay: float = sprite_res.get_frame_delay_sec(_anim_frame)
	if _anim_timer >= hdelay:
		_anim_timer = fmod(_anim_timer, hdelay)
		if _anim_frame + 1 < fcnt:
			_anim_frame += 1
		elif not hover_hold_last_frame:
			_anim_frame = hover_start
		queue_redraw()


func _draw() -> void:
	if ca_frame_mode == ECAButtonFrameMode.MODE_LEGACY_4STATE:
		return
	if not has_orig_sprite:
		return

	# CSelectServerStage side-card idle CGameObject animation (ca_part2.c:9908-9951)
	if idle_anim_sprite != null and idle_anim_sprite.is_valid() and not _is_hovered and not _is_pressed_down and not disabled:
		var ifidx: int = clampi(_idle_anim_frame, 0, idle_anim_sprite.get_frame_count() - 1)
		var itex: Texture2D = idle_anim_sprite.get_frame_texture(ifidx)
		if itex != null:
			draw_texture(itex, idle_anim_sprite.get_frame_offset(ifidx))
			return

	if sprite_res == null or not sprite_res.is_valid():
		return
	var fidx: int = _resolve_ca_frame(sprite_res.get_frame_count())
	var tex: Texture2D = sprite_res.get_frame_texture(fidx)
	if tex != null:
		draw_texture(tex, sprite_res.get_frame_offset(fidx))


func _has_point(point: Vector2) -> bool:
	if Rect2(Vector2.ZERO, size).has_point(point):
		return true
	if ca_frame_mode != ECAButtonFrameMode.MODE_LEGACY_4STATE and has_orig_sprite:
		if idle_anim_sprite != null and idle_anim_sprite.is_valid() and not _is_hovered and not _is_pressed_down and not disabled:
			var ifidx: int = clampi(_idle_anim_frame, 0, idle_anim_sprite.get_frame_count() - 1)
			var itex: Texture2D = idle_anim_sprite.get_frame_texture(ifidx)
			if itex != null and Rect2(idle_anim_sprite.get_frame_offset(ifidx), itex.get_size()).has_point(point):
				return true
		if sprite_res != null and sprite_res.is_valid():
			var fidx: int = _resolve_ca_frame(sprite_res.get_frame_count())
			var tex: Texture2D = sprite_res.get_frame_texture(fidx)
			if tex != null and Rect2(sprite_res.get_frame_offset(fidx), tex.get_size()).has_point(point):
				return true
	return false


func bind_sprite(
	img_lib: CAImageLib,
	candidates: Array,
	p_orig_pos: Vector2,
	fallback_text: String,
	fallback_size: Vector2 = Vector2(98.0, 30.0),
	p_fallback_variant: String = "blue",
	apply_pos: bool = true
) -> bool:
	orig_pos = p_orig_pos
	fallback_variant = p_fallback_variant
	if not fallback_text.is_empty():
		fallback_label = fallback_text
	sprite_res = img_lib.load_sprite_candidates(candidates) if img_lib != null else null
	if sprite_res != null and sprite_res.is_valid():
		has_orig_sprite = true
		var tex0: Texture2D = sprite_res.get_frame_texture(0)
		_frame0_offset = sprite_res.get_frame_offset(0)

		text = ""
		if tooltip_text.is_empty() and not fallback_label.is_empty():
			tooltip_text = fallback_label

		if ca_frame_mode != ECAButtonFrameMode.MODE_LEGACY_4STATE:
			# Authentic CCtrlButton custom draw: transparent chrome, native frame size & per-frame offset
			flat = true
			clip_contents = false
			var empty_sb := StyleBoxEmpty.new()
			add_theme_stylebox_override("normal", empty_sb)
			add_theme_stylebox_override("hover", empty_sb)
			add_theme_stylebox_override("pressed", empty_sb)
			add_theme_stylebox_override("hover_pressed", empty_sb)
			add_theme_stylebox_override("disabled", empty_sb)
			add_theme_stylebox_override("focus", empty_sb)
			var sz: Vector2 = fixed_hitbox_size if fixed_hitbox_size != Vector2.ZERO else tex0.get_size()
			custom_minimum_size = sz
			size = sz
			if apply_pos:
				position = orig_pos
			queue_redraw()
			return true

		var tex1: Texture2D = sprite_res.get_frame_texture(StageEnums.EUIButtonState.BTN_HOVER) if sprite_res.get_frame_count() > 1 else tex0
		var tex2: Texture2D = sprite_res.get_frame_texture(StageEnums.EUIButtonState.BTN_PRESSED) if sprite_res.get_frame_count() > 2 else tex1
		var tex3: Texture2D = sprite_res.get_frame_texture(StageEnums.EUIButtonState.BTN_DISABLED) if sprite_res.get_frame_count() > 3 else tex2

		flat = false
		add_theme_stylebox_override("normal", _make_tex_sb(tex0))
		add_theme_stylebox_override("hover", _make_tex_sb(tex1))
		add_theme_stylebox_override("pressed", _make_tex_sb(tex2))
		add_theme_stylebox_override("hover_pressed", _make_tex_sb(tex2))
		add_theme_stylebox_override("disabled", _make_tex_sb(tex3))
		add_theme_stylebox_override("focus", StyleBoxEmpty.new())

		var lsz: Vector2 = tex0.get_size()
		custom_minimum_size = lsz
		size = lsz
		if apply_pos:
			position = orig_pos + _frame0_offset
		return true

	has_orig_sprite = false
	_frame0_offset = Vector2.ZERO
	text = fallback_label if fallback_text.is_empty() else fallback_text
	var fsz: Vector2 = fixed_hitbox_size if (ca_frame_mode != ECAButtonFrameMode.MODE_LEGACY_4STATE and fixed_hitbox_size != Vector2.ZERO) else fallback_size
	custom_minimum_size = fsz
	size = fsz
	if no_fallback_draw:
		flat = true
		var empty_sb := StyleBoxEmpty.new()
		add_theme_stylebox_override("normal", empty_sb)
		add_theme_stylebox_override("hover", empty_sb)
		add_theme_stylebox_override("pressed", empty_sb)
		add_theme_stylebox_override("hover_pressed", empty_sb)
		add_theme_stylebox_override("disabled", empty_sb)
		add_theme_stylebox_override("focus", empty_sb)
		add_theme_color_override("font_color", Color(1.0, 0.98, 0.90))
		add_theme_color_override("font_hover_color", Color(1.0, 0.86, 0.22))
		add_theme_color_override("font_pressed_color", Color(0.95, 0.70, 0.14))
		add_theme_color_override("font_disabled_color", Color(0.55, 0.62, 0.72))
		add_theme_color_override("font_outline_color", Color(0.02, 0.16, 0.36))
		add_theme_constant_override("outline_size", 2)
		add_theme_font_size_override("font_size", 11)
	else:
		CAOrigUI.style_button(self, p_fallback_variant)
	if apply_pos:
		position = orig_pos
	queue_redraw()
	return false


static func _make_tex_sb(tex: Texture2D) -> StyleBoxTexture:
	var sbt := StyleBoxTexture.new()
	sbt.texture = tex
	sbt.content_margin_left = 0.0
	sbt.content_margin_right = 0.0
	sbt.content_margin_top = 0.0
	sbt.content_margin_bottom = 0.0
	return sbt
