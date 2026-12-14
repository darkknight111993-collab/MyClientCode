# @orig_class: CGOBomber, CGOGameBomber (Draw pipeline 0x005A700B / 0x005AFA39)
class_name GOBomberView
extends GameObjectView

var sim_bomber: GOBomberBase = null
var is_ally_of_local_viewer: bool = true

# C CGOBomber::Draw (0x005A700B) layer sprites — 100% real assets, zero procedural draw_* fallbacks.
var _shadow_sprite: Sprite2D = null
var _back_deco_sprite: Sprite2D = null
var _back_deco_adj_sprite: Sprite2D = null

# 13-slot CGOAvatar composite (slot 0 static uses self.texture; slots 1..12 static + 0..12 adjust use child Sprite2Ds).
var _avatar_static_sprites: Array[Sprite2D] = []
var _avatar_adjust_sprites: Array[Sprite2D] = []

# Named aliases pointing into the 13-slot CGOAvatar sprite array for compatibility.
var _cloth_sprite: Sprite2D = null
var _face_sprite: Sprite2D = null
var _head_sprite: Sprite2D = null

var _bubble_sprite: Sprite2D = null
var _shield_sprite: Sprite2D = null
var _curse_sprite: Sprite2D = null
var _front_deco_sprite: Sprite2D = null
var _front_deco_adj_sprite: Sprite2D = null
var _attached_fx_sprites: Array[Sprite2D] = []
var _overhead_icon_sprite: Sprite2D = null
var _mode_overlay_sprite: Sprite2D = null
var _boss_gauge_sprite: Sprite2D = null
var _overhead_indicator_sprite: Sprite2D = null
var _chat_balloon_sprite: Sprite2D = null
var _chat_label: Label = null

var _layers_initialized: bool = false
var _last_shield_tpl: String = ""
var _last_shadow_loaded: bool = false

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
var _cur_overhead_indicator: Dictionary = {}
var _bomber_effects_list: Array = []
var _mode_extras: Dictionary = {}


func _ready() -> void:
	super._ready()
	_ensure_layer_nodes()


func _ensure_layer_nodes() -> void:
	if _layers_initialized:
		return
	_layers_initialized = true
	centered = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	# 1. Ground shadow (ExtensionShadow/Shadow)
	_shadow_sprite = _make_layer_sprite(-4)

	# 2. Back-side CharDeco + CharDecoAdj (when byte_E2E8E8[deco, dir] is true)
	_back_deco_sprite = _make_layer_sprite(-2)
	_back_deco_adj_sprite = _make_layer_sprite(-2)

	# 3. 13-slot CGOAvatar composite (slots 0..12 Static + Adjust)
	_avatar_static_sprites.clear()
	_avatar_adjust_sprites.clear()
	for slot_i in range(GOAvatar.AVATAR_SLOT_COUNT):
		var sp_static: Sprite2D = null if slot_i == 0 else _make_layer_sprite(slot_i)
		var sp_adjust: Sprite2D = _make_layer_sprite(slot_i)
		_avatar_static_sprites.append(sp_static)
		_avatar_adjust_sprites.append(sp_adjust)

	_cloth_sprite = _avatar_static_sprites[GOAvatar.SLOT_CLOTH_ACC]
	_face_sprite = _avatar_static_sprites[GOAvatar.SLOT_EYE_ACC]
	_head_sprite = _avatar_static_sprites[GOAvatar.SLOT_FACE_ACC]

	# 4. Water bubble (m_goBubble = Bomb/Bubble, 0x005A0F21)
	_bubble_sprite = _make_layer_sprite(14)

	# 5. Shields (Item/ShieldOn, ShieldFlash, TeamShieldOn, TeamShieldFlash)
	_shield_sprite = _make_layer_sprite(15)

	# 6. BlackDevilEffect & attached GOBomberEffects
	_curse_sprite = _make_layer_sprite(16)

	# 7. Front-side CharDeco + CharDecoAdj (when !byte_E2E8E8[deco, dir])
	_front_deco_sprite = _make_layer_sprite(17)
	_front_deco_adj_sprite = _make_layer_sprite(17)

	# 8. Overhead icons, mode overlays, boss gauge, CGOGameBomber indicator, chat balloon
	_overhead_icon_sprite = _make_layer_sprite(18)
	_mode_overlay_sprite = _make_layer_sprite(18)
	_boss_gauge_sprite = _make_layer_sprite(19)
	_overhead_indicator_sprite = _make_layer_sprite(19)
	_chat_balloon_sprite = _make_layer_sprite(20)

	_chat_label = Label.new()
	_chat_label.visible = false
	_chat_label.z_index = 21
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
	_ensure_layer_nodes()
	sim_bomber = bomber
	_last_shield_tpl = ""
	_last_shadow_loaded = false
	bind(bomber, db)


