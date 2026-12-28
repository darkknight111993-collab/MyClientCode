# @orig_class: CGOBomber, CGOGameBomber, CGOTAvatar (Draw pipeline 0x005A700B / 0x005AFA39 / 0x005C9FF4)
class_name GOBomberView
extends GameObjectView

var sim_bomber: GOBomberBase = null
var is_ally_of_local_viewer: bool = true
var is_water_stealth: bool = false
var portrait_mode: bool = false
var bound_bubble: GOBubble = null
var bound_id_tag: GOIdTag = null

# C CGOBomber::Draw (0x005A700B) layer sprites — ALL children use z_index = 0 and rely strictly on
# scene-tree order (with self.texture = null) so the bomber composite never bleeds across global Z planes!
var _shadow_sprite: Sprite2D = null
var _held_item_sprite: Sprite2D = null
var _absorbed_item_back_sprite: Sprite2D = null
var _ship_back_sprite: Sprite2D = null
var _ship_front_sprite: Sprite2D = null
# Exact C CGOCharDecoratorSet slot order (0x005A9BE6/0x005A9CCC): A/B (head) -> accessory -> D (bag) -> E (effect).
const CHAR_DECO_KEYS: Array[String] = ["char_deco_head", "accessory", "bag", "effect"]
var _back_deco_sprite: Sprite2D = null
var _back_deco_adj_sprite: Sprite2D = null
var _back_deco_sprites: Array[Sprite2D] = []
var _back_deco_adj_sprites: Array[Sprite2D] = []

# 13-slot CGOAvatar composite (slots 0..12 Static + Adjust, all child Sprite2Ds for atomic painter order).
var _avatar_static_sprites: Array[Sprite2D] = []
var _avatar_adjust_sprites: Array[Sprite2D] = []
# Layer 4 CGOEmotionActor override sprites (0x005A7370..0x005A7393, same z_index = 0 as avatar slots).
var _emotion_static_sprite: Sprite2D = null
var _emotion_adjust_sprite: Sprite2D = null

# Named aliases pointing into the 13-slot CGOAvatar sprite array for compatibility.
var _cloth_sprite: Sprite2D = null
var _face_sprite: Sprite2D = null
var _head_sprite: Sprite2D = null

var _bubble_sprite: Sprite2D = null
var _bubble_help_sprite: Sprite2D = null
var _shield_sprite: Sprite2D = null
var _ginseng_sprite: Sprite2D = null
var _curse_sprite: Sprite2D = null
var _attached_fx_holder: Node2D = null
var _attached_fx_sprites: Array[Sprite2D] = []
var _front_deco_sprite: Sprite2D = null
var _front_deco_adj_sprite: Sprite2D = null
var _front_deco_sprites: Array[Sprite2D] = []
var _front_deco_adj_sprites: Array[Sprite2D] = []
var _absorbed_item_front_sprite: Sprite2D = null
var _overhead_icon_sprite: Sprite2D = null
var _mode_overlay_sprite: Sprite2D = null
var _boss_gauge_sprite: Sprite2D = null
var _overhead_indicator_sprite: Sprite2D = null
var _elec_display_sprite: Sprite2D = null
var _elec_display_label: Label = null
var _id_tag_label: Label = null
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
var _cur_locked_bob: Vector2i = Vector2i.ZERO
var _cur_locked_in_cnt: int = 0
var _cur_apply_locked_squish: bool = false
var _cur_avatar_alpha_override: float = 1.0
var _cur_shield_active: bool = false
var _cur_team_shield: bool = false
var _cur_shield_flash: bool = false
var _cur_devil_active: bool = false
var _cur_overhead_icon: Dictionary = {}
var _cur_overhead_indicator: Dictionary = {}
var _bomber_effects_list: Array = []
var _mode_extras: Dictionary = {}


# Authentic Crazy Arcade LayerAdjust team palette (CGOTAvatar / sub_8D5617 -> sub_A32B90 CWriteRLEModifyHLS)
static var _team_hls_shader: Shader = null
static var _team_hls_materials: Dictionary = {} # team_color -> ShaderMaterial

static func _get_team_hls_shader() -> Shader:
	if _team_hls_shader == null:
		_team_hls_shader = Shader.new()
		_team_hls_shader.code = """
shader_type canvas_item;
varying vec4 v_modulate;
uniform float target_hue = 0.0;
uniform float sat_scale = 1.0;
uniform float light_bias = 0.0;

void vertex() {
	v_modulate = COLOR;
}

vec3 rgb2hsl(vec3 c) {
	float cmax = max(c.r, max(c.g, c.b));
	float cmin = min(c.r, min(c.g, c.b));
	float l = 0.5 * (cmax + cmin);
	float d = cmax - cmin;
	float s = 0.0;
	float h = 0.0;
	if (d > 0.0001) {
		s = (l > 0.5) ? d / (2.0 - cmax - cmin) : d / max(cmax + cmin, 0.0001);
		if (cmax == c.r) {
			h = mod((c.g - c.b) / d + (c.g < c.b ? 6.0 : 0.0), 6.0) / 6.0;
		} else if (cmax == c.g) {
			h = ((c.b - c.r) / d + 2.0) / 6.0;
		} else {
			h = ((c.r - c.g) / d + 4.0) / 6.0;
		}
	}
	return vec3(h, s, l);
}

float hue2rgb(float p, float q, float t) {
	if (t < 0.0) t += 1.0;
	if (t > 1.0) t -= 1.0;
	if (t < 1.0 / 6.0) return p + (q - p) * 6.0 * t;
	if (t < 0.5) return q;
	if (t < 2.0 / 3.0) return p + (q - p) * (2.0 / 3.0 - t) * 6.0;
	return p;
}

vec3 hsl2rgb(vec3 hsl) {
	if (hsl.y <= 0.0001) {
		return vec3(hsl.z);
	}
	float q = hsl.z < 0.5 ? hsl.z * (1.0 + hsl.y) : hsl.z + hsl.y - hsl.z * hsl.y;
	float p = 2.0 * hsl.z - q;
	return vec3(
		hue2rgb(p, q, hsl.x + 1.0 / 3.0),
		hue2rgb(p, q, hsl.x),
		hue2rgb(p, q, hsl.x - 1.0 / 3.0)
	);
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec3 hsl = rgb2hsl(tex.rgb);
	if (hsl.y > 0.08 && hsl.z > 0.05 && hsl.z < 0.96) {
		hsl.x = target_hue;
		hsl.y = clamp(hsl.y * sat_scale, 0.0, 1.0);
		hsl.z = clamp(hsl.z + light_bias, 0.0, 1.0);
		tex.rgb = hsl2rgb(hsl);
	}
	COLOR = tex * v_modulate;
}
"""
	return _team_hls_shader


static var _runtime_team_hsl: Dictionary = {}


static func register_runtime_team_color(team_color: int, swatch: Color) -> void:
	if team_color == GameplayEnums.ETeamColor.TEAM_NONE:
		return
	var cmax: float = maxf(swatch.r, maxf(swatch.g, swatch.b))
	var cmin: float = minf(swatch.r, minf(swatch.g, swatch.b))
	var delta: float = cmax - cmin
	var l_val: float = (cmax + cmin) * 0.5
	var s_val: float = 0.0
	var h_val: float = swatch.h
	if delta > 0.0001:
		s_val = delta / (1.0 - absf(2.0 * l_val - 1.0))
	var sat_sc: float = clampf(s_val / 0.80, 0.88, 1.15)
	var l_bias: float = clampf((l_val - 0.50) * 0.45, -0.06, 0.12)
	_runtime_team_hsl[team_color] = {
		"h": h_val,
		"sat_sc": sat_sc,
		"l_bias": l_bias,
		"color": swatch,
	}
	if _team_hls_materials.has(team_color):
		var mat: ShaderMaterial = _team_hls_materials[team_color] as ShaderMaterial
		if mat != null:
			mat.set_shader_parameter("target_hue", h_val)
			mat.set_shader_parameter("sat_scale", sat_sc)
			mat.set_shader_parameter("light_bias", l_bias)


