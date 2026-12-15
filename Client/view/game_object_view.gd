class_name GameObjectView
extends Sprite2D

var sim_obj: GameObject = null
var catalog: CatalogDB = null

var _last_template: String = ""
var _last_state: int = -1
var _last_anim_index: int = -1


func _ready() -> void:
	centered = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func bind(obj: GameObject, db: CatalogDB) -> void:
	sim_obj = obj
	catalog = db
	_last_template = ""
	_last_state = -1
	_last_anim_index = -1
	sync_from_sim(0)


func sync_from_sim(elapsed_ms: int) -> void:
	if sim_obj == null:
		visible = false
		return
	visible = sim_obj.is_valid
	var ipos: Vector2i = Vector2i(sim_obj.pos_x, sim_obj.pos_y) if sim_obj is GOFlame else sim_obj.get_interpolated_pos(elapsed_ms)
	var visual_state: int = sim_obj.state
	if sim_obj is GOItem:
		var item_o: GOItem = sim_obj as GOItem
		modulate.a = float(item_o.alpha) / 255.0
		if item_o.state == -1:
			ipos = item_o.get_arc_draw_pos()
			visual_state = item_o.default_idle_state
	position = Vector2(ipos.x, ipos.y)
	z_index = ipos.y + sim_obj.draw_z_bias

	if catalog == null or not sim_obj.has_template():
		return
	if (
		_last_template != sim_obj.template_name
		or _last_state != visual_state
		or _last_anim_index != sim_obj.anim_index
	):
		_last_template = sim_obj.template_name
		_last_state = visual_state
		_last_anim_index = sim_obj.anim_index
		var visual: Dictionary = catalog.get_frame_visual(sim_obj.template_name, visual_state, sim_obj.anim_index)
		if visual.is_empty() and sim_obj is GOTileBox and visual_state > 1:
			visual = catalog.get_frame_visual(sim_obj.template_name, 1, 0)
		if visual.is_empty() and visual_state != 0:
			visual = catalog.get_frame_visual(sim_obj.template_name, 0, sim_obj.anim_index)
		if not visual.is_empty():
			texture = visual.get("texture", null) as Texture2D
			offset = visual.get("offset", Vector2.ZERO) as Vector2
