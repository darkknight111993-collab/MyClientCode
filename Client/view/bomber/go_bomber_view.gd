class_name GOBomberView
extends GameObjectView

var sim_bomber: GOBomberBase = null
var is_ally_of_local_viewer: bool = true

var _shield_sprite: Sprite2D = null
var _curse_sprite: Sprite2D = null
var _chat_label: Label = null
var _last_shield_tpl: String = ""

# Layered cosmetic sprites (original charte PNGs when unpacked) + procedural overlay drawers
var _back_deco_sprite: Sprite2D = null
var _cloth_sprite: Sprite2D = null
var _face_sprite: Sprite2D = null
var _head_sprite: Sprite2D = null
var _back_cosmetic_drawer: Node2D = null
var _front_cosmetic_drawer: Node2D = null

var _cur_loadout: Dictionary = {}
var _cur_facing_dir: int = 3
var _cur_anim_tick: int = 0
var _cur_is_mounted: bool = false
var _cur_is_dead: bool = false
var _cur_is_trapped: bool = false
var _cur_shield_active: bool = false
var _cur_team_shield: bool = false
var _cur_shield_flash: bool = false
var _cur_devil_active: bool = false
var _cur_overhead_icon: Dictionary = {}
var _has_back_tex: bool = false
var _has_cloth_tex: bool = false
var _has_face_tex: bool = false
var _has_head_tex: bool = false
var _has_shield_tex: bool = false
var _has_curse_tex: bool = false
var _bomber_effects_list: Array = []
var _attached_fx_sprites: Array[Sprite2D] = []
var _overhead_icon_sprite: Sprite2D = null
var _has_overhead_icon_tex: bool = false
var _mode_extras: Dictionary = {}
var _mode_overlay_sprite: Sprite2D = null
var _has_mode_overlay_tex: bool = false
var _boss_gauge_sprite: Sprite2D = null
var _has_boss_gauge_tex: bool = false


func _ready() -> void:
	super._ready()
	_back_deco_sprite = _make_layer_sprite(-1)
	_back_cosmetic_drawer = Node2D.new()
	_back_cosmetic_drawer.z_index = -1
	_back_cosmetic_drawer.draw.connect(_draw_back_cosmetics)
	add_child(_back_cosmetic_drawer)

	_cloth_sprite = _make_layer_sprite(1)
	_face_sprite = _make_layer_sprite(2)
	_head_sprite = _make_layer_sprite(3)

	_front_cosmetic_drawer = Node2D.new()
	_front_cosmetic_drawer.z_index = 3
	_front_cosmetic_drawer.draw.connect(_draw_front_cosmetics)
	add_child(_front_cosmetic_drawer)

	_shield_sprite = _make_layer_sprite(4)
	_curse_sprite = _make_layer_sprite(5)
	_overhead_icon_sprite = _make_layer_sprite(6)
	_mode_overlay_sprite = _make_layer_sprite(6)
	_boss_gauge_sprite = _make_layer_sprite(7)

	_chat_label = Label.new()
	_chat_label.visible = false
	_chat_label.position = Vector2(-40.0, -72.0)
	add_child(_chat_label)


func _make_layer_sprite(z_idx: int) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.centered = false
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.visible = false
	sp.z_index = z_idx
	add_child(sp)
	return sp


func bind_bomber(bomber: GOBomberBase, db: CatalogDB) -> void:
	sim_bomber = bomber
	_last_shield_tpl = ""
	bind(bomber, db)


