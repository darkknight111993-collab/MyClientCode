class_name GOBombView
extends GameObjectView

var sim_bomb: GOBomb = null
var is_local_or_ally_viewer: bool = false
var tile_allows_bomb: bool = true
var tile_has_shadow_suppression: bool = false

var _shadow_sprite: Sprite2D = null
var _deco_drawer: Node2D = null
var _pulse_phase: float = 0.0


func _ready() -> void:
	super._ready()
	_shadow_sprite = Sprite2D.new()
	_shadow_sprite.centered = false
	_shadow_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_shadow_sprite.visible = false
	_shadow_sprite.z_index = -1
	add_child(_shadow_sprite)

	_deco_drawer = Node2D.new()
	_deco_drawer.z_index = 2
	_deco_drawer.visible = false
	_deco_drawer.draw.connect(_draw_bomb_deco_fallback)
	add_child(_deco_drawer)


func bind_bomb(bomb: GOBomb, db: CatalogDB) -> void:
	sim_bomb = bomb
	bind(bomb, db)
	if _shadow_sprite != null and catalog != null:
		var shadow_vis: Dictionary = catalog.get_frame_visual("Shadow/Shadow", 0, 0)
		if not shadow_vis.is_empty():
			_shadow_sprite.texture = shadow_vis.get("texture", null) as Texture2D
			_shadow_sprite.offset = shadow_vis.get("offset", Vector2.ZERO) as Vector2


func sync_from_sim(elapsed_ms: int) -> void:
	super.sync_from_sim(elapsed_ms)
	if sim_bomb == null:
		if _shadow_sprite != null:
			_shadow_sprite.visible = false
		if _deco_drawer != null:
			_deco_drawer.visible = false
		visible = false
		return

	visible = sim_bomb.can_draw(tile_allows_bomb)
	var ipos: Vector2i = sim_bomb.get_interpolated_pos(elapsed_ms)
	var render_y: int = sim_bomb.compute_throw_render_y() if sim_bomb.is_thrown_arc != 0 else (ipos.y + sim_bomb.throw_z_offset)
	position = Vector2(ipos.x, render_y)
	z_index = sim_bomb.get_y_sort_key()

	var alpha_255: int = sim_bomb.get_draw_alpha(is_local_or_ally_viewer)
	modulate.a = clampf(float(alpha_255) / 255.0, 0.0, 1.0)

	if _shadow_sprite != null:
		_shadow_sprite.visible = sim_bomb.can_draw_shadow(tile_has_shadow_suppression)
		_shadow_sprite.position = Vector2(0.0, float(ipos.y - render_y))

	if _deco_drawer != null:
		var use_fallback_deco: bool = visible and sim_bomb.deco_id > 0 and texture == null
		_deco_drawer.visible = use_fallback_deco
		if use_fallback_deco:
			_pulse_phase = float(elapsed_ms) * 0.012
			_deco_drawer.queue_redraw()


func _draw_bomb_deco_fallback() -> void:
	if sim_bomb == null or sim_bomb.deco_id <= 0:
		return
	var spec: Dictionary = CosmeticRegistry.get_spec_by_bomb_deco_id(sim_bomb.deco_id)
	var style: String = str(spec.get("visual_style", "bomb_star"))
	var c1: Color = spec.get("primary_color", Color(1.0, 0.80, 0.14)) as Color
	var c2: Color = spec.get("secondary_color", Color(1.0, 0.98, 0.72)) as Color
	var center := Vector2(20.0, -18.0)
	var r: float = 15.0 + sin(_pulse_phase) * 1.4

	_deco_drawer.draw_circle(center, r, c1)
	_deco_drawer.draw_arc(center, r, 0.0, TAU, 24, c2, 2.0)
	_deco_drawer.draw_circle(center + Vector2(-5.0, -5.0), 3.6, Color(1.0, 1.0, 1.0, 0.65))

	if style == "bomb_heart":
		_deco_drawer.draw_circle(center + Vector2(-4.0, -2.0), 4.5, c2)
		_deco_drawer.draw_circle(center + Vector2(4.0, -2.0), 4.5, c2)
		_deco_drawer.draw_colored_polygon(PackedVector2Array([center + Vector2(-8.0, 0.0), center + Vector2(8.0, 0.0), center + Vector2(0.0, 8.0)]), c2)
	elif style == "bomb_skull":
		_deco_drawer.draw_circle(center + Vector2(0.0, -1.0), 6.2, c2)
		_deco_drawer.draw_circle(center + Vector2(-2.4, -2.0), 1.6, Color(0.10, 0.10, 0.14))
		_deco_drawer.draw_circle(center + Vector2(2.4, -2.0), 1.6, Color(0.10, 0.10, 0.14))
		_deco_drawer.draw_rect(Rect2(center + Vector2(-3.0, 3.0), Vector2(6.0, 3.0)), c2, true)
	elif style == "bomb_dragon":
		var horn_l := PackedVector2Array([center + Vector2(-11.0, -8.0), center + Vector2(-16.0, -16.0), center + Vector2(-5.0, -12.0)])
		var horn_r := PackedVector2Array([center + Vector2(11.0, -8.0), center + Vector2(16.0, -16.0), center + Vector2(5.0, -12.0)])
		_deco_drawer.draw_colored_polygon(horn_l, c2)
		_deco_drawer.draw_colored_polygon(horn_r, c2)
		_deco_drawer.draw_circle(center + Vector2(-4.0, -1.0), 2.2, c2)
		_deco_drawer.draw_circle(center + Vector2(4.0, -1.0), 2.2, c2)
	elif style == "bomb_ice":
		var diamond := PackedVector2Array([
			center + Vector2(0.0, -9.0),
			center + Vector2(7.0, 0.0),
			center + Vector2(0.0, 9.0),
			center + Vector2(-7.0, 0.0),
		])
		_deco_drawer.draw_colored_polygon(diamond, Color(c2.r, c2.g, c2.b, 0.85))
	else:
		# Star Bomb
		var star := PackedVector2Array([
			center + Vector2(0.0, -8.0),
			center + Vector2(2.4, -2.4),
			center + Vector2(8.0, -2.0),
			center + Vector2(3.4, 2.0),
			center + Vector2(5.0, 8.0),
			center + Vector2(0.0, 4.4),
			center + Vector2(-5.0, 8.0),
			center + Vector2(-3.4, 2.0),
			center + Vector2(-8.0, -2.0),
			center + Vector2(-2.4, -2.4),
		])
		_deco_drawer.draw_colored_polygon(star, c2)