# @orig_method: 0x008D5617 / 0x00A32B90 CWriteRLEModifyHLS (ca_part2.c:118353, 416337)
static func get_team_adjust_material(team_color: int) -> ShaderMaterial:
	if team_color == GameplayEnums.ETeamColor.TEAM_NONE:
		return null
	if _team_hls_materials.has(team_color):
		return _team_hls_materials[team_color] as ShaderMaterial
	var hue_norm: float = -1.0
	var sat_sc: float = 1.0
	var l_bias: float = 0.0
	if _runtime_team_hsl.has(team_color):
		var rt: Dictionary = _runtime_team_hsl[team_color] as Dictionary
		hue_norm = float(rt.get("h", 0.0))
		sat_sc = float(rt.get("sat_sc", 1.05))
		l_bias = float(rt.get("l_bias", 0.0))
	else:
		var hue_deg: float = -1.0
		match team_color:
			GameplayEnums.ETeamColor.TEAM_RED:
				hue_deg = 2.0
				sat_sc = 1.05
			GameplayEnums.ETeamColor.TEAM_BLUE:
				hue_deg = 216.0
				sat_sc = 1.05
			GameplayEnums.ETeamColor.TEAM_YELLOW:
				hue_deg = 48.0
				sat_sc = 1.08
				l_bias = 0.05
			GameplayEnums.ETeamColor.TEAM_GREEN:
				hue_deg = 128.0
				sat_sc = 1.02
			GameplayEnums.ETeamColor.TEAM_PURPLE:
				hue_deg = 276.0
				sat_sc = 1.02
			GameplayEnums.ETeamColor.TEAM_ORANGE:
				hue_deg = 26.0
				sat_sc = 1.08
				l_bias = 0.02
			GameplayEnums.ETeamColor.TEAM_PINK:
				hue_deg = 330.0
				sat_sc = 1.02
				l_bias = 0.04
			GameplayEnums.ETeamColor.TEAM_CYAN:
				hue_deg = 188.0
				sat_sc = 1.04
				l_bias = 0.02
			_:
				return null
		hue_norm = hue_deg / 360.0
	var mat := ShaderMaterial.new()
	mat.shader = _get_team_hls_shader()
	mat.set_shader_parameter("target_hue", hue_norm)
	mat.set_shader_parameter("sat_scale", sat_sc)
	mat.set_shader_parameter("light_bias", l_bias)
	_team_hls_materials[team_color] = mat
	return mat


static func clear_shared_materials() -> void:
	_team_hls_materials.clear()
	_runtime_team_hsl.clear()
	_team_hls_shader = null


static func get_team_adjust_color(team_color: int) -> Color:
	if _runtime_team_hsl.has(team_color):
		var rt: Dictionary = _runtime_team_hsl[team_color] as Dictionary
		if rt.has("color") and rt["color"] is Color:
			return rt["color"] as Color
	match team_color:
		GameplayEnums.ETeamColor.TEAM_RED:
			return Color(0.96, 0.22, 0.22)
		GameplayEnums.ETeamColor.TEAM_BLUE:
			return Color(0.20, 0.50, 0.98)
		GameplayEnums.ETeamColor.TEAM_YELLOW:
			return Color(0.98, 0.84, 0.16)
		GameplayEnums.ETeamColor.TEAM_GREEN:
			return Color(0.22, 0.82, 0.30)
		GameplayEnums.ETeamColor.TEAM_PURPLE:
			return Color(0.68, 0.30, 0.94)
		GameplayEnums.ETeamColor.TEAM_ORANGE:
			return Color(0.98, 0.54, 0.14)
		GameplayEnums.ETeamColor.TEAM_PINK:
			return Color(0.98, 0.44, 0.74)
		GameplayEnums.ETeamColor.TEAM_CYAN:
			return Color(0.20, 0.86, 0.96)
		_:
			return Color.WHITE


# @orig_method: 0x005C9FF4 CGOTAvatar::ShouldApplyTeamColor (ca_part1.c:380194-380262)
static func should_apply_team_color(state_idx: int, custom_state: String = "") -> bool:
	if state_idx == GOBomber.STATE_DIE or state_idx == GOBomber.STATE_FAINT:
		return false
	if not custom_state.is_empty():
		var low: String = custom_state.to_lower()
		if ("ghost" in low) or ("hedgehog" in low) or ("die" in low) or ("faint" in low):
			return false
	return true


func _ready() -> void:
	super._ready()
	_ensure_layer_nodes()


func _ensure_layer_nodes() -> void:
	if _layers_initialized:
		return
	_layers_initialized = true
	centered = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	texture = null

	# Exact C CGOBomber::Draw (sub_5A700B) painter's order (all children z_index = 0 -> zero Z-bleed!):
	# 1. Ground shadow (fx/Shadow/Shadow — verified on Drive)
	_shadow_sprite = _make_layer_sprite()

	# 2. Held CGOFieldItem (sub_59900F @ 0x005A7112 when emotion_block_flag && held_item_template != "")
	_held_item_sprite = _make_layer_sprite()

	# 3. Absorbed CGOFieldItem drawn behind body (byte_E2E8E8 == 1 @ 0x005A71B0)
	_absorbed_item_back_sprite = _make_layer_sprite()

	# 4. Mounted Ship drawn behind rider body (CGOBomber::DrawShip sub_59923A @ L349958-349993)
	_ship_back_sprite = _make_layer_sprite()

	# 5. Back-side CharDeco + CharDecoAdj (sub_5A15BF @ 0x005A1A74)
	_back_deco_sprites.clear()
	_back_deco_adj_sprites.clear()
	for _di in range(CHAR_DECO_KEYS.size()):
		_back_deco_sprites.append(_make_layer_sprite())
		_back_deco_adj_sprites.append(_make_layer_sprite())
	_back_deco_sprite = _back_deco_sprites[0]
	_back_deco_adj_sprite = _back_deco_adj_sprites[0]

	# 6. 13-slot CGOAvatar composite (slots 0..12, each Static then Adjust)
	_avatar_static_sprites.clear()
	_avatar_adjust_sprites.clear()
	for _slot_i in range(GOAvatar.AVATAR_SLOT_COUNT):
		var sp_static: Sprite2D = _make_layer_sprite()
		var sp_adjust: Sprite2D = _make_layer_sprite()
		_avatar_static_sprites.append(sp_static)
		_avatar_adjust_sprites.append(sp_adjust)

	_cloth_sprite = _avatar_static_sprites[GOAvatar.SLOT_CLOTH_ACC]
	_face_sprite = _avatar_static_sprites[GOAvatar.SLOT_EYE_ACC]
	_head_sprite = _avatar_static_sprites[GOAvatar.SLOT_FACE_ACC]

	# 6b. CGOEmotionActor override (replaces 13-slot CGOAvatar when active & unmounted, z_index = 0)
	_emotion_static_sprite = _make_layer_sprite()
	_emotion_adjust_sprite = _make_layer_sprite()

	# 7. Front-side CharDeco + CharDecoAdj (sub_5A15BF @ 0x005A1A8C)
	_front_deco_sprites.clear()
	_front_deco_adj_sprites.clear()
	for _di in range(CHAR_DECO_KEYS.size()):
		_front_deco_sprites.append(_make_layer_sprite())
		_front_deco_adj_sprites.append(_make_layer_sprite())
	_front_deco_sprite = _front_deco_sprites[0]
	_front_deco_adj_sprite = _front_deco_adj_sprites[0]

	# 7b. Mounted Ship drawn in front of rider body when is_double_mode (sub_4C6FD5 / sub_59923A @ ca.exe.c:349992)
	_ship_front_sprite = _make_layer_sprite()

	# 8. Water bubble (m_goBubble = Bomb/Bubble, 0x005A0F21) + Bomb/Help (0x00574370)
	_bubble_sprite = _make_layer_sprite()
	_bubble_help_sprite = _make_layer_sprite()

	# 9. Shields (Item/ShieldOn, ShieldFlash, TeamShieldOn, TeamShieldFlash) + Layer 7 CGOGinsengEffect (this+3352)
	_shield_sprite = _make_layer_sprite()
	_ginseng_sprite = _make_layer_sprite()

	# 10. BlackDevilEffect & attached GOBomberEffects container
	_curse_sprite = _make_layer_sprite()
	_attached_fx_holder = Node2D.new()
	_attached_fx_holder.z_index = 0
	add_child(_attached_fx_holder)

	# 11. Absorbed CGOFieldItem drawn in front of body (byte_E2E8E8 == 0 @ 0x005A7544)
	_absorbed_item_front_sprite = _make_layer_sprite()

	# 9. Overhead icons, mode overlays, boss gauge, CGOGameBomber indicator, CGOElecDisplay (this+6868, sub_44F2A5)
	_overhead_icon_sprite = _make_layer_sprite()
	_mode_overlay_sprite = _make_layer_sprite()
	_boss_gauge_sprite = _make_layer_sprite()
	_overhead_indicator_sprite = _make_layer_sprite()
	_elec_display_sprite = _make_layer_sprite()
	_elec_display_label = Label.new()
	_elec_display_label.visible = false
	_elec_display_label.z_index = 0
	_elec_display_label.clip_text = true
	_elec_display_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_elec_display_label.add_theme_font_size_override("font_size", 11)
	_elec_display_label.add_theme_constant_override("outline_size", 2)
	add_child(_elec_display_label)

	# 10. GOIdTag player nickname label (CGOGameId sub_5B273E/sub_5B27C6: centered above head at x=+20, y=-75/-95)
	_id_tag_label = Label.new()
	_id_tag_label.visible = false
	_id_tag_label.z_index = 0
	_id_tag_label.position = Vector2(-36.0, -75.0)
	_id_tag_label.size = Vector2(112.0, 16.0)
	_id_tag_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_id_tag_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_id_tag_label.add_theme_font_size_override("font_size", 11)
	_id_tag_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	_id_tag_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0))
	_id_tag_label.add_theme_constant_override("outline_size", 2)
	add_child(_id_tag_label)

	# 11. Chat balloon & text
	_chat_balloon_sprite = _make_layer_sprite()
	_chat_label = Label.new()
	_chat_label.visible = false
	_chat_label.z_index = 0
	_chat_label.position = Vector2(-40.0, -72.0)
	_chat_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_chat_label)


