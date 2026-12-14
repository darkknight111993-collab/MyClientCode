# @orig_class: CGOMonSeason2Bomber
# @status: done
class_name GOMonSeason2Bomber
extends GOMonGameBomber

var season2_skill_ids: Array[int] = []
var season2_skill_cooldowns: Dictionary = {}
var season2_phase: int = 0
var revive_token_count: int = 0
var active_buff_flags: int = 0
var combo_counter: int = 0


# @orig_method: 0x007D5847 CGOMonSeason2Bomber::CGOMonSeason2Bomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	game_mode = GameplayEnums.EGameMode.MODE_MONSTER_SEASON2
	season2_skill_ids = []
	season2_skill_cooldowns = {}
	season2_phase = 0
	revive_token_count = 0
	active_buff_flags = 0
	combo_counter = 0


# @orig_method: 0x007D55DA CGOMonSeason2Bomber::~CGOMonSeason2Bomber
func dispose() -> void:
	season2_skill_ids.clear()
	season2_skill_cooldowns.clear()
	super.dispose()


func cast_season2_skill(skill_id: int, cooldown_ms: int) -> bool:
	if int(season2_skill_cooldowns.get(skill_id, 0)) > 0:
		return false
	if not season2_skill_ids.has(skill_id):
		season2_skill_ids.append(skill_id)
	season2_skill_cooldowns[skill_id] = maxi(cooldown_ms, 0)
	return true


func update_skill_cooldowns(delta_ms: int) -> void:
	if delta_ms <= 0:
		return
	for skill_id: int in season2_skill_cooldowns.keys():
		var rem: int = int(season2_skill_cooldowns[skill_id])
		if rem > 0:
			season2_skill_cooldowns[skill_id] = maxi(rem - delta_ms, 0)


func step_anim() -> int:
	update_skill_cooldowns(GameObject.TICK_MS)
	return super.step_anim()


func get_mode_render_extras() -> Dictionary:
	return {
		"mode_kind": "monster_s2",
		"monster_hp": monster_mode_hp,
		"monster_max_hp": monster_mode_max_hp,
		"season2_phase": season2_phase,
		"combo_counter": combo_counter,
	}