func sync_from_sim(elapsed_ms: int) -> void:
	super.sync_from_sim(elapsed_ms)
	if sim_obj == null:
		_hide_aux_layers()
		return

	if not (sim_obj is GOBomber):
		return

	var rs: Dictionary = (sim_obj as GOBomber).get_render_state(elapsed_ms)
	visible = bool(rs.get("visible", sim_obj.is_valid))
	var jump_z: int = int(rs.get("jump_z_offset", 0))
	if jump_z > 0:
		position.y -= float(jump_z)
		z_index += 25

	var alpha_val: float = 1.0
	if rs.has("fade_alpha"):
		alpha_val = clampf(float(rs.get("fade_alpha", 255)) / 255.0, 0.0, 1.0)
	if bool(rs.get("ghost_flag", false)):
		if not is_ally_of_local_viewer:
			visible = false
			_hide_aux_layers()
			return
		alpha_val *= 0.42
	if bool(rs.get("invuln_blink", false)):
		alpha_val *= 0.5
	modulate.a = alpha_val

	_cur_loadout = rs.get("cosmetic_loadout", {}) as Dictionary
	_cur_facing_dir = int(rs.get("facing_dir", 3))
	_cur_anim_tick = int(rs.get("anim_tick", 0))
	_cur_is_mounted = bool(rs.get("is_mounted_ship", false))
	_cur_is_dead = bool(rs.get("is_dead", false))
	_cur_is_trapped = bool(rs.get("is_trapped", false))
	_cur_shield_active = bool(rs.get("shield_active", false))
	_cur_team_shield = bool(rs.get("team_shield_active", false))
	_cur_shield_flash = bool(rs.get("shield_flash", false))
	_cur_devil_active = bool(rs.get("black_devil_active", false)) or bool(rs.get("reverse_curse_active", false))
	_cur_overhead_icon = rs.get("overhead_icon", {}) as Dictionary
	_bomber_effects_list = rs.get("bomber_effects", []) as Array
	_mode_extras = {
		"mode_kind": str(rs.get("mode_kind", "")),
		"is_zombie": bool(rs.get("is_zombie", false)),
		"zombie_effect_template": str(rs.get("zombie_effect_template", "")),
		"is_boss": bool(rs.get("is_boss", false)),
		"boss_hp": int(rs.get("boss_hp", 0)),
		"boss_max_hp": int(rs.get("boss_max_hp", 0)),
		"show_gauge": bool(rs.get("show_gauge", false)),
		"gauge_width": int(rs.get("gauge_width", 0)),
		"gauge_texture": str(rs.get("gauge_texture", "IamBoss/B01_gaugebar")),
		"is_captain": bool(rs.get("is_captain", false)),
		"has_timebomb": bool(rs.get("has_timebomb", false)),
		"timebomb_ticks": int(rs.get("timebomb_ticks", 0)),
		"roulette": rs.get("roulette", {}) as Dictionary,
		"snow_hp": int(rs.get("snow_hp", 0)),
		"snow_max_hp": int(rs.get("snow_max_hp", 0)),
		"hero_level": int(rs.get("hero_level", 0)),
		"hero_active": bool(rs.get("hero_active", false)),
	}

	_has_shield_tex = false
	if _shield_sprite != null:
		var shield_tpl: String = ""
		if _cur_team_shield:
			shield_tpl = "Item/TeamShieldFlash" if _cur_shield_flash else "Item/TeamShieldOn"
		elif _cur_shield_active:
			shield_tpl = "Item/ShieldFlash" if _cur_shield_flash else "Item/ShieldOn"
		if shield_tpl.is_empty() or catalog == null:
			_shield_sprite.visible = false
			_last_shield_tpl = ""
		else:
			if _last_shield_tpl != shield_tpl:
				_last_shield_tpl = shield_tpl
				var vis: Dictionary = catalog.get_frame_visual(shield_tpl, 0, 0)
				if not vis.is_empty() and vis.get("texture", null) != null:
					_shield_sprite.texture = vis.get("texture", null) as Texture2D
					_shield_sprite.offset = vis.get("offset", Vector2.ZERO) as Vector2
				else:
					_shield_sprite.texture = null
			_has_shield_tex = (_shield_sprite.texture != null)
			_shield_sprite.visible = _has_shield_tex

	_has_curse_tex = false
	if _curse_sprite != null:
		if not _cur_devil_active or catalog == null:
			_curse_sprite.visible = false
		else:
			var c_frame: int = int(_cur_anim_tick / 4) % 4
			var cvis: Dictionary = catalog.get_frame_visual("Item/BlackDevilEffect", 0, c_frame)
			if cvis.is_empty() or cvis.get("texture", null) == null:
				cvis = catalog.get_frame_visual("Item/BlackDevilEffect", 0, 0)
			if not cvis.is_empty() and cvis.get("texture", null) != null:
				_curse_sprite.texture = cvis.get("texture", null) as Texture2D
				_curse_sprite.offset = (cvis.get("offset", Vector2.ZERO) as Vector2) + Vector2(0.0, -34.0)
				_has_curse_tex = true
				_curse_sprite.visible = true
			else:
				_curse_sprite.visible = false

	_sync_overhead_icon_sprite()
	_sync_attached_bomber_effects()
	_sync_mode_overlay_sprite()
	_sync_cosmetic_sprites()

	if _chat_label != null:
		var show_chat: bool = bool(rs.get("chat_bubble_visible", false))
		var msg: String = str(rs.get("chat_text", ""))
		_chat_label.visible = show_chat and not msg.is_empty()
		if _chat_label.visible:
			_chat_label.text = msg