func _make_layer_sprite(parent_node: Node = null) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.centered = false
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.visible = false
	sp.z_index = 0
	if parent_node != null:
		parent_node.add_child(sp)
	else:
		add_child(sp)
	return sp


func bind_bomber(bomber: GOBomberBase, db: CatalogDB) -> void:
	_ensure_layer_nodes()
	sim_bomber = bomber
	bound_bubble = null
	bound_id_tag = null
	_last_shield_tpl = ""
	_last_shadow_loaded = false
	bind(bomber, db)
	texture = null


# @orig_method: 0x005A700B CGOBomber::Draw
# @orig_method: 0x005AFA39 CGOGameBomber::Draw
func sync_from_sim(elapsed_ms: int) -> void:
	_ensure_layer_nodes()
	texture = null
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
	# @c_ref: 0x00599864 + 0x005BFE05 (ca_part1.c:346297..346490) — diving unmounted on water ground
	if is_water_stealth:
		if not is_ally_of_local_viewer:
			visible = false
			_hide_aux_layers()
			return
		alpha_val *= (128.0 / 255.0)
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

	var custom_st: String = str(rs.get("custom_state_name", ""))
	var apply_team: bool = bool(rs.get("team_color_allowed", true)) and should_apply_team_color(bomber.state, custom_st)
	var team_mat: ShaderMaterial = get_team_adjust_material(bomber.team_color) if apply_team else null

	var emo_block: bool = bool(rs.get("emotion_block_flag", bomber.emotion_block_flag))
	_cur_avatar_alpha_override = clampf(float(rs.get("avatar_alpha_override", 255)) / 255.0, 0.0, 1.0)

	if portrait_mode:
		z_index = 0
		_hide_aux_layers()
		_sync_locked_in_metrics(bomber, rs)
		if _sync_emotion_sprites(bomber, rs, team_mat):
			_hide_avatar_13_slots()
			_hide_char_deco_sprites()
		else:
			if not emo_block:
				_sync_char_deco_sprites(rs, team_mat)
			else:
				_hide_char_deco_sprites()
			_sync_avatar_13_slots(bomber, rs, team_mat)
		return

	# Layer 1: Ground shadow (stays anchored at floor while jumping)
	_sync_shadow_sprite(rs, jump_z)

	# Layer 2 & 3 & 11: Held item (0x005A7112) & Absorbed item behind/front (0x005A71B0 / 0x005A7544)
	_sync_held_item_sprite(rs)
	_sync_absorbed_item_sprites(rs)

	# Layer 4: Mounted ship drawn behind rider body (sub_5A700B / sub_59923A)
	_sync_ship_sprite(bomber, jump_z)

	_sync_locked_in_metrics(bomber, rs)

	# Layer 5, 6 & 7: sub_5A15BF returns early on emotion_active (L56) and skips CGOCharDecoratorSet on emotion_block_flag (L128).
	if _sync_emotion_sprites(bomber, rs, team_mat):
		_hide_avatar_13_slots()
		_hide_char_deco_sprites()
	else:
		if emo_block:
			_hide_char_deco_sprites()
		else:
			_sync_char_deco_sprites(rs, team_mat)
		_sync_avatar_13_slots(bomber, rs, team_mat)

	if (_cur_is_dead or bomber.state == GOBomber.STATE_DIE) and not has_visible_avatar_sprite() and not has_visible_emotion_sprite():
		_hide_aux_layers()
		return

	# Layer 5: Water bubble (Bomb/Bubble driven by bound_bubble or bomber state)
	_sync_bubble_sprite(bomber, rs)

	# Layer 6: Shield / TeamShield
	_sync_shield_sprite()

	# Layer 7: CGOGinsengEffect (this+3352), BlackDevilEffect & attached GOBomberEffects
	_sync_ginseng_sprite(rs)
	_sync_curse_sprite()
	_sync_attached_bomber_effects()

	# Layer 9: Overhead icon, mode overlays, boss gauge, CGOGameBomber indicator, CGOElecDisplay (this+6868)
	_sync_overhead_icon_sprite()
	_sync_mode_overlay_sprite()
	_sync_overhead_indicator_sprite()
	_sync_elec_display(rs)

	# Layer 10: GOIdTag nickname
	_sync_id_tag(bomber)

	# Layer 11: Chat balloon
	_sync_chat_balloon(rs)


func has_visible_avatar_sprite() -> bool:
	for sp_s: Sprite2D in _avatar_static_sprites:
		if sp_s != null and sp_s.visible and sp_s.texture != null:
			return true
	for sp_a: Sprite2D in _avatar_adjust_sprites:
		if sp_a != null and sp_a.visible and sp_a.texture != null:
			return true
	return false


func has_visible_emotion_sprite() -> bool:
	if _emotion_static_sprite != null and _emotion_static_sprite.visible and _emotion_static_sprite.texture != null:
		return true
	if _emotion_adjust_sprite != null and _emotion_adjust_sprite.visible and _emotion_adjust_sprite.texture != null:
		return true
	return false


func _sync_shadow_sprite(rs: Dictionary, jump_z: int) -> void:
	if _shadow_sprite == null:
		return
	var show_shadow: bool = bool(rs.get("shadow_visible", not _cur_is_dead))
	if _cur_is_dead or not show_shadow or catalog == null:
		_shadow_sprite.visible = false
		return
	if not _last_shadow_loaded:
		_last_shadow_loaded = true
		var svis: Dictionary = catalog.get_sprite_frame_direct("Shadow/Shadow", 0)
		if svis.is_empty() or svis.get("texture", null) == null:
			svis = catalog.get_default_visual("Shadow/Shadow", "Default")
		if not svis.is_empty() and svis.get("texture", null) != null:
			_shadow_sprite.texture = svis.get("texture", null) as Texture2D
			_shadow_sprite.offset = svis.get("offset", Vector2.ZERO) as Vector2
		else:
			_shadow_sprite.texture = null
	_shadow_sprite.position = Vector2(0.0, float(jump_z))
	_shadow_sprite.modulate.a = float(rs.get("shadow_alpha", 1.0)) * 0.5
	_shadow_sprite.visible = (_shadow_sprite.texture != null)


func _sync_ship_sprite(bomber: GOBomber, jump_z: int) -> void:
	if _ship_back_sprite == null:
		return
	_ship_back_sprite.visible = false
	if _ship_front_sprite != null:
		_ship_front_sprite.visible = false
	if _cur_is_dead or not bomber.is_mounted_ship or bomber.ship == null or not bomber.ship.is_valid or catalog == null:
		return
	if not bomber.is_ship_blink_visible():
		return
	var ship: GOShip = bomber.ship
	if ship._template_states.is_empty() and not ship.template_name.is_empty():
		catalog.bind_game_object(ship, ship.template_name)
	var vis: Dictionary = catalog.get_frame_visual(ship.template_name, ship.state, ship.anim_index)
	if vis.is_empty() or vis.get("texture", null) == null:
		vis = catalog.get_default_visual(ship.template_name, "Default")
	var tex: Texture2D = vis.get("texture", null) as Texture2D
	if tex == null:
		return
	var target_sp: Sprite2D = _ship_front_sprite if (ship.is_double_mode and _ship_front_sprite != null) else _ship_back_sprite
	target_sp.texture = tex
	target_sp.offset = vis.get("offset", Vector2.ZERO) as Vector2
	target_sp.position = Vector2(float(ship.pos_x - bomber.pos_x), float(ship.pos_y - bomber.pos_y + jump_z))
	target_sp.visible = true


const SINGLE_BODY_AVATAR_STATES: Array[int] = [
	GOBomber.STATE_DIE,
	GOBomber.STATE_FAINT,
	GOBomber.STATE_LOCKED_IN,
	GOBomber.STATE_GHOST_APPEAR,
	GOBomber.STATE_GHOST_WALK_BASE,
	GOBomber.STATE_GHOST_WALK_BASE + 1,
	GOBomber.STATE_GHOST_WALK_BASE + 2,
	GOBomber.STATE_GHOST_WALK_BASE + 3,
]


func _is_front_display_state(bomber: GOBomber) -> bool:
	return portrait_mode or (
		bomber.state == GOBomber.STATE_BLINK
		or bomber.state == GOBomber.STATE_HURRAH
		or bomber.state == GOBomber.STATE_STOP_BASE + GOBomberBase.DIR_DOWN
	)


static func _sprite_rel_is_single_body(sprite_rel: String) -> bool:
	if sprite_rel.is_empty():
		return false
	return (
		sprite_rel.find("Die") != -1
		or sprite_rel.find("Faint") != -1
		or sprite_rel.find("Locking") != -1
		or sprite_rel.find("Ghost") != -1
		or sprite_rel.find("Hedgehog") != -1
	)


static func _is_avatar_deco_tpl(tpl: String) -> bool:
	var low: String = tpl.replace("\\", "/").to_lower()
	return low.begins_with("avatardeco/") or low.find("/avatardeco/") != -1


