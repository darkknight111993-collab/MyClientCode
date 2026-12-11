# @orig_class: CDlgAIBattleResult
# @status: done
class_name DlgAIBattleResult
extends UIDialog

var result_code: int = -1
var achieved_tier: int = 1
var reward_lucci: int = 0
var kill_count: int = 0
var leveled_up: bool = false


# @orig_method: 0x0064DAEB CDlgAIBattleResult::CDlgAIBattleResult
func _init() -> void:
	super._init()
	result_code = -1
	achieved_tier = 1
	reward_lucci = 0
	kill_count = 0
	leveled_up = false


# @orig_method: 0x0064E30E CDlgAIBattleResult::ShowResult
func show_result(p_result: int, p_tier: int, p_kills: int = 0, p_leveled_up: bool = false) -> void:
	result_code = p_result
	achieved_tier = clampi(p_tier, 1, 5)
	kill_count = maxi(p_kills, 0)
	leveled_up = p_leveled_up
	var won: bool = p_result == GameplayEnums.EGameResult.RESULT_WIN
	reward_lucci = AIBattleClientUtil.calc_season2_reward_lucci(achieved_tier, won, kill_count)
	create({"dialog_id": 8100, "modal": true, "z_order": 50}, true)


func get_summary() -> Dictionary:
	return {
		"result": result_code,
		"tier": achieved_tier,
		"tier_label": AIBattleClientUtil.get_tier_label(achieved_tier),
		"kills": kill_count,
		"reward_lucci": reward_lucci,
		"leveled_up": leveled_up,
		"is_open": is_open,
	}
