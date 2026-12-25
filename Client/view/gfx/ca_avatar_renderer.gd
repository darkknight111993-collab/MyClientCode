# @orig_class: CAvatarContextGame, CAvatarContextMyInfo
# @port_phase: P1_GFX
class_name CAAvatarRenderer
extends Control

# Layered 2D Crazy Arcade character & avatar renderer mirroring:
#   - CAvatarContextGame   (in-match bomber + equipped costume/flag/frame composite)
#   - CAvatarContextMyInfo (lobby/prepare/shop/myinfo portrait & full-body preview)
# Strictly uses original unpacked sprites via CGOAvatar 13-slot rules — zero hand-drawn fallbacks.
# Uses per-layer child Sprite2D nodes so LayerAdjust overlays receive the exact HLS team-color
# ShaderMaterial (GOBomberView.get_team_adjust_material) without bleeding onto LayerStatic.

enum EContextMode {
	MODE_GAME = 0,
	MODE_MY_INFO = 1,
}

var context_mode: int = EContextMode.MODE_MY_INFO
var img_lib: CAImageLib = null
var sim_avatar: AvatarContextGame = null
var char_id: int = 0
var team_color: Color = Color(0.18, 0.56, 0.96)
var team_color_id: int = GameplayEnums.ETeamColor.TEAM_NONE # ETeamColor for HLS shader (CE-04)
var facing_state: String = "Down"
var custom_state_name: String = ""
var frame_idx: int = 0
var auto_animate: bool = true
var anim_speed: float = 1.0
var use_frame_offset: bool = true
var skip_slot_decorators: bool = false
var skip_ground_shadow: bool = false
var skip_char_deco: bool = false # Guard for sub_650712 (!sub_5AC55F(a1+12) && sub_64FBF5(a1) != 19)
var hide_costumes: bool = false # Single-body filtering matching sub_5C9FF4 / sub_5A700B (CE-06)
var draw_standalone_id_and_flag: bool = false # Opt-in only; CIDSlot/CGradeIconTab own these (CE-16)
var avatar_alpha_override: float = 1.0 # 0..1 override (e.g. 153/255 for emotion_block_flag, CE-20)
var char_deco_dir_offset: Vector2 = Vector2.ZERO # Directional offset matching sub_5A15BF (CE-20)
var emotion_active: bool = false # Optional GOEmotionActor preview support (CE-15)
var emotion_template: String = ""
var _layers: Array[Dictionary] = [] # ordered bottom -> top
var cosmetic_loadout: Dictionary = {}
var _go_avatar: GOAvatar = null
var _layer_sprites_root: Node2D = null
var _layer_sprites: Array[Sprite2D] = []


func _init(p_mode: int = EContextMode.MODE_MY_INFO, p_size: Vector2 = Vector2(96.0, 112.0)) -> void:
	context_mode = p_mode
	size = p_size
	custom_minimum_size = p_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_go_avatar = GOAvatar.new()
	_layer_sprites_root = Node2D.new()
	_layer_sprites_root.z_index = 0
	add_child(_layer_sprites_root)


func bind_context(p_img_lib: CAImageLib, p_sim_avatar: AvatarContextGame = null, p_char_id: int = -1, p_loadout: Dictionary = {}) -> void:
	img_lib = p_img_lib
	sim_avatar = p_sim_avatar
	if not p_loadout.is_empty():
		cosmetic_loadout = p_loadout.duplicate(true)
	if p_char_id >= 0:
		char_id = p_char_id
	elif sim_avatar != null and sim_avatar.avatar_data != null:
		char_id = sim_avatar.avatar_data.char_id
	rebuild_layers()


func set_character(p_char_id: int, p_facing: String = "Down", p_custom_state: String = "") -> void:
	char_id = maxi(0, p_char_id)
	facing_state = p_facing
	custom_state_name = p_custom_state
	rebuild_layers()


func set_team_color_id(p_team_color_id: int) -> void:
	team_color_id = p_team_color_id
	if p_team_color_id >= 0:
		team_color = GOBomberView.get_team_adjust_color(p_team_color_id)
	_sync_layer_sprites()


func set_emotion_actor(p_actor: GOEmotionActor) -> void:
	if p_actor != null and p_actor.is_active() and not p_actor.template_name.is_empty():
		emotion_active = true
		emotion_template = p_actor.template_name
	else:
		emotion_active = false
		emotion_template = ""
	rebuild_layers()