# @orig_method: 0x00574463 CGOBubble::Draw (ca_part1.c:307105-307134)
static func compute_bubble_alpha(bubble_state: int, bubble_anim_counter: int) -> float:
	if bubble_state == 1 or bubble_state == 2:
		return 196.0 / 256.0
	var alpha_256: int = 128
	if bubble_anim_counter > 150:
		alpha_256 = mini(256, 128 + int(110 * (bubble_anim_counter - 150) / 50))
	return float(alpha_256) / 256.0


# @orig_method: 0x00596F58 CGOBomber::DrawLockedIn (ca_part1.c:338041-338058)
static func compute_locked_in_bob_offset(locked_counter: int, bubble_anim_index: int, bubble_state0_frame_count: int) -> Vector2i:
	if bubble_state0_frame_count > 1 and bubble_anim_index < bubble_state0_frame_count - 1:
		return Vector2i.ZERO
	var lc: int = maxi(locked_counter, 0)
	var v5: int = int((lc % 60) / 5)
	var v30: int = (9 - v5) if v5 > 5 else (v5 - 3)
	var v6: int = int((lc % 30) / 5)
	var v7: int = (4 - v6) if v6 > 2 else (v6 - 1)
	return Vector2i(v7, v30)


# @orig_method: 0x00596F58 CGOBomber::DrawLockedIn (ca_part1.c:338036-338037)
static func compute_locked_in_frame_index(locked_counter: int, state_frame_count: int) -> int:
	if state_frame_count <= 1:
		return 0
	return int((maxi(locked_counter, 0) % 8) / 4) % state_frame_count


func _resolve_bubble_state0_frame_count(rs: Dictionary) -> int:
	if bound_bubble != null and bound_bubble.is_valid and not bound_bubble._template_states.is_empty():
		var st0: Variant = bound_bubble._template_states[0]
		if st0 is Dictionary:
			return ((st0 as Dictionary).get("frames", []) as Array).size()
	if catalog != null:
		var btpl: String = bound_bubble.template_name if (bound_bubble != null and bound_bubble.is_valid and not bound_bubble.template_name.is_empty()) else str(rs.get("bubble_template", "Bomb/Bubble"))
		var entry: Dictionary = catalog.get_by_name(btpl)
		var states: Array = entry.get("states", []) as Array
		if not states.is_empty() and states[0] is Dictionary:
			return ((states[0] as Dictionary).get("frames", []) as Array).size()
		var fc: int = catalog.get_sprite_frame_count("Bomb/Bubble00")
		if fc > 0:
			return fc
	return 0


func _sync_locked_in_metrics(bomber: GOBomber, rs: Dictionary) -> void:
	_cur_locked_bob = Vector2i.ZERO
	_cur_locked_in_cnt = maxi(int(rs.get("locked_in_ticks", 0)), bomber.anim_counter)
	var has_lock_bubble: bool = bomber.is_trapped or (bound_bubble != null and bound_bubble.is_valid and bound_bubble.state == 0)
	_cur_apply_locked_squish = (bomber.state == GOBomber.STATE_LOCKED_IN) and (not _cur_is_dead) and has_lock_bubble
	if not _cur_apply_locked_squish:
		return
	var bidx: int = bound_bubble.anim_index if (bound_bubble != null and bound_bubble.is_valid) else int(rs.get("bubble_anim_index", 0))
	var b_fc: int = _resolve_bubble_state0_frame_count(rs)
	_cur_locked_bob = compute_locked_in_bob_offset(_cur_locked_in_cnt, bidx, b_fc)


func _resolve_slot_visual_pair(
	bomber: GOBomber,
	slot_i: int,
	slot_tpl: String,
	custom_st: String,
	face_name: String,
	allow_display_deco: bool,
	fallback_base_tpl: String = ""
) -> Dictionary:
	if slot_tpl.is_empty():
		return {}
	if slot_tpl.begins_with("Character/"):
		var anim_idx: int = bomber.anim_index
		if bomber.state == GOBomber.STATE_LOCKED_IN and custom_st.is_empty() and catalog != null:
			var centry: Dictionary = catalog.get_by_name(slot_tpl)
			var cstates: Array = centry.get("states", []) as Array
			if GOBomber.STATE_LOCKED_IN < cstates.size() and cstates[GOBomber.STATE_LOCKED_IN] is Dictionary:
				var cframes: Array = (cstates[GOBomber.STATE_LOCKED_IN] as Dictionary).get("frames", []) as Array
				anim_idx = compute_locked_in_frame_index(_cur_locked_in_cnt, cframes.size())
		return catalog.get_character_layer_visuals(slot_tpl, bomber.state, anim_idx, custom_st, _cur_anim_tick)

	var is_deco: bool = _is_avatar_deco_tpl(slot_tpl)
	var base_fb: String = bomber.avatar_base_paths[slot_i] if slot_i < bomber.avatar_base_paths.size() else ""
	if base_fb.is_empty() and slot_i == GOAvatar.SLOT_BASE_A:
		base_fb = fallback_base_tpl

	if is_deco and not allow_display_deco and not catalog.has_avatar_deco_object_state(slot_tpl, bomber.state):
		if base_fb.is_empty():
			return {}
		if base_fb.begins_with("Character/"):
			return catalog.get_character_layer_visuals(base_fb, bomber.state, bomber.anim_index, custom_st, _cur_anim_tick)
		return catalog.get_avatar_deco_layer_visuals(base_fb, face_name, _cur_anim_tick, bomber.state, bomber.anim_index, fallback_base_tpl)

	var deco_vis: Dictionary = catalog.get_avatar_deco_layer_visuals(slot_tpl, face_name, _cur_anim_tick, bomber.state, bomber.anim_index, base_fb if base_fb.begins_with("Character/") else fallback_base_tpl)
	if is_deco and not allow_display_deco and not bool(deco_vis.get("matched_object_state", false)):
		if base_fb.is_empty():
			return {}
		if base_fb.begins_with("Character/"):
			return catalog.get_character_layer_visuals(base_fb, bomber.state, bomber.anim_index, custom_st, _cur_anim_tick)
		return {}
	return deco_vis


func _apply_slot_sprites(slot_i: int, vis_pair: Dictionary, team_mat: ShaderMaterial) -> bool:
	var sp_static: Sprite2D = _avatar_static_sprites[slot_i]
	var sp_adjust: Sprite2D = _avatar_adjust_sprites[slot_i]
	if vis_pair.is_empty():
		if sp_static != null:
			sp_static.texture = null
			sp_static.visible = false
		if sp_adjust != null:
			sp_adjust.texture = null
			sp_adjust.visible = false
		return false

	var vis_s: Dictionary = vis_pair.get("static", {}) as Dictionary
	var vis_a: Dictionary = vis_pair.get("adjust", {}) as Dictionary
	var tex_s: Texture2D = vis_s.get("texture", null) as Texture2D
	var tex_a: Texture2D = vis_a.get("texture", null) as Texture2D

	var squish_scale: Vector2 = Vector2(0.85, 0.85) if _cur_apply_locked_squish else Vector2.ONE
	var squish_pos: Vector2 = Vector2(3.0 + float(_cur_locked_bob.x), -5.0 + float(_cur_locked_bob.y)) if _cur_apply_locked_squish else Vector2.ZERO

	var avatar_mod := Color(1.0, 1.0, 1.0, _cur_avatar_alpha_override)
	if sp_static != null:
		sp_static.texture = tex_s
		sp_static.offset = vis_s.get("offset", Vector2.ZERO) as Vector2 if tex_s != null else Vector2.ZERO
		sp_static.scale = squish_scale
		sp_static.position = squish_pos
		sp_static.modulate = avatar_mod
		sp_static.material = null
		sp_static.visible = (tex_s != null)

	if sp_adjust != null:
		sp_adjust.texture = tex_a
		sp_adjust.offset = vis_a.get("offset", Vector2.ZERO) as Vector2 if tex_a != null else Vector2.ZERO
		sp_adjust.scale = squish_scale
		sp_adjust.position = squish_pos
		sp_adjust.modulate = avatar_mod
		sp_adjust.material = team_mat
		sp_adjust.visible = (tex_a != null)

	return (tex_s != null) or (tex_a != null)


# @orig_method: 0x005C9FF4 CGOTAvatar::Draw (single-body non-composite states & 13-slot composite)
func _sync_avatar_13_slots(bomber: GOBomber, rs: Dictionary, team_mat: ShaderMaterial) -> void:
	if catalog == null:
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
	var allow_display_deco: bool = _is_front_display_state(bomber)

	var base_a_tpl: String = str(slots[GOAvatar.SLOT_BASE_A]) if GOAvatar.SLOT_BASE_A < slots.size() else ""
	if base_a_tpl.is_empty():
		base_a_tpl = fallback_tpl

	# Resolve SLOT_BASE_A (slot 0) first to inspect resolved sprite_static for single-body states (sub_5C9FF4).
	var vis_pair_0: Dictionary = _resolve_slot_visual_pair(bomber, GOAvatar.SLOT_BASE_A, base_a_tpl, custom_st, face_name, allow_display_deco, fallback_tpl)
	var slot0_sprite_static: String = str(vis_pair_0.get("sprite_static", ""))
	var hide_costumes: bool = bool(rs.get("hide_costumes", false)) or bomber.should_hide_costumes()
	var single_body_only: bool = hide_costumes or SINGLE_BODY_AVATAR_STATES.has(bomber.state) or _sprite_rel_is_single_body(slot0_sprite_static)
	_apply_slot_sprites(GOAvatar.SLOT_BASE_A, vis_pair_0, team_mat)

	for slot_i in range(1, GOAvatar.AVATAR_SLOT_COUNT):
		if single_body_only:
			_apply_slot_sprites(slot_i, {}, team_mat)
			continue
		var slot_tpl: String = str(slots[slot_i]) if slot_i < slots.size() else ""
		var vis_pair: Dictionary = _resolve_slot_visual_pair(bomber, slot_i, slot_tpl, custom_st, face_name, allow_display_deco)
		_apply_slot_sprites(slot_i, vis_pair, team_mat)