func _sync_overhead_icon_sprite() -> void:
	_has_overhead_icon_tex = false
	if _overhead_icon_sprite == null:
		return
	var vis_flag: bool = bool(_cur_overhead_icon.get("visible", false)) and not _cur_is_dead
	var ipath: String = str(_cur_overhead_icon.get("icon_path", "")).strip_edges()
	if not vis_flag or ipath.is_empty() or catalog == null:
		_overhead_icon_sprite.visible = false
		return
	var vis: Dictionary = catalog.get_default_visual(ipath, "Default")
	if vis.is_empty() or vis.get("texture", null) == null:
		vis = catalog.get_sprite_frame_direct(ipath, 0)
	var tex: Texture2D = vis.get("texture", null) as Texture2D
	if tex == null:
		_overhead_icon_sprite.visible = false
		return
	_overhead_icon_sprite.texture = tex
	_overhead_icon_sprite.offset = (vis.get("offset", Vector2.ZERO) as Vector2) + Vector2(20.0 - tex.get_width() * 0.5, -56.0 - tex.get_height() * 0.5)
	_overhead_icon_sprite.visible = true
	_has_overhead_icon_tex = true


func _sync_attached_bomber_effects() -> void:
	for sp: Sprite2D in _attached_fx_sprites:
		if sp != null:
			sp.visible = false
	if _cur_is_dead or _bomber_effects_list.is_empty() or catalog == null:
		return
	while _attached_fx_sprites.size() < _bomber_effects_list.size():
		_attached_fx_sprites.append(_make_layer_sprite(5))
	for i in range(_bomber_effects_list.size()):
		var fd: Variant = _bomber_effects_list[i]
		if not (fd is Dictionary):
			continue
		var d: Dictionary = fd as Dictionary
		var tpl: String = str(d.get("template", ""))
		if tpl.is_empty():
			continue
		var st_i: int = int(d.get("state", 0))
		var fr_i: int = int(d.get("anim_index", 0))
		var vis: Dictionary = catalog.get_frame_visual(tpl, st_i, fr_i)
		if vis.is_empty() or vis.get("texture", null) == null:
			vis = catalog.get_sprite_frame_direct(tpl, fr_i)
		if vis.is_empty() or vis.get("texture", null) == null:
			vis = catalog.get_default_visual(tpl, "Default")
		var tex: Texture2D = vis.get("texture", null) as Texture2D
		if tex == null:
			continue
		var sp: Sprite2D = _attached_fx_sprites[i]
		sp.texture = tex
		sp.offset = vis.get("offset", Vector2.ZERO) as Vector2
		sp.visible = true


func _sync_mode_overlay_sprite() -> void:
	_has_mode_overlay_tex = false
	_has_boss_gauge_tex = false
	if _boss_gauge_sprite != null:
		if not _cur_is_dead and catalog != null and bool(_mode_extras.get("is_boss", false)) and bool(_mode_extras.get("show_gauge", false)):
			var gtpl: String = str(_mode_extras.get("gauge_texture", "IamBoss/B01_gaugebar"))
			var gvis: Dictionary = catalog.get_frame_visual(gtpl, 0, 0)
			if gvis.is_empty() or gvis.get("texture", null) == null:
				gvis = catalog.get_sprite_frame_direct(gtpl, 0)
			var gtex: Texture2D = gvis.get("texture", null) as Texture2D
			if gtex != null:
				var gw: int = int(_mode_extras.get("gauge_width", 86))
				var ratio: float = clampf(float(gw) / float(GOIamBossBomber.GAUGE_BAR_MAX_WIDTH), 0.0, 1.0)
				var rw: float = maxf(1.0, float(gtex.get_width()) * ratio)
				_boss_gauge_sprite.texture = gtex
				_boss_gauge_sprite.region_enabled = true
				_boss_gauge_sprite.region_rect = Rect2(0.0, 0.0, rw, float(gtex.get_height()))
				_boss_gauge_sprite.offset = (gvis.get("offset", Vector2.ZERO) as Vector2) + Vector2(20.0 - float(gtex.get_width()) * 0.5, -58.0)
				_boss_gauge_sprite.visible = true
				_has_boss_gauge_tex = true
			else:
				_boss_gauge_sprite.visible = false
		else:
			_boss_gauge_sprite.visible = false

	if _mode_overlay_sprite == null:
		return
	if _cur_is_dead or catalog == null:
		_mode_overlay_sprite.visible = false
		return
	var cand_tpl: String = ""
	var extra_off := Vector2.ZERO
	var tb_roulette: Dictionary = _mode_extras.get("roulette", {}) as Dictionary
	if bool(tb_roulette.get("visible", false)):
		cand_tpl = str(tb_roulette.get("template", "Game/TimebombRoulette"))
		extra_off = Vector2(20.0, -68.0 if _cur_is_mounted else -52.0)
	elif bool(_mode_extras.get("has_timebomb", false)):
		cand_tpl = "Game/TimebombIndicator"
		extra_off = Vector2(20.0, -56.0)
	elif bool(_mode_extras.get("is_captain", false)):
		cand_tpl = "Game/CaptainFlag"
		extra_off = Vector2(20.0, -54.0)
	elif not str(_mode_extras.get("zombie_effect_template", "")).is_empty():
		cand_tpl = str(_mode_extras.get("zombie_effect_template", ""))
		extra_off = Vector2(20.0, -18.0)
	if cand_tpl.is_empty():
		_mode_overlay_sprite.visible = false
		return
	var vis: Dictionary = catalog.get_frame_visual(cand_tpl, 0, int(_cur_anim_tick / 4) % 4)
	if vis.is_empty() or vis.get("texture", null) == null:
		vis = catalog.get_sprite_frame_direct(cand_tpl, 0)
	var tex: Texture2D = vis.get("texture", null) as Texture2D
	if tex == null:
		_mode_overlay_sprite.visible = false
		return
	_mode_overlay_sprite.texture = tex
	_mode_overlay_sprite.offset = (vis.get("offset", Vector2.ZERO) as Vector2) + extra_off - Vector2(tex.get_width() * 0.5, tex.get_height() * 0.5)
	_mode_overlay_sprite.visible = true
	_has_mode_overlay_tex = true


