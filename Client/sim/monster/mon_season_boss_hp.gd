# @orig_class: CMonSeasonBossHP
# @c_ref: ca_part1.c:sub_7DD537 (L818356 ctor), sub_7DD4FE (L818332 dtor), sub_7DD5FD (L818388 tick), sub_7DD83C (L818500 render)
# @status: done
class_name MonSeasonBossHP
extends RefCounted

# Exact C++ state machine values (this[37] in sub_7DD5FD L818388-818497):
const STATE_INIT_FIND_BOSS: int = 0
const STATE_APPEAR: int = 1
const STATE_ACTIVE: int = 2
const STATE_ANGER_SHAKE: int = 3
const STATE_BOSS_LOST: int = 4
const STATE_DEAD: int = 5
const STATE_HIDDEN: int = 6

# Exact C++ render layout & shake constants (sub_7DD5FD & sub_7DD83C):
const SHAKE_TIMER_ON_DAMAGE: int = 5       # this[40] = 5 on HP drop in state 2
const SHAKE_TIMER_ANGER_LOOP: int = 25     # this[40] reloads to 25 in state 3
const SHAKE_AMP_DIVISOR: int = 8           # rand % (timer / 8) - (timer / 8) / 2
const ICON_POS: Vector2i = Vector2i(208, 50)
const BAR_POS: Vector2i = Vector2i(291, 81)
const BAR_WIDTH_PX: int = 280
const SANDKING_TYPE_ID: int = 43           # UI_BossHP_Back_SandKing if type == 43 else UI_BossHP_Back (sub_7DD83C L818610)

# Exact Drive fx/ sprite keys referenced in ca_part1.c:sub_7DD537 / sub_7DD5FD / sub_7DD83C (strings.txt 0xC6A98C..0xC6AA58).
# Ordered low-HP -> high-HP to match bar_thresholds [anger_pct, 50, 75, 100] in sub_7DD5FD L818459-818468.
const SPRITE_BAR_KEYS: Array[String] = [
	"MonsterSeason2/UI_BossHP_Gage_Red",    # 0xC6AA00 (aMonsterseason2_12, this[4])
	"MonsterSeason2/UI_BossHP_Gage_Orange", # 0xC6A9D8 (aMonsterseason2_13, this[5])
	"MonsterSeason2/UI_BossHP_Gage_Yellow", # 0xC6A9B0 (aMonsterseason2_14, this[6])
	"MonsterSeason2/UI_BossHP_Gage_Green",  # 0xC6A98C (aMonsterseason2_15, this[7])
]
const SPRITE_ICON_SANDKING: String = "MonsterSeason2/UI_BossHP_Back_SandKing" # 0xC6AA58 (aMonsterseason2_16)
const SPRITE_ICON_DEFAULT: String = "MonsterSeason2/UI_BossHP_Back"           # 0xC6AA38 (aMonsterseason2_17)

# Reference audit table of <InitInfo life="Max=...,Anger=..."/> ratios observed in fx/MapScriptTemplate/MonInfo_* XMLs
# (game_unknown_14). Runtime HP & Anger always come from the bound GONpcObject initialized via StageClearScriptParser.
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

# SandKing MonInfo XML is absent from Drive MonInfo_* archive (kept Unknown)
const UNKNOWN_SANDKING_MONINFO_XML: String = "unknown_sandking_moninfo_absent"

var map_script: MapScriptStageClear = null
var game_context: Variant = null
var bound_boss: GONpcObject = null

var boss_name: String = ""
var current_hp: int = 0
var prev_hp: int = 0           # this[36]
var max_hp: int = 0
var anger_hp_threshold: int = 0 # read from boss.anger_hp (vtable+192)
var ui_state: int = STATE_INIT_FIND_BOSS # this[37]
var shake_timer: int = 0       # this[40]
var visible: bool = false
var anger_triggered: bool = false
# Exact 4 gauge bar thresholds in this+44..56: [anger_hp * 100 / max_hp, 50, 75, 100]
var bar_thresholds: Array[int] = [0, 50, 75, 100]
var boss_icon_key: String = SPRITE_ICON_DEFAULT


# @orig_method: 0x007DD537 CMonSeasonBossHP::CMonSeasonBossHP
# @c_ref: ca_part1.c:sub_7DD537 (L818356)
func _init(p_map_script: MapScriptStageClear = null, p_context: Variant = null) -> void:
	reset()
	map_script = p_map_script
	game_context = p_context


# @orig_method: 0x007DD4FE CMonSeasonBossHP::~CMonSeasonBossHP
func reset() -> void:
	map_script = null
	game_context = null
	bound_boss = null
	boss_name = ""
	current_hp = 0
	prev_hp = 0
	max_hp = 0
	anger_hp_threshold = 0
	ui_state = STATE_INIT_FIND_BOSS
	shake_timer = 0
	visible = false
	anger_triggered = false
	bar_thresholds = [0, 50, 75, 100]
	boss_icon_key = SPRITE_ICON_DEFAULT


static func get_xml_anger_ratio(boss_key: String) -> float:
	if XML_ANGER_RATIOS.has(boss_key):
		return float(XML_ANGER_RATIOS[boss_key])
	return -1.0


func set_map_script(p_map_script: MapScriptStageClear, p_context: Variant = null) -> void:
	map_script = p_map_script
	if p_context != null:
		game_context = p_context
	ui_state = STATE_INIT_FIND_BOSS


