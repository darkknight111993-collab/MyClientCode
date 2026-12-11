class_name ComponentAddOnSpecialTileView
extends Node2D

const LEFT_PANEL_POS: Vector2 = Vector2(20.0, 526.0)
const RIGHT_PANEL_POS: Vector2 = Vector2(354.0, 526.0)
const LEFT_TIMER_POS: Vector2 = Vector2(119.0, 533.0)
const RIGHT_TIMER_POS: Vector2 = Vector2(361.0, 533.0)
const BADGE_SPRITES: Array[String] = [
	"bnbolympic/Olympic_Count_Blue",
	"bnbolympic/Olympic_Count_Green",
	"bnbolympic/Olympic_Count_Yellow",
	"bnbolympic/olympic_Count_Left_Back",
	"bnbolympic/olympic_Count_Right_Back",
]

var sim_component: ComponentAddOnSpecialTile = null
var catalog: CatalogDB = null
var game_mode: int = 0

var _left_sprite: Sprite2D = null
var _right_sprite: Sprite2D = null
var _left_label: Label = null
var _right_label: Label = null
var _left_digit_sprite_name: String = BADGE_SPRITES[0]
var _right_digit_sprite_name: String = BADGE_SPRITES[1]


static func format_elapsed_ms(elapsed_ms: int) -> String:
	var ms: int = maxi(elapsed_ms, 0)
	var total_sec: int = int(ms / 1000)
	var ms_rem: int = ms % 1000
	var minutes: int = int(total_sec / 60)
	var seconds: int = total_sec % 60
	var centis: int = int(ms_rem / 10)
	return "%02d:%02d.%02d" % [minutes, seconds, centis]


static func get_timer_sprite_name(color_idx: int) -> String:
	return BADGE_SPRITES[clampi(color_idx, 0, 2)]


func _ready() -> void:
	_left_sprite = Sprite2D.new()
	_left_sprite.centered = false
	_left_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_left_sprite.position = LEFT_PANEL_POS
	add_child(_left_sprite)

	_right_sprite = Sprite2D.new()
	_right_sprite.centered = false
	_right_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_right_sprite.position = RIGHT_PANEL_POS
	add_child(_right_sprite)

	_left_label = Label.new()
	_left_label.position = LEFT_TIMER_POS
	add_child(_left_label)

	_right_label = Label.new()
	_right_label.position = RIGHT_TIMER_POS
	add_child(_right_label)
	visible = false


func bind(comp: ComponentAddOnSpecialTile, db: CatalogDB, p_mode: int = 0) -> void:
	sim_component = comp
	catalog = db
	game_mode = p_mode
	_refresh_badges()
	sync_hud(p_mode)


func _refresh_badges() -> void:
	if catalog == null:
		return
	var left_vis: Dictionary = catalog.get_frame_visual(BADGE_SPRITES[3], 0, 0)
	if not left_vis.is_empty() and _left_sprite != null:
		_left_sprite.texture = left_vis.get("texture", null) as Texture2D
	var right_vis: Dictionary = catalog.get_frame_visual(BADGE_SPRITES[4], 0, 0)
	if not right_vis.is_empty() and _right_sprite != null:
		_right_sprite.texture = right_vis.get("texture", null) as Texture2D


func sync_hud(p_mode: int, left_team: int = 0, right_team: int = 1) -> void:
	game_mode = p_mode
	var active: bool = (
		sim_component != null
		and (
			game_mode == ComponentAddOnSpecialTile.OLYMPIC_MODE_A
			or game_mode == ComponentAddOnSpecialTile.OLYMPIC_MODE_B
		)
	)
	visible = active
	if not active or sim_component == null:
		return
	_left_digit_sprite_name = get_timer_sprite_name(0)
	_right_digit_sprite_name = get_timer_sprite_name(1)
	var l_idx: int = clampi(left_team, 0, ComponentAddOnSpecialTile.MAX_BOMBERS - 1)
	var r_idx: int = clampi(right_team, 0, ComponentAddOnSpecialTile.MAX_BOMBERS - 1)
	if _left_label != null:
		_left_label.text = format_elapsed_ms(sim_component.team_elapsed_ms[l_idx])
	if _right_label != null:
		_right_label.text = format_elapsed_ms(sim_component.team_elapsed_ms[r_idx])