func _hide_avatar_13_slots() -> void:
	for i in range(GOAvatar.AVATAR_SLOT_COUNT):
		if i < _avatar_static_sprites.size() and _avatar_static_sprites[i] != null:
			_avatar_static_sprites[i].texture = null
			_avatar_static_sprites[i].scale = Vector2.ONE
			_avatar_static_sprites[i].position = Vector2.ZERO
			_avatar_static_sprites[i].visible = false
		if i < _avatar_adjust_sprites.size() and _avatar_adjust_sprites[i] != null:
			_avatar_adjust_sprites[i].texture = null
			_avatar_adjust_sprites[i].scale = Vector2.ONE
			_avatar_adjust_sprites[i].position = Vector2.ZERO
			_avatar_adjust_sprites[i].visible = false


func _hide_emotion_sprites() -> void:
	for sp in [_emotion_static_sprite, _emotion_adjust_sprite]:
		if sp != null:
			sp.texture = null
			sp.material = null
			sp.scale = Vector2.ONE
			sp.position = Vector2.ZERO
			sp.visible = false


# Shared 2-layer emotion visual lookup (EmoTEObjectTable + Drive emote/Character 685 Static/Adjust pairs).
static func resolve_emotion_visual_pair(p_catalog: CatalogDB, emo_tpl: String, emo_idx: int) -> Dictionary:
	if p_catalog == null or emo_tpl.is_empty():
		return {}
	var vis_s: Dictionary = {}
	var vis_a: Dictionary = {}
	var matched_static: String = ""

	# 1. Try EmoTEObjectTable entry via CatalogDB (exact template name).
	var obj_vis: Dictionary = p_catalog.get_frame_visual(emo_tpl, 0, emo_idx)
	if not obj_vis.is_empty() and obj_vis.get("texture", null) != null:
		vis_s = obj_vis
		var entry: Dictionary = p_catalog.get_by_name(emo_tpl)
		var states: Array = entry.get("states", []) as Array
		if not states.is_empty() and states[0] is Dictionary:
			var srel: String = str((states[0] as Dictionary).get("sprite", ""))
			matched_static = srel
			var arel: String = CatalogDB.derive_adjust_sprite_rel(srel)
			if not arel.is_empty() and p_catalog.has_sprite(arel):
				var acnt: int = p_catalog.get_sprite_frame_count(arel)
				if acnt > 0:
					vis_a = p_catalog.get_sprite_frame_direct(arel, posmod(emo_idx, acnt))

	# 2. Direct emote/Character folder lookup (handles Cxx-Emotion* dash and Cxx_EmotionH041* underscore).
	if vis_s.get("texture", null) == null and vis_a.get("texture", null) == null:
		var base_rel: String = CatalogDB._strip_archive_prefix(emo_tpl)
		var dash_rel: String = base_rel.replace("_Emotion", "-Emotion")
		var static_cands: Array[String] = [
			"emote/" + dash_rel + "LayerStatic",
			"emote/" + base_rel + "LayerStatic",
			"emote/" + dash_rel,
			"emote/" + base_rel,
			dash_rel + "LayerStatic",
			base_rel + "LayerStatic",
			dash_rel,
			base_rel,
		]
		for sc: String in static_cands:
			if p_catalog.has_sprite(sc):
				matched_static = sc
				break
		if not matched_static.is_empty():
			var fcnt: int = p_catalog.get_sprite_frame_count(matched_static)
			var fi: int = posmod(emo_idx, maxi(fcnt, 1))
			vis_s = p_catalog.get_sprite_frame_direct(matched_static, fi)
			var adj_rel: String = CatalogDB.derive_adjust_sprite_rel(matched_static)
			if adj_rel.is_empty():
				adj_rel = matched_static + "LayerAdjust"
			if p_catalog.has_sprite(adj_rel):
				var acnt2: int = p_catalog.get_sprite_frame_count(adj_rel)
				if acnt2 > 0:
					vis_a = p_catalog.get_sprite_frame_direct(adj_rel, posmod(fi, acnt2))

	return {
		"static": vis_s,
		"adjust": vis_a,
		"matched_static": matched_static,
	}


# Shared CAImageLib 2-layer emotion resource lookup for UI slots & CAAvatarRenderer (sub_64FB34 / emote/Character/).
static func resolve_emotion_resource_pair(p_img_lib: CAImageLib, emo_tpl: String) -> Dictionary:
	if p_img_lib == null or emo_tpl.is_empty():
		return {}
	var base_rel: String = CatalogDB._strip_archive_prefix(emo_tpl)
	var dash_rel: String = base_rel.replace("_Emotion", "-Emotion")
	var static_cands: Array[String] = [
		"emote/" + dash_rel + "LayerStatic",
		"emote/" + base_rel + "LayerStatic",
		dash_rel + "LayerStatic",
		base_rel + "LayerStatic",
		"emote/" + dash_rel,
		"emote/" + base_rel,
		dash_rel,
		base_rel,
	]
	var adj_cands: Array[String] = [
		"emote/" + dash_rel + "LayerAdjust",
		"emote/" + base_rel + "LayerAdjust",
		dash_rel + "LayerAdjust",
		base_rel + "LayerAdjust",
	]
	var res_s: CAImageResource = p_img_lib.load_sprite_candidates(static_cands)
	var res_a: CAImageResource = null
	if res_s != null and res_s.is_valid():
		var derived: String = CatalogDB.derive_adjust_sprite_rel(res_s.resource_path)
		if not derived.is_empty():
			adj_cands.push_front(derived)
	res_a = p_img_lib.load_sprite_candidates(adj_cands)
	return {
		"static": res_s,
		"adjust": res_a,
	}


# @orig_method: 0x005A700B CGOBomber::Draw (code_0166.c:175-195)
# @orig_method: 0x005ABB87 CGOEmotionActor::Draw
func _sync_emotion_sprites(bomber: GOBomber, rs: Dictionary, team_mat: ShaderMaterial) -> bool:
	if _cur_is_mounted:
		if bomber != null and bomber.is_emotion_active():
			bomber.stop_emotion()
		_hide_emotion_sprites()
		return false
	# sub_5A700B checks hide_costumes/single-body (this[381]+38) and trapped/locked-in (this+595) BEFORE sub_5ABA84(this+605).
	var hide_costumes: bool = bool(rs.get("hide_costumes", false)) or (bomber != null and bomber.should_hide_costumes())
	var emo_block: bool = bool(rs.get("emotion_block_flag", bomber != null and bomber.emotion_block_flag))
	if _cur_is_dead or _cur_is_trapped or hide_costumes or emo_block:
		_hide_emotion_sprites()
		return false
	if not bool(rs.get("emotion_active", false)) or catalog == null:
		_hide_emotion_sprites()
		return false
	var emo_tpl: String = str(rs.get("emotion_template", ""))
	if emo_tpl.is_empty():
		_hide_emotion_sprites()
		return false
	var emo_idx: int = maxi(int(rs.get("emotion_anim_index", 0)), 0)
	var pair: Dictionary = resolve_emotion_visual_pair(catalog, emo_tpl, emo_idx)
	var vis_s: Dictionary = pair.get("static", {}) as Dictionary
	var vis_a: Dictionary = pair.get("adjust", {}) as Dictionary
	var tex_s: Texture2D = vis_s.get("texture", null) as Texture2D
	var tex_a: Texture2D = vis_a.get("texture", null) as Texture2D
	if tex_s == null and tex_a == null:
		_hide_emotion_sprites()
		return false

	var squish_scale: Vector2 = Vector2(0.85, 0.85) if _cur_apply_locked_squish else Vector2.ONE
	var squish_pos: Vector2 = Vector2(3.0 + float(_cur_locked_bob.x), -5.0 + float(_cur_locked_bob.y)) if _cur_apply_locked_squish else Vector2.ZERO
	var avatar_mod := Color(1.0, 1.0, 1.0, _cur_avatar_alpha_override)
	if _emotion_static_sprite != null:
		_emotion_static_sprite.texture = tex_s
		_emotion_static_sprite.offset = vis_s.get("offset", Vector2.ZERO) as Vector2 if tex_s != null else Vector2.ZERO
		_emotion_static_sprite.scale = squish_scale
		_emotion_static_sprite.position = squish_pos
		_emotion_static_sprite.modulate = avatar_mod
		_emotion_static_sprite.material = null
		_emotion_static_sprite.visible = (tex_s != null)
	if _emotion_adjust_sprite != null:
		_emotion_adjust_sprite.texture = tex_a
		_emotion_adjust_sprite.offset = vis_a.get("offset", Vector2.ZERO) as Vector2 if tex_a != null else Vector2.ZERO
		_emotion_adjust_sprite.scale = squish_scale
		_emotion_adjust_sprite.position = squish_pos
		_emotion_adjust_sprite.modulate = avatar_mod
		_emotion_adjust_sprite.material = team_mat
		_emotion_adjust_sprite.visible = (tex_a != null)
	return true


