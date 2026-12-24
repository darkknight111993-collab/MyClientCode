# @orig_class: CAvatarContextGame, CAvatarContextMyInfo
# @port_phase: P1_GFX
class_name CAAvatarRenderer
extends Control

# Layered 2D Crazy Arcade character & avatar renderer mirroring:
#   - CAvatarContextGame   (in-match bomber + equipped costume/flag/frame composite)
#   - CAvatarContextMyInfo (lobby/prepare/shop/myinfo portrait & full-body preview)
# Strictly uses original unpacked sprites via CGOAvatar 13-slot rules — zero hand-drawn fallbacks.

enum EContextMode {
	MODE_GAME = 0,
	MODE_MY_INFO = 1,
}

var context_mode: int = EContextMode.MODE_MY_INFO
var img_lib: CAImageLib = null
var sim_avatar: AvatarContextGame = null
var char_id: int = 0
var team_color: Color = Color(0.18, 0.56, 0.96)
var facing_state: String = "Down"
var custom_state_name: String = ""
var frame_idx: int = 0
var auto_animate: bool = true
var anim_speed: float = 1.0
var use_frame_offset: bool = true
var skip_slot_decorators: bool = false
var skip_ground_shadow: bool = false
var _layers: Array[Dictionary] = [] # ordered bottom -> top: slot_bg, frame, shadow, ship, back deco, 13-slot CGOAvatar, pet, front deco, emote, id_deco, flag
var cosmetic_loadout: Dictionary = {}
var _go_avatar: GOAvatar = null


func _init(p_mode: int = EContextMode.MODE_MY_INFO, p_size: Vector2 = Vector2(96.0, 112.0)) -> void:
	context_mode = p_mode
	size = p_size
	custom_minimum_size = p_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_go_avatar = GOAvatar.new()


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
	queue_redraw()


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
		# Keep all 13-slot character parts & adjust overlays synchronized with slot 0 primary frame
		if (tag.begins_with("avatar_slot_") or tag.ends_with("_adjust")) and tag != "avatar_slot_0_static" and body_frame >= 0:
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
		if tag == "avatar_slot_0_static":
			body_frame = cur_f
			frame_idx = cur_f
	if changed:
		queue_redraw()


