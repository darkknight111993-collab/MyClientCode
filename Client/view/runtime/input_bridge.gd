class_name InputBridge
extends Node

var ctx: AppContext = null


func bind_context(p_ctx: AppContext) -> void:
	ctx = p_ctx


func _unhandled_input(event: InputEvent) -> void:
	if ctx == null or ctx.input_man == null:
		return

	if event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		if kev.echo:
			return
		var vk: int = _godot_key_event_to_vk(kev)
		if vk > 0:
			var msg: int = SystemEnums.EWindowMessage.WM_KEYDOWN if kev.pressed else SystemEnums.EWindowMessage.WM_KEYUP
			ctx.input_man.dispatch_window_message(msg, vk)
			# Also maintain generic VK_SHIFT / VK_CTRL for 1P & legacy callers.
			if vk == MatchController.VK_LSHIFT or vk == MatchController.VK_RSHIFT:
				ctx.input_man.dispatch_window_message(msg, MatchController.VK_SHIFT)
			elif vk == MatchController.VK_LCONTROL or vk == MatchController.VK_RCONTROL:
				ctx.input_man.dispatch_window_message(msg, MatchController.VK_CTRL)
			elif vk == MatchController.VK_LMENU or vk == MatchController.VK_RMENU:
				ctx.input_man.dispatch_window_message(msg, MatchController.VK_MENU)
			if vk == MatchController.VK_MENU or vk == MatchController.VK_LMENU or vk == MatchController.VK_RMENU:
				# Prevent Alt from opening OS window menu during gameplay.
				get_viewport().set_input_as_handled()
			if ctx.window_man.focused_dialog != null:
				ctx.window_man.focused_dialog.on_window_message(msg, vk, 0)
		if kev.pressed and kev.unicode >= 32 and ctx.window_man.focused_dialog != null:
			ctx.window_man.focused_dialog.on_window_message(SystemEnums.EWindowMessage.WM_CHAR, kev.unicode, 0)

	elif event is InputEventMouseMotion:
		var mev: InputEventMouseMotion = event as InputEventMouseMotion
		ctx.input_man.mouse_pos = Vector2i(int(mev.position.x), int(mev.position.y))
		if ctx.window_man.focused_dialog != null:
			ctx.window_man.focused_dialog.on_window_message(
				SystemEnums.EWindowMessage.WM_MOUSEMOVE,
				int(mev.position.x),
				int(mev.position.y)
			)

	elif event is InputEventMouseButton:
		var bev: InputEventMouseButton = event as InputEventMouseButton
		var msg: int = -1
		if bev.button_index == MOUSE_BUTTON_LEFT:
			msg = SystemEnums.EWindowMessage.WM_LBUTTONDOWN if bev.pressed else SystemEnums.EWindowMessage.WM_LBUTTONUP
		elif bev.button_index == MOUSE_BUTTON_RIGHT:
			msg = SystemEnums.EWindowMessage.WM_RBUTTONDOWN if bev.pressed else SystemEnums.EWindowMessage.WM_RBUTTONUP
		if msg >= 0:
			ctx.input_man.dispatch_window_message(msg, 0)
			if ctx.window_man.focused_dialog != null:
				ctx.window_man.focused_dialog.on_window_message(msg, int(bev.position.x), int(bev.position.y))


static func _godot_key_event_to_vk(kev: InputEventKey) -> int:
	if kev.keycode == KEY_SHIFT:
		return MatchController.VK_RSHIFT if kev.location == KEY_LOCATION_RIGHT else MatchController.VK_LSHIFT
	if kev.keycode == KEY_CTRL:
		return MatchController.VK_RCONTROL if kev.location == KEY_LOCATION_RIGHT else MatchController.VK_LCONTROL
	if kev.keycode == KEY_ALT:
		return MatchController.VK_RMENU if kev.location == KEY_LOCATION_RIGHT else MatchController.VK_LMENU
	return _godot_key_to_vk(kev.keycode)


static func _godot_key_to_vk(kc: Key) -> int:
	match kc:
		KEY_LEFT:
			return MatchController.VK_LEFT
		KEY_UP:
			return MatchController.VK_UP
		KEY_RIGHT:
			return MatchController.VK_RIGHT
		KEY_DOWN:
			return MatchController.VK_DOWN
		KEY_SPACE:
			return MatchController.VK_SPACE
		KEY_W:
			return MatchController.VK_W
		KEY_A:
			return MatchController.VK_A
		KEY_S:
			return MatchController.VK_S
		KEY_D:
			return MatchController.VK_D
		KEY_E:
			return MatchController.VK_E
		KEY_Q:
			return MatchController.VK_Q
		KEY_SHIFT:
			return MatchController.VK_SHIFT
		KEY_CTRL:
			return MatchController.VK_CTRL
		KEY_ALT:
			return MatchController.VK_MENU
		KEY_ESCAPE:
			return MatchController.VK_ESCAPE
		KEY_Z:
			return MatchController.VK_Z
		KEY_ENTER:
			return MatchController.VK_RETURN
		KEY_KP_ENTER:
			return MatchController.VK_KP_ENTER
		KEY_SLASH:
			return MatchController.VK_SLASH
		KEY_MINUS:
			return MatchController.VK_MINUS
		KEY_EQUAL:
			return MatchController.VK_EQUAL
		KEY_KP_0:
			return MatchController.VK_KP_0
		KEY_KP_1:
			return MatchController.VK_KP_1
		KEY_KP_2:
			return MatchController.VK_KP_2
		KEY_KP_3:
			return MatchController.VK_KP_3
		KEY_KP_4:
			return MatchController.VK_KP_4
		KEY_KP_5:
			return MatchController.VK_KP_5
		KEY_KP_6:
			return MatchController.VK_KP_6
		KEY_BACKSPACE:
			return 8
		KEY_ESCAPE:
			return 27
		_:
			return int(kc) if int(kc) >= 32 and int(kc) <= 126 else 0
