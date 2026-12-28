class_name GameObjectView
extends Sprite2D

var sim_obj: GameObject = null
var catalog: CatalogDB = null

var _last_template: String = ""
var _last_state: int = -1
var _last_anim_index: int = -1
var _base_offset: Vector2 = Vector2.ZERO
var _base_shadow_flag: int = -1
var _item_shadow_sprite: Sprite2D = null
var _last_item_shadow_idx: int = -1
var _last_item_outline_idx: int = -1


func _ready() -> void:
	centered = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func bind(obj: GameObject, db: CatalogDB) -> void:
	sim_obj = obj
	catalog = db
	_last_template = ""
	_last_state = -1
	_last_anim_index = -1
	_base_offset = Vector2.ZERO
	_base_shadow_flag = -1
	_last_item_shadow_idx = -1
	_last_item_outline_idx = -1
	if _item_shadow_sprite != null:
		_item_shadow_sprite.visible = false
	sync_from_sim(0)


func sync_from_sim(elapsed_ms: int) -> void:
	if sim_obj == null:
		visible = false
		if _item_shadow_sprite != null:
			_item_shadow_sprite.visible = false
		return
	visible = sim_obj.is_valid
	var ipos: Vector2i = Vector2i(sim_obj.pos_x, sim_obj.pos_y) if sim_obj is GOFlame else sim_obj.get_interpolated_pos(elapsed_ms)
	var visual_state: int = sim_obj.state
	var visual_anim_index: int = sim_obj.anim_index
	var is_item: bool = sim_obj is GOItem
	var bob_y: int = 0
	var item_o: GOItem = null
	var item_fcnt: int = 0
	var item_outline_idx: int = -1
	if is_item:
		item_o = sim_obj as GOItem
		if item_o.spawn_delay_ticks > 0:
			visible = false
			if _item_shadow_sprite != null:
				_item_shadow_sprite.visible = false
			return
		modulate.a = float(item_o.alpha) / 255.0
		if item_o.state == -1:
			ipos = item_o.get_arc_draw_pos()
			visual_state = item_o.default_idle_state
		bob_y = item_o.get_bob_y_offset()
		if not item_o.is_animated_template and catalog != null and sim_obj.has_template():
			item_fcnt = catalog.get_sprite_frame_count(sim_obj.template_name)
			if item_fcnt > 1:
				visual_anim_index = int(int(maxi(item_o.idle_bob_tick, 0) / 3)) % item_fcnt
			elif item_fcnt == 1:
				if item_o.state != -1 and not item_o.is_bouncing:
					item_outline_idx = item_o.get_outline_frame_index(GOItem.OUTLINE_FRAME_COUNT)
					visual_anim_index = item_outline_idx
				else:
					visual_anim_index = 0
	if sim_obj is GOSimpleShowEffect and catalog != null and sim_obj._template_states.is_empty():
		var fx_cnt: int = catalog.get_sprite_frame_count(sim_obj.template_name)
		if fx_cnt > 0:
			var fx_obj: GOSimpleShowEffect = sim_obj as GOSimpleShowEffect
			var elapsed_fx: int = maxi(fx_obj.initial_ticks - fx_obj.remaining_ticks, 0)
			visual_anim_index = mini(int(elapsed_fx / 2), fx_cnt - 1)
	position = Vector2(ipos.x, ipos.y)
	# @c_ref: 0x0072C756 — within row r ([40*r, 40*r+39]), CGOFlame renders before CGOBomber.
	if sim_obj is GOFlame:
		z_index = (sim_obj as GOFlame).grid_row * TileGrid.TILE_SIZE - 1 + sim_obj.draw_z_bias
	else:
		z_index = ipos.y + sim_obj.draw_z_bias

	if catalog == null or not sim_obj.has_template():
		if _item_shadow_sprite != null:
			_item_shadow_sprite.visible = false
		return
	if (
		_last_template != sim_obj.template_name
		or _last_state != visual_state
		or _last_anim_index != visual_anim_index
		or _last_item_outline_idx != item_outline_idx
	):
		_last_template = sim_obj.template_name
		_last_state = visual_state
		_last_anim_index = visual_anim_index
		_last_item_outline_idx = item_outline_idx
		var visual: Dictionary = {}
		if is_item and not item_o.is_animated_template:
			if item_fcnt > 1:
				visual = catalog.get_sprite_frame_direct(sim_obj.template_name, visual_anim_index)
			elif item_fcnt == 1 and item_outline_idx >= 0:
				visual = catalog.get_outlined_sprite_frame(sim_obj.template_name, 0, item_outline_idx)
			elif item_fcnt == 1:
				visual = catalog.get_sprite_frame_direct(sim_obj.template_name, 0)
		if visual.is_empty():
			visual = catalog.get_frame_visual(sim_obj.template_name, visual_state, visual_anim_index)
		if visual.is_empty() and sim_obj is GOTileBox and visual_state > 1:
			visual = catalog.get_frame_visual(sim_obj.template_name, 1, 0)
		if visual.is_empty() and visual_state != 0:
			visual = catalog.get_frame_visual(sim_obj.template_name, 0, visual_anim_index)
		if visual.is_empty() and sim_obj is GOSimpleShowEffect:
			var direct_tpl: String = sim_obj.template_name
			if direct_tpl == "Item/SuperStarEffect":
				direct_tpl = "Item/SuperStarEffectPowerDown" if visual_state == 1 else "Item/SuperStarEffectPowerUp"
			var direct_cnt: int = catalog.get_sprite_frame_count(direct_tpl)
			if direct_cnt > 0:
				visual = catalog.get_sprite_frame_direct(direct_tpl, clampi(visual_anim_index, 0, direct_cnt - 1))
		if not visual.is_empty():
			texture = visual.get("texture", null) as Texture2D
			_base_offset = visual.get("offset", Vector2.ZERO) as Vector2
			_base_shadow_flag = int(visual.get("flag", -1))

	if is_item:
		# @c_ref: code_0172.c sub_5B5940: arc scales w*anim_index/arc_duration at (v5 - v9/2 + 20, v8)
		if item_o.state == -1 and item_o.arc_duration > 0:
			var arc_ratio: float = clampf(float(item_o.anim_index) / float(item_o.arc_duration), 0.0, 1.0)
			scale = Vector2(arc_ratio, arc_ratio)
			offset = _base_offset
			if texture != null and _base_offset.x == 0.0:
				position.x = float(ipos.x) + 20.0 - float(texture.get_width()) * arc_ratio * 0.5
		else:
			scale = Vector2.ONE
			offset = _base_offset + Vector2(0.0, float(bob_y))
		_sync_item_shadow(item_o, bob_y)
	else:
		scale = Vector2.ONE
		offset = _base_offset
		if _item_shadow_sprite != null:
			_item_shadow_sprite.visible = false


