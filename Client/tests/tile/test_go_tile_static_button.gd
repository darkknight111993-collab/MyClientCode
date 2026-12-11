# @orig_class: CGOTileStaticButton
class_name TestGOTileStaticButton
extends RefCounted

var _failures: Array[String] = []
var _signal_events: Array[Vector2i] = []


func _on_button_pressed(action_code: int, button_id: int) -> void:
	_signal_events.append(Vector2i(action_code, button_id))


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_signal_events.clear()
	_test_ctor_action_codes()
	_test_setup_button_and_layout()
	_test_step_anim_and_draw_guard()
	_test_view_adapter_headless()
	return _failures


func _make_states(count: int, delay: int = 1) -> Array:
	var arr: Array = []
	for _i in range(count):
		arr.append({"frames": [{"delay": delay}]})
	return arr


func _test_ctor_action_codes() -> void:
	var b1 := GOTileStaticButton.new("TileSquare/SquareStaticBtFriendSearch")
	_expect_eq(b1.button_active, false, "ctor.button_active")
	_expect_eq(b1.action_code, 208, "ctor.action_friend_search")
	_expect_eq(b1.button_res, "Square/SquareStaticBtFriendSearchBt", "ctor.res_square")
	_expect_eq(b1.offset_x, 0, "ctor.offset_x")
	_expect_eq(b1.offset_y, 0, "ctor.offset_y")

	var b2 := GOTileStaticButton.new("TileSquare/SquareStaticBtGamePlay")
	_expect_eq(b2.action_code, 77, "ctor.action_game_play")


func _test_setup_button_and_layout() -> void:
	var b := GOTileStaticButton.new("TileSquare/SquareStaticBtNormal")
	b.init_static_tile(null, "TileSquare/SquareStaticBtNormal", 2, 3, 0, 0, _make_states(3, 1))
	b.setup_button(6001, 4, -8, 10, 20)
	_expect_eq(b.button_active, true, "setup.active")
	_expect_eq(b.button_id, 6001, "setup.button_id")
	_expect_eq(b.offset_x, 4, "setup.offset_x")
	_expect_eq(b.offset_y, -8, "setup.offset_y")
	_expect_eq(b.tooltip_enabled, true, "setup.tooltip_enabled")
	_expect_eq(b.tooltip_offset_x, -2, "setup.tooltip_off_x")
	_expect_eq(b.tooltip_offset_y, -5, "setup.tooltip_off_y")
	# pos=(120, 119) + cam=(10, 20) + off=(4, -8) = (134, 131)
	_expect_eq(b.button_x, 134, "layout.button_x")
	_expect_eq(b.button_y, 131, "layout.button_y")
	_expect_eq(b.tooltip_x, 132, "layout.tooltip_x")
	_expect_eq(b.tooltip_y, 126, "layout.tooltip_y")

	# Fishing board button disables tooltip (0x005C1BF7)
	var fb := GOTileStaticButton.new("TileLobbySquare/SquareBtFishingBoard")
	_expect_eq(fb.button_res, GOTileStaticButton.FISHING_BOARD_RES, "fishing.res")
	fb.setup_button(6002, 0, 0)
	_expect_eq(fb.tooltip_enabled, false, "fishing.tooltip_disabled")
	_expect_eq(fb.tooltip_offset_x, 0, "fishing.tooltip_off_x")
	_expect_eq(fb.tooltip_offset_y, 0, "fishing.tooltip_off_y")


func _test_step_anim_and_draw_guard() -> void:
	var b := GOTileStaticButton.new("TileSquare/SquareStaticBtNormal")
	_expect_eq(b.should_draw_button(), false, "draw.inactive_false")
	b.init_static_tile(null, "TileSquare/SquareStaticBtNormal", 1, 1, 0, 0, _make_states(3, 1))
	b.setup_button(6001, 0, 0)
	_expect_eq(b.should_draw_button(), true, "draw.active_true")
	b.button_state = 1
	_expect_eq(b.should_draw_button(), false, "draw.state1_false")

	b.set_state_and_reset(1)
	_expect_eq(b.step_anim(), 2, "step.loop_ret_2")
	_expect_eq(b.state, 2, "step.transitions_1_to_2")


func _test_view_adapter_headless() -> void:
	_signal_events.clear()
	var b := GOTileStaticButton.new("TileSquare/SquareStaticBtGamePlay")
	b.init_static_tile(null, "TileSquare/SquareStaticBtGamePlay", 1, 2, 0, 0, _make_states(3, 1))
	b.setup_button(7000, 5, -3)

	var view := GOTileStaticButtonView.new()
	view._ready()
	view.button_pressed.connect(_on_button_pressed)
	view.bind_button(b, null)
	_expect_eq(view.ui_button != null, true, "view.ui_button_created")
	_expect_eq(view.ui_button.visible, true, "view.ui_button_visible")
	_expect_eq(view.base_sprite.visible, false, "view.base_sprite_hidden_when_ui_visible")
	_expect_eq(view.tooltip_label.visible, true, "view.tooltip_visible")
	_expect_eq(view.tooltip_label.text, GOTileStaticButton.TOOLTIP_MSG_KEY, "view.tooltip_text")

	b.button_state = 1
	view.sync_button_ui(0, 0)
	_expect_eq(view.ui_button.visible, false, "view.ui_button_hidden_state1")
	_expect_eq(view.base_sprite.visible, true, "view.base_sprite_visible_when_ui_hidden")

	view._on_button_pressed()
	_expect_eq(_signal_events, [Vector2i(77, 7000)], "view.emits_button_pressed")
	view.free()
