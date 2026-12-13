# @orig_class: CAvatarContextGame, CAvatarContextMyInfo
# @port_phase: P1_GFX
class_name CAAvatarRenderer
extends Control

# Layered 2D Crazy Arcade character & avatar renderer mirroring:
#   - CAvatarContextGame   (in-match bomber + equipped costume/flag/frame composite)
#   - CAvatarContextMyInfo (lobby/prepare/shop/myinfo portrait & full-body preview)

enum EContextMode {
	MODE_GAME = 0,
	MODE_MY_INFO = 1,
}

# Authentic Crazy Arcade bomber sprite folder prefix per ECharacterId (C00..C18)
const CHAR_SPRITE_PREFIXES: Array[String] = [
	"Bazzi",
	"Dao",
	"Marid",
	"Cappi",
	"Uni",
	"Dizni",
	"Ethi",
	"Mos",
	"Su",
	"Hoodi",
	"Ray",
	"Luxe",
	"Mashi",
	"Rodumani",
	"Santa",
	"Ruci",
	"Tutu",
	"Juju",
	"Plopi",
]

var context_mode: int = EContextMode.MODE_MY_INFO
var img_lib: CAImageLib = null
var sim_avatar: AvatarContextGame = null
var char_id: int = 0
var team_color: Color = Color(0.18, 0.56, 0.96)
var facing_state: String = "Down"
var frame_idx: int = 0
var auto_animate: bool = true
var anim_speed: float = 1.0
var use_frame_offset: bool = true
var _layers: Array[Dictionary] = [] # ordered bottom -> top: frame, flag, body, clothes, hair, hat, face, acc
var cosmetic_loadout: Dictionary = {}


func _init(p_mode: int = EContextMode.MODE_MY_INFO, p_size: Vector2 = Vector2(96.0, 112.0)) -> void:
	context_mode = p_mode
	size = p_size
	custom_minimum_size = p_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE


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


func set_character(p_char_id: int, p_facing: String = "Down") -> void:
	char_id = maxi(0, p_char_id)
	facing_state = p_facing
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
		# Keep adjust overlay synchronized with base body animation frame
		if tag == "body_adjust" and body_frame >= 0:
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
		if tag == "body":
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


func rebuild_layers() -> void:
	_layers.clear()
	if img_lib == null:
		queue_redraw()
		return

	var ccode: String = CharacterCatalog.get_char_code(char_id)
	var face_key: String = facing_state if not facing_state.is_empty() else "Down"

	# 1. Slot Background (emote/Slot/Slot01..07_*)
	if context_mode == EContextMode.MODE_MY_INFO:
		var bg_spec: Dictionary = cosmetic_loadout.get("slot_bg", {}) as Dictionary
		var bg_res: CAImageResource = _load_cosmetic_res(bg_spec, face_key)
		if bg_res != null and bg_res.is_valid():
			_layers.append(_make_layer("slot_bg", bg_res, true))

	# 2. Character Frame (charte/GradeDeco/*)
	if context_mode == EContextMode.MODE_MY_INFO:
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
				_layers.append(_make_layer("frame", frame_res, true))

	# 3. Back Decorations behind character (Aura effect + Wings/Tail accessory + Shadow + Ship)
	var shadow_res: CAImageResource = img_lib.load_sprite_candidates([
		"ExtensionShadow/Shadow",
		"ExtensionShadow/Shadow_00",
	])
	if shadow_res != null and shadow_res.is_valid():
		_layers.append(_make_layer("shadow", shadow_res, false))

	var ship_spec: Dictionary = cosmetic_loadout.get("ship", {}) as Dictionary
	var ship_res: CAImageResource = _load_cosmetic_res(ship_spec, face_key)
	if ship_res != null and ship_res.is_valid():
		_layers.append(_make_layer("ship", ship_res, false))

	for back_slot: String in ["effect", "accessory"]:
		var b_spec: Dictionary = cosmetic_loadout.get(back_slot, {}) as Dictionary
		var b_res: CAImageResource = _load_cosmetic_res(b_spec, face_key)
		if b_res != null and b_res.is_valid():
			_layers.append(_make_layer(back_slot, b_res, false))

	# 4. Base character body sprite (real fx/manifest.json Character/C*, N*, Z*, B* & StaticChar/* paths)
	var body_cands: Array[String] = []
	if context_mode == EContextMode.MODE_MY_INFO:
		body_cands.append("Character/%s-Portrait_ALayerStatic" % ccode)
		body_cands.append("Character/%s-Blink_ALayerStatic" % ccode)
		body_cands.append("Character/%s-WalkDown_ALayerStatic" % ccode)
		body_cands.append("Character/%s-WalkingDown_ALayerStatic" % ccode)
		body_cands.append("Character/%s-Hurrah_ALayerStatic" % ccode)
		body_cands.append("StaticChar/%s_Normal" % ccode)
		body_cands.append("StaticChar/%s" % ccode)
	else:
		body_cands.append("Character/%s-Walk%s_ALayerStatic" % [ccode, face_key])
		body_cands.append("Character/%s-Walking%s_ALayerStatic" % [ccode, face_key])
		body_cands.append("Character/%s-WalkDown_ALayerStatic" % ccode)
		body_cands.append("Character/%s-WalkingDown_ALayerStatic" % ccode)
		body_cands.append("Character/%s-Blink_ALayerStatic" % ccode)
		body_cands.append("Character/%s-Portrait_ALayerStatic" % ccode)
		body_cands.append("StaticChar/%s_Normal" % ccode)

	var body_res: CAImageResource = img_lib.load_sprite_candidates(body_cands)
	if body_res != null and body_res.is_valid():
		_layers.append(_make_layer("body", body_res, false))

	# 5. Character adjust/overlay layer + equipped front AvatarDeco (cloth, face, head)
	var adj_cands: Array[String] = [
		"Character/%s-Portrait_ALayerAdjust" % ccode,
		"Character/%s-Portrait_CLayerAdjust" % ccode,
		"Character/%s-Walk%s_ALayerAdjust" % [ccode, face_key],
		"Character/%s-Walking%s_ALayerAdjust" % [ccode, face_key],
		"Character/%s-WalkDown_ALayerAdjust" % ccode,
		"Character/%s-WalkingDown_ALayerAdjust" % ccode,
	]
	var adj_res: CAImageResource = img_lib.load_sprite_candidates(adj_cands)
	if adj_res != null and adj_res.is_valid():
		_layers.append(_make_layer("body_adjust", adj_res, false))

	for front_slot: String in ["cloth", "face", "head"]:
		var f_spec2: Dictionary = cosmetic_loadout.get(front_slot, {}) as Dictionary
		var f_res2: CAImageResource = _load_cosmetic_res(f_spec2, face_key)
		if f_res2 != null and f_res2.is_valid():
			_layers.append(_make_layer(front_slot, f_res2, false))

	# 5B. Live Emote preview layer (emote/Character/*) when selected or equipped
	var em_spec: Dictionary = cosmetic_loadout.get("emote", {}) as Dictionary
	var em_res: CAImageResource = _load_cosmetic_res(em_spec, face_key)
	if em_res != null and em_res.is_valid():
		_layers.append(_make_layer("emote", em_res, false))

	# 6. ID Frame Decoration banner at bottom (emote/IDDeco/*)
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


