# @orig_class: CRpgSkill, CSkillTable, CSkillTableMan, CRPGSkillItem, CRPGSkillUpgradeItem, CRPGSkillPowerUp, CRPGSkillDefenseUp, CRPGSkillDodge, CRPGSkillConfuse, CRPGSkillBigSnowBall, CGORPGSkillPowerUp, CGORPGSkillDefenseUp, CGORPGSkillDodge, CGORPGSkillConfuse, CGORPGSkillFallingNuclear
# @port_phase: P3_4_GAME_HUD
class_name RpgSkillBarView
extends CAWndView

# Authentic Crazy Arcade RPG / SnowFight / Monster Mode Skill Bar & Skill Table View mirroring:
#   - CSkillTable / CSkillTableMan (skill definitions, cooldowns, upgrade levels)
#   - CRpgSkill / CRPGSkillItem / CRPGSkillUpgradeItem
#   - Active skills & VFX state: PowerUp, DefenseUp, Dodge, Confuse, BigSnowBall, FallingNuclear

signal skill_cast_requested(skill_id: String, level: int)
signal skill_upgraded(skill_id: String, new_level: int)

const DEFAULT_SKILLS: Array = [
	{"id": "power_up", "name": "Power Up", "key": "Q", "cooldown": 15.0, "max_lv": 5, "color": Color(0.95, 0.34, 0.22), "sprites": ["RPG/RPG_SkillEffect_PowerUp", "RPG/RPG_SkillContinueEffect"]},
	{"id": "defense_up", "name": "Defense Up", "key": "W", "cooldown": 18.0, "max_lv": 5, "color": Color(0.24, 0.62, 0.98), "sprites": ["RPG/RPG_SkillEffect_DefenseUp"]},
	{"id": "dodge", "name": "Dodge", "key": "E", "cooldown": 12.0, "max_lv": 5, "color": Color(0.22, 0.84, 0.56), "sprites": ["RPG/RPG_SkillEffect_Dodge", "RPG/RPG_SkillEffect_ChargeDash"]},
	{"id": "confuse", "name": "Confuse", "key": "R", "cooldown": 20.0, "max_lv": 5, "color": Color(0.76, 0.36, 0.94), "sprites": ["RPG/RPG_SkillEffect_Confuse"]},
	{"id": "big_snowball", "name": "Big Snow", "key": "T", "cooldown": 14.0, "max_lv": 3, "color": Color(0.64, 0.90, 1.0), "sprites": ["Game/SnowBall_BigSnow_Use", "RPG/RPG_SkillEffect_BombMissile"]},
	{"id": "falling_nuclear", "name": "Nuclear", "key": "Y", "cooldown": 35.0, "max_lv": 3, "color": Color(1.0, 0.78, 0.16), "sprites": ["RPG/RPG_SkillEffect_FallingNuclear", "RPG/RPG_SkillEffect_RectNuclear"]},
]

var img_lib: CAImageLib = null
var skill_table: Dictionary = {} # skill_id -> {name, key, cooldown, level, max_lv, remaining, color, sprites}
var skill_points: int = 3

var _frame: PanelContainer = null
var _table_bg_img: CACtrlImage = null
var _slot_panels: Dictionary = {} # skill_id -> Dictionary{btn, cd_lbl, icon_img}
var _active_vfx_lbl: CACtrlLabel = null
var _active_vfx_ttl: float = 0.0
var _sp_lbl: CACtrlLabel = null


func _init() -> void:
	super._init(8100, Vector2(18.0, 500.0), Vector2(430.0, 68.0))
	_init_skill_table()
	_build_bar()


