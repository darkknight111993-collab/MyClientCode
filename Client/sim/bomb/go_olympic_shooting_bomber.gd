# @orig_class: CGOOlympicShootingBomber
# @c_ref: ca_part1.c:sub_48B559 (extends CGOStageClearBomber sub_76A0BA + score helper sub_7AE27F at this+3161)
# @status: done
class_name GOOlympicShootingBomber
extends GOStageClearBomber

var shooting_score: int = 0  # this+3161 (embedded counter helper initialized via sub_7AE27F)


# @orig_method: 0x0048B559 CGOOlympicShootingBomber::CGOOlympicShootingBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	game_mode = GameplayEnums.EGameMode.MODE_OLYMPIC
	shooting_score = 0


func dispose() -> void:
	shooting_score = 0
	super.dispose()