func _has_layer_tag(tag_name: String) -> bool:
	for layer_d: Dictionary in _layers:
		if str(layer_d.get("tag", "")) == tag_name:
			return true
	return false


func _draw() -> void:
	var has_bg_tex: bool = _has_layer_tag("slot_bg")
	var has_frame_tex: bool = _has_layer_tag("frame")
	var has_id_tex: bool = _has_layer_tag("id_deco")
	var has_flag_tex: bool = _has_layer_tag("flag")

	# Fallback styled slot background if equipped but emote/Slot PNG not unpacked yet
	if not has_bg_tex:
		var bg_spec: Dictionary = cosmetic_loadout.get("slot_bg", {}) as Dictionary
		if not bg_spec.is_empty():
			var bc1: Color = bg_spec.get("primary_color", Color(0.32, 0.76, 1.0)) as Color
			var bc2: Color = bg_spec.get("secondary_color", Color(0.92, 0.98, 1.0)) as Color
			draw_rect(Rect2(Vector2.ZERO, size), Color(bc1.r, bc1.g, bc1.b, 0.32), true)
			draw_rect(Rect2(Vector2(2.0, 2.0), size - Vector2(4.0, 4.0)), Color(bc2.r, bc2.g, bc2.b, 0.45), false, 1.5)

	if not _layers.is_empty():
		var center: Vector2 = size * 0.5
		var body_anchor: Vector2 = Vector2.ZERO
		var has_body_anchor: bool = false
		for layer_d: Dictionary in _layers:
			var res: CAImageResource = layer_d.get("res", null) as CAImageResource
			if res == null or not res.is_valid():
				continue
			var l_idx: int = int(layer_d.get("frame_idx", frame_idx))
			var tex: Texture2D = res.get_frame_texture_wrapped(l_idx)
			if tex == null:
				continue
			var tag: String = str(layer_d.get("tag", ""))
			if bool(layer_d.get("stretch", false)):
				draw_texture_rect(tex, Rect2(Vector2.ZERO, size), false)
			elif tag == "flag":
				var fsz: Vector2 = tex.get_size()
				var fw: float = minf(fsz.x, size.x * 0.34)
				var fh: float = fw * (fsz.y / maxf(1.0, fsz.x))
				draw_texture_rect(tex, Rect2(Vector2(size.x - fw - 3.0, 3.0), Vector2(fw, fh)), false)
			elif tag == "id_deco":
				var isz: Vector2 = tex.get_size()
				var ih: float = clampf(isz.y, 14.0, size.y * 0.24)
				var iw: float = minf(size.x - 4.0, ih * (isz.x / maxf(1.0, isz.y)))
				draw_texture_rect(tex, Rect2(Vector2((size.x - iw) * 0.5, size.y - ih - 2.0), Vector2(iw, ih)), false)
			else:
				var sz: Vector2 = tex.get_size()
				var pos: Vector2 = center - sz * 0.5
				if use_frame_offset:
					var cur_off: Vector2 = res.get_frame_offset_wrapped(l_idx)
					if tag == "body":
						var base_sz: Vector2 = layer_d.get("base_sz", sz) as Vector2
						var base_off: Vector2 = layer_d.get("base_off", cur_off) as Vector2
						body_anchor = center - base_sz * 0.5 - base_off
						has_body_anchor = true
						pos = body_anchor + cur_off
					elif (tag == "body_adjust" or tag == "cloth" or tag == "face" or tag == "head" or tag == "accessory" or tag == "effect") and has_body_anchor:
						pos = body_anchor + cur_off
					else:
						var base_sz2: Vector2 = layer_d.get("base_sz", sz) as Vector2
						var base_off2: Vector2 = layer_d.get("base_off", cur_off) as Vector2
						pos = center - base_sz2 * 0.5 + (cur_off - base_off2)
				draw_texture_rect(tex, Rect2(pos, sz), false)
	else:
		# Clean styled character emblem fallback when character PNGs are absent
		var r: Rect2 = Rect2(Vector2.ZERO, size)
		draw_rect(r, Color(0.08, 0.22, 0.46, 0.78), true)
		draw_rect(r, team_color, false, 2.0)
		var cx: float = size.x * 0.5
		var cy: float = size.y * 0.44
		var rad: float = minf(size.x, size.y) * 0.26
		draw_circle(Vector2(cx, cy), rad, Color(1.0, 0.90, 0.76))
		draw_arc(Vector2(cx, cy), rad, 0.0, TAU, 24, team_color, 2.5)
		var font: Font = ThemeDB.fallback_font
		if font != null:
			var cname: String = CharacterCatalog.get_char_name_vn(char_id)
			draw_string(font, Vector2(6.0, size.y - 10.0), cname, HORIZONTAL_ALIGNMENT_CENTER, size.x - 12.0, 11, Color(1.0, 0.98, 0.88))

	# Fallback visual accents for equipped frame / id_deco / flag when PNGs are not unpacked yet
	if not has_frame_tex:
		var fr_spec: Dictionary = cosmetic_loadout.get("frame", {}) as Dictionary
		if not fr_spec.is_empty():
			var fc1: Color = fr_spec.get("primary_color", Color(1.0, 0.82, 0.18)) as Color
			var fc2: Color = fr_spec.get("secondary_color", Color(0.72, 0.44, 0.04)) as Color
			draw_rect(Rect2(Vector2(1.0, 1.0), size - Vector2(2.0, 2.0)), fc1, false, 3.0)
			draw_rect(Rect2(Vector2(3.0, 3.0), size - Vector2(6.0, 6.0)), fc2, false, 1.5)
			for corner in [Vector2(4.0, 4.0), Vector2(size.x - 4.0, 4.0), Vector2(4.0, size.y - 4.0), Vector2(size.x - 4.0, size.y - 4.0)]:
				draw_circle(corner, 3.0, fc1)

	if not has_id_tex:
		var id_s: Dictionary = cosmetic_loadout.get("id_deco", {}) as Dictionary
		if not id_s.is_empty():
			var ic1: Color = id_s.get("primary_color", Color(0.24, 0.72, 1.0)) as Color
			var ic2: Color = id_s.get("secondary_color", Color(1.0, 0.94, 0.36)) as Color
			var strip := Rect2(Vector2(4.0, size.y - 16.0), Vector2(size.x - 8.0, 13.0))
			draw_rect(strip, Color(ic1.r, ic1.g, ic1.b, 0.82), true)
			draw_rect(strip, ic2, false, 1.4)

	if not has_flag_tex:
		var fl_s: Dictionary = cosmetic_loadout.get("flag", {}) as Dictionary
		if not fl_s.is_empty():
			var lc1: Color = fl_s.get("primary_color", Color(1.0, 0.78, 0.16)) as Color
			var lc2: Color = fl_s.get("secondary_color", Color(0.84, 0.18, 0.22)) as Color
			var fx: float = size.x - 16.0
			var fy: float = 5.0
			draw_line(Vector2(fx, fy), Vector2(fx, fy + 15.0), Color(0.95, 0.92, 0.80), 1.8)
			draw_colored_polygon(PackedVector2Array([Vector2(fx, fy), Vector2(fx + 11.0, fy + 4.5), Vector2(fx, fy + 9.0)]), lc2)
			draw_circle(Vector2(fx + 4.0, fy + 4.5), 1.8, lc1)