func _hide_aux_layers() -> void:
	for sp in [_shield_sprite, _curse_sprite, _back_deco_sprite, _cloth_sprite, _face_sprite, _head_sprite, _overhead_icon_sprite, _mode_overlay_sprite, _boss_gauge_sprite]:
		if sp != null:
			sp.visible = false
	for fx_sp: Sprite2D in _attached_fx_sprites:
		if fx_sp != null:
			fx_sp.visible = false
	if _chat_label != null:
		_chat_label.visible = false
	if _back_cosmetic_drawer != null:
		_back_cosmetic_drawer.visible = false
	if _front_cosmetic_drawer != null:
		_front_cosmetic_drawer.visible = false


func _sync_cosmetic_sprites() -> void:
	var show_cos: bool = not _cur_is_dead and not _cur_loadout.is_empty()
	_has_back_tex = _apply_cosmetic_sprite(_back_deco_sprite, _cur_loadout.get("accessory", {}) as Dictionary, true, show_cos)
	if not _has_back_tex:
		_has_back_tex = _apply_cosmetic_sprite(_back_deco_sprite, _cur_loadout.get("effect", {}) as Dictionary, false, show_cos)
	_has_cloth_tex = _apply_cosmetic_sprite(_cloth_sprite, _cur_loadout.get("cloth", {}) as Dictionary, false, show_cos)
	_has_face_tex = _apply_cosmetic_sprite(_face_sprite, _cur_loadout.get("face", {}) as Dictionary, false, show_cos)
	_has_head_tex = _apply_cosmetic_sprite(_head_sprite, _cur_loadout.get("head", {}) as Dictionary, false, show_cos)
	var has_mode_overlay_draw: bool = (
		(bool(_mode_extras.get("is_zombie", false)) and not _has_mode_overlay_tex)
		or (bool(_mode_extras.get("is_boss", false)) and not _has_boss_gauge_tex)
		or (bool(_mode_extras.get("is_captain", false)) and not _has_mode_overlay_tex)
		or (bool(_mode_extras.get("has_timebomb", false)) and not _has_mode_overlay_tex)
		or int(_mode_extras.get("snow_max_hp", 0)) > 0
		or bool(_mode_extras.get("hero_active", false))
	)
	var need_fx_draw: bool = show_cos or (not _cur_is_dead and (
		((_cur_shield_active or _cur_team_shield) and not _has_shield_tex)
		or (_cur_devil_active and not _has_curse_tex)
		or (bool(_cur_overhead_icon.get("visible", false)) and not _has_overhead_icon_tex)
		or has_mode_overlay_draw
	))
	if _back_cosmetic_drawer != null:
		_back_cosmetic_drawer.visible = show_cos
		if show_cos:
			_back_cosmetic_drawer.queue_redraw()
	if _front_cosmetic_drawer != null:
		_front_cosmetic_drawer.visible = need_fx_draw
		if need_fx_draw:
			_front_cosmetic_drawer.queue_redraw()