func _resolve_field_item_visual(item_tpl: String, use_outlined: bool) -> Dictionary:
	if catalog == null or item_tpl.is_empty():
		return {}
	var vis: Dictionary = {}
	if use_outlined:
		vis = catalog.get_outlined_sprite_frame(item_tpl, 0, 0)
	if vis.is_empty() or vis.get("texture", null) == null:
		vis = catalog.get_frame_visual(item_tpl, 0, 0)
	if vis.is_empty() or vis.get("texture", null) == null:
		vis = catalog.get_default_visual(item_tpl, "Default")
	if vis.is_empty() or vis.get("texture", null) == null:
		vis = catalog.get_sprite_frame_direct(item_tpl, 0)
	return vis


func _reset_item_sprite(sp: Sprite2D) -> void:
	if sp == null:
		return
	sp.texture = null
	sp.offset = Vector2.ZERO
	sp.position = Vector2.ZERO
	sp.scale = Vector2.ONE
	sp.modulate = Color.WHITE
	sp.visible = false


# @orig_method: 0x0059900F CGOBomber::DrawHeldItem
func _sync_held_item_sprite(rs: Dictionary) -> void:
	_reset_item_sprite(_held_item_sprite)
	if _held_item_sprite == null or _cur_is_dead or catalog == null:
		return
	var d_v: Variant = rs.get("held_item_draw", {})
	if not (d_v is Dictionary):
		return
	var d: Dictionary = d_v as Dictionary
	if not bool(d.get("active", false)):
		return
	var item_tpl: String = str(d.get("template", ""))
	var vis: Dictionary = _resolve_field_item_visual(item_tpl, true)
	var tex: Texture2D = vis.get("texture", null) as Texture2D
	if tex == null:
		return
	var sc: float = float(d.get("scale", GOBomber.HELD_ITEM_SCALE))
	var alpha: float = clampf(float(d.get("alpha", GOBomber.HELD_ITEM_ALPHA)) / 255.0, 0.0, 1.0)
	_held_item_sprite.texture = tex
	_held_item_sprite.offset = vis.get("offset", Vector2.ZERO) as Vector2
	_held_item_sprite.position = Vector2(float(d.get("offset_x", GOBomber.HELD_ITEM_OFFSET_X)), float(d.get("offset_y", 0)))
	_held_item_sprite.scale = Vector2(sc, sc)
	_held_item_sprite.modulate = Color(1.0, 1.0, 1.0, alpha)
	_held_item_sprite.visible = true


# @orig_method: 0x005A700B CGOBomber::Draw (0x005A71B0..0x005A72AA, 0x005A7544..0x005A763E)
func _sync_absorbed_item_sprites(rs: Dictionary) -> void:
	_reset_item_sprite(_absorbed_item_back_sprite)
	_reset_item_sprite(_absorbed_item_front_sprite)
	if _cur_is_dead or catalog == null:
		return
	var d_v: Variant = rs.get("absorbed_item_draw", {})
	if not (d_v is Dictionary):
		return
	var d: Dictionary = d_v as Dictionary
	if not bool(d.get("active", false)) or not bool(d.get("valid", false)):
		return
	var item_tpl: String = str(d.get("template", ""))
	var vis: Dictionary = _resolve_field_item_visual(item_tpl, false)
	var tex: Texture2D = vis.get("texture", null) as Texture2D
	if tex == null:
		return
	var target: Sprite2D = _absorbed_item_back_sprite if bool(d.get("behind", true)) else _absorbed_item_front_sprite
	if target == null:
		return
	var sc: float = float(d.get("scale", 1.0))
	var alpha: float = clampf(float(d.get("alpha", 255)) / 255.0, 0.0, 1.0)
	target.texture = tex
	target.offset = vis.get("offset", Vector2.ZERO) as Vector2
	target.position = Vector2(float(d.get("offset_x", 0)), 0.0)
	target.scale = Vector2(sc, sc)
	target.modulate = Color(1.0, 1.0, 1.0, alpha)
	target.visible = true


func _hide_char_deco_sprites() -> void:
	for sp_arr in [_back_deco_sprites, _back_deco_adj_sprites, _front_deco_sprites, _front_deco_adj_sprites]:
		for sp: Sprite2D in sp_arr:
			if sp != null:
				sp.position = Vector2.ZERO
				sp.visible = false


static func _normalize_char_deco_key(tpl: String) -> String:
	var low: String = tpl.replace("\\", "/").strip_edges().to_lower()
	for pfx: String in ["charte/", "chardecoadj/", "chardeco/"]:
		if low.begins_with(pfx):
			low = low.substr(pfx.length())
	for suf: String in ["layerstatic", "layeradjust"]:
		if low.ends_with(suf):
			low = low.substr(0, low.length() - suf.length())
	low = low.replace("chardecoadj_", "chardeco_")
	for dsuf: String in ["left", "right", "down", "up"]:
		if low.ends_with(dsuf):
			low = low.substr(0, low.length() - dsuf.length())
			break
	return low


func _sync_char_deco_sprites(rs: Dictionary, team_mat: ShaderMaterial) -> void:
	_hide_char_deco_sprites()
	if _cur_is_dead or bool(rs.get("hide_costumes", false)) or _cur_loadout.is_empty() or catalog == null:
		return
	var dir_names: Array[String] = ["Left", "Up", "Right", "Down"]
	var face_name: String = dir_names[clampi(_cur_facing_dir, 0, 3)]
	var default_behind: bool = bool(rs.get("char_deco_behind", true))
	var dir_off_v: Variant = rs.get("char_deco_dir_offset", Vector2i.ZERO)
	var dir_off := Vector2(float((dir_off_v as Vector2i).x), float((dir_off_v as Vector2i).y)) if dir_off_v is Vector2i else Vector2.ZERO
	# @c_ref: 0x0059EA9D (0x0059EAF0..0x0059EB04) CGOCharDecoratorSet::SetAllPos(x, y - 25) when mounted on ship
	var mount_pos := Vector2(0.0, -25.0) if _cur_is_mounted else Vector2.ZERO
	var back_set_keys: Dictionary = {}
	for bd_v: Variant in (rs.get("char_deco_back_slots", []) as Array):
		if bd_v is GOCharDecorator:
			var bk: String = _normalize_char_deco_key((bd_v as GOCharDecorator).template_name)
			if not bk.is_empty():
				back_set_keys[bk] = true
	var front_set_keys: Dictionary = {}
	for fd_v: Variant in (rs.get("char_deco_front_slots", []) as Array):
		if fd_v is GOCharDecorator:
			var fk: String = _normalize_char_deco_key((fd_v as GOCharDecorator).template_name)
			if not fk.is_empty():
				front_set_keys[fk] = true
	var deco_mod := Color(1.0, 1.0, 1.0, _cur_avatar_alpha_override)
	for idx: int in range(CHAR_DECO_KEYS.size()):
		var slot_key: String = CHAR_DECO_KEYS[idx]
		var spec_v: Variant = _cur_loadout.get(slot_key, null)
		if not (spec_v is Dictionary):
			continue
		var deco_tpl: String = str((spec_v as Dictionary).get("resolved_template", (spec_v as Dictionary).get("template", "")))
		if deco_tpl.is_empty():
			continue
		var vis_pair: Dictionary = catalog.get_char_deco_layer_visuals(deco_tpl, face_name, _cur_anim_tick)
		if vis_pair.is_empty():
			vis_pair = catalog.get_avatar_deco_layer_visuals(deco_tpl, face_name, _cur_anim_tick)
		if vis_pair.is_empty():
			continue
		var norm_key: String = _normalize_char_deco_key(deco_tpl)
		var low_tpl: String = deco_tpl.replace("\\", "/").strip_edges().to_lower()
		if low_tpl.begins_with("charte/"):
			low_tpl = low_tpl.substr("charte/".length())
		var behind: bool = default_behind
		# C CGOCharDecorator::DrawBack/DrawFront (0x005A9601/0x005A96B1) checks state_entry+20 ('U' flag from 0x005C7F8E).
		if low_tpl.begins_with("chardeco/") or low_tpl.begins_with("chardecoadj/"):
			behind = not CosmeticRegistry.is_char_deco_front(deco_tpl, face_name)
			if front_set_keys.has(norm_key):
				behind = false
		elif front_set_keys.has(norm_key):
			behind = false
		elif back_set_keys.has(norm_key):
			behind = true
		var target_s: Sprite2D = _back_deco_sprites[idx] if behind else _front_deco_sprites[idx]
		var target_a: Sprite2D = _back_deco_adj_sprites[idx] if behind else _front_deco_adj_sprites[idx]

		var vis_s: Dictionary = vis_pair.get("static", {}) as Dictionary
		var tex_s: Texture2D = vis_s.get("texture", null) as Texture2D
		if target_s != null and tex_s != null:
			target_s.texture = tex_s
			target_s.offset = (vis_s.get("offset", Vector2.ZERO) as Vector2) + dir_off
			target_s.position = mount_pos
			target_s.modulate = deco_mod
			target_s.material = null
			target_s.visible = true

		var vis_a: Dictionary = vis_pair.get("adjust", {}) as Dictionary
		var tex_a: Texture2D = vis_a.get("texture", null) as Texture2D
		if target_a != null and tex_a != null:
			target_a.texture = tex_a
			target_a.offset = (vis_a.get("offset", Vector2.ZERO) as Vector2) + dir_off
			target_a.position = mount_pos
			target_a.modulate = deco_mod
			target_a.material = team_mat
			target_a.visible = true
	_back_deco_sprite = _back_deco_sprites[0]
	_back_deco_adj_sprite = _back_deco_adj_sprites[0]
	_front_deco_sprite = _front_deco_sprites[0]
	_front_deco_adj_sprite = _front_deco_adj_sprites[0]
	for idx_b: int in range(CHAR_DECO_KEYS.size()):
		if _back_deco_sprites[idx_b].visible:
			_back_deco_sprite = _back_deco_sprites[idx_b]
			_back_deco_adj_sprite = _back_deco_adj_sprites[idx_b]
			break
	for idx_f: int in range(CHAR_DECO_KEYS.size()):
		if _front_deco_sprites[idx_f].visible:
			_front_deco_sprite = _front_deco_sprites[idx_f]
			_front_deco_adj_sprite = _front_deco_adj_sprites[idx_f]
			break


