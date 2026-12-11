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

# Authentic Crazy Arcade bomber sprite folder prefix per ECharacterId (C00..C07)
const CHAR_SPRITE_PREFIXES: Array[String] = [
	"Bazzi",
	"Dao",
	"Marid",
	"Cappi",
	"Uni",
	"Dizni",
	"Ethi",
	"Mos",
]

var context_mode: int = EContextMode.MODE_MY_INFO
var img_lib: CAImageLib = null
var sim_avatar: AvatarContextGame = null
var char_id: int = 0
var team_color: Color = Color(0.18, 0.56, 0.96)
var facing_state: String = "Down"
var frame_idx: int = 0
var _layers: Array[Dictionary] = [] # ordered bottom -> top: frame, flag, body, clothes, hair, hat, face, acc


func _init(p_mode: int = EContextMode.MODE_MY_INFO, p_size: Vector2 = Vector2(96.0, 112.0)) -> void:
	context_mode = p_mode
	size = p_size
	custom_minimum_size = p_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func bind_context(p_img_lib: CAImageLib, p_sim_avatar: AvatarContextGame = null, p_char_id: int = -1) -> void:
	img_lib = p_img_lib
	sim_avatar = p_sim_avatar
	if p_char_id >= 0:
		char_id = p_char_id
	elif sim_avatar != null and sim_avatar.avatar_data != null:
		char_id = sim_avatar.avatar_data.char_id
	rebuild_layers()


func set_character(p_char_id: int, p_facing: String = "Down") -> void:
	char_id = clampi(p_char_id, 0, CHAR_SPRITE_PREFIXES.size() - 1)
	facing_state = p_facing
	rebuild_layers()


func set_frame(p_frame_idx: int) -> void:
	frame_idx = maxi(0, p_frame_idx)
	queue_redraw()


func rebuild_layers() -> void:
	_layers.clear()
	if img_lib == null:
		queue_redraw()
		return

	var cname: String = CHAR_SPRITE_PREFIXES[clampi(char_id, 0, CHAR_SPRITE_PREFIXES.size() - 1)]

	# 1. Portrait background frame (MyInfo / Lobby / Shop)
	if context_mode == EContextMode.MODE_MY_INFO and sim_avatar != null and sim_avatar.equipped_frame_id >= 0:
		var frame_res: CAImageResource = img_lib.load_sprite_candidates([
			"Item/Frame_%d" % sim_avatar.equipped_frame_id,
			"MyRoom/Frame_%d" % sim_avatar.equipped_frame_id,
		])
		if frame_res != null and frame_res.is_valid():
			_layers.append({"tag": "frame", "res": frame_res, "stretch": true})

	# 2. Base character body sprite
	var body_cands: Array[String] = []
	if context_mode == EContextMode.MODE_MY_INFO:
		body_cands.append("Character/%s/Portrait" % cname)
		body_cands.append("Lobby/%s" % cname)
		body_cands.append("Prepare/%s" % cname)
	body_cands.append("Character/%s/%s" % [cname, facing_state])
	body_cands.append("Character/%s/Stand" % cname)
	body_cands.append("Character/%s" % cname)
	body_cands.append(cname)

	var body_res: CAImageResource = img_lib.load_sprite_candidates(body_cands)
	if body_res != null and body_res.is_valid():
		_layers.append({"tag": "body", "res": body_res, "stretch": false})

	# 3. Equipped avatar cosmetic parts from AvatarContextGame
	if sim_avatar != null and sim_avatar.avatar_data != null:
		for slot_i in range(sim_avatar.avatar_data.part_ids.size()):
			var part_id: int = int(sim_avatar.avatar_data.part_ids[slot_i])
			if part_id <= 0:
				continue
			var part_res: CAImageResource = img_lib.load_sprite_candidates([
				"Avatar/Item_%d" % part_id,
				"Item/Avatar_%d" % part_id,
				"Shop/Item_%d" % part_id,
			])
			if part_res != null and part_res.is_valid():
				_layers.append({"tag": "part_%d" % slot_i, "res": part_res, "stretch": false})

	# 4. Equipped flag overlay
	if sim_avatar != null and sim_avatar.equipped_flag_id >= 0:
		var flag_res: CAImageResource = img_lib.load_sprite_candidates([
			"Item/Flag_%d" % sim_avatar.equipped_flag_id,
			"Flag/Flag_%d" % sim_avatar.equipped_flag_id,
		])
		if flag_res != null and flag_res.is_valid():
			_layers.append({"tag": "flag", "res": flag_res, "stretch": false})

	queue_redraw()


func _draw() -> void:
	if not _layers.is_empty():
		var center: Vector2 = size * 0.5
		for layer_d: Dictionary in _layers:
			var res: CAImageResource = layer_d.get("res", null) as CAImageResource
			if res == null or not res.is_valid():
				continue
			var tex: Texture2D = res.get_frame_texture(frame_idx)
			if tex == null:
				continue
			if bool(layer_d.get("stretch", false)):
				draw_texture_rect(tex, Rect2(Vector2.ZERO, size), false)
			else:
				var sz: Vector2 = tex.get_size()
				var pos: Vector2 = center - sz * 0.5
				draw_texture_rect(tex, Rect2(pos, sz), false)
		return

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
		var cname: String = CHAR_SPRITE_PREFIXES[clampi(char_id, 0, CHAR_SPRITE_PREFIXES.size() - 1)]
		draw_string(font, Vector2(6.0, size.y - 10.0), cname, HORIZONTAL_ALIGNMENT_CENTER, size.x - 12.0, 12, Color(1.0, 0.98, 0.88))