# @orig_method: 0x005A700B CGOBomber::Draw
# @orig_method: 0x005AFA39 CGOGameBomber::Draw
func sync_from_sim(elapsed_ms: int) -> void:
	_ensure_layer_nodes()
	if sim_obj == null:
		visible = false
		_hide_aux_layers()
		return

	var ipos: Vector2i = sim_obj.get_interpolated_pos(elapsed_ms)
	position = Vector2(ipos.x, ipos.y)
	z_index = ipos.y + sim_obj.draw_z_bias

	if not (sim_obj is GOBomber):
		super.sync_from_sim(elapsed_ms)
		return

	var bomber: GOBomber = sim_obj as GOBomber
	var rs: Dictionary = bomber.get_render_state(elapsed_ms)
	visible = bool(rs.get("visible", sim_obj.is_valid))
	if not visible:
		_hide_aux_layers()
		return

	# Ghost / Camouflage visibility rule (0x005A700B): hide for enemies, 50% alpha for allies.
	var alpha_val: float = 1.0
	if rs.has("fade_alpha"):
		alpha_val = clampf(float(rs.get("fade_alpha", 255)) / 255.0, 0.0, 1.0)
	if bool(rs.get("ghost_flag", false)):
		if not is_ally_of_local_viewer:
			visible = false
			_hide_aux_layers()
			return
		alpha_val *= 0.5
	if bool(rs.get("invuln_blink", false)):
		alpha_val *= 0.5
	modulate.a = alpha_val

	var jump_z: int = int(rs.get("jump_z_offset", 0))
	if jump_z > 0:
		position.y -= float(jump_z)
		z_index += 25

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
	_cur_overhead_indicator = rs.get("overhead_indicator", {}) as Dictionary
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
	}

	# Layer 1: Ground shadow (stays anchored at floor while jumping)
	_sync_shadow_sprite(rs, jump_z)

	# Layer 2 & 7: CharDeco / CharDecoAdj (behind or in front per byte_E2E8E8)
	_sync_char_deco_sprites(rs)

	# Layer 3: 13-slot CGOAvatar composite (slots 0..12, each Static + Adjust)
	_sync_avatar_13_slots(bomber, rs)

	# Layer 4: Water bubble (Bomb/Bubble)
	_sync_bubble_sprite(rs)

	# Layer 5: Shield / TeamShield
	_sync_shield_sprite()

	# Layer 6: BlackDevilEffect & attached GOBomberEffects
	_sync_curse_sprite()
	_sync_attached_bomber_effects()

	# Layer 8: Overhead icon, mode overlays, boss gauge, CGOGameBomber indicator, chat balloon
	_sync_overhead_icon_sprite()
	_sync_mode_overlay_sprite()
	_sync_overhead_indicator_sprite()
	_sync_chat_balloon(rs)


func _sync_shadow_sprite(rs: Dictionary, jump_z: int) -> void:
	if _shadow_sprite == null:
		return
	var show_shadow: bool = bool(rs.get("shadow_visible", not _cur_is_dead))
	if not show_shadow or catalog == null:
		_shadow_sprite.visible = false
		return
	if not _last_shadow_loaded:
		_last_shadow_loaded = true
		var svis: Dictionary = catalog.get_default_visual("ExtensionShadow/Shadow", "Default")
		if svis.is_empty() or svis.get("texture", null) == null:
			svis = catalog.get_sprite_frame_direct("ExtensionShadow/Shadow", 0)
		if svis.is_empty() or svis.get("texture", null) == null:
			svis = catalog.get_sprite_frame_direct("ExtensionShadow/Shadow_00", 0)
		if not svis.is_empty() and svis.get("texture", null) != null:
			_shadow_sprite.texture = svis.get("texture", null) as Texture2D
			_shadow_sprite.offset = svis.get("offset", Vector2.ZERO) as Vector2
		else:
			_shadow_sprite.texture = null
	_shadow_sprite.position = Vector2(0.0, float(jump_z))
	_shadow_sprite.modulate.a = float(rs.get("shadow_alpha", 1.0))
	_shadow_sprite.visible = (_shadow_sprite.texture != null)


