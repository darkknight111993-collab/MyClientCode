# @orig_class: CGameSlot, CGOSlotDecorator, CIDSlot, CSlotListMain, CSlotViewer
# @port_phase: P2_UI_CORE
# @status: verified
class_name CAGameSlotView
extends Control

# Unified 98x98 Crazy Arcade character slot widget shared across Prepare, MyInfo, Shop, and Inventory.
# Mirrors CGameSlot (0x006500F4) exact 4-pass draw order (sub_650852 / sub_65089D):
#   Pass 1 (sub_65056A): CGOSlotDecorator[0] (full-set Slot00 override) OR CGOSlotDecorator[1..3] (Slot01..03),
#                        then CGOSlotDecorator[4] (Slot04) OR default shadow Prepare/PRE_Img frame 10 at (57, 46),
#                        then CLevelIconEffector (Etc/LevelIcons 3-layer composite) at (72, 60), plus back effect aura.
#   Pass 2 (sub_650712): CAAvatarRenderer backed by GOAvatar (CGOAvatar 13-slot + CharDeco + Ship), clipped 98x98.
#                        Note: In C++, CGameSlot (sub_65023B) never embeds CGOBomber; only CShopPlayWnd spawns CGOShopBomber.
#   Pass 3 (sub_6500CE): CGOPet at (-8, 95) unclipped on left/bottom.
#   Pass 4 (sub_650483): CGOSlotDecorator[5..8] (Slot05..08, skipped if Slot00 active), optional emote,
#                        then CGradeIconTab (sub_9049A5: LadderDeco flag 1:1 top-left + GradeDeco badge 1:1 at (-3, 6)).
#   CIDSlot (sub_651BA7): IDDeco drawn 1:1 behind nickname label ONLY when show_id_slot = true (never inside 98x98 body).
# Strictly zero synthetic StyleBoxFlat or draw_rect fallbacks.

const SLOT_SIZE: Vector2 = Vector2(98.0, 98.0)
const ID_SLOT_HEIGHT: float = 20.0
const BOMBER_SLOT_POS: Vector2i = Vector2i(12, 94) # Exact CGameSlot::SetPos (sub_64FFFE L480837)
const PET_SLOT_POS: Vector2 = Vector2(-8.0, 95.0) # sub_64FFFE L480858 & sub_650998 L481365
const SHADOW_POS: Vector2 = Vector2(57.0, 46.0) # sub_6504EC default PRE_Img frame 10 shadow
const LEVEL_ICON_POS: Vector2 = Vector2(72.0, 60.0) # sub_64FFFE L480838 & sub_65056A L481100
const GRADE_BADGE_POS: Vector2 = Vector2(-3.0, 6.0) # CGradeIconTab::Draw sub_9049A5 top-left over flag

var slot_mode: String = "prepare" # prepare | myinfo | shop | inventory | game
var show_id_slot: bool = false
var show_grade_tab: bool = true
var is_ai_npc: bool = false
var id_slot_position: String = "bottom" # bottom | top
var display_name: String = ""
var team_color: int = GameplayEnums.ETeamColor.TEAM_RED
var player_level: int = 1
var player_grade: int = -1

var img_lib: CAImageLib = null
var sim_avatar: AvatarContextGame = null
var sim_game_slot: GameSlot = GameSlot.new(0)
var char_id: int = 0
var facing_state: String = "Down"
var custom_state_name: String = ""
var cosmetic_loadout: Dictionary = {}
var auto_animate: bool = true

var _slot_rect: Rect2 = Rect2(Vector2.ZERO, SLOT_SIZE)
var _back_layers: Array[Dictionary] = []
var _front_layers: Array[Dictionary] = []
var _has_slot00: bool = false

var _back_canvas: Control = null
var _id_deco_clip: Control = null
var _tier2_clip: Control = null
var _pet_sprite: Sprite2D = null
var _pet_res: CAImageResource = null
var _pet_frame_idx: int = 0
var _pet_accum: float = 0.0
var _id_deco_res: CAImageResource = null
var _id_deco_frame_idx: int = 0
var _id_deco_accum: float = 0.0
var _id_deco_override_active: bool = false
var _id_deco_override_rect: Rect2 = Rect2(0.0, 106.0, 98.0, 18.0)
var _sim_accum_ms: float = 0.0
var _avatar_renderer: CAAvatarRenderer = null
var _front_canvas: Control = null
var _id_slot_lbl: CACtrlLabel = null
var grade_icon_tab: CAGradeIconTab = null # CGameSlot (sub_65023B -> sub_904DEA)
var _emotion_static_sprite: Sprite2D = null # Pass 4 sub_64FB34 (LayerStatic)
var _emotion_adjust_sprite: Sprite2D = null # Pass 4 sub_64FB34 (LayerAdjust + HLS team_mat)
var _emotion_static_res: CAImageResource = null
var _emotion_adjust_res: CAImageResource = null
var _emotion_frame_idx: int = 0
var _emotion_accum: float = 0.0


