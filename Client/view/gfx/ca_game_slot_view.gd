# @orig_class: CGameSlot, CGOSlotDecorator, CIDSlot, CSlotViewer
# @port_phase: P2_UI_CORE
class_name CAGameSlotView
extends Control

# Unified 98x98 Crazy Arcade character slot widget shared across Prepare, MyInfo, Shop, and Inventory.
# Mirrors CGameSlot (0x006500F4) 3-pass draw order & CGOSlotDecorator[9] + CGOAvatar + CGOPet + CIDSlot:
#   1. sub_65056A: Back CGOSlotDecorators (slot_bg, flag, back_deco/effect)
#   2. sub_650712: Real GOBomberView + GOBomber (13-slot CGOAvatar + HLS team shader + Shadow + Ship + CharDeco) + CGOPet
#   3. sub_6500CE: Front CGOSlotDecorators (frame/border, fanfare, id_deco, emote, badge/front_effect)
# Strictly zero synthetic StyleBoxFlat or draw_rect fallbacks.

const SLOT_SIZE: Vector2 = Vector2(98.0, 98.0)
const ID_SLOT_HEIGHT: float = 20.0
const BOMBER_SLOT_POS: Vector2i = Vector2i(29, 76) # Bottom-center (29+20, 76) = (49, 76) inside 98x98
const PET_SLOT_POS: Vector2 = Vector2(72.0, 74.0)

var slot_mode: String = "prepare" # prepare | myinfo | shop | inventory | game
var show_id_slot: bool = false
var id_slot_position: String = "bottom" # bottom | top
var display_name: String = ""
var team_color: int = GameplayEnums.ETeamColor.TEAM_RED

var img_lib: CAImageLib = null
var sim_avatar: AvatarContextGame = null
var char_id: int = 0
var facing_state: String = "Down"
var custom_state_name: String = ""
var cosmetic_loadout: Dictionary = {}
var auto_animate: bool = true

var _slot_rect: Rect2 = Rect2(Vector2.ZERO, SLOT_SIZE)
var _back_layers: Array[Dictionary] = []
var _front_layers: Array[Dictionary] = []

var _back_canvas: Control = null
var _tier2_clip: Control = null
var _sim_bomber: GOBomberBase = null
var _bomber_view: GOBomberView = null
var _pet_sprite: Sprite2D = null
var _pet_res: CAImageResource = null
var _pet_frame_idx: int = 0
var _pet_accum: float = 0.0
var _sim_accum_ms: float = 0.0
var _avatar_renderer: CAAvatarRenderer = null
var _front_canvas: Control = null
var _id_slot_lbl: CACtrlLabel = null