func bind_image_lib(p_img_lib: CAImageLib) -> void:
	img_lib = p_img_lib
	var has_bg: bool = false
	if _table_bg_img != null:
		has_bg = _table_bg_img.bind_sprite(img_lib, ["RPG/SkillTable", "RPG/SnowBallSkillTable", "RPG/ZzolmanSkillTable"], Vector2.ZERO, false, Vector2(430.0, 68.0), false)
	if _frame != null:
		var bg_alpha: float = 0.45 if has_bg else 0.88
		_frame.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.05, 0.16, 0.38, bg_alpha), Color(0.56, 0.86, 1.0), 8, 2, 6, 4, 2))
	for raw in DEFAULT_SKILLS:
		var d: Dictionary = raw as Dictionary
		var sid: String = str(d.get("id", ""))
		if _slot_panels.has(sid):
			var ui: Dictionary = _slot_panels[sid] as Dictionary
			var icon_img: CACtrlImage = ui.get("icon_img", null) as CACtrlImage
			var sprites: Array = d.get("sprites", []) as Array
			if icon_img != null and not sprites.is_empty():
				icon_img.bind_sprite(img_lib, sprites, Vector2.ZERO, false, Vector2(22.0, 22.0), true)


func _init_skill_table() -> void:
	skill_table.clear()
	for raw in DEFAULT_SKILLS:
		var d: Dictionary = raw as Dictionary
		var sid: String = str(d.get("id", ""))
		skill_table[sid] = {
			"id": sid,
			"name": str(d.get("name", sid)),
			"key": str(d.get("key", "")),
			"cooldown": float(d.get("cooldown", 10.0)),
			"level": 1,
			"max_lv": int(d.get("max_lv", 5)),
			"remaining": 0.0,
			"color": d.get("color", Color(0.3, 0.7, 1.0)) as Color,
			"sprites": d.get("sprites", []) as Array,
		}


func get_skill_entry(skill_id: String) -> Dictionary:
	if skill_table.has(skill_id):
		return skill_table[skill_id] as Dictionary
	return {}


func can_cast(skill_id: String) -> bool:
	if not skill_table.has(skill_id):
		return false
	var st: Dictionary = skill_table[skill_id] as Dictionary
	return int(st.get("level", 0)) > 0 and float(st.get("remaining", 0.0)) <= 0.0


func trigger_skill(skill_id: String) -> bool:
	if not can_cast(skill_id):
		return false
	var st: Dictionary = skill_table[skill_id] as Dictionary
	var cd: float = float(st.get("cooldown", 10.0))
	var lv: int = int(st.get("level", 1))
	st["remaining"] = maxf(2.0, cd - float(lv - 1) * 1.0)
	_show_vfx_banner("Kích hoạt kỹ năng %s (Lv.%d)!" % [str(st.get("name", skill_id)), lv])
	_refresh_slot(skill_id)
	skill_cast_requested.emit(skill_id, lv)
	return true


func upgrade_skill(skill_id: String) -> bool:
	if skill_points <= 0 or not skill_table.has(skill_id):
		return false
	var st: Dictionary = skill_table[skill_id] as Dictionary
	var lv: int = int(st.get("level", 1))
	var max_lv: int = int(st.get("max_lv", 5))
	if lv >= max_lv:
		return false
	st["level"] = lv + 1
	skill_points -= 1
	_refresh_slot(skill_id)
	_refresh_sp()
	skill_upgraded.emit(skill_id, lv + 1)
	return true


func _process(delta: float) -> void:
	for sid_raw in skill_table.keys():
		var sid: String = str(sid_raw)
		var st: Dictionary = skill_table[sid] as Dictionary
		var rem: float = float(st.get("remaining", 0.0))
		if rem > 0.0:
			st["remaining"] = maxf(0.0, rem - delta)
			_refresh_slot(sid)
	if _active_vfx_ttl > 0.0:
		_active_vfx_ttl -= delta
		if _active_vfx_ttl <= 0.0 and _active_vfx_lbl != null:
			_active_vfx_lbl.visible = false


func _show_vfx_banner(msg: String) -> void:
	if _active_vfx_lbl != null:
		_active_vfx_lbl.text = msg
		_active_vfx_lbl.visible = true
		_active_vfx_ttl = 1.8