func _make_layer(tag: String, res: CAImageResource, stretch: bool) -> Dictionary:
	var fc: int = res.get_frame_count() if res != null else 1
	var init_f: int = frame_idx % maxi(1, fc)
	var base_off: Vector2 = res.get_frame_offset(0) if res != null else Vector2.ZERO
	var base_sz: Vector2 = res.get_frame_size(0) if res != null else Vector2.ZERO
	return {
		"tag": tag,
		"res": res,
		"stretch": stretch,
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
		queue_redraw()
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

	# 3. Ground shadow + Ship + Back CharDeco (effect / accessory)
	# Skip ground shadow when hosted in CAGameSlotView (Pass 1 already draws PRE_Img[10] per sub_6504EC)
	if not skip_ground_shadow:
		var shadow_res: CAImageResource = img_lib.load_sprite_candidates([
			"Shadow/Shadow",
			"ExtensionShadow/Shadow",
			"ExtensionShadow/Shadow_00",
		])
		if shadow_res != null and shadow_res.is_valid():
			_layers.append(_make_layer("shadow", shadow_res, false))

	var ship_spec: Dictionary = cosmetic_loadout.get("ship", {}) as Dictionary
	var ship_res: CAImageResource = _load_cosmetic_res(ship_spec, face_key)
	if ship_res != null and ship_res.is_valid():
		_layers.append(_make_layer("ship", ship_res, false))

	# 3b. Split CharDeco slots by CharTEObjectTable 'U' flag (ca.exe.c:378780 -> sub_5A9601/sub_5A96B1)
	var cd_back: Array[Dictionary] = []
	var cd_front: Array[Dictionary] = []
	for cd_slot: String in ["effect", "bag", "accessory", "char_deco_head"]:
		var cd_spec: Dictionary = cosmetic_loadout.get(cd_slot, {}) as Dictionary
		var cd_res: CAImageResource = _load_cosmetic_res(cd_spec, face_key)
		if cd_res == null or not cd_res.is_valid():
			continue
		var cd_tpl: String = str(cd_spec.get("resolved_template", cd_spec.get("template", "")))
		var cd_layer: Dictionary = _make_layer(cd_slot, cd_res, false)
		if CosmeticRegistry.is_char_deco_front(cd_tpl, face_key):
			cd_front.append(cd_layer)
		else:
			cd_back.append(cd_layer)
	for b_layer: Dictionary in cd_back:
		_layers.append(b_layer)

	# 4. Authentic 13-slot CGOAvatar layers (0..12, each Static + Adjust)
	for slot_i in range(GOAvatar.AVATAR_SLOT_COUNT):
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
				_layers.append(_make_layer("avatar_slot_%d_static" % slot_i, st_res, false))
			var adj_res: CAImageResource = img_lib.load_sprite_candidates(_build_char_part_candidates(ccode, part, "Adjust", face_key))
			if adj_res != null and adj_res.is_valid():
				_layers.append(_make_layer("avatar_slot_%d_adjust" % slot_i, adj_res, false))
		else:
			var st_cands: Array[String] = CosmeticRegistry.expand_sprite_candidates(slot_tpl, face_key)
			var deco_s_res: CAImageResource = img_lib.load_sprite_candidates(st_cands)
			if deco_s_res != null and deco_s_res.is_valid():
				_layers.append(_make_layer("avatar_slot_%d_static" % slot_i, deco_s_res, false))
			var adj_cands: Array[String] = [
				"%s_%sLayerAdjust" % [slot_tpl, face_key],
				"%s_0LayerAdjust" % slot_tpl,
				"%sLayerAdjust" % slot_tpl,
			]
			var deco_a_res: CAImageResource = img_lib.load_sprite_candidates(adj_cands)
			if deco_a_res != null and deco_a_res.is_valid():
				_layers.append(_make_layer("avatar_slot_%d_adjust" % slot_i, deco_a_res, false))

	# 4a. Front-pass CharDeco layers (state byte[2] == 'U' in CharTEObjectTable)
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

	if not skip_slot_decorators:
		# 5. ID Frame Decoration banner at bottom (emote/IDDeco/*)
		# Note: Emotes only play via CGOEmotion (IDA sub_650712), never as a static overlay on CGOAvatar.
		if context_mode == EContextMode.MODE_MY_INFO:
			var id_spec: Dictionary = cosmetic_loadout.get("id_deco", {}) as Dictionary
			var id_res: CAImageResource = _load_cosmetic_res(id_spec, face_key)
			if id_res != null and id_res.is_valid():
				_layers.append(_make_layer("id_deco", id_res, false))

		# 7. Equipped flag / ladder deco badge at top-right corner (charte/LadderDeco/*)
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

	queue_redraw()


func _draw() -> void:
	if _layers.is_empty():
		return
	var center: Vector2 = size * 0.5
	var body_anchor: Vector2 = Vector2(12.0, 94.0) # Exact CGameSlot::SetPos (sub_64FFFE 0x650032: a2 + 12, a3 + 94)
	for layer_d: Dictionary in _layers:
		var res: CAImageResource = layer_d.get("res", null) as CAImageResource
		if res == null or not res.is_valid():
			continue
		var l_idx: int = int(layer_d.get("frame_idx", frame_idx))
		var tex: Texture2D = res.get_frame_texture_wrapped(l_idx)
		if tex == null:
			continue
		var tag: String = str(layer_d.get("tag", ""))
		if tag == "slot_bg":
			var bg_sz: Vector2 = tex.get_size()
			draw_texture_rect(tex, Rect2(res.get_frame_offset_wrapped(l_idx), bg_sz), false)
		elif tag == "frame":
			var fr_sz: Vector2 = tex.get_size()
			if res.resource_path.to_lower().begins_with("slot/"):
				draw_texture_rect(tex, Rect2(res.get_frame_offset_wrapped(l_idx), fr_sz), false)
			elif fr_sz.x < 90.0 or fr_sz.y < 90.0:
				draw_texture_rect(tex, Rect2(Vector2(-3.0, 6.0) + res.get_frame_offset_wrapped(l_idx), fr_sz), false)
			else:
				draw_texture_rect(tex, Rect2(Vector2.ZERO, fr_sz), false)
		elif tag == "flag":
			var fsz: Vector2 = tex.get_size()
			draw_texture_rect(tex, Rect2(res.get_frame_offset_wrapped(l_idx), fsz), false)
		elif tag == "id_deco":
			var isz: Vector2 = tex.get_size()
			var id_y: float = maxf(0.0, size.y - isz.y)
			draw_texture_rect(tex, Rect2(Vector2(0.0, id_y) + res.get_frame_offset_wrapped(l_idx), isz), false)
		else:
			var sz: Vector2 = tex.get_size()
			var pos: Vector2 = center - sz * 0.5
			if use_frame_offset:
				var cur_off: Vector2 = res.get_frame_offset_wrapped(l_idx)
				if tag.begins_with("avatar_slot_") or tag == "accessory" or tag == "bag" or tag == "char_deco_head" or tag == "effect" or tag == "shadow" or tag == "ship":
					pos = body_anchor + cur_off
				else:
					var base_sz2: Vector2 = layer_d.get("base_sz", sz) as Vector2
					var base_off2: Vector2 = layer_d.get("base_off", cur_off) as Vector2
					pos = center - base_sz2 * 0.5 + (cur_off - base_off2)
			var mod_c: Color = Color(1.0, 1.0, 1.0, 0.5) if tag == "shadow" else Color.WHITE
			draw_texture_rect(tex, Rect2(pos, sz), false, mod_c)
