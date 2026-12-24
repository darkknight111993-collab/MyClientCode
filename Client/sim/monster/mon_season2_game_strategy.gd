# @orig_class: CMonSeason2GameStrategy
# @c_ref: ca_part1.c:sub_7E7BA1 (L827290 ctor), sub_7E79D2 (L827207 dtor), CMonSeason2Component::sub_7DB74D (L816557 time_limit=300000ms)
# @status: done
class_name MonSeason2GameStrategy
extends GameStrategy


# @orig_method: 0x007E7BA1 CMonSeason2GameStrategy::CMonSeason2GameStrategy
# @c_ref: ca_part1.c:sub_7E7BA1 (L827290); dtor is sub_7E79D2 (L827207).
# Time limit 300000 ms matches CMonSeason2Component::sub_7DB74D (this[19] = 300000).
func _init() -> void:
	super._init(GameplayEnums.EGameMode.MODE_MONSTER_SEASON2)
	time_limit_ms = MonSeason2Component.TIME_LIMIT_MS
	allow_team_rescue = true


# TODO_VERIFY: exact PvE victory/loss condition is server-authoritative in ca.exe (no server binary).
func evaluate_pve_outcome(players_alive: int, monsters_alive: int, is_final_stage: bool, remaining_ms: int) -> int:
	if players_alive <= 0:
		return GameplayEnums.EGameResult.RESULT_LOSE
	if monsters_alive <= 0 and is_final_stage:
		return GameplayEnums.EGameResult.RESULT_WIN
	if remaining_ms <= 0:
		return GameplayEnums.EGameResult.RESULT_LOSE
	return -1