func _sync_avatar_13_slots(bomber: GOBomber, rs: Dictionary) -> void:
	if catalog == null:
		texture = null
		for i in range(GOAvatar.AVATAR_SLOT_COUNT):
			if _avatar_static_sprites[i] != null:
				_avatar_static_sprites[i].visible = false
			if _avatar_adjust_sprites[i] != null:
				_avatar_adjust_sprites[i].visible = false
		return

	var slots: Array = rs.get("avatar_slots", bomber.avatar_layer_paths) as Array
	var custom_st: String = str(rs.get("custom_state_name", ""))
	var dir_names: Array[String] = ["Left", "Up", "Right", "Down"]
	var face_name: String = dir_names[clampi(_cur_facing_dir, 0, 3)]
	var fallback_tpl: String = bomber.template_name if bomber.has_template() else CharacterCatalog.get_template_name(bomber.char_id)

	for slot_i in range(GOAvatar.AVATAR_SLOT_COUNT):
		var slot_tpl: String = str(slots[slot_i]) if slot_i < slots.size() else ""
		if slot_i == GOAvatar.SLOT_BASE_A and slot_tpl.is_empty():
			slot_tpl = fallback_tpl

		var sp_static: Sprite2D = _avatar_static_sprites[slot_i]
		var sp_adjust: Sprite2D = _avatar_adjust_sprites[slot_i]

		if slot_tpl.is_empty():
			if slot_i == 0:
				texture = null
			elif sp_static != null:
				sp_static.visible = false
			if sp_adjust != null:
				sp_adjust.visible = false
			continue

		var vis_pair: Dictionary = {}
		if slot_tpl.begins_with("Character/"):
			vis_pair = catalog.get_character_layer_visuals(slot_tpl, bomber.state, bomber.anim_index, custom_st, _cur_anim_tick)
			if vis_pair.is_empty() and slot_i == GOAvatar.SLOT_BASE_A and bomber.state != 0:
				vis_pair = catalog.get_character_layer_visuals(slot_tpl, 0, bomber.anim_index, "", _cur_anim_tick)
		else:
			vis_pair = catalog.get_avatar_deco_layer_visuals(slot_tpl, face_name, _cur_anim_tick, bomber.state, bomber.anim_index)

		var vis_s: Dictionary = vis_pair.get("static", {}) as Dictionary
		var vis_a: Dictionary = vis_pair.get("adjust", {}) as Dictionary
		var tex_s: Texture2D = vis_s.get("texture", null) as Texture2D
		var tex_a: Texture2D = vis_a.get("texture", null) as Texture2D

		if slot_i == 0:
			texture = tex_s
			offset = vis_s.get("offset", Vector2.ZERO) as Vector2 if tex_s != null else Vector2.ZERO
		elif sp_static != null:
			sp_static.texture = tex_s
			sp_static.offset = vis_s.get("offset", Vector2.ZERO) as Vector2 if tex_s != null else Vector2.ZERO
			sp_static.visible = (tex_s != null)

		if sp_adjust != null:
			sp_adjust.texture = tex_a
			sp_adjust.offset = vis_a.get("offset", Vector2.ZERO) as Vector2 if tex_a != null else Vector2.ZERO
			sp_adjust.visible = (tex_a != null)


func _sync_char_deco_sprites(rs: Dictionary) -> void:
	for sp in [_back_deco_sprite, _back_deco_adj_sprite, _front_deco_sprite, _front_deco_adj_sprite]:
		if sp != null:
			sp.visible = false
	if _cur_is_dead or _cur_loadout.is_empty() or catalog == null:
		return
	var deco_tpl: String = ""
	for slot_key: String in ["accessory", "effect"]:
		var spec_v: Variant = _cur_loadout.get(slot_key, null)
		if spec_v is Dictionary:
			var cand: String = str((spec_v as Dictionary).get("resolved_template", (spec_v as Dictionary).get("template", "")))
			if not cand.is_empty():
				deco_tpl = cand
				break
	if deco_tpl.is_empty():
		return
	var dir_names: Array[String] = ["Left", "Up", "Right", "Down"]
	var face_name: String = dir_names[clampi(_cur_facing_dir, 0, 3)]
	var vis_pair: Dictionary = catalog.get_char_deco_layer_visuals(deco_tpl, face_name, _cur_anim_tick)
	if vis_pair.is_empty():
		vis_pair = catalog.get_avatar_deco_layer_visuals(deco_tpl, face_name, _cur_anim_tick)
	if vis_pair.is_empty():
		return
	var behind: bool = bool(rs.get("char_deco_behind", true))
	var dir_off_v: Variant = rs.get("char_deco_dir_offset", Vector2i.ZERO)
	var dir_off := Vector2(float((dir_off_v as Vector2i).x), float((dir_off_v as Vector2i).y)) if dir_off_v is Vector2i else Vector2.ZERO
	var target_s: Sprite2D = _back_deco_sprite if behind else _front_deco_sprite
	var target_a: Sprite2D = _back_deco_adj_sprite if behind else _front_deco_adj_sprite

	var vis_s: Dictionary = vis_pair.get("static", {}) as Dictionary
	var tex_s: Texture2D = vis_s.get("texture", null) as Texture2D
	if target_s != null and tex_s != null:
		target_s.texture = tex_s
		target_s.offset = (vis_s.get("offset", Vector2.ZERO) as Vector2) + dir_off
		target_s.visible = true

	var vis_a: Dictionary = vis_pair.get("adjust", {}) as Dictionary
	var tex_a: Texture2D = vis_a.get("texture", null) as Texture2D
	if target_a != null and tex_a != null:
		target_a.texture = tex_a
		target_a.offset = (vis_a.get("offset", Vector2.ZERO) as Vector2) + dir_off
		target_a.visible = true


