# @orig_class: CGOCAHeroGameBomber
# @c_ref: ca_part1.c:sub_41E579, sub_41E610
# @status: done
class_name GOCAHeroGameBomber
extends GOAIBattleBomber

## Verified from sub_41E579: calls CGOAIBattleBomber::CGOAIBattleBomber (sub_78727A)
## and sets this[3168] = 32 (overrides GOAIBattleBomber default ai_think_interval 16 -> 32).
const HERO_AI_THINK_INTERVAL: int = 32


# @orig_method: 0x0041E579 CGOCAHeroGameBomber::CGOCAHeroGameBomber
func _init(p_controller_state: int = 0, p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_controller_state, p_stage, p_ctx)
	game_mode = GameplayEnums.EGameMode.MODE_CA_HERO
	ai_think_interval = HERO_AI_THINK_INTERVAL


# @orig_method: 0x0041E610 CGOCAHeroGameBomber::~CGOCAHeroGameBomber
func dispose() -> void:
	super.dispose()


func get_mode_render_extras() -> Dictionary:
	return {
		"mode_kind": "ca_hero",
		"ai_think_interval": ai_think_interval,
	}
