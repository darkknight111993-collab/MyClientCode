# @orig_class: CAIBattleAbility
# @status: done
class_name AIBattleAbility
extends RefCounted

# C++ fields: std::map<int, Tuple3i> (ability IDs 0..12) + level (0..6)
var ai_level: int = 2
var abilities: Dictionary = {}

# shortcut: legacy shim, remove after tasks 022..024
var difficulty_level: int = 2
var think_interval_ticks: int = 8
var fight_bias: float = 1.0
var item_bias: float = 0.95
var block_break_bias: float = 0.8
var push_block_bias: float = 0.45
var move_aside_bias: float = 0.35
var bomb_aggression: float = 0.75
var stupid_chance_pct: int = 5
var reaction_delay_ticks: int = 2
var bomb_cooldown_ticks: int = 45
var can_use_needle: bool = true


# @orig_method: 0x0078831C CAIBattleAbility::CAIBattleAbility
func _init(p_level: int = 2) -> void:
	abilities = {}
	configure_for_level(p_level)


# @orig_method: 0x00788261 CAIBattleAbility::~CAIBattleAbility
func dispose() -> void:
	clear_abilities()


func clear_abilities() -> void:
	abilities.clear()


# @orig_method: 0x00788215 CAIBattleAbility::HasAbility
func has_ability(id: int) -> bool:
	return abilities.has(id)


# @orig_method: 0x00788366 CAIBattleAbility::GetAbility
func get_ability(id: int) -> Vector3i:
	if abilities.has(id):
		return abilities[id] as Vector3i
	return Vector3i(-1, -1, -1)


# @orig_method: 0x0078839F CAIBattleAbility::SetAbility
func set_ability(id: int, p0: int, p1: int, p2: int) -> void:
	# C++ sub_78839F inserts only when key does not already exist
	if not has_ability(id):
		abilities[id] = Vector3i(p0, p1, p2)


# @orig_method: 0x007883DA CAIBattleAbility::ConfigureForLevel
func configure_for_level(p_level: int) -> void:
	clear_abilities()
	ai_level = p_level
	match p_level:
		0:
			set_ability(0, -1, -1, -1)
			set_ability(1, -1, -1, -1)
			set_ability(2, -1, -1, -1)
			set_ability(3, -1, -1, -1)
			set_ability(5, 4, 1, 200)
			set_ability(6, 5, 7, 30)
			set_ability(7, 5, 7, 2000)
			set_ability(8, 30, 10, 2000)
		1:
			set_ability(0, -1, -1, -1)
			set_ability(1, -1, -1, -1)
			set_ability(2, -1, -1, -1)
			set_ability(3, -1, -1, -1)
			set_ability(4, -1, -1, -1)
			set_ability(5, 10, 3, 60)
			set_ability(6, 5, 3, 30)
			set_ability(7, 5, 4, 1000)
			set_ability(8, 30, 10, 1000)
		2:
			set_ability(4, -1, -1, -1)
			set_ability(5, 12, 8, 60)
			set_ability(6, 3, 0, 30)
			set_ability(7, 3, 2, 500)
			set_ability(10, 50, -1, -1)
			set_ability(11, 0, 1, -1)
		3:
			set_ability(4, -1, -1, -1)
			set_ability(7, 2, 1, 100)
			set_ability(9, 50, -1, -1)
			set_ability(10, 85, -1, -1)
			set_ability(11, 1, -1, -1)
		4:
			set_ability(4, -1, -1, -1)
			set_ability(9, 100, -1, -1)
			set_ability(10, 100, -1, -1)
			set_ability(11, 1, -1, -1)
		5:
			set_ability(4, -1, -1, -1)
			set_ability(9, 100, -1, -1)
			set_ability(10, 100, -1, -1)
			set_ability(11, 1, -1, -1)
		6:
			set_ability(3, -1, -1, -1)
			set_ability(4, -1, -1, -1)
			set_ability(5, 11, 5, 60)
			set_ability(6, 5, 2, 30)
			set_ability(7, 4, 3, 800)
			set_ability(8, 30, 10, 1000)
			set_ability(10, 20, -1, -1)
			set_ability(11, 0, 1, -1)
		_:
			pass
	_update_legacy_shim(p_level)


# @orig_method: 0x00788816 CAIBattleAbility::AddEventNpcProvocation
func add_event_npc_provocation() -> void:
	set_ability(12, 1, -1, 800)


# Maps UI difficulty tier (1..5) to C++ CAIBattleAbility level (0..4), matching MatchController stat override clampi(slot_ai_lv - 1, 0, 6).
static func ui_tier_to_cpp_level(ui_tier: int) -> int:
	return clampi(ui_tier - 1, 0, 6)


# Configures authentic C++ 0..6 abilities for a UI tier (1..5) while keeping legacy difficulty_level aligned to 1..5.
func configure_for_ui_tier(ui_tier: int) -> void:
	var clamped_ui: int = clampi(ui_tier, 1, 5)
	configure_for_level(ui_tier_to_cpp_level(clamped_ui))
	_update_legacy_shim(clamped_ui)


# @orig_method: 0x00790829 CAIGoalThink::ApplyAllHumansDeadHandicap (Event 6)
func apply_all_humans_dead_handicap() -> void:
	clear_abilities()
	set_ability(5, 4, 1, 200)
	set_ability(2, -1, -1, -1)
	set_ability(3, -1, -1, -1)
	set_ability(6, 7, 7, 1)
	set_ability(7, 5, 7, 2000)
	set_ability(8, 90, 10, 2000)
	set_ability(11, 0, -1, -1)
	can_use_needle = false
	stupid_chance_pct = 25


# @orig_method: 0x00789105 CAIGoalUtil::IsManyBombs
static func calc_many_bombs_threshold(p0: int, p1: int, p2: int, elapsed_ticks: int) -> int:
	var num: int = (30 * elapsed_ticks) & 0xFFFFFFFF
	var den: int = (1000 * p2) & 0xFFFFFFFF
	var ratio_f32: float = 1.0
	if num < den:
		var ratio_buf := PackedFloat32Array([float(num) / float(den)])
		ratio_f32 = ratio_buf[0]
	return int(float(p0) - float(p0 - p1) * float(ratio_f32))


# @orig_method: 0x00789105 CAIGoalUtil::IsManyBombs
func is_many_bombs(elapsed_ticks: int, bomb_count: int) -> bool:
	if not has_ability(5):
		return false
	var t: Vector3i = get_ability(5)
	return bomb_count >= calc_many_bombs_threshold(t.x, t.y, t.z, elapsed_ticks)


# shortcut: legacy shim, remove after tasks 022..024
func _update_legacy_shim(p_level: int) -> void:
	difficulty_level = clampi(p_level, 1, 5)
	think_interval_ticks = maxi(14 - difficulty_level * 2, 2)
	fight_bias = 0.54 + float(difficulty_level) * 0.18
	item_bias = 0.70 + float(difficulty_level) * 0.13
	block_break_bias = 0.65 + float(difficulty_level) * 0.09
	push_block_bias = 0.30 + float(difficulty_level) * 0.10
	move_aside_bias = 0.45 - float(difficulty_level) * 0.04
	bomb_aggression = clampf(0.40 + float(difficulty_level) * 0.12, 0.2, 1.0)
	stupid_chance_pct = maxi(18 - difficulty_level * 4, 0) if difficulty_level < 5 else 0
	reaction_delay_ticks = maxi(4 - difficulty_level, 0)
	bomb_cooldown_ticks = maxi(72 - difficulty_level * 11, 16)
	can_use_needle = difficulty_level >= 2
