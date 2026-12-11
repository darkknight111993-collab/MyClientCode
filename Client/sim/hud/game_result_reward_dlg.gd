# @orig_class: CGameResultRewardDlg
# @status: done
class_name GameResultRewardDlg
extends UIDialog

var result_code: int = -1
var base_exp: int = 0
var bonus_exp: int = 0
var base_lucci: int = 0
var bonus_lucci: int = 0
var kill_count: int = 0
var rescue_count: int = 0


# @orig_method: 0x006FC884 CGameResultRewardDlg::CGameResultRewardDlg
func _init() -> void:
	super._init()
	result_code = -1
	base_exp = 0
	bonus_exp = 0
	base_lucci = 0
	bonus_lucci = 0
	kill_count = 0
	rescue_count = 0


# @orig_method: 0x006FEB99 CGameResultRewardDlg::ShowRewards
func show_rewards(p_result: int, p_kills: int = 0, p_rescues: int = 0, bonus_multiplier: float = 1.0) -> Dictionary:
	result_code = p_result
	kill_count = maxi(p_kills, 0)
	rescue_count = maxi(p_rescues, 0)
	var mult: float = maxf(bonus_multiplier, 1.0)
	match p_result:
		GameplayEnums.EGameResult.RESULT_WIN:
			base_exp = 100
			base_lucci = 120
		GameplayEnums.EGameResult.RESULT_DRAW:
			base_exp = 45
			base_lucci = 50
		_:
			base_exp = 25
			base_lucci = 30
	bonus_exp = int(float(kill_count * 25 + rescue_count * 15) * mult)
	bonus_lucci = int(float(kill_count * 30 + rescue_count * 20) * mult)
	create({"dialog_id": 8210, "modal": true, "z_order": 65}, true)
	return get_totals()


func get_totals() -> Dictionary:
	return {
		"result": result_code,
		"total_exp": base_exp + bonus_exp,
		"total_lucci": base_lucci + bonus_lucci,
		"kills": kill_count,
		"rescues": rescue_count,
	}