func _build_bar() -> void:
	_table_bg_img = CACtrlImage.new(8105, Vector2.ZERO, Vector2(430.0, 68.0))
	_table_bg_img.fallback_fill = Color(0.05, 0.16, 0.38, 0.0)
	_table_bg_img.fallback_border = Color(0.0, 0.0, 0.0, 0.0)
	add_child(_table_bg_img)

	_frame = PanelContainer.new()
	_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	_frame.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.05, 0.16, 0.38, 0.88), Color(0.56, 0.86, 1.0), 8, 2, 6, 4, 2))
	add_child(_frame)

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 5)
	_frame.add_child(hb)

	for idx in range(DEFAULT_SKILLS.size()):
		var d: Dictionary = DEFAULT_SKILLS[idx] as Dictionary
		var sid: String = str(d.get("id", ""))
		var col: Color = d.get("color", Color(0.3, 0.7, 1.0)) as Color
		var box := VBoxContainer.new()
		box.custom_minimum_size = Vector2(58.0, 54.0)
		box.add_theme_constant_override("separation", 1)
		hb.add_child(box)

		var slot_head := Control.new()
		slot_head.custom_minimum_size = Vector2(58.0, 36.0)
		box.add_child(slot_head)

		var btn := CACtrlButton.new(8110 + idx, Vector2.ZERO)
		btn.bind_sprite(null, [], Vector2.ZERO, "[%s] %s" % [str(d.get("key", "")), str(d.get("name", sid)).left(5)], Vector2(58.0, 36.0), "blue", false)
		btn.add_theme_font_size_override("font_size", 9)
		btn.add_theme_stylebox_override("normal", CAOrigUI.make_box(col.darkened(0.35), col.lightened(0.25), 5, 1, 2, 2, 0))
		btn.add_theme_stylebox_override("hover", CAOrigUI.make_box(col.darkened(0.12), Color(1.0, 0.90, 0.30), 5, 1, 2, 2, 0))
		btn.add_theme_color_override("font_color", Color(1.0, 0.98, 0.92))
		var cap_sid: String = sid
		btn.command_triggered.connect(func(_cid: int) -> void: trigger_skill(cap_sid))
		slot_head.add_child(btn)

		var icon_img := CACtrlImage.new(8120 + idx, Vector2(2.0, 2.0), Vector2(22.0, 22.0))
		icon_img.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon_img.fallback_fill = Color(col.r, col.g, col.b, 0.25)
		icon_img.fallback_border = Color(1.0, 1.0, 1.0, 0.0)
		slot_head.add_child(icon_img)

		var cd_lbl := CACtrlLabel.new(8130 + idx, "Lv.1")
		cd_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cd_lbl.apply_body_style(9, Color(1.0, 0.94, 0.64))
		box.add_child(cd_lbl)

		_slot_panels[sid] = {"btn": btn, "cd_lbl": cd_lbl, "icon_img": icon_img}

	_sp_lbl = CACtrlLabel.new(8140, "SP: 3")
	_sp_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_sp_lbl.apply_title_style(11, Color(1.0, 0.88, 0.30))
	hb.add_child(_sp_lbl)

	_active_vfx_lbl = CACtrlLabel.new(8141, "")
	_active_vfx_lbl.position = Vector2(0.0, -22.0)
	_active_vfx_lbl.size = Vector2(430.0, 20.0)
	_active_vfx_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_active_vfx_lbl.visible = false
	_active_vfx_lbl.apply_title_style(12, Color(1.0, 0.92, 0.32))
	add_child(_active_vfx_lbl)


func _refresh_slot(skill_id: String) -> void:
	if not _slot_panels.has(skill_id) or not skill_table.has(skill_id):
		return
	var ui: Dictionary = _slot_panels[skill_id] as Dictionary
	var st: Dictionary = skill_table[skill_id] as Dictionary
	var btn: CACtrlButton = ui.get("btn", null) as CACtrlButton
	var cd_lbl: CACtrlLabel = ui.get("cd_lbl", null) as CACtrlLabel
	var rem: float = float(st.get("remaining", 0.0))
	var lv: int = int(st.get("level", 1))
	if btn != null:
		btn.enable_btn(rem <= 0.0)
	if cd_lbl != null:
		cd_lbl.text = "%.1fs" % rem if rem > 0.0 else "Lv.%d" % lv


func _refresh_sp() -> void:
	if _sp_lbl != null:
		_sp_lbl.text = "SP: %d" % skill_points
