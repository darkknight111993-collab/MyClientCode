# Full headless verification across all CharacterCatalog characters x 43 GOBomber states + Portrait/PortraitDie.
class_name TestBomberAllCharactersAssets
extends RefCounted

const STATE_COUNT: int = 43
const THREE_PART_CODES: Array[String] = [
	"C02", "C06", "C08", "C09", "C10", "C11", "C12", "C13", "C17", "C18",
]

var _failures: Array[String] = []


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)


func _slot_has_texture(bv: GOBomberView, slot_idx: int) -> bool:
	if slot_idx < 0 or slot_idx >= GOAvatar.AVATAR_SLOT_COUNT:
		return false
	var sp_s: Sprite2D = bv._avatar_static_sprites[slot_idx]
	if sp_s != null and sp_s.visible and sp_s.texture != null:
		return true
	var sp_a: Sprite2D = bv._avatar_adjust_sprites[slot_idx]
	if sp_a != null and sp_a.visible and sp_a.texture != null:
		return true
	return false


func _has_any_slot_texture(bv: GOBomberView) -> bool:
	for slot_i in range(GOAvatar.AVATAR_SLOT_COUNT):
		if _slot_has_texture(bv, slot_i):
			return true
	return false


func _scan_portrait_folders_on_disk() -> Dictionary:
	var found: Dictionary = {}
	var dir := DirAccess.open("res://Assets/fx/Character")
	if dir == null:
		return found
	var subdirs: PackedStringArray = dir.get_directories()
	for sub: String in subdirs:
		var parsed: Dictionary = CatalogDB.parse_character_folder_name(sub)
		if parsed.is_empty():
			continue
		var sk: String = str(parsed.get("state_key", ""))
		if sk != "Portrait" and sk != "PortraitDie":
			continue
		var part: String = str(parsed.get("part", ""))
		if part != "" and part != "A":
			continue
		var cc: String = str(parsed.get("char_code", ""))
		if not cc.is_empty():
			found["%s:%s" % [cc, sk]] = true
	return found


func run() -> Array[String]:
	_failures.clear()
	var db := CatalogDB.new()
	db.load_all()

	var portrait_on_disk: Dictionary = _scan_portrait_folders_on_disk()
	var has_full_char_assets: bool = db.has_sprite("Character/C00-WalkDown_ALayerStatic")

	var bv := GOBomberView.new()
	bv._ready()

	var char_ids: Array = CharacterCatalog.CHAR_META.keys()
	char_ids.sort()

	for cid_v in char_ids:
		var cid: int = int(cid_v)
		var meta: Dictionary = CharacterCatalog.CHAR_META[cid_v] as Dictionary
		var code: String = str(meta.get("code", ""))
		# Skip N19 whose unpacked sprite.json has "error": "undecodable pixel stream" on disk
		if code == "N19":
			continue

		var expected_prefix: String = "Character/%s" % code
		var expected_tpl: String = "Character/%s_A" % code

		var b := GOBomber.new()
		b.set_char_id_and_avatar(cid, 0)
		b.set_valid(true)
		b.set_pos(80, 119)
		b.sync_last_update_pos()

		_check(b.template_name == expected_tpl, "%s(id=%d).template_name expected=%s actual=%s" % [code, cid, expected_tpl, b.template_name])
		_check(b.avatar_prefix == expected_prefix, "%s(id=%d).avatar_prefix expected=%s actual=%s" % [code, cid, expected_prefix, b.avatar_prefix])
		_check(
			b.avatar_layer_paths.size() == GOAvatar.AVATAR_SLOT_COUNT and b.avatar_layer_paths[GOAvatar.SLOT_BASE_A] == expected_tpl,
			"%s(id=%d).avatar_layer_paths_bound" % [code, cid]
		)

		if not has_full_char_assets:
			continue

		bv.bind_bomber(b, db)

		# 1. All 43 states (0..42) must render at least one real non-null Texture2D across composite slots
		for st in range(STATE_COUNT):
			b.state = st
			b.anim_index = 0
			b.custom_state_name = ""
			bv.sync_from_sim(0)
			var rendered: bool = _has_any_slot_texture(bv)
			if not rendered:
				# Step anim_index = 1 when frame 0 is an intentionally blank intro frame (e.g. N07-Start)
				b.anim_index = 1
				bv.sync_from_sim(1)
				rendered = _has_any_slot_texture(bv)
			_check(rendered, "%s(id=%d).state_%02d.renders_texture" % [code, cid, st])

		# 2. 3-part characters facing UP (WalkUp = 21) render _B/_C and NEVER draw SLOT_BASE_A fallback face
		if THREE_PART_CODES.has(code):
			b.state = GOBomber.STATE_WALK_BASE + GOBomberBase.DIR_UP
			b.anim_index = 0
			b.custom_state_name = ""
			bv.sync_from_sim(0)
			var has_bc: bool = _slot_has_texture(bv, GOAvatar.SLOT_HEAD_B) or _slot_has_texture(bv, GOAvatar.SLOT_BODY_C)
			var has_a: bool = _slot_has_texture(bv, GOAvatar.SLOT_BASE_A)
			_check(has_bc, "%s(id=%d).walk_up.renders_B_or_C" % [code, cid])
			_check(not has_a, "%s(id=%d).walk_up.no_SLOT_BASE_A_fallback_face" % [code, cid])

		# 3. Portrait and PortraitDie resolve real textures via CatalogDB whenever those folders exist on disk
		for p_state: String in ["Portrait", "PortraitDie"]:
			if portrait_on_disk.has("%s:%s" % [code, p_state]):
				var pvis: Dictionary = db.get_character_layer_visuals(b.template_name, 0, 0, p_state, 0)
				var ps: Dictionary = pvis.get("static", {}) as Dictionary
				var pa: Dictionary = pvis.get("adjust", {}) as Dictionary
				var p_ok: bool = (ps.get("texture", null) != null) or (pa.get("texture", null) != null)
				_check(p_ok, "%s(id=%d).%s.resolves_real_texture" % [code, cid, p_state])

	bv.free()
	return _failures
