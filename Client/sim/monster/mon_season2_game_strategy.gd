# @orig_class: CMonSeason2GameStrategy
# @c_ref: ca_part1.c:sub_7E7BA1 (L827290 ctor), sub_7E79D2 (L827207 dtor), CMonSeason2Component::sub_7DB74D (L816557 time_limit=300000ms)
# @status: partial
class_name MonSeason2GameStrategy
extends GameStrategy


var time_limit_ms: int = MonSeason2Component.TIME_LIMIT_MS
var allow_team_rescue: bool = true


# @orig_method: 0x007E7BA1 CMonSeason2GameStrategy::CMonSeason2GameStrategy
# @c_ref: ca_part1.c:sub_7E7BA1 (L827290); dtor is sub_7E79D2 (L827207).
# Time limit 300000 ms matches CMonSeason2Component::sub_7DB74D (this[19] = 300000).
func _init() -> void:
	super._init()
	time_limit_ms = MonSeason2Component.TIME_LIMIT_MS
	allow_team_rescue = true


# @orig_method: 0x007E7180 CMonSeason2GameStrategy::StepStrategy
# @c_ref: ca_part1.c:826732-826740 (sub_7E7180)
var sub_1074_cb: Callable = Callable() # this[1074] vtable+0
var sub_1022_cb: Callable = Callable() # this+1022 vtable+20


func step_strategy() -> void:
	if sub_1074_cb.is_valid():
		sub_1074_cb.call()
	if sub_1022_cb.is_valid():
		sub_1022_cb.call()


# TODO_VERIFY: exact PvE victory/loss condition is server-authoritative in ca.exe (no server binary).
func evaluate_pve_outcome(players_alive: int, monsters_alive: int, is_final_stage: bool, remaining_ms: int) -> int:
	if players_alive <= 0:
		return GameplayEnums.EGameResult.RESULT_LOSE
	if monsters_alive <= 0 and is_final_stage:
		return GameplayEnums.EGameResult.RESULT_WIN
	if remaining_ms <= 0:
		return GameplayEnums.EGameResult.RESULT_LOSE
	return -1