func set_auto_animate(enabled: bool, speed: float = 1.0) -> void:
	auto_animate = enabled
	anim_speed = maxf(0.05, speed)


func set_frame(p_frame_idx: int) -> void:
	frame_idx = maxi(0, p_frame_idx)
	for layer_d: Dictionary in _layers:
		var res: CAImageResource = layer_d.get("res", null) as CAImageResource
		var fc: int = res.get_frame_count() if res != null else 1
		layer_d["frame_idx"] = frame_idx % maxi(1, fc)
		layer_d["accum"] = 0.0
	_sync_layer_sprites()


func _process(delta: float) -> void:
	if not visible or not auto_animate or _layers.is_empty():
		return
	var dt: float = delta * maxf(0.05, anim_speed)
	var changed: bool = false
	var body_frame: int = -1
	for layer_d: Dictionary in _layers:
		var tag: String = str(layer_d.get("tag", ""))
		var res: CAImageResource = layer_d.get("res", null) as CAImageResource
		if res == null or not res.is_valid():
			continue
		var fcount: int = res.get_frame_count()
		if fcount <= 1:
			continue
		# Keep all 13-slot character parts & adjust overlays synchronized with slot 0 / emotion static primary frame
		if (tag.begins_with("avatar_slot_") or tag.ends_with("_adjust")) and tag != "avatar_slot_0_static" and tag != "emotion_static" and body_frame >= 0:
			var synced: int = body_frame % fcount
			if int(layer_d.get("frame_idx", 0)) != synced:
				layer_d["frame_idx"] = synced
				changed = true
			continue
		var cur_f: int = int(layer_d.get("frame_idx", 0)) % fcount
		var accum: float = float(layer_d.get("accum", 0.0)) + dt
		var delay: float = res.get_frame_delay_sec(cur_f)
		var advanced: bool = false
		var guard: int = 0
		while accum >= delay and guard < 8:
			accum -= delay
			cur_f = (cur_f + 1) % fcount
			delay = res.get_frame_delay_sec(cur_f)
			advanced = true
			guard += 1
		layer_d["accum"] = accum
		if advanced:
			layer_d["frame_idx"] = cur_f
			changed = true
		if tag == "avatar_slot_0_static" or tag == "emotion_static":
			body_frame = cur_f
			frame_idx = cur_f
	if changed:
		_sync_layer_sprites()