func _apply_cosmetic_sprite(sp: Sprite2D, spec: Dictionary, directional: bool, enabled: bool) -> bool:
	if sp == null:
		return false
	if not enabled or spec.is_empty() or catalog == null:
		sp.visible = false
		return false
	var tpl: String = str(spec.get("resolved_template", spec.get("template", "")))
	if tpl.is_empty():
		sp.visible = false
		return false
	var dir_names: Array[String] = ["Left", "Up", "Right", "Down"]
	var face_name: String = dir_names[clampi(_cur_facing_dir, 0, 3)]
	var cands: Array[String] = CosmeticRegistry.expand_sprite_candidates(tpl, face_name)
	for cand: String in cands:
		var entry: Dictionary = catalog.get_by_name(cand)
		var states: Array = entry.get("states", []) as Array
		if not states.is_empty():
			var st_idx: int = clampi(_cur_facing_dir, 0, states.size() - 1) if directional and states.size() >= 4 else 0
			var st_d: Dictionary = states[st_idx] as Dictionary
			var frames: Array = st_d.get("frames", []) as Array
			var f_idx: int = int(_cur_anim_tick / 4) % maxi(frames.size(), 1)
			var vis: Dictionary = catalog.get_frame_visual(cand, st_idx, f_idx)
			var tex: Texture2D = vis.get("texture", null) as Texture2D
			if tex != null:
				sp.texture = tex
				sp.offset = vis.get("offset", Vector2.ZERO) as Vector2
				sp.visible = true
				return true
		var fc: int = catalog.get_sprite_frame_count(cand)
		if fc > 0:
			var df_idx: int = int(_cur_anim_tick / 4) % fc
			var dvis: Dictionary = catalog.get_sprite_frame_direct(cand, df_idx)
			var dtex: Texture2D = dvis.get("texture", null) as Texture2D
			if dtex != null:
				sp.texture = dtex
				sp.offset = dvis.get("offset", Vector2.ZERO) as Vector2
				sp.visible = true
				return true
	sp.visible = false
	return false


func _draw_back_cosmetics() -> void:
	if _cur_is_dead or _cur_loadout.is_empty():
		return
	var base_y: float = -18.0 if not _cur_is_mounted else -30.0
	var bob: float = sin(float(_cur_anim_tick) * 0.25) * 1.6

	# GradeDeco Frame emblem beneath bomber feet (SLOT_FRAME)
	var frame_d: Dictionary = _cur_loadout.get("frame", {}) as Dictionary
	if not frame_d.is_empty():
		var fc1: Color = frame_d.get("primary_color", Color(1.0, 0.82, 0.18)) as Color
		var fc2: Color = frame_d.get("secondary_color", Color(0.72, 0.44, 0.04)) as Color
		_back_cosmetic_drawer.draw_rect(Rect2(Vector2(3.0, -34.0), Vector2(34.0, 34.0)), Color(fc1.r, fc1.g, fc1.b, 0.42), false, 1.5)
		for corner in [Vector2(3.0, -34.0), Vector2(37.0, -34.0), Vector2(3.0, 0.0), Vector2(37.0, 0.0)]:
			_back_cosmetic_drawer.draw_circle(corner, 2.2, fc2)

	# Shared CharDeco Aura (SLOT_EFFECT)
	var eff: Dictionary = _cur_loadout.get("effect", {}) as Dictionary
	if not eff.is_empty() and not _has_back_tex:
		var style: String = str(eff.get("visual_style", "aura_star"))
		var c1: Color = eff.get("primary_color", Color(1.0, 0.88, 0.24)) as Color
		var c2: Color = eff.get("secondary_color", Color(0.46, 0.90, 1.0)) as Color
		var phase: float = float(_cur_anim_tick) * 0.14
		var r: float = 17.0 + sin(phase) * 2.0
		_back_cosmetic_drawer.draw_arc(Vector2(20.0, -4.0), r, 0.0, TAU, 24, Color(c1.r, c1.g, c1.b, 0.72), 2.2)
		if style == "aura_rainbow":
			_back_cosmetic_drawer.draw_arc(Vector2(20.0, -4.0), r - 3.5, 0.0, TAU, 20, Color(c2.r, c2.g, c2.b, 0.65), 1.8)
		for si in range(4):
			var ang: float = phase + float(si) * (TAU * 0.25)
			var sx: float = 20.0 + cos(ang) * r
			var sy: float = -6.0 + sin(ang) * (r * 0.55)
			_back_cosmetic_drawer.draw_circle(Vector2(sx, sy), 2.3, Color(c2.r, c2.g, c2.b, 0.92))

	# Shared CharDeco Wings / Tail (SLOT_ACCESSORY)
	var acc: Dictionary = _cur_loadout.get("accessory", {}) as Dictionary
	if not acc.is_empty() and not _has_back_tex:
		var c1: Color = acc.get("primary_color", Color(0.98, 0.99, 1.0)) as Color
		var c2: Color = acc.get("secondary_color", Color(0.68, 0.90, 1.0)) as Color
		var flap: float = sin(float(_cur_anim_tick) * 0.35) * 3.0
		var wy: float = base_y + bob
		var left_wing := PackedVector2Array([
			Vector2(14.0, wy),
			Vector2(2.0, wy - 9.0 + flap),
			Vector2(4.0, wy + 2.0 + flap * 0.5),
			Vector2(13.0, wy + 5.0),
		])
		var right_wing := PackedVector2Array([
			Vector2(26.0, wy),
			Vector2(38.0, wy - 9.0 + flap),
			Vector2(36.0, wy + 2.0 + flap * 0.5),
			Vector2(27.0, wy + 5.0),
		])
		_back_cosmetic_drawer.draw_colored_polygon(left_wing, Color(c1.r, c1.g, c1.b, 0.92))
		_back_cosmetic_drawer.draw_colored_polygon(right_wing, Color(c1.r, c1.g, c1.b, 0.92))
		_back_cosmetic_drawer.draw_polyline(left_wing, c2, 1.3)
		_back_cosmetic_drawer.draw_polyline(right_wing, c2, 1.3)


