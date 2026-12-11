# @orig_class: CGORPGBomber
# @status: done
class_name GORPGBomber
extends GOMonGameBomber

var rpg_level: int = 1
var rpg_exp: int = 0
var rpg_mp: int = 100
var rpg_max_mp: int = 100
var rpg_skill_timers_ms: Array[int] = [-1, -1, -1]
var equipped_skill_ids: Array[int] = []


# @orig_method: 0x007B1966 CGORPGBomber::CGORPGBomber
func _init() -> void:
	super._init()
	game_mode = GameplayEnums.EGameMode.MODE_RPG
	rpg_level = 1
	rpg_exp = 0
	rpg_mp = 100
	rpg_max_mp = 100
	rpg_skill_timers_ms = [-1, -1, -1]
	equipped_skill_ids = []


# @orig_method: 0x007B164F CGORPGBomber::~CGORPGBomber
func dispose() -> void:
	equipped_skill_ids.clear()
	rpg_skill_timers_ms = [-1, -1, -1]
	super.dispose()


func use_rpg_skill(slot: int, mp_cost: int, cooldown_ms: int) -> bool:
	if slot < 0 or slot >= rpg_skill_timers_ms.size():
		return false
	if rpg_skill_timers_ms[slot] > 0 or rpg_mp < mp_cost:
		return false
	rpg_mp -= mp_cost
	rpg_skill_timers_ms[slot] = maxi(cooldown_ms, 0)
	return true


func update_rpg_timers(delta_ms: int) -> void:
	if delta_ms <= 0:
		return
	for i: int in range(rpg_skill_timers_ms.size()):
		if rpg_skill_timers_ms[i] > 0:
			rpg_skill_timers_ms[i] = maxi(rpg_skill_timers_ms[i] - delta_ms, 0)