func _make_layer(tag: String, res: CAImageResource, stretch: bool, p_is_adjust: bool = false) -> Dictionary:
	var fc: int = res.get_frame_count() if res != null else 1
	var init_f: int = frame_idx % maxi(1, fc)
	var base_off: Vector2 = res.get_frame_offset(0) if res != null else Vector2.ZERO
	var base_sz: Vector2 = res.get_frame_size(0) if res != null else Vector2.ZERO
	return {
		"tag": tag,
		"res": res,
		"stretch": stretch,
		"is_adjust": p_is_adjust or tag.ends_with("_adjust"),
		"frame_idx": init_f,
		"accum": 0.0,
		"base_off": base_off,
		"base_sz": base_sz,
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


func _load_char_deco_resource_pair(tpl: String, face_key: String) -> Dictionary:
	if img_lib == null or tpl.is_empty():
		return {}
	var clean: String = CatalogDB._strip_archive_prefix(tpl)
	var is_adj_input: bool = clean.begins_with("CharDecoAdj/")
	var raw_file: String = clean.substr("CharDecoAdj/".length()) if is_adj_input else (clean.substr("CharDeco/".length()) if clean.begins_with("CharDeco/") else clean.get_file())
	for suf: String in ["LayerStatic", "LayerAdjust"]:
		if raw_file.ends_with(suf):
			raw_file = raw_file.substr(0, raw_file.length() - suf.length())
			break
	var base_name: String = raw_file.replace("CharDecoAdj_", "CharDeco_")
	var base_stem: String = base_name
	for dsuf: String in ["Left", "Right", "Down", "Up"]:
		if base_stem.ends_with(dsuf):
			base_stem = base_stem.substr(0, base_stem.length() - dsuf.length())
			break
	var adj_prefix: String = base_name.replace("CharDeco_", "CharDecoAdj_")
	var adj_stem: String = base_stem.replace("CharDeco_", "CharDecoAdj_")

	var static_cands: Array[String] = []
	var adjust_cands: Array[String] = []

	# 1. CharTEObjectTable lookup (197 states under CharDeco/* point directly to CharDecoAdj/*).
	if img_lib.catalog != null:
		var obj_entry: Dictionary = img_lib.catalog.get_by_name("CharDeco/" + base_stem)
		var states: Array = obj_entry.get("states", []) as Array
		var matched_st: Dictionary = {}
		var face_low: String = face_key.to_lower()
		for st_v: Variant in states:
			if st_v is Dictionary:
				var st_d: Dictionary = st_v as Dictionary
				if not face_low.is_empty() and face_low in str(st_d.get("state", "")).to_lower():
					matched_st = st_d
					break
		if matched_st.is_empty() and not states.is_empty() and states[0] is Dictionary:
			matched_st = states[0] as Dictionary
		if not matched_st.is_empty():
			var srel: String = str(matched_st.get("sprite", ""))
			if not srel.is_empty():
				static_cands.append(srel)
				static_cands.append(srel + "LayerStatic")
				var d_adj: String = CatalogDB.derive_adjust_sprite_rel(srel)
				if not d_adj.is_empty():
					adjust_cands.append(d_adj)
				adjust_cands.append(srel + "LayerAdjust")

	# 2. Direct CharDecoAdj/*LayerStatic (213 pairs) + CharDeco/* (663 flat) candidates.
	for sc: String in [
		clean,
		"%sLayerStatic" % clean if is_adj_input else "",
		"CharDecoAdj/%s%sLayerStatic" % [adj_stem, face_key],
		"CharDecoAdj/%sDownLayerStatic" % adj_stem,
		"CharDecoAdj/%sLayerStatic" % adj_prefix,
		"CharDecoAdj/%sLayerStatic" % adj_stem,
		"CharDeco/%s%s" % [base_stem, face_key],
		"CharDeco/%s_%s" % [base_stem, face_key],
		"CharDeco/%s" % base_name,
		"CharDeco/%s" % base_stem,
	]:
		if not sc.is_empty() and not static_cands.has(sc):
			static_cands.append(sc)
	for c: String in CosmeticRegistry.expand_sprite_candidates(tpl, face_key):
		if not static_cands.has(c):
			static_cands.append(c)

	var res_s: CAImageResource = img_lib.load_sprite_candidates(static_cands)
	if res_s != null and res_s.is_valid():
		var derived: String = CatalogDB.derive_adjust_sprite_rel(res_s.resource_path)
		if not derived.is_empty() and not adjust_cands.has(derived):
			adjust_cands.push_front(derived)
	for ac: String in [
		"CharDecoAdj/%s%sLayerAdjust" % [adj_stem, face_key],
		"CharDecoAdj/%sDownLayerAdjust" % adj_stem,
		"CharDecoAdj/%sLayerAdjust" % adj_prefix,
		"CharDecoAdj/%sLayerAdjust" % adj_stem,
	]:
		if not adjust_cands.has(ac):
			adjust_cands.append(ac)
	var res_a: CAImageResource = img_lib.load_sprite_candidates(adjust_cands)
	return {"static": res_s, "adjust": res_a}


func _build_char_part_candidates(ccode: String, part: String, pass_suffix: String, face_key: String) -> Array[String]:
	var cands: Array[String] = []
	var suf: String = "_%sLayer%s" % [part, pass_suffix]
	if not custom_state_name.is_empty():
		cands.append("Character/%s-%s%s" % [ccode, custom_state_name, suf])
		if part == "A":
			cands.append("Character/%s-%sLayer%s" % [ccode, custom_state_name, pass_suffix])
	if context_mode == EContextMode.MODE_MY_INFO:
		if face_key == "Down":
			cands.append("Character/%s-Blink%s" % [ccode, suf])
			cands.append("Character/%s-WalkDown%s" % [ccode, suf])
		else:
			cands.append("Character/%s-Walk%s%s" % [ccode, face_key, suf])
			cands.append("Character/%s-Walking%s%s" % [ccode, face_key, suf])
			cands.append("Character/%s-Blink%s" % [ccode, suf])
		cands.append("Character/%s-WalkDown%s" % [ccode, suf])
		cands.append("Character/%s-WalkingDown%s" % [ccode, suf])
		cands.append("Character/%s-AttackB_Down%s" % [ccode, suf])
		cands.append("Character/%s-Hurrah%s" % [ccode, suf])
		cands.append("Character/%s-Portrait%s" % [ccode, suf])
		if part == "A" and pass_suffix == "Static":
			cands.append("StaticChar/%s_Normal" % ccode)
			cands.append("StaticChar/%s" % ccode)
	else:
		cands.append("Character/%s-Walk%s%s" % [ccode, face_key, suf])
		cands.append("Character/%s-Walking%s%s" % [ccode, face_key, suf])
		cands.append("Character/%s-WalkDown%s" % [ccode, suf])
		cands.append("Character/%s-WalkingDown%s" % [ccode, suf])
		cands.append("Character/%s-AttackB_%s%s" % [ccode, face_key, suf])
		cands.append("Character/%s-AttackB_Down%s" % [ccode, suf])
		cands.append("Character/%s-Blink%s" % [ccode, suf])
		cands.append("Character/%s-Portrait%s" % [ccode, suf])
		if part == "A" and pass_suffix == "Static":
			cands.append("StaticChar/%s_Normal" % ccode)
	return cands


func rebuild_layers() -> void:
	_layers.clear()
	if img_lib == null:
		_sync_layer_sprites()
		return

	var ccode: String = CharacterCatalog.get_char_code(char_id)
	var face_key: String = facing_state if not facing_state.is_empty() else "Down"

	if _go_avatar == null:
		_go_avatar = GOAvatar.new()
	_go_avatar.set_character_prefix("Character/%s" % ccode, char_id)
	var slot_loadout: Dictionary = {}
	for k_map in [
		["head", "head_tpl"],
		["face", "face_tpl"],
		["cloth", "cloth_tpl"],
		["accessory", "acc_tpl"],
	]:
		var sv: Variant = cosmetic_loadout.get(k_map[0], null)
		if sv is Dictionary:
			var t_str: String = str((sv as Dictionary).get("resolved_template", (sv as Dictionary).get("template", "")))
			if not t_str.is_empty():
				slot_loadout[k_map[1]] = t_str
	var av_slots_v: Variant = cosmetic_loadout.get("avatar_slots", null)
	if av_slots_v is Dictionary and not (av_slots_v as Dictionary).is_empty():
		slot_loadout["avatar_slots"] = (av_slots_v as Dictionary).duplicate(true)
	_go_avatar.apply_cosmetic_loadout_to_avatar_slots(slot_loadout, char_id)

	# 1. Slot Background (emote/Slot/*) — skipped when hosted inside CAGameSlotView (Tier 1 draws this)
	if not skip_slot_decorators and context_mode == EContextMode.MODE_MY_INFO:
		var bg_spec: Dictionary = cosmetic_loadout.get("slot_bg", {}) as Dictionary
		var bg_res: CAImageResource = _load_cosmetic_res(bg_spec, face_key)
		if bg_res != null and bg_res.is_valid():
			_layers.append(_make_layer("slot_bg", bg_res, false))

	# 2. Character Frame / Grade Badge (charte/GradeDeco/*) — skipped when hosted inside CAGameSlotView (Tier 3 draws this)
	if not skip_slot_decorators and context_mode == EContextMode.MODE_MY_INFO:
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
				_layers.append(_make_layer("frame", frame_res, false))

	# 3. Ground shadow + Ship
	if not skip_ground_shadow:
		var shadow_res: CAImageResource = img_lib.load_sprite_candidates(["Shadow/Shadow"])
		if shadow_res != null and shadow_res.is_valid():
			_layers.append(_make_layer("shadow", shadow_res, false))

	var ship_spec: Dictionary = cosmetic_loadout.get("ship", {}) as Dictionary
	var ship_res: CAImageResource = _load_cosmetic_res(ship_spec, face_key)
	if ship_res != null and ship_res.is_valid():
		_layers.append(_make_layer("ship", ship_res, false))

	# Optional GOEmotionActor override (CE-15): replaces CharDeco & 13-slot CGOAvatar (sub_5A15BF / sub_650712)
	if emotion_active and not emotion_template.is_empty():
		var em_pair: Dictionary = GOBomberView.resolve_emotion_resource_pair(img_lib, emotion_template)
		var em_s: CAImageResource = em_pair.get("static", null) as CAImageResource
		var em_a: CAImageResource = em_pair.get("adjust", null) as CAImageResource
		if (em_s != null and em_s.is_valid()) or (em_a != null and em_a.is_valid()):
			if em_s != null and em_s.is_valid():
				_layers.append(_make_layer("emotion_static", em_s, false, false))
			if em_a != null and em_a.is_valid():
				_layers.append(_make_layer("emotion_adjust", em_a, false, true))
			_sync_layer_sprites()
			return

	# Resolve slot 0 first to detect single-body states (Die/Faint/Ghost/Hedgehog/Locking, sub_5C9FF4, CE-06).
	var slot0_tpl: String = _go_avatar.avatar_layer_paths[0] if not _go_avatar.avatar_layer_paths.is_empty() else ""
	var slot0_st_res: CAImageResource = null
	var slot0_adj_res: CAImageResource = null
	if not slot0_tpl.is_empty():
		if slot0_tpl.begins_with("Character/"):
			var p0: String = "B" if slot0_tpl.ends_with("_B") else ("C" if slot0_tpl.ends_with("_C") else "A")
			slot0_st_res = img_lib.load_sprite_candidates(_build_char_part_candidates(ccode, p0, "Static", face_key))
			slot0_adj_res = img_lib.load_sprite_candidates(_build_char_part_candidates(ccode, p0, "Adjust", face_key))
		else:
			slot0_st_res = img_lib.load_sprite_candidates(CosmeticRegistry.expand_sprite_candidates(slot0_tpl, face_key))
			var adj0_cands: Array[String] = []
			if slot0_st_res != null and slot0_st_res.is_valid():
				var d0: String = CatalogDB.derive_adjust_sprite_rel(slot0_st_res.resource_path)
				if not d0.is_empty():
					adj0_cands.append(d0)
			for c0: String in ["%s_%sLayerAdjust" % [slot0_tpl, face_key], "%s_0LayerAdjust" % slot0_tpl, "%sLayerAdjust" % slot0_tpl]:
				if not adj0_cands.has(c0):
					adj0_cands.append(c0)
			slot0_adj_res = img_lib.load_sprite_candidates(adj0_cands)

	var slot0_path: String = slot0_st_res.resource_path if (slot0_st_res != null and slot0_st_res.is_valid()) else ""
	var single_body_only: bool = hide_costumes or GOBomberView._sprite_rel_is_single_body(custom_state_name) or GOBomberView._sprite_rel_is_single_body(slot0_path)
	var suppress_char_deco: bool = skip_char_deco or single_body_only

	# 3b. Split CharDeco / CharDecoAdj slots by CharTEObjectTable 'U' flag (sub_5A9601 back == 0, sub_5A96B1 front == 1)
	var cd_back: Array[Dictionary] = []
	var cd_front: Array[Dictionary] = []
	if not suppress_char_deco:
		for cd_slot: String in GOBomberView.CHAR_DECO_KEYS:
			var cd_spec: Dictionary = cosmetic_loadout.get(cd_slot, {}) as Dictionary
			if cd_spec.is_empty():
				continue
			var cd_tpl: String = str(cd_spec.get("resolved_template", cd_spec.get("template", "")))
			if cd_tpl.is_empty():
				continue
			var cd_pair: Dictionary = _load_char_deco_resource_pair(cd_tpl, face_key)
			var cd_s: CAImageResource = cd_pair.get("static", null) as CAImageResource
			var cd_a: CAImageResource = cd_pair.get("adjust", null) as CAImageResource
			var has_s: bool = cd_s != null and cd_s.is_valid()
			var has_a: bool = cd_a != null and cd_a.is_valid()
			if not has_s and not has_a:
				continue
			var target_arr: Array[Dictionary] = cd_front if CosmeticRegistry.is_char_deco_front(cd_tpl, face_key) else cd_back
			if has_s:
				target_arr.append(_make_layer(cd_slot, cd_s, false, false))
			if has_a:
				target_arr.append(_make_layer(cd_slot + "_adjust", cd_a, false, true))
	for b_layer: Dictionary in cd_back:
		_layers.append(b_layer)

	# 4. Authentic 13-slot CGOAvatar layers (0..12, each Static + Adjust)
	if slot0_st_res != null and slot0_st_res.is_valid():
		_layers.append(_make_layer("avatar_slot_0_static", slot0_st_res, false, false))
	if slot0_adj_res != null and slot0_adj_res.is_valid():
		_layers.append(_make_layer("avatar_slot_0_adjust", slot0_adj_res, false, true))

	if not single_body_only:
		for slot_i in range(1, GOAvatar.AVATAR_SLOT_COUNT):
			var slot_tpl: String = _go_avatar.avatar_layer_paths[slot_i] if slot_i < _go_avatar.avatar_layer_paths.size() else ""
			if slot_tpl.is_empty():
				continue
			if slot_tpl.begins_with("Character/"):
				var part: String = "A"
				if slot_tpl.ends_with("_B"):
					part = "B"
				elif slot_tpl.ends_with("_C"):
					part = "C"
				var st_res: CAImageResource = img_lib.load_sprite_candidates(_build_char_part_candidates(ccode, part, "Static", face_key))
				if st_res != null and st_res.is_valid():
					_layers.append(_make_layer("avatar_slot_%d_static" % slot_i, st_res, false, false))
				var adj_res: CAImageResource = img_lib.load_sprite_candidates(_build_char_part_candidates(ccode, part, "Adjust", face_key))
				if adj_res != null and adj_res.is_valid():
					_layers.append(_make_layer("avatar_slot_%d_adjust" % slot_i, adj_res, false, true))
			else:
				var st_cands: Array[String] = CosmeticRegistry.expand_sprite_candidates(slot_tpl, face_key)
				var deco_s_res: CAImageResource = img_lib.load_sprite_candidates(st_cands)
				if deco_s_res != null and deco_s_res.is_valid():
					_layers.append(_make_layer("avatar_slot_%d_static" % slot_i, deco_s_res, false, false))
				var adj_cands: Array[String] = []
				if deco_s_res != null and deco_s_res.is_valid():
					var derived_adj: String = CatalogDB.derive_adjust_sprite_rel(deco_s_res.resource_path)
					if not derived_adj.is_empty():
						adj_cands.append(derived_adj)
				for ca: String in [
					"%s_%sLayerAdjust" % [slot_tpl, face_key],
					"%s_0LayerAdjust" % slot_tpl,
					"%sLayerAdjust" % slot_tpl,
				]:
					if not adj_cands.has(ca):
						adj_cands.append(ca)
				var deco_a_res: CAImageResource = img_lib.load_sprite_candidates(adj_cands)
				if deco_a_res != null and deco_a_res.is_valid():
					_layers.append(_make_layer("avatar_slot_%d_adjust" % slot_i, deco_a_res, false, true))

	# 4a. Front-pass CharDeco layers (state byte[2] == 'U' -> sub_5A9CCC / sub_5A96B1)
	for f_layer: Dictionary in cd_front:
		_layers.append(f_layer)

	# 4b. Equipped Pet (skipped when hosted inside CAGameSlotView, which renders CGOPet unclipped in Pass 3)
	if not skip_slot_decorators:
		var pet_spec: Dictionary = cosmetic_loadout.get("pet", {}) as Dictionary
		if pet_spec.is_empty():
			var pet_iid: int = int(cosmetic_loadout.get("pet_id", 0))
			if pet_iid > 0:
				pet_spec = CosmeticRegistry.get_spec(pet_iid)
		var pet_res: CAImageResource = _load_cosmetic_res(pet_spec, face_key)
		if pet_res != null and pet_res.is_valid():
			_layers.append(_make_layer("pet", pet_res, false))

	# Standalone IDDeco / LadderDeco are owned by CIDSlot / CGradeIconTab; opt-in only to prevent overlap (CE-16).
	if not skip_slot_decorators and draw_standalone_id_and_flag:
		if context_mode == EContextMode.MODE_MY_INFO:
			var id_spec: Dictionary = cosmetic_loadout.get("id_deco", {}) as Dictionary
			var id_res: CAImageResource = _load_cosmetic_res(id_spec, face_key)
			if id_res != null and id_res.is_valid():
				_layers.append(_make_layer("id_deco", id_res, false))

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
				_layers.append(_make_layer("flag", flag_res, false))

	_sync_layer_sprites()


func _sync_layer_sprites() -> void:
	if _layer_sprites_root == null:
		return
	while _layer_sprites.size() < _layers.size():
		var sp := Sprite2D.new()
		sp.centered = false
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.z_index = 0
		sp.visible = false
		_layer_sprites_root.add_child(sp)
		_layer_sprites.append(sp)
	for hide_i: int in range(_layers.size(), _layer_sprites.size()):
		_layer_sprites[hide_i].texture = null
		_layer_sprites[hide_i].material = null
		_layer_sprites[hide_i].visible = false

	var apply_team: bool = GOBomberView.should_apply_team_color(-1, custom_state_name)
	var team_mat: ShaderMaterial = GOBomberView.get_team_adjust_material(team_color_id) if apply_team else null
	var center: Vector2 = size * 0.5
	var body_anchor: Vector2 = Vector2(12.0, 94.0) # Exact CGameSlot::SetPos (sub_64FFFE 0x650032: a2 + 12, a3 + 94)
	var alpha_clamp: float = clampf(avatar_alpha_override, 0.0, 1.0)

	for i: int in range(_layers.size()):
		var layer_d: Dictionary = _layers[i]
		var sp: Sprite2D = _layer_sprites[i]
		var res: CAImageResource = layer_d.get("res", null) as CAImageResource
		if res == null or not res.is_valid():
			sp.texture = null
			sp.material = null
			sp.visible = false
			continue
		var l_idx: int = int(layer_d.get("frame_idx", frame_idx))
		var tex: Texture2D = res.get_frame_texture_wrapped(l_idx)
		if tex == null:
			sp.texture = null
			sp.material = null
			sp.visible = false
			continue

		var tag: String = str(layer_d.get("tag", ""))
		var is_adj: bool = bool(layer_d.get("is_adjust", false))
		var is_char_deco: bool = tag in ["accessory", "bag", "effect", "char_deco_head", "accessory_adjust", "bag_adjust", "effect_adjust", "char_deco_head_adjust"]
		var is_avatar_or_emo: bool = tag.begins_with("avatar_slot_") or tag.begins_with("emotion_")
		var pos: Vector2 = Vector2.ZERO
		if tag == "slot_bg":
			pos = res.get_frame_offset_wrapped(l_idx)
		elif tag == "frame":
			var fr_sz: Vector2 = tex.get_size()
			if res.resource_path.to_lower().begins_with("slot/"):
				pos = res.get_frame_offset_wrapped(l_idx)
			elif fr_sz.x < 90.0 or fr_sz.y < 90.0:
				pos = Vector2(-3.0, 6.0) + res.get_frame_offset_wrapped(l_idx)
			else:
				pos = Vector2.ZERO
		elif tag == "flag":
			pos = res.get_frame_offset_wrapped(l_idx)
		elif tag == "id_deco":
			var isz: Vector2 = tex.get_size()
			var id_y: float = maxf(0.0, size.y - isz.y)
			pos = Vector2(0.0, id_y) + res.get_frame_offset_wrapped(l_idx)
		else:
			var sz: Vector2 = tex.get_size()
			pos = center - sz * 0.5
			if use_frame_offset:
				var cur_off: Vector2 = res.get_frame_offset_wrapped(l_idx)
				if is_avatar_or_emo or is_char_deco or tag == "shadow" or tag == "ship":
					pos = body_anchor + cur_off
				else:
					var base_sz2: Vector2 = layer_d.get("base_sz", sz) as Vector2
					var base_off2: Vector2 = layer_d.get("base_off", cur_off) as Vector2
					pos = center - base_sz2 * 0.5 + (cur_off - base_off2)
			if is_char_deco:
				pos += char_deco_dir_offset

		var mod_c: Color = Color.WHITE
		if tag == "shadow":
			mod_c = Color(1.0, 1.0, 1.0, 0.5)
		elif is_avatar_or_emo or is_char_deco:
			mod_c = Color(1.0, 1.0, 1.0, alpha_clamp)

		sp.texture = tex
		sp.position = pos
		sp.offset = Vector2.ZERO
		sp.modulate = mod_c
		sp.material = team_mat if (is_adj and team_mat != null) else null
		sp.visible = true
