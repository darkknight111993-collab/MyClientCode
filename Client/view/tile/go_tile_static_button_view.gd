class_name GOTileStaticButtonView
extends Node2D

signal button_pressed(action_code: int, button_id: int)

var sim_button: GOTileStaticButton = null
var base_sprite: GameObjectView = null
var ui_button: Button = null
var tooltip_label: Label = null


func _ready() -> void:
	base_sprite = GameObjectView.new()
	add_child(base_sprite)

	ui_button = Button.new()
	ui_button.flat = true
	ui_button.visible = false
	ui_button.pressed.connect(_on_button_pressed)
	add_child(ui_button)

	tooltip_label = Label.new()
	tooltip_label.visible = false
	tooltip_label.add_theme_color_override("font_color", Color(0.0, 55.0 / 255.0, 119.0 / 255.0))
	add_child(tooltip_label)


func bind_button(btn: GOTileStaticButton, db: CatalogDB) -> void:
	sim_button = btn
	if base_sprite != null:
		base_sprite.bind(btn, db)
	sync_button_ui(0, 0)


func sync_from_sim(elapsed_ms: int, cam_x: int = 0, cam_y: int = 0) -> void:
	if base_sprite != null:
		base_sprite.sync_from_sim(elapsed_ms)
	sync_button_ui(cam_x, cam_y)


func sync_button_ui(cam_x: int = 0, cam_y: int = 0) -> void:
	if sim_button == null:
		if base_sprite != null:
			base_sprite.visible = false
		if ui_button != null:
			ui_button.visible = false
		if tooltip_label != null:
			tooltip_label.visible = false
		return

	sim_button.update_button_layout(cam_x, cam_y)
	var use_ui: bool = sim_button.should_draw_button()
	if base_sprite != null:
		base_sprite.visible = sim_button.is_valid and not use_ui
	if ui_button != null:
		ui_button.visible = use_ui
		ui_button.global_position = Vector2(sim_button.button_x, sim_button.button_y)
	if tooltip_label != null:
		tooltip_label.visible = use_ui and sim_button.tooltip_enabled
		tooltip_label.text = sim_button.tooltip_key
		tooltip_label.global_position = Vector2(sim_button.tooltip_x, sim_button.tooltip_y)


func _on_button_pressed() -> void:
	if sim_button != null:
		button_pressed.emit(sim_button.action_code, sim_button.button_id)