func _sync_bubble_sprite(rs: Dictionary) -> void:
	if _bubble_sprite == null:
		return
	var show_bubble: bool = bool(rs.get("bubble_visible", _cur_is_trapped and not _cur_is_dead))
	if not show_bubble or catalog == null:
		_bubble_sprite.visible = false
		return
	var btpl: String = str(rs.get("bubble_template", "Bomb/Bubble"))
	var bst: int = int(rs.get("bubble_state", 0))
	var bidx: int = int(rs.get("bubble_anim_index", 0))
	var vis: Dictionary = catalog.get_frame_visual(btpl, bst, bidx)
	if vis.is_empty() or vis.get("texture", null) == null:
		vis = catalog.get_frame_visual("Bubble/Bubble", bst, bidx)
	if vis.is_empty() or vis.get("texture", null) == null:
		var fc: int = catalog.get_sprite_frame_count("Bomb/Bubble00")
		if fc > 0:
			vis = catalog.get_sprite_frame_direct("Bomb/Bubble00", posmod(int(_cur_anim_tick / 5), fc))
	var tex: Texture2D = vis.get("texture", null) as Texture2D
	if tex == null:
		_bubble_sprite.visible = false
		return
	_bubble_sprite.texture = tex
	_bubble_sprite.offset = vis.get("offset", Vector2.ZERO) as Vector2
	_bubble_sprite.visible = true


func _sync_shield_sprite() -> void:
	if _shield_sprite == null:
		return
	var shield_tpl: String = ""
	if _cur_team_shield:
		shield_tpl = "Item/TeamShieldFlash" if _cur_shield_flash else "Item/TeamShieldOn"
	elif _cur_shield_active:
		shield_tpl = "Item/ShieldFlash" if _cur_shield_flash else "Item/ShieldOn"
	if shield_tpl.is_empty() or catalog == null:
		_shield_sprite.visible = false
		_last_shield_tpl = ""
		return
	var fc: int = catalog.get_sprite_frame_count(shield_tpl)
	var fi: int = posmod(int(_cur_anim_tick / 3), maxi(fc, 1))
	var vis: Dictionary = catalog.get_frame_visual(shield_tpl, 0, fi)
	if vis.is_empty() or vis.get("texture", null) == null:
		vis = catalog.get_frame_visual(shield_tpl, 0, 0)
	if vis.is_empty() or vis.get("texture", null) == null:
		vis = catalog.get_sprite_frame_direct(shield_tpl, fi)
	_last_shield_tpl = shield_tpl
	var tex: Texture2D = vis.get("texture", null) as Texture2D
	if tex != null:
		_shield_sprite.texture = tex
		_shield_sprite.offset = vis.get("offset", Vector2.ZERO) as Vector2
		_shield_sprite.visible = true
	else:
		_shield_sprite.texture = null
		_shield_sprite.visible = false