# Binds a boss GONpcObject directly (mirroring state 0 lookup via CMapScriptStageClear::sub_753AC9).
func bind_boss(boss: GONpcObject, xml_anger_hp: int = -1) -> void:
	bound_boss = boss
	if boss == null:
		bound_boss = null
		visible = false
		ui_state = STATE_INIT_FIND_BOSS
		return
	boss_name = boss.monster_name
	max_hp = maxi(boss.max_hp, 0)
	current_hp = maxi(boss.hp, 0)
	prev_hp = current_hp
	if xml_anger_hp >= 0:
		anger_hp_threshold = xml_anger_hp
	else:
		anger_hp_threshold = boss.anger_hp
	_recompute_bar_thresholds()
	boss_icon_key = SPRITE_ICON_SANDKING if boss.npc_type_id == SANDKING_TYPE_ID else SPRITE_ICON_DEFAULT
	visible = boss.is_valid and current_hp > 0
	ui_state = STATE_APPEAR if visible else STATE_HIDDEN
	anger_triggered = false
	shake_timer = 0


# @c_ref: ca_part1.c:sub_7DD5FD (L818412): bar thresholds [anger_hp * 100 / max_hp, 50, 75, 100]
func _recompute_bar_thresholds() -> void:
	var anger_pct: int = 0
	if max_hp > 0 and anger_hp_threshold > 0:
		anger_pct = int((anger_hp_threshold * 100) / max_hp)
	bar_thresholds = [anger_pct, 50, 75, 100]


# @orig_method: 0x007DD5FD CMonSeasonBossHP::Update
# @c_ref: ca_part1.c:sub_7DD5FD (L818388-818497)
func step_boss_hp(is_context_hidden: bool = false) -> void:
	if is_context_hidden:
		ui_state = STATE_HIDDEN
		visible = false
		return

	if shake_timer > 0:
		shake_timer -= 1

	match ui_state:
		STATE_INIT_FIND_BOSS:
			if bound_boss == null and map_script != null:
				var found: GONpcObject = map_script.find_boss_script_object()
				if found != null:
					bind_boss(found)
					return
			elif bound_boss != null:
				bind_boss(bound_boss)
		STATE_APPEAR:
			if bound_boss == null or not bound_boss.is_valid:
				ui_state = STATE_BOSS_LOST
				return
			visible = true
			ui_state = STATE_ACTIVE
		STATE_ACTIVE:
			if bound_boss == null or not bound_boss.is_valid:
				ui_state = STATE_BOSS_LOST
				return
			max_hp = maxi(bound_boss.max_hp, 0)
			current_hp = maxi(bound_boss.hp, 0)
			if current_hp <= 0:
				visible = false
				ui_state = STATE_BOSS_LOST
				return
			if current_hp < prev_hp:
				shake_timer = SHAKE_TIMER_ON_DAMAGE
			prev_hp = current_hp
			# Strict '<' check matching ca_part1.c:L818455 (hp < anger_hp -> state 3)
			if anger_hp_threshold > 0 and current_hp < anger_hp_threshold:
				anger_triggered = true
				ui_state = STATE_ANGER_SHAKE
				shake_timer = SHAKE_TIMER_ANGER_LOOP
		STATE_ANGER_SHAKE:
			if bound_boss == null or not bound_boss.is_valid:
				ui_state = STATE_BOSS_LOST
				return
			max_hp = maxi(bound_boss.max_hp, 0)
			current_hp = maxi(bound_boss.hp, 0)
			prev_hp = current_hp
			if current_hp <= 0:
				visible = false
				ui_state = STATE_BOSS_LOST
				return
			# L818466: reload shake timer to 25 when 0 while in anger state
			if shake_timer <= 0:
				shake_timer = SHAKE_TIMER_ANGER_LOOP
		STATE_BOSS_LOST:
			bound_boss = null
			visible = false
			ui_state = STATE_DEAD
		STATE_DEAD, STATE_HIDDEN:
			visible = false


# Convenience sync wrapper invoking the exact C++ state machine tick.
func sync_from_boss() -> void:
	if ui_state == STATE_APPEAR:
		step_boss_hp()
	step_boss_hp()


# @orig_method: 0x007DD83C CMonSeasonBossHP::GetRenderBarStage
# Returns active gauge bar index (0..3) and bar pixel width (0..280).
func get_render_info() -> Dictionary:
	var hp_pct: int = 0
	if max_hp > 0:
		hp_pct = clampi(int((current_hp * 100) / max_hp), 0, 100)
	var bar_index: int = 0
	for i: int in range(bar_thresholds.size()):
		if hp_pct <= bar_thresholds[i]:
			bar_index = i
			break
	var fill_px: int = 0
	if max_hp > 0:
		fill_px = clampi(int((current_hp * BAR_WIDTH_PX) / max_hp), 0, BAR_WIDTH_PX)
	var shake_amp: int = int(shake_timer / SHAKE_AMP_DIVISOR) if ui_state == STATE_ANGER_SHAKE else 0
	return {
		"visible": visible,
		"ui_state": ui_state,
		"icon_key": boss_icon_key,
		"icon_pos": ICON_POS,
		"bar_pos": BAR_POS,
		"bar_sprite_key": SPRITE_BAR_KEYS[bar_index],
		"bar_index": bar_index,
		"fill_px": fill_px,
		"shake_amp": shake_amp,
	}


func get_hp_ratio() -> float:
	if max_hp <= 0:
		return 0.0
	return clampf(float(current_hp) / float(max_hp), 0.0, 1.0)