func _sync_bubble_sprite(bomber: GOBomber, rs: Dictionary) -> void:
	if _bubble_sprite == null:
		return
	var use_bound: bool = (bound_bubble != null and bound_bubble.is_valid)
	var bound_exp: bool = use_bound and (bound_bubble.state == 1 or bound_bubble.state == 2)
	var show_bubble: bool = bound_exp or (not _cur_is_dead and (use_bound or bool(rs.get("bubble_visible", _cur_is_trapped and not _cur_is_dead))))
	if not show_bubble or catalog == null:
		_bubble_sprite.visible = false
		if _bubble_help_sprite != null:
			_bubble_help_sprite.visible = false
		return

	var btpl: String = bound_bubble.template_name if (use_bound and not bound_bubble.template_name.is_empty()) else str(rs.get("bubble_template", "Bomb/Bubble"))
	if use_bound and bound_bubble._template_states.is_empty() and not btpl.is_empty():
		catalog.bind_game_object(bound_bubble, btpl)
	elif not use_bound and bomber != null and bomber.bubble_fx != null and bomber.bubble_fx._template_states.is_empty() and not btpl.is_empty():
		catalog.bind_game_object(bomber.bubble_fx, btpl)

	var bst: int = bound_bubble.state if use_bound else int(rs.get("bubble_state", 0))
	var bidx: int = bound_bubble.anim_index if use_bound else int(rs.get("bubble_anim_index", 0))
	var bcnt: int = bound_bubble.anim_counter if use_bound else int(rs.get("bubble_anim_counter", 0))

	var vis: Dictionary = catalog.get_frame_visual(btpl, bst, bidx)
	if (vis.is_empty() or vis.get("texture", null) == null) and bst == 0:
		vis = catalog.get_frame_visual("Bubble/Bubble", bst, bidx)
	if (vis.is_empty() or vis.get("texture", null) == null) and bst == 0 and catalog.get_by_name(btpl).is_empty():
		var fc: int = catalog.get_sprite_frame_count("Bomb/Bubble00")
		if fc > 0:
			vis = catalog.get_sprite_frame_direct("Bomb/Bubble00", mini(maxi(bidx, 0), fc - 1))
	var tex: Texture2D = vis.get("texture", null) as Texture2D
	if tex == null:
		_bubble_sprite.visible = false
		if _bubble_help_sprite != null:
			_bubble_help_sprite.visible = false
		return

	_bubble_sprite.texture = tex
	_bubble_sprite.offset = vis.get("offset", Vector2.ZERO) as Vector2
	_bubble_sprite.position = Vector2(0.0, float(_cur_locked_bob.y)) if (bst == 0 and not _cur_is_dead) else Vector2.ZERO
	_bubble_sprite.modulate = Color(1.0, 1.0, 1.0, compute_bubble_alpha(bst, bcnt))
	_bubble_sprite.visible = true

	if _bubble_help_sprite != null:
		if bst != 0 or _cur_is_dead:
			_bubble_help_sprite.visible = false
		else:
			var help_idx: int = 0
			if use_bound and bound_bubble.help_fx != null:
				if bound_bubble.help_fx._template_states.is_empty():
					catalog.bind_game_object(bound_bubble.help_fx, "Bomb/Help")
				help_idx = bound_bubble.help_fx.anim_index
			var hvis: Dictionary = catalog.get_frame_visual("Bomb/Help", 0, help_idx)
			if hvis.is_empty() or hvis.get("texture", null) == null:
				# Verified Drive folder name is fx/Bomb/HELP! (uppercase + '!')
				var hfc: int = catalog.get_sprite_frame_count("Bomb/HELP!")
				if hfc > 0:
					hvis = catalog.get_sprite_frame_direct("Bomb/HELP!", posmod(int(_cur_anim_tick / 4), hfc))
			var htex: Texture2D = hvis.get("texture", null) as Texture2D
			if htex != null:
				_bubble_help_sprite.texture = htex
				_bubble_help_sprite.offset = hvis.get("offset", Vector2.ZERO) as Vector2
				_bubble_help_sprite.position = _bubble_sprite.position + Vector2(0.0, -40.0)
				_bubble_help_sprite.visible = true
			else:
				_bubble_help_sprite.visible = false


func _sync_shield_sprite() -> void:
	if _shield_sprite == null:
		return
	var shield_tpl: String = ""
	if _cur_team_shield:
		shield_tpl = "Item/TeamShieldFlash" if _cur_shield_flash else "Item/TeamShieldOn"
	elif _cur_shield_active:
		shield_tpl = "Item/ShieldFlash" if _cur_shield_flash else "Item/ShieldOn"
	if _cur_is_dead or shield_tpl.is_empty() or catalog == null:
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
		_shield_sprite.modulate = Color(1.0, 1.0, 1.0, 191.0 / 255.0) # sub_5A700B (ca.exe.c:350168..350197)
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


# @orig_method: 0x005A700B Layer 7 CGOGinsengEffect (this+3352) / 0x0051A530 CGinsengBodyEffect::Draw
func _sync_ginseng_sprite(rs: Dictionary) -> void:
	if _ginseng_sprite == null:
		return
	var gd_v: Variant = rs.get("ginseng_effect_draw", null)
	if _cur_is_dead or catalog == null or not (gd_v is Dictionary):
		_ginseng_sprite.visible = false
		return
	var gd: Dictionary = gd_v as Dictionary
	if not bool(gd.get("visible", false)):
		_ginseng_sprite.visible = false
		return
	var tpl: String = str(gd.get("template", ""))
	var sprite_tpl: String = str(gd.get("sprite_template", "Item/GinsengEffectOn"))
	var st_i: int = int(gd.get("state", 1))
	var fr_i: int = int(gd.get("anim_index", 0))
	var vis: Dictionary = catalog.get_frame_visual(tpl, st_i, fr_i) if not tpl.is_empty() else {}
	if vis.is_empty() or vis.get("texture", null) == null:
		var fc: int = catalog.get_sprite_frame_count(sprite_tpl)
		var fi: int = posmod(int(_cur_anim_tick / 3), maxi(fc, 1))
		vis = catalog.get_sprite_frame_direct(sprite_tpl, fi)
	var tex: Texture2D = vis.get("texture", null) as Texture2D
	if tex != null:
		_ginseng_sprite.texture = tex
		_ginseng_sprite.offset = vis.get("offset", Vector2.ZERO) as Vector2
		_ginseng_sprite.position = Vector2(0.0, float(int(gd.get("offset_y", 0))))
		_ginseng_sprite.visible = true
	else:
		_ginseng_sprite.visible = false