func _draw_front_cosmetics() -> void:
	if _cur_is_dead:
		return
	var shift_y: float = -12.0 if _cur_is_mounted else 0.0
	var dir_x: float = -2.0 if _cur_facing_dir == 0 else (2.0 if _cur_facing_dir == 2 else 0.0)

	# 0. Shield / TeamShield dome fallback & BlackDevilEffect horned crown fallback when PNG absent
	if (_cur_shield_active or _cur_team_shield) and not _has_shield_tex:
		if not (_cur_shield_flash and ((_cur_anim_tick >> 1) & 1) == 0):
			var sc: Color = Color(1.0, 0.82, 0.26) if _cur_team_shield else Color(0.24, 0.94, 0.76)
			var s_center := Vector2(20.0, -18.0 + shift_y)
			_front_cosmetic_drawer.draw_circle(s_center, 22.0, Color(sc.r, sc.g, sc.b, 0.22))
			_front_cosmetic_drawer.draw_arc(s_center, 22.5, 0.0, TAU, 24, Color(sc.r, sc.g, sc.b, 0.92), 2.2)
			_front_cosmetic_drawer.draw_arc(s_center + Vector2(-4.0, -5.0), 8.0, PI * 0.9, PI * 1.45, 10, Color(1.0, 1.0, 1.0, 0.72), 1.8)

	if _cur_devil_active and not _has_curse_tex:
		var bob_d: float = sin(float(_cur_anim_tick) * 0.35) * 2.5
		var dy: float = -45.0 + shift_y + bob_d
		_front_cosmetic_drawer.draw_circle(Vector2(20.0, dy), 5.5, Color(0.46, 0.14, 0.78, 0.92))
		_front_cosmetic_drawer.draw_colored_polygon(PackedVector2Array([Vector2(15.0, dy - 2.0), Vector2(12.0, dy - 9.0), Vector2(18.0, dy - 4.0)]), Color(0.84, 0.24, 0.98))
		_front_cosmetic_drawer.draw_colored_polygon(PackedVector2Array([Vector2(25.0, dy - 2.0), Vector2(28.0, dy - 9.0), Vector2(22.0, dy - 4.0)]), Color(0.84, 0.24, 0.98))
		_front_cosmetic_drawer.draw_circle(Vector2(18.0, dy), 1.2, Color(1.0, 0.92, 0.28))
		_front_cosmetic_drawer.draw_circle(Vector2(22.0, dy), 1.2, Color(1.0, 0.92, 0.28))

	if bool(_cur_overhead_icon.get("visible", false)) and not _has_overhead_icon_tex:
		_front_cosmetic_drawer.draw_circle(Vector2(20.0, -52.0 + shift_y), 4.0, Color(1.0, 0.88, 0.22, 0.95))

	# Mode-specific overlays when subclass active (fallback when sprite not unpacked)
	if bool(_mode_extras.get("is_zombie", false)) and not _has_mode_overlay_tex:
		_front_cosmetic_drawer.draw_arc(Vector2(20.0, -18.0 + shift_y), 19.0, 0.0, TAU, 20, Color(0.45, 0.92, 0.24, 0.82), 2.0)
	if bool(_mode_extras.get("is_boss", false)) and not _has_boss_gauge_tex:
		var b_max: int = maxi(1, int(_mode_extras.get("boss_max_hp", 10)))
		var b_hp: int = clampi(int(_mode_extras.get("boss_hp", b_max)), 0, b_max)
		var bar_r := Rect2(Vector2(-2.0, -58.0 + shift_y), Vector2(44.0, 6.0))
		_front_cosmetic_drawer.draw_rect(bar_r, Color(0.08, 0.08, 0.12, 0.85), true)
		_front_cosmetic_drawer.draw_rect(Rect2(bar_r.position + Vector2(1.0, 1.0), Vector2(42.0 * float(b_hp) / float(b_max), 4.0)), Color(0.96, 0.24, 0.20, 0.95), true)
	if bool(_mode_extras.get("is_captain", false)) and not _has_mode_overlay_tex:
		var cy: float = -48.0 + shift_y
		var cpts := PackedVector2Array([
			Vector2(13.0, cy + 4.0), Vector2(12.0, cy - 3.0), Vector2(17.0, cy),
			Vector2(20.0, cy - 5.0), Vector2(23.0, cy), Vector2(28.0, cy - 3.0), Vector2(27.0, cy + 4.0),
		])
		_front_cosmetic_drawer.draw_colored_polygon(cpts, Color(1.0, 0.84, 0.18, 0.96))
	if bool(_mode_extras.get("has_timebomb", false)) and not _has_mode_overlay_tex:
		var ty: float = -50.0 + shift_y + sin(float(_cur_anim_tick) * 0.45) * 2.0
		_front_cosmetic_drawer.draw_circle(Vector2(20.0, ty), 6.0, Color(0.95, 0.22, 0.18, 0.95))
		_front_cosmetic_drawer.draw_arc(Vector2(20.0, ty), 7.5, 0.0, TAU, 14, Color(1.0, 0.88, 0.25, 0.95), 1.5)
	var s_max: int = int(_mode_extras.get("snow_max_hp", 0))
	if s_max > 0:
		var s_hp: int = clampi(int(_mode_extras.get("snow_hp", s_max)), 0, s_max)
		_front_cosmetic_drawer.draw_rect(Rect2(Vector2(4.0, -50.0 + shift_y), Vector2(32.0, 5.0)), Color(0.08, 0.16, 0.26, 0.85), true)
		_front_cosmetic_drawer.draw_rect(Rect2(Vector2(5.0, -49.0 + shift_y), Vector2(30.0 * float(s_hp) / float(s_max), 3.0)), Color(0.32, 0.86, 1.0, 0.95), true)
	if bool(_mode_extras.get("hero_active", false)):
		_front_cosmetic_drawer.draw_arc(Vector2(20.0, -16.0 + shift_y), 20.0, 0.0, TAU, 22, Color(1.0, 0.82, 0.24, 0.78), 1.8)

	if _cur_loadout.is_empty():
		return

	# 1. AvatarDeco Cloth / Outfit (SLOT_CLOTH)
	var cloth: Dictionary = _cur_loadout.get("cloth", {}) as Dictionary
	if not cloth.is_empty() and not _has_cloth_tex and not _cur_is_trapped:
		var c1: Color = cloth.get("primary_color", Color(0.84, 0.16, 0.22)) as Color
		var c2: Color = cloth.get("secondary_color", Color(1.0, 0.86, 0.26)) as Color
		var torso := Rect2(Vector2(12.0 + dir_x * 0.4, -17.0 + shift_y), Vector2(16.0, 11.0))
		_front_cosmetic_drawer.draw_rect(torso, Color(c1.r, c1.g, c1.b, 0.92), true)
		_front_cosmetic_drawer.draw_rect(torso, c2, false, 1.4)
		_front_cosmetic_drawer.draw_line(Vector2(20.0 + dir_x * 0.4, -17.0 + shift_y), Vector2(20.0 + dir_x * 0.4, -6.0 + shift_y), c2, 1.6)

	# 2. AvatarDeco Face / Glasses (SLOT_FACE)
	var face: Dictionary = _cur_loadout.get("face", {}) as Dictionary
	if not face.is_empty() and not _has_face_tex and _cur_facing_dir != 1:
		var fc1: Color = face.get("primary_color", Color(0.12, 0.14, 0.20)) as Color
		var fc2: Color = face.get("secondary_color", Color(1.0, 0.88, 0.22)) as Color
		var gy: float = -27.0 + shift_y
		var gx: float = 20.0 + dir_x
		_front_cosmetic_drawer.draw_rect(Rect2(Vector2(gx - 7.5, gy), Vector2(6.5, 4.2)), fc1, true)
		_front_cosmetic_drawer.draw_rect(Rect2(Vector2(gx + 1.0, gy), Vector2(6.5, 4.2)), fc1, true)
		_front_cosmetic_drawer.draw_line(Vector2(gx - 1.0, gy + 1.8), Vector2(gx + 1.0, gy + 1.8), fc2, 1.4)
		_front_cosmetic_drawer.draw_rect(Rect2(Vector2(gx - 7.5, gy), Vector2(6.5, 4.2)), fc2, false, 1.0)
		_front_cosmetic_drawer.draw_rect(Rect2(Vector2(gx + 1.0, gy), Vector2(6.5, 4.2)), fc2, false, 1.0)

	# 3. AvatarDeco Hat / Cap / Crown (SLOT_HEAD)
	var head: Dictionary = _cur_loadout.get("head", {}) as Dictionary
	if not head.is_empty() and not _has_head_tex:
		var hstyle: String = str(head.get("visual_style", "hat_pirate"))
		var hc1: Color = head.get("primary_color", Color(0.16, 0.14, 0.22)) as Color
		var hc2: Color = head.get("secondary_color", Color(1.0, 0.82, 0.18)) as Color
		var hy: float = -35.0 + shift_y
		var hx: float = 20.0 + dir_x * 0.6
		if hstyle == "hat_crown":
			var pts := PackedVector2Array([
				Vector2(hx - 8.0, hy + 2.0),
				Vector2(hx - 9.0, hy - 6.0),
				Vector2(hx - 3.0, hy - 2.0),
				Vector2(hx, hy - 8.0),
				Vector2(hx + 3.0, hy - 2.0),
				Vector2(hx + 9.0, hy - 6.0),
				Vector2(hx + 8.0, hy + 2.0),
			])
			_front_cosmetic_drawer.draw_colored_polygon(pts, hc1)
			_front_cosmetic_drawer.draw_circle(Vector2(hx, hy - 2.0), 2.0, hc2)
		elif hstyle == "hat_knight":
			_front_cosmetic_drawer.draw_circle(Vector2(hx, hy - 1.0), 9.0, hc1)
			_front_cosmetic_drawer.draw_rect(Rect2(Vector2(hx - 2.0, hy - 11.0), Vector2(4.0, 6.0)), hc2, true)
		elif hstyle == "hat_speed":
			_front_cosmetic_drawer.draw_rect(Rect2(Vector2(hx - 10.0, hy - 4.0), Vector2(20.0, 6.0)), hc1, true)
			_front_cosmetic_drawer.draw_line(Vector2(hx - 9.0, hy - 1.0), Vector2(hx + 9.0, hy - 1.0), hc2, 2.0)
		else:
			# Pirate Captain Hat
			var brim := PackedVector2Array([
				Vector2(hx - 13.0, hy + 2.0),
				Vector2(hx - 9.0, hy - 7.0),
				Vector2(hx, hy - 10.0),
				Vector2(hx + 9.0, hy - 7.0),
				Vector2(hx + 13.0, hy + 2.0),
			])
			_front_cosmetic_drawer.draw_colored_polygon(brim, hc1)
			_front_cosmetic_drawer.draw_polyline(brim, hc2, 1.5)
			_front_cosmetic_drawer.draw_circle(Vector2(hx, hy - 3.0), 2.3, hc2)

	# 4. LadderDeco Rank Flag badge above head
	var flag: Dictionary = _cur_loadout.get("flag", {}) as Dictionary
	if not flag.is_empty():
		var fc1: Color = flag.get("primary_color", Color(1.0, 0.78, 0.16)) as Color
		var fc2: Color = flag.get("secondary_color", Color(0.84, 0.18, 0.22)) as Color
		var fx: float = 31.0
		var fy: float = -44.0 + shift_y
		_front_cosmetic_drawer.draw_line(Vector2(fx, fy), Vector2(fx, fy + 12.0), Color(0.95, 0.92, 0.80), 1.5)
		var tri := PackedVector2Array([Vector2(fx, fy), Vector2(fx + 9.0, fy + 3.5), Vector2(fx, fy + 7.0)])
		_front_cosmetic_drawer.draw_colored_polygon(tri, fc2)
		_front_cosmetic_drawer.draw_circle(Vector2(fx + 3.0, fy + 3.5), 1.4, fc1)