func _sync_curse_sprite() -> void:
	if _curse_sprite == null:
		return
	if not _cur_devil_active or _cur_is_dead or catalog == null:
		_curse_sprite.visible = false
		return
	var c_frame: int = int(_cur_anim_tick / 4) % 4
	var cvis: Dictionary = catalog.get_frame_visual("Item/BlackDevilEffect", 0, c_frame)
	if cvis.is_empty() or cvis.get("texture", null) == null:
		cvis = catalog.get_frame_visual("Item/BlackDevilEffect", 0, 0)
	if cvis.is_empty() or cvis.get("texture", null) == null:
		cvis = catalog.get_sprite_frame_direct("Item/BlackDevilEffect", c_frame)
	var ctex: Texture2D = cvis.get("texture", null) as Texture2D
	if ctex != null:
		_curse_sprite.texture = ctex
		_curse_sprite.offset = (cvis.get("offset", Vector2.ZERO) as Vector2) + Vector2(0.0, -34.0)
		_curse_sprite.visible = true
	else:
		_curse_sprite.visible = false


func _sync_overhead_icon_sprite() -> void:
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


func _sync_overhead_indicator_sprite() -> void:
	if _overhead_indicator_sprite == null:
		return
	if _cur_is_dead or catalog == null or not bool(_cur_overhead_indicator.get("visible", false)):
		_overhead_indicator_sprite.visible = false
		return
	var tpl: String = str(_cur_overhead_indicator.get("template", "Game/MyMark"))
	if tpl.is_empty():
		_overhead_indicator_sprite.visible = false
		return
	var st_i: int = int(_cur_overhead_indicator.get("state", 0))
	var fr_i: int = int(_cur_overhead_indicator.get("anim_index", 0))
	var vis: Dictionary = catalog.get_frame_visual(tpl, st_i, fr_i)
	if vis.is_empty() or vis.get("texture", null) == null:
		vis = catalog.get_sprite_frame_direct(tpl, fr_i)
	var tex: Texture2D = vis.get("texture", null) as Texture2D
	if tex == null:
		_overhead_indicator_sprite.visible = false
		return
	_overhead_indicator_sprite.texture = tex
	var ox: float = float(_cur_overhead_indicator.get("offset_x", 0))
	var oy: float = float(_cur_overhead_indicator.get("offset_y", 0))
	_overhead_indicator_sprite.offset = (vis.get("offset", Vector2.ZERO) as Vector2) + Vector2(ox, oy)
	_overhead_indicator_sprite.visible = true


func _sync_attached_bomber_effects() -> void:
	for sp: Sprite2D in _attached_fx_sprites:
		if sp != null:
			sp.visible = false
	if _cur_is_dead or _bomber_effects_list.is_empty() or catalog == null:
		return
	while _attached_fx_sprites.size() < _bomber_effects_list.size():
		_attached_fx_sprites.append(_make_layer_sprite(16))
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


func _sync_chat_balloon(rs: Dictionary) -> void:
	var show_chat: bool = bool(rs.get("chat_bubble_visible", false))
	var msg: String = str(rs.get("chat_text", ""))
	var active: bool = show_chat and not msg.is_empty()
	if _chat_label != null:
		_chat_label.visible = active
		if active:
			_chat_label.text = msg
	if _chat_balloon_sprite != null:
		if not active or catalog == null:
			_chat_balloon_sprite.visible = false
		else:
			var bvis: Dictionary = catalog.get_default_visual("Game/ChatBalloon", "Default")
			if bvis.is_empty() or bvis.get("texture", null) == null:
				bvis = catalog.get_sprite_frame_direct("Game/ChatBalloon", 0)
			var btex: Texture2D = bvis.get("texture", null) as Texture2D
			if btex != null:
				_chat_balloon_sprite.texture = btex
				_chat_balloon_sprite.offset = (bvis.get("offset", Vector2.ZERO) as Vector2) + Vector2(20.0 - btex.get_width() * 0.5, -78.0)
				_chat_balloon_sprite.visible = true
			else:
				_chat_balloon_sprite.visible = false


func _hide_aux_layers() -> void:
	for sp in [
		_shadow_sprite,
		_back_deco_sprite,
		_back_deco_adj_sprite,
		_bubble_sprite,
		_shield_sprite,
		_curse_sprite,
		_front_deco_sprite,
		_front_deco_adj_sprite,
		_overhead_icon_sprite,
		_mode_overlay_sprite,
		_boss_gauge_sprite,
		_overhead_indicator_sprite,
		_chat_balloon_sprite,
	]:
		if sp != null:
			sp.visible = false
	for sp_s: Sprite2D in _avatar_static_sprites:
		if sp_s != null:
			sp_s.visible = false
	for sp_a: Sprite2D in _avatar_adjust_sprites:
		if sp_a != null:
			sp_a.visible = false
	for fx_sp: Sprite2D in _attached_fx_sprites:
		if fx_sp != null:
			fx_sp.visible = false
	if _chat_label != null:
		_chat_label.visible = false