func _init(p_slot_mode: String = "prepare", p_show_id_slot: bool = false, p_id_slot_position: String = "bottom") -> void:
	slot_mode = p_slot_mode
	show_id_slot = p_show_id_slot
	id_slot_position = p_id_slot_position
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Pass 1 (sub_65056A): Back CGOSlotDecorator canvas
	_back_canvas = Control.new()
	_back_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_back_canvas.draw.connect(_draw_back_decorators)
	add_child(_back_canvas)

	# CIDSlot IDDeco clip container (98x20, clipped strictly to slot width behind _id_slot_lbl)
	_id_deco_clip = Control.new()
	_id_deco_clip.clip_contents = true
	_id_deco_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_id_deco_clip.draw.connect(_draw_id_deco_strip)
	_id_deco_clip.visible = false
	add_child(_id_deco_clip)

	# Pass 2 (sub_650712): Clipped 98x98 Tier-2 container hosting CAAvatarRenderer (GOAvatar, no gameplay GOBomber)
	_tier2_clip = Control.new()
	_tier2_clip.clip_contents = true
	_tier2_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_tier2_clip)

	_avatar_renderer = CAAvatarRenderer.new(CAAvatarRenderer.EContextMode.MODE_MY_INFO, SLOT_SIZE)
	_avatar_renderer.skip_slot_decorators = true
	_avatar_renderer.skip_ground_shadow = true
	_avatar_renderer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tier2_clip.add_child(_avatar_renderer)

	# Pass 3 (sub_6500CE): CGOPet as direct child between _tier2_clip and _front_canvas so (-8, 95) is never clipped
	_pet_sprite = Sprite2D.new()
	_pet_sprite.centered = false
	_pet_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_pet_sprite.visible = false
	add_child(_pet_sprite)

	# Pass 4 (sub_650483 / sub_9049A5): Front CGOSlotDecorators[5..8] + emote + CGradeIconTab (flag + grade badge)
	_front_canvas = Control.new()
	_front_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_front_canvas.draw.connect(_draw_front_decorators)
	add_child(_front_canvas)

	grade_icon_tab = CAGradeIconTab.new()
	grade_icon_tab.visible = false
	add_child(grade_icon_tab)

	# Pass 4 (sub_650483 -> sub_64FB34): 2-layer CGOEmotionActor drawn after CGradeIconTab with HLS team shader
	_emotion_static_sprite = Sprite2D.new()
	_emotion_static_sprite.centered = false
	_emotion_static_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_emotion_static_sprite.z_index = 0
	_emotion_static_sprite.visible = false
	add_child(_emotion_static_sprite)

	_emotion_adjust_sprite = Sprite2D.new()
	_emotion_adjust_sprite.centered = false
	_emotion_adjust_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_emotion_adjust_sprite.z_index = 0
	_emotion_adjust_sprite.visible = false
	add_child(_emotion_adjust_sprite)

	# Optional CIDSlot label (used by MyInfo / Shop / Inventory when show_id_slot = true)
	_id_slot_lbl = CACtrlLabel.new(0, "", Vector2(2.0, 99.0))
	_id_slot_lbl.set_orig_rect(2.0, 99.0, 94.0, 16.0)
	_id_slot_lbl.apply_outline_style(10, Color.WHITE, Color.BLACK, 2, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	_id_slot_lbl.visible = false
	add_child(_id_slot_lbl)

	_sync_slot_geometry()


func _sync_slot_geometry() -> void:
	var total_sz: Vector2 = SLOT_SIZE
	var id_clip_pos: Vector2 = Vector2(0.0, SLOT_SIZE.y)
	var id_clip_sz: Vector2 = Vector2(SLOT_SIZE.x, ID_SLOT_HEIGHT)
	if show_id_slot:
		total_sz = Vector2(SLOT_SIZE.x, SLOT_SIZE.y + ID_SLOT_HEIGHT)
		if id_slot_position == "top":
			_slot_rect = Rect2(Vector2(0.0, ID_SLOT_HEIGHT), SLOT_SIZE)
			id_clip_pos = Vector2.ZERO
			if _id_slot_lbl != null:
				_id_slot_lbl.set_orig_rect(2.0, 2.0, SLOT_SIZE.x - 4.0, 16.0)
		else:
			_slot_rect = Rect2(Vector2.ZERO, SLOT_SIZE)
			id_clip_pos = Vector2(0.0, SLOT_SIZE.y)
			if _id_slot_lbl != null:
				_id_slot_lbl.set_orig_rect(2.0, SLOT_SIZE.y + 1.0, SLOT_SIZE.x - 4.0, 16.0)
	else:
		_slot_rect = Rect2(Vector2.ZERO, SLOT_SIZE)
	if _id_deco_override_active:
		id_clip_pos = _id_deco_override_rect.position
		id_clip_sz = _id_deco_override_rect.size

	var show_id_deco_clip: bool = (show_id_slot or _id_deco_override_active) and _id_deco_res != null and _id_deco_res.is_valid()
	custom_minimum_size = total_sz
	size = total_sz
	if _back_canvas != null:
		_back_canvas.position = Vector2.ZERO
		_back_canvas.size = total_sz
	if _id_deco_clip != null:
		_id_deco_clip.position = id_clip_pos
		_id_deco_clip.custom_minimum_size = id_clip_sz
		_id_deco_clip.size = id_clip_sz
		_id_deco_clip.visible = show_id_deco_clip
	if _tier2_clip != null:
		_tier2_clip.position = _slot_rect.position
		_tier2_clip.custom_minimum_size = SLOT_SIZE
		_tier2_clip.size = SLOT_SIZE
	if _pet_sprite != null:
		_pet_sprite.position = _slot_rect.position + PET_SLOT_POS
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


func set_id_deco_override(p_active: bool, p_rect: Rect2 = Rect2(0.0, 106.0, 98.0, 18.0)) -> void:
	_id_deco_override_active = p_active
	if p_active:
		_id_deco_override_rect = p_rect
	_sync_slot_geometry()
	if _id_deco_clip != null:
		_id_deco_clip.queue_redraw()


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


func set_character_visible(vis: bool) -> void:
	# Hides only the character avatar (e.g. moving into CShopPlayWnd), keeping slot bg, flag & border decorators
	if _avatar_renderer != null:
		_avatar_renderer.visible = vis


func set_team_color(p_team_color: int) -> void:
	if p_team_color >= 0:
		team_color = p_team_color
	_rebuild_all_tiers()


func get_avatar_renderer() -> CAAvatarRenderer:
	return _avatar_renderer


func get_sim_game_slot() -> GameSlot:
	return sim_game_slot


func is_fanfare_active() -> bool:
	return sim_game_slot != null and ((sim_game_slot.fanfare_actor != null and sim_game_slot.fanfare_actor.active) or (sim_game_slot.fanfare != null and sim_game_slot.fanfare.active))


func is_emotion_active() -> bool:
	return sim_game_slot != null and sim_game_slot.emotion_actor != null and sim_game_slot.emotion_actor.is_active()


func trigger_emotion_actor(p_cat: int, p_anim_id: int, p_loop: bool = false) -> bool:
	if sim_game_slot == null:
		return false
	var validator := Callable()
	if img_lib != null and img_lib.catalog != null:
		var db: CatalogDB = img_lib.catalog
		validator = func(tpl_name: String) -> bool:
			return db.has_sprite(tpl_name) or img_lib.load_sprite_candidates([tpl_name]) != null
	var ok: bool = sim_game_slot.trigger_emotion(p_cat, p_anim_id, p_loop, validator)
	if ok and img_lib != null and img_lib.catalog != null and sim_game_slot.emotion_actor != null:
		img_lib.catalog.bind_game_object(sim_game_slot.emotion_actor, sim_game_slot.emotion_actor.template_name)
	_rebuild_all_tiers()
	return ok


func stop_emotion_actor() -> void:
	if sim_game_slot != null:
		sim_game_slot.stop_emotion()
	_rebuild_all_tiers()


func trigger_auto_emotion(emotion_id: int, duration_ticks: int = 40) -> void:
	if sim_game_slot != null:
		sim_game_slot.trigger_auto_emotion(emotion_id, duration_ticks)
	_rebuild_all_tiers()


func play_fanfare(p_fanfare_id: int, duration_ticks: int = 60, with_couple_ring: bool = false, p_loop: bool = false, p_play_sound: bool = true) -> bool:
	if sim_game_slot == null:
		return false
	var ok: bool = sim_game_slot.play_fanfare(p_fanfare_id, duration_ticks, with_couple_ring, p_loop, p_play_sound)
	_rebuild_all_tiers()
	return ok


var stage_game_type: int = 0
var stage_alpha: int = 256


func queue_pending_fanfare(p_fanfare_id: int) -> void:
	if sim_game_slot != null:
		sim_game_slot.queue_pending_fanfare(p_fanfare_id)


func stop_fanfare() -> void:
	if sim_game_slot != null:
		sim_game_slot.stop_fanfare()
	_rebuild_all_tiers()


func bind_slot(
	p_img_lib: CAImageLib,
	p_sim_avatar: AvatarContextGame = null,
	p_char_id: int = -1,
	p_loadout: Dictionary = {},
	p_display_name: String = "",
	p_slot_mode: String = "",
	p_team_color: int = -1,
	p_player_level: int = -1,
	p_player_grade: int = -1,
	p_is_ai_npc: bool = false
) -> void:
	if not p_slot_mode.is_empty():
		slot_mode = p_slot_mode
	if p_team_color >= 0:
		team_color = p_team_color
	if p_player_level >= 1:
		player_level = p_player_level
	player_grade = p_player_grade if p_player_grade >= 1 else -1
	is_ai_npc = p_is_ai_npc
	display_name = p_display_name
	cosmetic_loadout = p_loadout.duplicate(true)
	_apply_binding(p_img_lib, p_sim_avatar, p_char_id)


func bind_context(
	p_img_lib: CAImageLib,
	p_sim_avatar: AvatarContextGame = null,
	p_char_id: int = -1,
	p_loadout: Dictionary = {},
	p_team_color: int = -1,
	p_player_level: int = -1,
	p_player_grade: int = -1,
	p_is_ai_npc: bool = false
) -> void:
	if p_team_color >= 0:
		team_color = p_team_color
	if p_player_level >= 1:
		player_level = p_player_level
	player_grade = p_player_grade if p_player_grade >= 1 else -1
	is_ai_npc = p_is_ai_npc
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


func _make_deco_layer(tag: String, res: CAImageResource, mode: String, p_frame_idx: int = 0, p_animate: bool = true) -> Dictionary:
	return {
		"tag": tag,
		"res": res,
		"mode": mode,
		"frame_idx": p_frame_idx,
		"accum": 0.0,
		"animate": p_animate,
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


func _resolve_slot_deco_res(raw_v: Variant, face_key: String) -> CAImageResource:
	if img_lib == null or raw_v == null:
		return null
	if raw_v is Dictionary:
		return _load_cosmetic_res(raw_v as Dictionary, face_key)
	var tpl: String = str(raw_v).strip_edges()
	if tpl.is_empty():
		return null
	return img_lib.load_sprite_candidates(CosmeticRegistry.expand_sprite_candidates(tpl, face_key))


func _extract_slot_decorators() -> Dictionary:
	var out: Dictionary = {}
	for i: int in range(9):
		var key: String = "slot_deco_%d" % i
		if cosmetic_loadout.has(key):
			var v: Variant = cosmetic_loadout[key]
			if v is Dictionary and not (v as Dictionary).is_empty():
				out[i] = v
			elif v is String and not str(v).strip_edges().is_empty():
				out[i] = str(v).strip_edges()

	var bg_v: Variant = cosmetic_loadout.get("slot_bg", null)
	if bg_v is Dictionary and not (bg_v as Dictionary).is_empty():
		var bg_d: Dictionary = bg_v as Dictionary
		var bg_tpl: String = str(bg_d.get("resolved_template", bg_d.get("template", ""))).strip_edges()
		if not bg_tpl.is_empty():
			var bg_idx: int = CosmeticRegistry._extract_slot_deco_index(bg_tpl, 1)
			if bg_idx >= 0 and bg_idx <= 8 and not out.has(bg_idx):
				out[bg_idx] = bg_d

	var fr_v: Variant = cosmetic_loadout.get("frame", null)
	if fr_v is Dictionary and not (fr_v as Dictionary).is_empty():
		var fr_d: Dictionary = fr_v as Dictionary
		var fr_tpl: String = str(fr_d.get("resolved_template", fr_d.get("template", ""))).strip_edges()
		var fr_low: String = fr_tpl.replace("\\", "/").to_lower()
		if fr_low.begins_with("slot/") or fr_low.begins_with("emote/slot/"):
			var fr_idx: int = CosmeticRegistry._extract_slot_deco_index(fr_tpl, 6)
			if fr_idx >= 0 and fr_idx <= 8 and not out.has(fr_idx):
				out[fr_idx] = fr_d
	return out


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
	_pet_sprite.position = _slot_rect.position + PET_SLOT_POS
	_pet_sprite.z_index = 0
	_pet_sprite.visible = true


func _sync_slot_emotion_sprites() -> void:
	var emo_anchor: Vector2 = _slot_rect.position + Vector2(BOMBER_SLOT_POS) # sub_64FFFE: emotion_actor SetPos(a2 + 12, a3 + 94)
	var team_mat: ShaderMaterial = GOBomberView.get_team_adjust_material(team_color)
	if _emotion_static_sprite != null:
		var tex_s: Texture2D = _emotion_static_res.get_frame_texture_wrapped(_emotion_frame_idx) if (_emotion_static_res != null and _emotion_static_res.is_valid()) else null
		if tex_s != null:
			_emotion_static_sprite.texture = tex_s
			_emotion_static_sprite.position = emo_anchor
			_emotion_static_sprite.offset = _emotion_static_res.get_frame_offset_wrapped(_emotion_frame_idx)
			_emotion_static_sprite.material = null
			_emotion_static_sprite.visible = true
		else:
			_emotion_static_sprite.texture = null
			_emotion_static_sprite.offset = Vector2.ZERO
			_emotion_static_sprite.material = null
			_emotion_static_sprite.visible = false
	if _emotion_adjust_sprite != null:
		var tex_a: Texture2D = _emotion_adjust_res.get_frame_texture_wrapped(_emotion_frame_idx) if (_emotion_adjust_res != null and _emotion_adjust_res.is_valid()) else null
		if tex_a != null:
			_emotion_adjust_sprite.texture = tex_a
			_emotion_adjust_sprite.position = emo_anchor
			_emotion_adjust_sprite.offset = _emotion_adjust_res.get_frame_offset_wrapped(_emotion_frame_idx)
			_emotion_adjust_sprite.material = team_mat
			_emotion_adjust_sprite.visible = true
		else:
			_emotion_adjust_sprite.texture = null
			_emotion_adjust_sprite.offset = Vector2.ZERO
			_emotion_adjust_sprite.material = null
			_emotion_adjust_sprite.visible = false


func _rebuild_all_tiers() -> void:
	_back_layers.clear()
	_front_layers.clear()
	_has_slot00 = false
	_pet_res = null
	_pet_frame_idx = 0
	_pet_accum = 0.0
	_emotion_static_res = null
	_emotion_adjust_res = null
	_emotion_frame_idx = 0
	_emotion_accum = 0.0
	_id_deco_res = null
	_id_deco_frame_idx = 0
	_id_deco_accum = 0.0
	_sim_accum_ms = 0.0

	var face_key: String = facing_state if not facing_state.is_empty() else "Down"
	if sim_game_slot != null:
		sim_game_slot.apply_loadout_decorators(char_id, cosmetic_loadout, team_color, player_level, player_grade, display_name, is_ai_npc)
	var fanfare_on: bool = is_fanfare_active()
	var emotion_on: bool = is_emotion_active() and not fanfare_on
	# sub_650712 @0x650757 -> sub_64FBF5 -> sub_5ABA63: checks emotion_actor char_id (this+144) == 19.
	var skip_cd_pass2: bool = sim_game_slot != null and sim_game_slot.emotion_actor != null and sim_game_slot.emotion_actor.char_id == 19

	# ------------------------------------------------------------------
	# Pass 2 (sub_650712): CAAvatarRenderer (GOAvatar, clipped to 98x98) — matches CGameSlot + CGOAvatar (no CGOBomber)
	# Pass 3 (sub_6500CE): CGOPet Sprite2D at (-8, 95) unclipped
	# ------------------------------------------------------------------
	if _tier2_clip != null:
		_tier2_clip.visible = (not fanfare_on) and (not emotion_on)
	if _avatar_renderer != null:
		_avatar_renderer.visible = (img_lib != null) and (not fanfare_on) and (not emotion_on)
		_avatar_renderer.context_mode = CAAvatarRenderer.EContextMode.MODE_GAME if slot_mode == "game" else CAAvatarRenderer.EContextMode.MODE_MY_INFO
		_avatar_renderer.facing_state = facing_state
		_avatar_renderer.custom_state_name = custom_state_name
		_avatar_renderer.auto_animate = auto_animate
		_avatar_renderer.skip_slot_decorators = true
		_avatar_renderer.skip_ground_shadow = true
		_avatar_renderer.skip_char_deco = skip_cd_pass2
		_avatar_renderer.team_color_id = team_color
		_avatar_renderer.team_color = GOBomberView.get_team_adjust_color(team_color)
		_avatar_renderer.cosmetic_loadout = cosmetic_loadout.duplicate(true)
		_avatar_renderer.bind_context(img_lib, sim_avatar, char_id, cosmetic_loadout)

	if img_lib != null:
		var pet_spec: Dictionary = cosmetic_loadout.get("pet", {}) as Dictionary
		if pet_spec.is_empty():
			var pet_iid: int = int(cosmetic_loadout.get("pet_id", 0))
			if pet_iid > 0:
				pet_spec = CosmeticRegistry.get_spec(pet_iid)
		_pet_res = _load_cosmetic_res(pet_spec, face_key)
		_sync_pet_sprite_frame()
		if fanfare_on and _pet_sprite != null:
			_pet_sprite.visible = false
	elif _pet_sprite != null:
		_pet_sprite.texture = null
		_pet_sprite.visible = false

	if img_lib == null:
		_sync_slot_emotion_sprites()
		_queue_decorator_redraws()
		return

	if fanfare_on:
		# sub_65056A @0x650574 & sub_651B4B @0x651B54: Fanfare hides all slot decorations, badges, and couple ring.
		if grade_icon_tab != null:
			grade_icon_tab.visible = false
		if _id_deco_clip != null:
			_id_deco_clip.visible = false
		_sync_slot_emotion_sprites()
		if sim_game_slot != null and sim_game_slot.fanfare_actor != null:
			var ff_tpl: String = sim_game_slot.fanfare_actor.sprite_path
			if not ff_tpl.is_empty():
				var ff_res: CAImageResource = img_lib.load_sprite_candidates([ff_tpl])
				if ff_res != null and ff_res.is_valid():
					_front_layers.append(_make_deco_layer("fanfare", ff_res, "center_slot"))
		_queue_decorator_redraws()
		return

	# ------------------------------------------------------------------
	# Pass 1 (sub_65056A): Back CGOSlotDecorator[0..4] + shadow + CLevelIconEffector + back aura
	# ------------------------------------------------------------------
	var slot_decos: Dictionary = _extract_slot_decorators()
	if slot_decos.has(0):
		var res0: CAImageResource = _resolve_slot_deco_res(slot_decos[0], face_key)
		if res0 != null and res0.is_valid():
			_has_slot00 = true
			_back_layers.append(_make_deco_layer("slot_deco_0", res0, "slot_native"))

	if not _has_slot00:
		for s_i: int in [1, 2, 3]:
			if slot_decos.has(s_i):
				var res_i: CAImageResource = _resolve_slot_deco_res(slot_decos[s_i], face_key)
				if res_i != null and res_i.is_valid():
					_back_layers.append(_make_deco_layer("slot_deco_%d" % s_i, res_i, "slot_native"))

	var deco4_res: CAImageResource = _resolve_slot_deco_res(slot_decos.get(4, null), face_key)
	if deco4_res != null and deco4_res.is_valid():
		_back_layers.append(_make_deco_layer("slot_deco_4", deco4_res, "slot_native"))
	elif char_id >= 0 and not is_ai_npc:
		var pre_res: CAImageResource = img_lib.load_sprite_candidates(CAUISkinRegistry.get_button_candidates("prepare_img"))
		if pre_res != null and pre_res.is_valid() and pre_res.get_frame_count() > 10:
			_back_layers.append(_make_deco_layer("pre_shadow", pre_res, "pre_shadow", 10, false))

	if char_id >= 0 and not is_ai_npc and player_level >= 1:
		var lv_res: CAImageResource = img_lib.load_sprite_candidates([LevelIconDrawer.get_sprite_key()])
		if lv_res != null and lv_res.is_valid():
			var lv_fcount: int = maxi(1, lv_res.get_frame_count())
			var comp_frames: Array[int] = LevelIconDrawer.get_composite_frames(player_level)
			var comp_tags: Array[String] = ["level_icon_bg", "level_icon_pips", "level_icon_emblem"]
			for ci: int in range(comp_frames.size()):
				var lv_idx: int = clampi(comp_frames[ci], 0, lv_fcount - 1)
				_back_layers.append(_make_deco_layer(comp_tags[ci], lv_res, "level_icon", lv_idx, false))

	# CharDeco effect (CGOCharDecoratorSet) is rendered in Pass 2 inside CAAvatarRenderer at body_anchor (sub_650712).

	# ------------------------------------------------------------------
	# Pass 4 (sub_650483 / sub_9049A5): Front CGOSlotDecorator[5..8] + emote + CGradeIconTab
	# ------------------------------------------------------------------
	if not _has_slot00:
		for s_j: int in [5, 6, 7, 8]:
			if slot_decos.has(s_j):
				var res_j: CAImageResource = _resolve_slot_deco_res(slot_decos[s_j], face_key)
				if res_j != null and res_j.is_valid():
					_front_layers.append(_make_deco_layer("slot_deco_%d" % s_j, res_j, "slot_native"))

	# IDA sub_650712 (code_0235.c) & sub_64FB34 (code_0234.c): CGOEmotionActor uses 2-layer
	# emote/Character/*LayerStatic + LayerAdjust (HLS team shader); hides Pass 2 while active.
	if emotion_on and sim_game_slot != null and sim_game_slot.emotion_actor != null:
		var actor_tpl: String = sim_game_slot.emotion_actor.template_name
		if not actor_tpl.is_empty():
			var em_pair: Dictionary = GOBomberView.resolve_emotion_resource_pair(img_lib, actor_tpl)
			_emotion_static_res = em_pair.get("static", null) as CAImageResource
			_emotion_adjust_res = em_pair.get("adjust", null) as CAImageResource
	_sync_slot_emotion_sprites()

	# CGradeIconTab (sub_9049A5 / sub_904DEA): active ONLY for real player slots (AI NPCs have no grade/ladder flag)
	var ladder_visible: bool = show_grade_tab and bool(cosmetic_loadout.get("ladder_show", true))
	if char_id >= 0 and ladder_visible and not is_ai_npc:
		var flag_cands: Array[String] = []
		var fl_spec: Dictionary = cosmetic_loadout.get("flag", {}) as Dictionary
		if not fl_spec.is_empty():
			var fl_tpl: String = str(fl_spec.get("resolved_template", fl_spec.get("template", "")))
			for c: String in CosmeticRegistry.expand_sprite_candidates(fl_tpl, face_key):
				if not flag_cands.has(c):
					flag_cands.append(c)
		if sim_avatar != null and sim_avatar.equipped_flag_id >= 0:
			var fl_num: int = clampi(sim_avatar.equipped_flag_id, 0, 8)
			var fl_cand: String = "LadderDeco/LadderDeco_A%03d" % fl_num
			if not flag_cands.has(fl_cand):
				flag_cands.append(fl_cand)
		var flag_res: CAImageResource = img_lib.load_sprite_candidates(flag_cands) if not flag_cands.is_empty() else null
		var grade_cands: Array[String] = []
		var g_spec: Dictionary = cosmetic_loadout.get("grade_deco", {}) as Dictionary
		if g_spec.is_empty():
			var f_spec: Dictionary = cosmetic_loadout.get("frame", {}) as Dictionary
			if not f_spec.is_empty():
				var f_tpl: String = str(f_spec.get("resolved_template", f_spec.get("template", ""))).strip_edges()
				var f_low: String = f_tpl.replace("\\", "/").to_lower()
				if not (f_low.begins_with("slot/") or f_low.begins_with("emote/slot/")):
					g_spec = f_spec
		if not g_spec.is_empty():
			var g_tpl: String = str(g_spec.get("resolved_template", g_spec.get("template", "")))
			for c: String in CosmeticRegistry.expand_sprite_candidates(g_tpl, face_key):
				if not grade_cands.has(c):
					grade_cands.append(c)
		if sim_avatar != null and sim_avatar.equipped_frame_id >= 0:
			var f_num: int = clampi(sim_avatar.equipped_frame_id + 1, 1, 8)
			var g_cand: String = "GradeDeco/GradeDeco_S001_%02d" % f_num
			if not grade_cands.has(g_cand):
				grade_cands.append(g_cand)
		elif player_grade >= 1:
			var gr_num: int = clampi(player_grade, 1, 8)
			for def_grade: String in [
				"GradeDeco/GradeDeco_S001_%02d" % gr_num,
				"GradeDeco/GradeDeco_S001_%02dG" % gr_num,
			]:
				if not grade_cands.has(def_grade):
					grade_cands.append(def_grade)
		var grade_res: CAImageResource = img_lib.load_sprite_candidates(grade_cands) if not grade_cands.is_empty() else null
		if grade_icon_tab != null:
			grade_icon_tab.bind_slot_badge(flag_res, grade_res, _slot_rect.position)
	elif grade_icon_tab != null:
		grade_icon_tab.visible = false

	# CIDSlot (sub_651BA7): IDDeco stored separately and drawn when show_id_slot or external override is active
	var id_spec: Dictionary = cosmetic_loadout.get("id_deco", {}) as Dictionary
	_id_deco_res = _load_cosmetic_res(id_spec, face_key)
	if _id_deco_clip != null:
		_id_deco_clip.visible = (show_id_slot or _id_deco_override_active) and _id_deco_res != null and _id_deco_res.is_valid()

	_queue_decorator_redraws()


func _queue_decorator_redraws() -> void:
	if _back_canvas != null:
		_back_canvas.queue_redraw()
	if _id_deco_clip != null:
		_id_deco_clip.queue_redraw()
	if _front_canvas != null:
		_front_canvas.queue_redraw()


func _process(delta: float) -> void:
	if not visible or not auto_animate:
		return

	var actors_had_state: bool = is_fanfare_active() or is_emotion_active()
	_sim_accum_ms += delta * 1000.0
	var tick_guard: int = 0
	while _sim_accum_ms >= 30.0 and tick_guard < 8:
		_sim_accum_ms -= 30.0
		if sim_game_slot != null:
			sim_game_slot.step_actors_tick(stage_game_type, stage_alpha)
		tick_guard += 1
	if _sim_accum_ms >= 30.0:
		_sim_accum_ms = fmod(_sim_accum_ms, 30.0)

	var actors_now_state: bool = is_fanfare_active() or is_emotion_active()
	if actors_had_state != actors_now_state:
		_rebuild_all_tiers()
		return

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

	var redraw_back: bool = _step_deco_layers(_back_layers, delta)
	var redraw_id: bool = false
	if (show_id_slot or _id_deco_override_active) and _id_deco_res != null and _id_deco_res.is_valid():
		var id_fcount: int = _id_deco_res.get_frame_count()
		if id_fcount > 1:
			var cur_idf: int = _id_deco_frame_idx % id_fcount
			_id_deco_accum += delta
			var id_delay: float = maxf(0.02, _id_deco_res.get_frame_delay_sec(cur_idf))
			var id_guard: int = 0
			while _id_deco_accum >= id_delay and id_guard < 8:
				_id_deco_accum -= id_delay
				cur_idf = (cur_idf + 1) % id_fcount
				id_delay = maxf(0.02, _id_deco_res.get_frame_delay_sec(cur_idf))
				redraw_id = true
				id_guard += 1
			_id_deco_frame_idx = cur_idf

	var em_driver: CAImageResource = _emotion_static_res if (_emotion_static_res != null and _emotion_static_res.is_valid()) else _emotion_adjust_res
	if em_driver != null and em_driver.is_valid():
		var ef_count: int = em_driver.get_frame_count()
		if ef_count > 1:
			var cur_ef: int = _emotion_frame_idx % ef_count
			_emotion_accum += delta
			var e_delay: float = maxf(0.02, em_driver.get_frame_delay_sec(cur_ef))
			var e_guard: int = 0
			var e_changed: bool = false
			while _emotion_accum >= e_delay and e_guard < 8:
				_emotion_accum -= e_delay
				cur_ef = (cur_ef + 1) % ef_count
				e_delay = maxf(0.02, em_driver.get_frame_delay_sec(cur_ef))
				e_changed = true
				e_guard += 1
			if e_changed:
				_emotion_frame_idx = cur_ef
				_sync_slot_emotion_sprites()

	if redraw_back and _back_canvas != null:
		_back_canvas.queue_redraw()
	if redraw_id and _id_deco_clip != null:
		_id_deco_clip.queue_redraw()
	if _step_deco_layers(_front_layers, delta) and _front_canvas != null:
		_front_canvas.queue_redraw()


func _step_deco_layers(layers: Array[Dictionary], delta: float) -> bool:
	var changed: bool = false
	for layer_d: Dictionary in layers:
		if not bool(layer_d.get("animate", true)):
			continue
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


func _draw_id_deco_strip() -> void:
	# CIDSlot (sub_651BA7): IDDeco drawn 1:1 clipped to ID strip width behind nickname label
	if (show_id_slot or _id_deco_override_active) and _id_deco_clip != null and _id_deco_res != null and _id_deco_res.is_valid():
		var id_tex: Texture2D = _id_deco_res.get_frame_texture_wrapped(_id_deco_frame_idx)
		if id_tex != null:
			var tsz: Vector2 = id_tex.get_size()
			var dx: float = roundf((_id_deco_clip.size.x - tsz.x) * 0.5)
			var dy: float = roundf((_id_deco_clip.size.y - tsz.y) * 0.5)
			_id_deco_clip.draw_texture_rect(id_tex, Rect2(Vector2(dx, dy), tsz), false)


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
			"pre_shadow":
				var sh_sz: Vector2 = tex.get_size()
				var sh_off: Vector2 = res.get_frame_offset_wrapped(f_idx)
				canvas.draw_texture_rect(tex, Rect2(s_pos + SHADOW_POS + sh_off, sh_sz), false)
			"level_icon":
				var lv_sz: Vector2 = tex.get_size()
				var lv_off: Vector2 = res.get_frame_offset_wrapped(f_idx)
				canvas.draw_texture_rect(tex, Rect2(s_pos + LEVEL_ICON_POS + lv_off, lv_sz), false)
			_:
				var tsz: Vector2 = tex.get_size()
				var base_off: Vector2 = res.get_frame_offset(0)
				var base_sz: Vector2 = res.get_frame_size(0)
				var cur_off: Vector2 = res.get_frame_offset_wrapped(f_idx)
				var pos: Vector2 = s_center - base_sz * 0.5 + (cur_off - base_off)
				canvas.draw_texture_rect(tex, Rect2(pos, tsz), false)