func _sync_item_shadow(item_o: GOItem, bob_y: int) -> void:
	if catalog == null or item_o == null or not item_o.is_valid or item_o.state == -1 or item_o.spawn_delay_ticks > 0:
		if _item_shadow_sprite != null:
			_item_shadow_sprite.visible = false
		return
	if _item_shadow_sprite == null:
		_item_shadow_sprite = Sprite2D.new()
		_item_shadow_sprite.centered = false
		_item_shadow_sprite.show_behind_parent = true
		_item_shadow_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(_item_shadow_sprite)
		_last_item_shadow_idx = -1
	var base_flag: int = _base_shadow_flag if _base_shadow_flag >= 0 else 7
	var shadow_idx: int = base_flag + (1 if bob_y > 0 else 0)
	if _last_item_shadow_idx != shadow_idx:
		_last_item_shadow_idx = shadow_idx
		var svis: Dictionary = catalog.get_sprite_frame_direct("Shadow/Shadow", shadow_idx)
		if not svis.is_empty() and svis.get("texture", null) != null:
			_item_shadow_sprite.texture = svis.get("texture", null) as Texture2D
			_item_shadow_sprite.offset = svis.get("offset", Vector2.ZERO) as Vector2
		else:
			_item_shadow_sprite.texture = null
	_item_shadow_sprite.modulate.a = 0.5
	_item_shadow_sprite.visible = (_item_shadow_sprite.texture != null)