func _init(p_slot_mode: String = "prepare", p_show_id_slot: bool = false, p_id_slot_position: String = "bottom") -> void:
	slot_mode = p_slot_mode
	show_id_slot = p_show_id_slot
	id_slot_position = p_id_slot_position
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Pass 1 (sub_65056A): Back CGOSlotDecorator canvas (slot_bg, flag, back_deco)
	_back_canvas = Control.new()
	_back_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_back_canvas.draw.connect(_draw_back_decorators)
	add_child(_back_canvas)

	# Pass 2 (sub_650712): Clipped 98x98 Tier-2 container hosting real GOBomberView + CGOPet (+ fallback CAAvatarRenderer)
	_tier2_clip = Control.new()
	_tier2_clip.clip_contents = true
	_tier2_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_tier2_clip)

	_sim_bomber = GOBomber.new()
	_bomber_view = GOBomberView.new()
	_bomber_view.visible = false
	_tier2_clip.add_child(_bomber_view)

	_pet_sprite = Sprite2D.new()
	_pet_sprite.centered = false
	_pet_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_pet_sprite.visible = false
	_tier2_clip.add_child(_pet_sprite)

	_avatar_renderer = CAAvatarRenderer.new(CAAvatarRenderer.EContextMode.MODE_MY_INFO, SLOT_SIZE)
	_avatar_renderer.skip_slot_decorators = true
	_avatar_renderer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tier2_clip.add_child(_avatar_renderer)

	# Pass 3 (sub_6500CE): Front CGOSlotDecorator canvas (frame/border, fanfare, id_deco, emote, badge)
	_front_canvas = Control.new()
	_front_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_front_canvas.draw.connect(_draw_front_decorators)
	add_child(_front_canvas)

	# Optional CIDSlot label (used by MyInfo / Shop / Inventory when show_id_slot = true)
	_id_slot_lbl = CACtrlLabel.new(0, "", Vector2(2.0, 99.0))
	_id_slot_lbl.set_orig_rect(2.0, 99.0, 94.0, 16.0)
	_id_slot_lbl.apply_outline_style(10, Color.WHITE, Color.BLACK, 2, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	_id_slot_lbl.visible = false
	add_child(_id_slot_lbl)

	_sync_slot_geometry()


func _sync_slot_geometry() -> void:
	var total_sz: Vector2 = SLOT_SIZE
	if show_id_slot:
		total_sz = Vector2(SLOT_SIZE.x, SLOT_SIZE.y + ID_SLOT_HEIGHT)
		if id_slot_position == "top":
			_slot_rect = Rect2(Vector2(0.0, ID_SLOT_HEIGHT), SLOT_SIZE)
			if _id_slot_lbl != null:
				_id_slot_lbl.set_orig_rect(2.0, 2.0, SLOT_SIZE.x - 4.0, 16.0)
		else:
			_slot_rect = Rect2(Vector2.ZERO, SLOT_SIZE)
			if _id_slot_lbl != null:
				_id_slot_lbl.set_orig_rect(2.0, SLOT_SIZE.y + 1.0, SLOT_SIZE.x - 4.0, 16.0)
	else:
		_slot_rect = Rect2(Vector2.ZERO, SLOT_SIZE)

	custom_minimum_size = total_sz
	size = total_sz
	if _back_canvas != null:
		_back_canvas.position = Vector2.ZERO
		_back_canvas.size = total_sz
	if _tier2_clip != null:
		_tier2_clip.position = _slot_rect.position
		_tier2_clip.custom_minimum_size = SLOT_SIZE
		_tier2_clip.size = SLOT_SIZE
	if _avatar_renderer != null:
		_avatar_renderer.position = Vector2.ZERO
		_avatar_renderer.custom_minimum_size = SLOT_SIZE
		_avatar_renderer.size = SLOT_SIZE
	if _front_canvas != null:
		_front_canvas.position = Vector2.ZERO
		_front_canvas.size = total_sz
	if _id_slot_lbl != null:
		_id_slot_lbl.text = display_name
		_id_slot_lbl.visible = show_id_slot and not display_name.is_empty()


func configure_id_slot(p_show: bool, p_position: String = "bottom", p_name: String = "") -> void:
	show_id_slot = p_show
	id_slot_position = p_position
	if not p_name.is_empty():
		display_name = p_name
	_sync_slot_geometry()
	_queue_decorator_redraws()


func set_display_name(p_name: String) -> void:
	display_name = p_name
	if _id_slot_lbl != null:
		_id_slot_lbl.text = display_name
		_id_slot_lbl.visible = show_id_slot and not display_name.is_empty()


func set_slot_mode(p_mode: String) -> void:
	slot_mode = p_mode
	if _avatar_renderer != null:
		_avatar_renderer.context_mode = CAAvatarRenderer.EContextMode.MODE_GAME if slot_mode == "game" else CAAvatarRenderer.EContextMode.MODE_MY_INFO
	_rebuild_all_tiers()


func set_facing(p_facing: String) -> void:
	facing_state = p_facing if not p_facing.is_empty() else "Down"
	_rebuild_all_tiers()


func set_team_color(p_team_color: int) -> void:
	if p_team_color >= 0:
		team_color = p_team_color
	_rebuild_all_tiers()


func get_avatar_renderer() -> CAAvatarRenderer:
	return _avatar_renderer


func get_bomber_view() -> GOBomberView:
	return _bomber_view


func get_sim_bomber() -> GOBomberBase:
	return _sim_bomber


func bind_slot(
	p_img_lib: CAImageLib,
	p_sim_avatar: AvatarContextGame = null,
	p_char_id: int = -1,
	p_loadout: Dictionary = {},
	p_display_name: String = "",
	p_slot_mode: String = "",
	p_team_color: int = -1
) -> void:
	if not p_slot_mode.is_empty():
		slot_mode = p_slot_mode
	if p_team_color >= 0:
		team_color = p_team_color
	display_name = p_display_name
	cosmetic_loadout = p_loadout.duplicate(true)
	_apply_binding(p_img_lib, p_sim_avatar, p_char_id)


func bind_context(
	p_img_lib: CAImageLib,
	p_sim_avatar: AvatarContextGame = null,
	p_char_id: int = -1,
	p_loadout: Dictionary = {},
	p_team_color: int = -1
) -> void:
	if p_team_color >= 0:
		team_color = p_team_color
	cosmetic_loadout = p_loadout.duplicate(true)
	_apply_binding(p_img_lib, p_sim_avatar, p_char_id)


func _apply_binding(p_img_lib: CAImageLib, p_sim_avatar: AvatarContextGame, p_char_id: int) -> void:
	img_lib = p_img_lib
	sim_avatar = p_sim_avatar
	if p_char_id >= 0:
		char_id = p_char_id
	elif sim_avatar != null and sim_avatar.avatar_data != null:
		char_id = sim_avatar.avatar_data.char_id
	_sync_slot_geometry()
	_rebuild_all_tiers()


func _make_deco_layer(tag: String, res: CAImageResource, mode: String) -> Dictionary:
	return {
		"tag": tag,
		"res": res,
		"mode": mode,
		"frame_idx": 0,
		"accum": 0.0,
	}


func _load_cosmetic_res(spec: Dictionary, face_key: String) -> CAImageResource:
	if img_lib == null or spec.is_empty():
		return null
	var tpl: String = str(spec.get("resolved_template", spec.get("template", "")))
	if tpl.is_empty():
		return null
	var cands: Array[String] = CosmeticRegistry.expand_sprite_candidates(tpl, face_key)
	if cands.is_empty():
		return null
	return img_lib.load_sprite_candidates(cands)


func _resolve_facing_dir(face_key: String) -> int:
	match face_key:
		"Left":
			return GOBomberBase.DIR_LEFT
		"Up":
			return GOBomberBase.DIR_UP
		"Right":
			return GOBomberBase.DIR_RIGHT
		_:
			return GOBomberBase.DIR_DOWN


func _sync_pet_sprite_frame() -> void:
	if _pet_sprite == null:
		return
	if _pet_res == null or not _pet_res.is_valid():
		_pet_sprite.texture = null
		_pet_sprite.visible = false
		return
	var tex: Texture2D = _pet_res.get_frame_texture_wrapped(_pet_frame_idx)
	if tex == null:
		_pet_sprite.texture = null
		_pet_sprite.visible = false
		return
	var off: Vector2 = _pet_res.get_frame_offset_wrapped(_pet_frame_idx)
	if off == Vector2.ZERO:
		var tsz: Vector2 = tex.get_size()
		off = Vector2(-tsz.x * 0.5, -tsz.y)
	_pet_sprite.texture = tex
	_pet_sprite.offset = off
	_pet_sprite.position = PET_SLOT_POS
	_pet_sprite.z_index = 0
	_pet_sprite.visible = true


func _rebuild_all_tiers() -> void:
	_back_layers.clear()
	_front_layers.clear()
	_pet_res = null
	_pet_frame_idx = 0
	_pet_accum = 0.0
	_sim_accum_ms = 0.0

	var db: CatalogDB = img_lib.catalog if img_lib != null else null
	var use_real_bomber: bool = (img_lib != null and db != null and char_id >= 0 and _sim_bomber is GOBomber and _bomber_view != null)
	var face_key: String = facing_state if not facing_state.is_empty() else "Down"
	var dir_val: int = _resolve_facing_dir(face_key)

	# ------------------------------------------------------------------
	# Tier 2 (sub_650712): Real GOBomberView + GOBomber + CGOPet
	# ------------------------------------------------------------------
	if use_real_bomber:
		if _avatar_renderer != null:
			_avatar_renderer.visible = false
		var bomber: GOBomber = _sim_bomber as GOBomber
		bomber.set_char_id_and_avatar(char_id, team_color)
		bomber.set_valid(true)
		bomber.set_pos(BOMBER_SLOT_POS.x, BOMBER_SLOT_POS.y)
		bomber.sync_last_update_pos()
		bomber.apply_cosmetic_loadout(cosmetic_loadout)
		db.bind_game_object(bomber, CharacterCatalog.get_template_name(char_id))
		bomber.custom_state_name = custom_state_name
		bomber.anim_tick = 0

		var ship_spec_v: Variant = cosmetic_loadout.get("ship", null)
		var ship_tpl: String = ""
		if ship_spec_v is Dictionary:
			ship_tpl = str((ship_spec_v as Dictionary).get("resolved_template", (ship_spec_v as Dictionary).get("template", ""))).strip_edges()
		if not ship_tpl.is_empty() and bomber.ship != null:
			bomber.is_mounted_ship = true
			bomber.ship.set_valid(true)
			bomber.ship.set_pos(BOMBER_SLOT_POS.x, BOMBER_SLOT_POS.y)
			bomber.ship.sync_last_update_pos()
			db.bind_game_object(bomber.ship, ship_tpl)
			bomber.ship.set_state_and_reset(dir_val)
			bomber.set_state_and_reset(GOBomber.STATE_STOP_RIDE_BASE + dir_val)
		else:
			bomber.is_mounted_ship = false
			if bomber.ship != null:
				bomber.ship.set_valid(false)
			if dir_val == GOBomberBase.DIR_DOWN and custom_state_name.is_empty():
				bomber.set_state_and_reset(GOBomber.STATE_BLINK)
			else:
				bomber.set_state_and_reset(GOBomber.STATE_STOP_BASE + dir_val)

		_bomber_view.bind_bomber(bomber, db)
		_bomber_view.sync_from_sim(0)
		_bomber_view.z_index = 0
		_bomber_view.visible = true

		var pet_spec: Dictionary = cosmetic_loadout.get("pet", {}) as Dictionary
		if pet_spec.is_empty():
			var pet_iid: int = int(cosmetic_loadout.get("pet_id", 0))
			if pet_iid > 0:
				pet_spec = CosmeticRegistry.get_spec(pet_iid)
		_pet_res = _load_cosmetic_res(pet_spec, face_key)
		_sync_pet_sprite_frame()
	else:
		if _bomber_view != null:
			_bomber_view.visible = false
		if _pet_sprite != null:
			_pet_sprite.texture = null
			_pet_sprite.visible = false
		if _avatar_renderer != null:
			_avatar_renderer.visible = (img_lib != null)
			_avatar_renderer.context_mode = CAAvatarRenderer.EContextMode.MODE_GAME if slot_mode == "game" else CAAvatarRenderer.EContextMode.MODE_MY_INFO
			_avatar_renderer.facing_state = facing_state
			_avatar_renderer.custom_state_name = custom_state_name
			_avatar_renderer.auto_animate = auto_animate
			_avatar_renderer.skip_slot_decorators = true
			_avatar_renderer.cosmetic_loadout = cosmetic_loadout.duplicate(true)
			_avatar_renderer.bind_context(img_lib, sim_avatar, char_id, cosmetic_loadout)

	if img_lib == null:
		_queue_decorator_redraws()
		return

	# ------------------------------------------------------------------
	# Tier 1 (sub_65056A): Back CGOSlotDecorators (slot_bg, flag, back effect)
	# ------------------------------------------------------------------
	var bg_spec: Dictionary = cosmetic_loadout.get("slot_bg", {}) as Dictionary
	var bg_res: CAImageResource = _load_cosmetic_res(bg_spec, face_key)
	if bg_res != null and bg_res.is_valid():
		_back_layers.append(_make_deco_layer("slot_bg", bg_res, "slot_native"))

	var flag_cands: Array[String] = []
	var fl_spec: Dictionary = cosmetic_loadout.get("flag", {}) as Dictionary
	if not fl_spec.is_empty():
		var fl_tpl: String = str(fl_spec.get("resolved_template", fl_spec.get("template", "")))
		for c: String in CosmeticRegistry.expand_sprite_candidates(fl_tpl, face_key):
			flag_cands.append(c)
	if sim_avatar != null and sim_avatar.equipped_flag_id >= 0:
		var fl_num: int = clampi(sim_avatar.equipped_flag_id, 0, 8)
		flag_cands.append("LadderDeco/LadderDeco_A%03d" % fl_num)
		flag_cands.append("LadderDeco/LadderDeco_A")
	if not flag_cands.is_empty():
		var flag_res: CAImageResource = img_lib.load_sprite_candidates(flag_cands)
		if flag_res != null and flag_res.is_valid():
			_back_layers.append(_make_deco_layer("flag", flag_res, "flag_corner"))

	var acc_spec_v: Variant = cosmetic_loadout.get("accessory", null)
	var has_accessory_deco: bool = false
	if acc_spec_v is Dictionary:
		var acc_d: Dictionary = acc_spec_v as Dictionary
		has_accessory_deco = not str(acc_d.get("resolved_template", acc_d.get("template", ""))).is_empty()
	# GOBomberView draws accessory first and skips effect; render aura in Tier 1 whenever GOBomberView didn't draw it.
	var bomber_drew_effect: bool = use_real_bomber and not has_accessory_deco
	if not bomber_drew_effect:
		var eff_spec: Dictionary = cosmetic_loadout.get("effect", {}) as Dictionary
		var eff_res: CAImageResource = _load_cosmetic_res(eff_spec, face_key)
		if eff_res != null and eff_res.is_valid():
			_back_layers.append(_make_deco_layer("back_deco", eff_res, "center_slot"))

	# ------------------------------------------------------------------
	# Tier 3 (sub_6500CE): Front CGOSlotDecorators (frame/border, emote, id_deco)
	# ------------------------------------------------------------------
	var frame_cands: Array[String] = []
	var f_spec: Dictionary = cosmetic_loadout.get("frame", {}) as Dictionary
	if not f_spec.is_empty():
		var f_tpl: String = str(f_spec.get("resolved_template", f_spec.get("template", "")))
		for c: String in CosmeticRegistry.expand_sprite_candidates(f_tpl, face_key):
			frame_cands.append(c)
	if sim_avatar != null and sim_avatar.equipped_frame_id >= 0:
		var f_num: int = clampi(sim_avatar.equipped_frame_id + 1, 1, 8)
		frame_cands.append("GradeDeco/GradeDeco_S001_%02d" % f_num)
		frame_cands.append("GradeDeco/GradeDeco_S001_01")
	if not frame_cands.is_empty():
		var frame_res: CAImageResource = img_lib.load_sprite_candidates(frame_cands)
		if frame_res != null and frame_res.is_valid():
			var f_res_low: String = frame_res.resource_path.to_lower()
			var f_sz0: Vector2 = frame_res.get_frame_size(0)
			var frame_mode: String = "grade_badge"
			if f_res_low.begins_with("slot/") or f_res_low.begins_with("emote/slot/") or (f_sz0.x >= 90.0 and f_sz0.y >= 90.0):
				frame_mode = "slot_native"
			_front_layers.append(_make_deco_layer("border", frame_res, frame_mode))

	var em_spec: Dictionary = cosmetic_loadout.get("emote", {}) as Dictionary
	var em_res: CAImageResource = _load_cosmetic_res(em_spec, face_key)
	if em_res != null and em_res.is_valid():
		_front_layers.append(_make_deco_layer("emote", em_res, "center_slot"))

	var id_spec: Dictionary = cosmetic_loadout.get("id_deco", {}) as Dictionary
	var id_res: CAImageResource = _load_cosmetic_res(id_spec, face_key)
	if id_res != null and id_res.is_valid():
		_front_layers.append(_make_deco_layer("id_deco", id_res, "id_banner"))

	_queue_decorator_redraws()


func _queue_decorator_redraws() -> void:
	if _back_canvas != null:
		_back_canvas.queue_redraw()
	if _front_canvas != null:
		_front_canvas.queue_redraw()


func _process(delta: float) -> void:
	if not visible or not auto_animate:
		return

	if _bomber_view != null and _bomber_view.visible and _sim_bomber is GOBomber:
		var bomber: GOBomber = _sim_bomber as GOBomber
		_sim_accum_ms += delta * 1000.0
		var guard: int = 0
		while _sim_accum_ms >= 30.0 and guard < 8:
			_sim_accum_ms -= 30.0
			bomber.step_anim()
			guard += 1
		if _sim_accum_ms >= 30.0:
			_sim_accum_ms = fmod(_sim_accum_ms, 30.0)
		_bomber_view.sync_from_sim(int(_sim_accum_ms))
		_bomber_view.z_index = 0

	if _pet_res != null and _pet_res.is_valid() and _pet_sprite != null:
		var pf_count: int = _pet_res.get_frame_count()
		if pf_count > 1:
			var cur_pf: int = _pet_frame_idx % pf_count
			_pet_accum += delta
			var p_delay: float = maxf(0.02, _pet_res.get_frame_delay_sec(cur_pf))
			var p_guard: int = 0
			var p_changed: bool = false
			while _pet_accum >= p_delay and p_guard < 8:
				_pet_accum -= p_delay
				cur_pf = (cur_pf + 1) % pf_count
				p_delay = maxf(0.02, _pet_res.get_frame_delay_sec(cur_pf))
				p_changed = true
				p_guard += 1
			if p_changed:
				_pet_frame_idx = cur_pf
				_sync_pet_sprite_frame()

	if _step_deco_layers(_back_layers, delta) and _back_canvas != null:
		_back_canvas.queue_redraw()
	if _step_deco_layers(_front_layers, delta) and _front_canvas != null:
		_front_canvas.queue_redraw()


func _step_deco_layers(layers: Array[Dictionary], delta: float) -> bool:
	var changed: bool = false
	for layer_d: Dictionary in layers:
		var res: CAImageResource = layer_d.get("res", null) as CAImageResource
		if res == null or not res.is_valid():
			continue
		var fcount: int = res.get_frame_count()
		if fcount <= 1:
			continue
		var cur_f: int = int(layer_d.get("frame_idx", 0)) % fcount
		var accum: float = float(layer_d.get("accum", 0.0)) + delta
		var delay: float = maxf(0.02, res.get_frame_delay_sec(cur_f))
		var guard: int = 0
		var advanced: bool = false
		while accum >= delay and guard < 8:
			accum -= delay
			cur_f = (cur_f + 1) % fcount
			delay = maxf(0.02, res.get_frame_delay_sec(cur_f))
			advanced = true
			guard += 1
		layer_d["accum"] = accum
		if advanced:
			layer_d["frame_idx"] = cur_f
			changed = true
	return changed


func _draw_back_decorators() -> void:
	_draw_deco_pass(_back_canvas, _back_layers)


func _draw_front_decorators() -> void:
	_draw_deco_pass(_front_canvas, _front_layers)


func _draw_deco_pass(canvas: Control, layers: Array[Dictionary]) -> void:
	if canvas == null or layers.is_empty():
		return
	var s_pos: Vector2 = _slot_rect.position
	var s_sz: Vector2 = _slot_rect.size
	var s_center: Vector2 = s_pos + s_sz * 0.5
	for layer_d: Dictionary in layers:
		var res: CAImageResource = layer_d.get("res", null) as CAImageResource
		if res == null or not res.is_valid():
			continue
		var f_idx: int = int(layer_d.get("frame_idx", 0))
		var tex: Texture2D = res.get_frame_texture_wrapped(f_idx)
		if tex == null:
			continue
		var draw_mode: String = str(layer_d.get("mode", "center_slot"))
		match draw_mode:
			"slot_native":
				var sn_sz: Vector2 = tex.get_size()
				var sn_off: Vector2 = res.get_frame_offset_wrapped(f_idx)
				canvas.draw_texture_rect(tex, Rect2(s_pos + sn_off, sn_sz), false)
			"grade_badge":
				var gb_sz: Vector2 = tex.get_size()
				canvas.draw_texture_rect(tex, Rect2(s_pos + Vector2(4.0, 4.0), gb_sz), false)
			"stretch_slot":
				var st_sz: Vector2 = tex.get_size()
				if st_sz.x >= 90.0 and st_sz.y >= 90.0:
					canvas.draw_texture_rect(tex, Rect2(s_pos, s_sz), false)
				else:
					canvas.draw_texture_rect(tex, Rect2(s_pos + res.get_frame_offset_wrapped(f_idx), st_sz), false)
			"flag_corner":
				var fsz: Vector2 = tex.get_size()
				var fw: float = minf(fsz.x, s_sz.x * 0.34)
				var fh: float = fw * (fsz.y / maxf(1.0, fsz.x))
				canvas.draw_texture_rect(tex, Rect2(Vector2(s_pos.x + s_sz.x - fw - 3.0, s_pos.y + 3.0), Vector2(fw, fh)), false)
			"id_banner":
				var isz: Vector2 = tex.get_size()
				var ih: float = clampf(isz.y, 14.0, 20.0)
				var iw: float = minf(s_sz.x - 4.0, ih * (isz.x / maxf(1.0, isz.y)))
				var banner_y: float = s_pos.y + s_sz.y + 1.0 if (show_id_slot and id_slot_position == "bottom") else (2.0 if (show_id_slot and id_slot_position == "top") else s_pos.y + s_sz.y - ih - 2.0)
				canvas.draw_texture_rect(tex, Rect2(Vector2(s_pos.x + (s_sz.x - iw) * 0.5, banner_y), Vector2(iw, ih)), false)
			_:
				var tsz: Vector2 = tex.get_size()
				var base_off: Vector2 = res.get_frame_offset(0)
				var base_sz: Vector2 = res.get_frame_size(0)
				var cur_off: Vector2 = res.get_frame_offset_wrapped(f_idx)
				var pos: Vector2 = s_center - base_sz * 0.5 + (cur_off - base_off)
				canvas.draw_texture_rect(tex, Rect2(pos, tsz), false)
