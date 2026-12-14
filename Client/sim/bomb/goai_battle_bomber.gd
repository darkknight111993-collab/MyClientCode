# @orig_class: CGOAIBattleBomber
# @status: done
class_name GOAIBattleBomber
extends GOGameBomber

var game_mode: int = GameplayEnums.EGameMode.MODE_AI_BATTLE

const DEFAULT_AI_THINK_INTERVAL: int = 16

var ai_mode_flags: int = 0
var ai_difficulty: int = 0
var ai_target_id: int = -1
var ai_controller_state: int = 0
var ai_think_interval: int = DEFAULT_AI_THINK_INTERVAL
var ai_think_accumulator: int = 0
var ai_decision_timer_ms: int = 0


# @orig_method: 0x0078727A CGOAIBattleBomber::CGOAIBattleBomber
func _init(p_controller_state: int = 0, p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	ai_mode_flags = 0
	ai_difficulty = 0
	ai_target_id = -1
	ai_controller_state = p_controller_state
	ai_think_interval = DEFAULT_AI_THINK_INTERVAL
	ai_think_accumulator = 0
	ai_decision_timer_ms = 0


# @orig_method: 0x00786F97 CGOAIBattleBomber::~CGOAIBattleBomber
func dispose() -> void:
	ai_target_id = -1
	ai_controller_state = 0
	ai_decision_timer_ms = 0


func tick_ai(delta_ms: int) -> bool:
	if delta_ms <= 0:
		return false
	ai_decision_timer_ms += delta_ms
	ai_think_accumulator += delta_ms
	if ai_think_accumulator >= ai_think_interval:
		ai_think_accumulator -= ai_think_interval
		return true
	return false


func set_ai_target(target_id: int) -> void:
	ai_target_id = target_id
