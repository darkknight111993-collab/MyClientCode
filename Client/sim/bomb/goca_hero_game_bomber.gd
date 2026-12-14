# @orig_class: CGOCAHeroGameBomber
# @status: done
class_name GOCAHeroGameBomber
extends GOAIBattleBomber

const HERO_AI_THINK_INTERVAL: int = 32

var hero_id: int = 0
var hero_skill_gauge: int = 0


# @orig_method: 0x0041E579 CGOCAHeroGameBomber::CGOCAHeroGameBomber
func _init(p_controller_state: int = 0, p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_controller_state, p_stage, p_ctx)
	game_mode = GameplayEnums.EGameMode.MODE_CA_HERO
	ai_think_interval = HERO_AI_THINK_INTERVAL
	hero_id = 0
	hero_skill_gauge = 0


# @orig_method: 0x0041E610 CGOCAHeroGameBomber::~CGOCAHeroGameBomber
func dispose() -> void:
	hero_skill_gauge = 0
	super.dispose()


func add_hero_gauge(amount: int) -> void:
	hero_skill_gauge = clampi(hero_skill_gauge + amount, 0, 100)


func consume_hero_gauge() -> bool:
	if hero_skill_gauge < 100:
		return false
	hero_skill_gauge = 0
	return true


func step_anim() -> int:
	tick_ai(GameObject.TICK_MS)
	return super.step_anim()


func get_mode_render_extras() -> Dictionary:
	return {
		"mode_kind": "ca_hero",
		"hero_active": true,
		"hero_id": hero_id,
		"hero_skill_gauge": hero_skill_gauge,
	}
