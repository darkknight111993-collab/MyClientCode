# @orig_class: CGOOlympicShootingBomber
# @status: done
class_name GOOlympicShootingBomber
extends GOStageClearBomber

var shooting_score: int = 0
var shooting_ammo: int = 0
var shooting_aim_angle: int = 0
var shooting_cooldown_ms: int = 0


# @orig_method: 0x0048B559 CGOOlympicShootingBomber::CGOOlympicShootingBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	game_mode = GameplayEnums.EGameMode.MODE_OLYMPIC
	shooting_score = 0
	shooting_ammo = 0
	shooting_aim_angle = 0
	shooting_cooldown_ms = 0


func fire_shot(cooldown_ms: int = 250) -> bool:
	if shooting_cooldown_ms > 0 or shooting_ammo <= 0:
		return false
	shooting_ammo -= 1
	shooting_cooldown_ms = maxi(cooldown_ms, 0)
	return true


func add_shooting_score(points: int) -> void:
	shooting_score = maxi(shooting_score + points, 0)


func update_shooting(delta_ms: int) -> void:
	if delta_ms > 0 and shooting_cooldown_ms > 0:
		shooting_cooldown_ms = maxi(shooting_cooldown_ms - delta_ms, 0)
