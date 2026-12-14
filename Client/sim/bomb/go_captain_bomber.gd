# @orig_class: CGOCaptainBomber
# @status: done
class_name GOCaptainBomber
extends GOGameBomber

var game_mode: int = GameplayEnums.EGameMode.MODE_CAPTAIN

var is_captain: bool = true
var captain_hp: int = 3
var captain_max_hp: int = 3
var crown_effect_timer_ms: int = -1
var crown_effect_visible: bool = true


# @orig_method: 0x00748C72 CGOCaptainBomber::CGOCaptainBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	is_captain = true
	captain_hp = 3
	captain_max_hp = 3
	crown_effect_timer_ms = -1
	crown_effect_visible = true


# @orig_method: 0x00748B78 CGOCaptainBomber::~CGOCaptainBomber
func dispose() -> void:
	crown_effect_visible = false
	crown_effect_timer_ms = -1


func apply_captain_damage(amount: int) -> bool:
	if amount <= 0:
		return false
	captain_hp = maxi(captain_hp - amount, 0)
	return captain_hp == 0


func tick_crown_timer(delta_ms: int) -> void:
	if crown_effect_timer_ms > 0 and delta_ms > 0:
		crown_effect_timer_ms = maxi(crown_effect_timer_ms - delta_ms, 0)


func step_anim() -> int:
	tick_crown_timer(GameObject.TICK_MS)
	return super.step_anim()


func get_mode_render_extras() -> Dictionary:
	return {
		"mode_kind": "captain",
		"is_captain": is_captain and crown_effect_visible,
		"captain_hp": captain_hp,
		"captain_max_hp": captain_max_hp,
	}
