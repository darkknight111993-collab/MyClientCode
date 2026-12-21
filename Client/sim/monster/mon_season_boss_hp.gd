# @orig_class: CMonSeasonBossHP
# @c_ref: sub_7DD4FE, sub_7DD537 (game_screen_matrix.md game_unknown_14: resolved XML Anger preset ratios & ActionList 600/601)
# @status: done
class_name MonSeasonBossHP
extends RefCounted

const STATE_IDLE: int = 0
const STATE_APPEAR: int = 1
const STATE_ACTIVE: int = 2
const STATE_ANGER_SHAKE: int = 3
const STATE_DAMAGE_FLASH: int = 4
const STATE_DEAD: int = 5
const STATE_HIDDEN: int = 6

# Resolved XML <Anger> preset ratios from MonInfo_* XMLs (game_unknown_14)
const XML_ANGER_RATIOS: Dictionary = {
	"MonGolem": 0.20,
	"MonGolem_Lv1_Easy": 0.35,
	"MonGolem_Lv1_Normal": 0.395,
	"MonGolem_Lv2": 0.25,
	"MonGolem_Lv3": 0.25,
	"MonGolem_Lv4": 0.25,
	"MonOcto": 0.03,
	"MonPenguin": 0.03,
	"MonSeal": 0.03,
	"MonHidden": 0.03,
	"MonGhost": 0.08,
}

# Resolved ActionList triggers (game_unknown_14):
# - bossAnger (ActionList 601): speed=3, playAnim Angry PlayAndWait
# - bossDamaged (ActionList 600): speed=5, chase 3000ms, speed=3
const ACTION_LIST_BOSS_DAMAGED: int = 600
const ACTION_LIST_BOSS_ANGER: int = 601
const BOSS_ANGER_SPEED: int = 3
const BOSS_DAMAGED_CHASE_SPEED: int = 5
const BOSS_DAMAGED_CHASE_MS: int = 3000

# SandKing MonInfo XML is absent from Drive MonInfo_* archive (kept Unknown)
const UNKNOWN_SANDKING_MONINFO_XML: String = "unknown_sandking_moninfo_absent"

var boss_name: String = ""
var current_hp: int = 0
var max_hp: int = 1
var visible: bool = false
var bound_boss: GONpcObject = null
var ui_state: int = STATE_IDLE
var anger_hp_threshold: int = -1 # Loaded from XML MonInfo_* <Anger>; -1 when unset
var anger_triggered: bool = false
var shake_ticks: int = 0


# @orig_method: 0x007DD4FE CMonSeasonBossHP::CMonSeasonBossHP
func _init() -> void:
	reset()


func reset() -> void:
	boss_name = ""
	current_hp = 0
	max_hp = 1
	visible = false
	bound_boss = null
	ui_state = STATE_IDLE
	anger_hp_threshold = -1
	anger_triggered = false
	shake_ticks = 0


# @c_ref: game_unknown_14 (resolve XML Anger ratio by boss key; returns -1.0 if unknown e.g. SandKing)
static func get_xml_anger_ratio(boss_key: String) -> float:
	if XML_ANGER_RATIOS.has(boss_key):
		return float(XML_ANGER_RATIOS[boss_key])
	return -1.0


# @c_ref: CMonSeasonBossHP::LoadAngerFromXml (reads Anger threshold from MonInfo_* XML instead of hardcoding 0.5/0.35)
func set_anger_threshold_from_xml(xml_anger_hp: int) -> void:
	anger_hp_threshold = xml_anger_hp


func apply_xml_anger_preset(boss_key: String, p_max_hp: int) -> int:
	var ratio: float = get_xml_anger_ratio(boss_key)
	if ratio < 0.0:
		anger_hp_threshold = -1
		return -1
	anger_hp_threshold = int(round(float(maxi(1, p_max_hp)) * ratio))
	return anger_hp_threshold


# @orig_method: 0x007DD537 CMonSeasonBossHP::BindBoss
func bind_boss(boss: GONpcObject, xml_anger_hp: int = -1) -> void:
	bound_boss = boss
	if boss == null:
		reset()
		return
	boss_name = boss.monster_name
	max_hp = maxi(boss.max_hp, 1)
	current_hp = clampi(boss.hp, 0, max_hp)
	visible = boss.is_valid and boss.hp > 0
	if xml_anger_hp >= 0:
		anger_hp_threshold = xml_anger_hp
	ui_state = STATE_APPEAR if visible else STATE_HIDDEN
	anger_triggered = false


func sync_from_boss() -> void:
	if bound_boss == null:
		return
	var prev_hp: int = current_hp
	current_hp = clampi(bound_boss.hp, 0, maxi(bound_boss.max_hp, 1))
	max_hp = maxi(bound_boss.max_hp, 1)
	visible = bound_boss.is_valid and current_hp > 0
	if current_hp <= 0:
		ui_state = STATE_DEAD
		return
	if anger_hp_threshold >= 0 and current_hp <= anger_hp_threshold and not anger_triggered:
		anger_triggered = true
		ui_state = STATE_ANGER_SHAKE
		shake_ticks = 30
	elif current_hp < prev_hp and ui_state != STATE_ANGER_SHAKE:
		ui_state = STATE_DAMAGE_FLASH
	elif shake_ticks > 0:
		shake_ticks -= 1
		if shake_ticks == 0:
			ui_state = STATE_ACTIVE


func get_hp_ratio() -> float:
	return clampf(float(current_hp) / float(maxi(max_hp, 1)), 0.0, 1.0)