# @orig_method: 0x0044F2A5 CGOElecDisplay::Draw (CGOBomber+6868, Layer 9 LobbySquare LED marquee)
func _sync_elec_display(rs: Dictionary) -> void:
	if _elec_display_sprite == null or _elec_display_label == null:
		return
	var ed_v: Variant = rs.get("elec_display_draw", null)
	if _cur_is_dead or catalog == null or not (ed_v is Dictionary):
		_elec_display_sprite.visible = false
		_elec_display_label.visible = false
		return
	var ed: Dictionary = ed_v as Dictionary
	if not bool(ed.get("visible", false)):
		_elec_display_sprite.visible = false
		_elec_display_label.visible = false
		return
	var tpl: String = str(ed.get("template", "LobbySquare/ElecDisplay001"))
	var fi: int = int(ed.get("frame_index", 0))
	var vis: Dictionary = catalog.get_frame_visual(tpl, 0, fi)
	if vis.is_empty() or vis.get("texture", null) == null:
		vis = catalog.get_sprite_frame_direct(tpl, fi)
	var tex: Texture2D = vis.get("texture", null) as Texture2D
	if tex != null:
		_elec_display_sprite.texture = tex
		_elec_display_sprite.offset = vis.get("offset", Vector2.ZERO) as Vector2
		_elec_display_sprite.position = Vector2(0.0, float(int(ed.get("frame_offset_y", GOElecDisplay.DRAW_FRAME_Y_OFFSET))))
		_elec_display_sprite.visible = true
	else:
		_elec_display_sprite.visible = false
	var msg: String = str(ed.get("message", ""))
	if not msg.is_empty():
		_elec_display_label.text = msg
		_elec_display_label.position = Vector2(
			float(int(ed.get("clip_x", -48))),
			float(int(ed.get("text_offset_y", GOElecDisplay.DRAW_TEXT_Y_OFFSET)))
		)
		_elec_display_label.size = Vector2(
			float(maxi(int(ed.get("clip_w", 96)), 16)),
			float(int(ed.get("clip_h", GOElecDisplay.CLIP_HEIGHT)))
		)
		_elec_display_label.add_theme_color_override("font_color", ed.get("text_color", Color(1.0, 1.0, 0.2, 1.0)) as Color)
		_elec_display_label.add_theme_color_override("font_outline_color", ed.get("outline_color", Color.BLACK) as Color)
		_elec_display_label.visible = true
	else:
		_elec_display_label.visible = false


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
	var tpl: String = str(_cur_overhead_indicator.get("template", "Game/SelfIndicator"))
	if tpl.is_empty():
		tpl = "Game/SelfIndicator"
	var st_i: int = int(_cur_overhead_indicator.get("state", 0))
	var fr_i: int = int(_cur_overhead_indicator.get("anim_index", 0))
	var is_intro: bool = (sim_bomber is GOBomber and (sim_bomber as GOBomber).state == GOBomber.STATE_START)

	# Build authentic C binary candidate chain (sub_597F30 0xC33FD8..0xC34070 & Drive fx/Game/):
	# During match start intro (STATE_START), prefer Game/StartIndicator1P|2P_LayerStatic -> Game/StartIndicator -> Game/SelfIndicator*.
	var cands: Array[String] = []
	if is_intro:
		if tpl == "Game/SelfIndicator01":
			cands.append("Game/StartIndicator2P_LayerStatic")
		elif tpl == "Game/SelfIndicator00":
			cands.append("Game/StartIndicator1P_LayerStatic")
		cands.append("Game/StartIndicator")
	cands.append(tpl)
	if tpl != "Game/SelfIndicator":
		cands.append("Game/SelfIndicator")
	if not is_intro:
		cands.append("Game/StartIndicator")

	var vis: Dictionary = {}
	var matched_tpl: String = ""
	for cand: String in cands:
		var cand_fr: int = fr_i
		var fcnt: int = catalog.get_sprite_frame_count(cand)
		if cand.begins_with("Game/StartIndicator") and fcnt > 0:
			cand_fr = int(_cur_anim_tick / 3) % fcnt # sub_595F46 @ L337132: ~60ms/frame
		var try_vis: Dictionary = catalog.get_frame_visual(cand, st_i, cand_fr)
		if try_vis.is_empty() or try_vis.get("texture", null) == null:
			try_vis = catalog.get_frame_visual(cand, 0, cand_fr)
		if try_vis.is_empty() or try_vis.get("texture", null) == null:
			try_vis = catalog.get_sprite_frame_direct(cand, cand_fr)
		if not try_vis.is_empty() and try_vis.get("texture", null) != null:
			vis = try_vis
			matched_tpl = cand
			break

	var used_fallback: bool = false
	if vis.is_empty() or vis.get("texture", null) == null:
		used_fallback = true
		var fb_tpl: String = "Game/Player02" if (st_i == 1 or tpl == "Game/SelfIndicator01") else "Game/Player01"
		vis = catalog.get_sprite_frame_direct(fb_tpl, 0)

	var tex: Texture2D = vis.get("texture", null) as Texture2D
	if tex == null:
		_overhead_indicator_sprite.visible = false
		return
	_overhead_indicator_sprite.texture = tex
	var native_off: Vector2 = vis.get("offset", Vector2.ZERO) as Vector2
	if used_fallback:
		_overhead_indicator_sprite.offset = native_off + Vector2(20.0 - float(tex.get_width()) * 0.5, -56.0 - float(tex.get_height()))
	elif matched_tpl.begins_with("Game/StartIndicator"):
		# ca_part1.c:337126: StartIndicator drawn at (bomber_x, max(bomber_y - 50, 19)) with native sprite offset
		var y_off: float = -50.0
		if position.y + y_off < 19.0:
			y_off = 19.0 - position.y
		_overhead_indicator_sprite.offset = native_off + Vector2(0.0, y_off)
	else:
		# sub_59EA9D (ca.exe.c:344071-344076): SelfIndicator centered at (bomber_x + 20, bomber_y - 62 / -76 mounted)
		var ind_y: float = -76.0 if _cur_is_mounted else -62.0
		_overhead_indicator_sprite.offset = native_off + Vector2(20.0, ind_y)
	_overhead_indicator_sprite.visible = true


func _sync_attached_bomber_effects() -> void:
	for sp: Sprite2D in _attached_fx_sprites:
		if sp != null:
			sp.visible = false
	if _cur_is_dead or _bomber_effects_list.is_empty() or catalog == null or _attached_fx_holder == null:
		return
	while _attached_fx_sprites.size() < _bomber_effects_list.size():
		_attached_fx_sprites.append(_make_layer_sprite(_attached_fx_holder))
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


func _sync_id_tag(bomber: GOBomber) -> void:
	if _id_tag_label == null:
		return
	if bound_id_tag == null or not bound_id_tag.is_valid or _cur_is_dead or bound_id_tag.nickname.is_empty():
		_id_tag_label.visible = false
		return
	_id_tag_label.position = Vector2(-36.0, -95.0 if _cur_is_mounted else -75.0)
	_id_tag_label.text = bound_id_tag.nickname
	_id_tag_label.add_theme_color_override("font_color", Color(1.0, 0.94, 0.36) if bomber.player_slot == 0 else Color(1.0, 1.0, 1.0))
	_id_tag_label.visible = true


func _sync_chat_balloon(rs: Dictionary) -> void:
	var show_chat: bool = bool(rs.get("chat_bubble_visible", false))
	var msg: String = str(rs.get("chat_text", ""))
	var active: bool = (not _cur_is_dead) and show_chat and not msg.is_empty()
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
	_cur_locked_bob = Vector2i.ZERO
	_cur_apply_locked_squish = false
	_reset_item_sprite(_held_item_sprite)
	_reset_item_sprite(_absorbed_item_back_sprite)
	_reset_item_sprite(_absorbed_item_front_sprite)
	for sp_arr in [_back_deco_sprites, _back_deco_adj_sprites, _front_deco_sprites, _front_deco_adj_sprites]:
		for sp: Sprite2D in sp_arr:
			if sp != null:
				sp.visible = false
	for sp in [
		_shadow_sprite,
		_held_item_sprite,
		_absorbed_item_back_sprite,
		_ship_back_sprite,
		_ship_front_sprite,
		_bubble_sprite,
		_bubble_help_sprite,
		_shield_sprite,
		_ginseng_sprite,
		_curse_sprite,
		_absorbed_item_front_sprite,
		_overhead_icon_sprite,
		_mode_overlay_sprite,
		_boss_gauge_sprite,
		_overhead_indicator_sprite,
		_elec_display_sprite,
		_chat_balloon_sprite,
	]:
		if sp != null:
			sp.visible = false
	if _bubble_sprite != null:
		_bubble_sprite.position = Vector2.ZERO
		_bubble_sprite.modulate = Color.WHITE
	if _bubble_help_sprite != null:
		_bubble_help_sprite.position = Vector2.ZERO
	_hide_emotion_sprites()
	for sp_s: Sprite2D in _avatar_static_sprites:
		if sp_s != null:
			sp_s.texture = null
			sp_s.scale = Vector2.ONE
			sp_s.position = Vector2.ZERO
			sp_s.visible = false
	for sp_a: Sprite2D in _avatar_adjust_sprites:
		if sp_a != null:
			sp_a.texture = null
			sp_a.scale = Vector2.ONE
			sp_a.position = Vector2.ZERO
			sp_a.visible = false
	for fx_sp: Sprite2D in _attached_fx_sprites:
		if fx_sp != null:
			fx_sp.visible = false
	if _elec_display_label != null:
		_elec_display_label.visible = false
	if _id_tag_label != null:
		_id_tag_label.visible = false
	if _chat_label != null:
		_chat_label.visible = false
