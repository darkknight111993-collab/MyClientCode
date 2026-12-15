# @orig_class: CGOBomb
# @orig_source: ca_part1.c (CGOBomb::Draw, Shadow/Shadow @0x00C16888)
class_name GOBombView
extends GameObjectView

var sim_bomb: GOBomb = null
var is_local_or_ally_viewer: bool = false
var tile_allows_bomb: bool = true
var tile_has_shadow_suppression: bool = false

var _shadow_sprite: Sprite2D = null


func _ready() -> void:
	super._ready()
	_shadow_sprite = Sprite2D.new()
	_shadow_sprite.centered = false
	_shadow_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_shadow_sprite.visible = false
	_shadow_sprite.z_index = -1
	add_child(_shadow_sprite)


func bind_bomb(bomb: GOBomb, db: CatalogDB) -> void:
	sim_bomb = bomb
	bind(bomb, db)
	if _shadow_sprite != null and catalog != null:
		var shadow_vis: Dictionary = catalog.get_frame_visual("Shadow/Shadow", 0, 0)
		if shadow_vis.is_empty() or shadow_vis.get("texture", null) == null:
			shadow_vis = catalog.get_default_visual("Shadow/Shadow", "Default")
		if shadow_vis.is_empty() or shadow_vis.get("texture", null) == null:
			shadow_vis = catalog.get_default_visual("ExtensionShadow/Shadow", "Default")
		if not shadow_vis.is_empty() and shadow_vis.get("texture", null) != null:
			_shadow_sprite.texture = shadow_vis.get("texture", null) as Texture2D
			_shadow_sprite.offset = shadow_vis.get("offset", Vector2.ZERO) as Vector2
		else:
			_shadow_sprite.texture = null


func sync_from_sim(elapsed_ms: int) -> void:
	super.sync_from_sim(elapsed_ms)
	if sim_bomb == null:
		if _shadow_sprite != null:
			_shadow_sprite.visible = false
		visible = false
		return

	# If a cosmetic deco bomb template PNG is absent, fall back to authentic Bomb/BasicBomb / Bomb/Bomb00 sprite (zero synthetic shapes per AGENTS.md).
	if texture == null and catalog != null:
		var fb: Dictionary = catalog.get_frame_visual("Bomb/BasicBomb", sim_bomb.state, sim_bomb.anim_index)
		if fb.is_empty() or fb.get("texture", null) == null:
			fb = catalog.get_default_visual("Bomb/BasicBomb", "Default")
		if fb.is_empty() or fb.get("texture", null) == null:
			var fcount: int = catalog.get_sprite_frame_count("Bomb/Bomb00")
			var fi: int = posmod(maxi(sim_bomb.anim_index, 0), maxi(fcount, 1)) if fcount > 0 else 0
			fb = catalog.get_sprite_frame_direct("Bomb/Bomb00", fi)
		if not fb.is_empty() and fb.get("texture", null) != null:
			texture = fb.get("texture", null) as Texture2D
			offset = fb.get("offset", Vector2.ZERO) as Vector2

	visible = sim_bomb.can_draw(tile_allows_bomb)
	var ipos: Vector2i = sim_bomb.get_interpolated_pos(elapsed_ms)
	var render_y: int = sim_bomb.compute_throw_render_y() if sim_bomb.is_thrown_arc != 0 else (ipos.y + sim_bomb.throw_z_offset)
	position = Vector2(ipos.x, render_y)
	z_index = sim_bomb.get_y_sort_key()

	var alpha_255: int = sim_bomb.get_draw_alpha(is_local_or_ally_viewer)
	modulate.a = clampf(float(alpha_255) / 255.0, 0.0, 1.0)

	if _shadow_sprite != null:
		_shadow_sprite.visible = (_shadow_sprite.texture != null) and sim_bomb.can_draw_shadow(tile_has_shadow_suppression)
		_shadow_sprite.position = Vector2(0.0, float(ipos.y - render_y))
