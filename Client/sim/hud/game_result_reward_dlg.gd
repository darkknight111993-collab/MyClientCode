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


var lucci_multiplier: float = 1.0
var exp_multiplier: float = 1.0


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
	lucci_multiplier = 1.0
	exp_multiplier = 1.0


# @orig_method: 0x006FEB99 CGameResultRewardDlg::ShowRewards
func show_rewards(
	p_result: int,
	p_kills: int = 0,
	p_rescues: int = 0,
	bonus_multiplier: float = 1.0,
	exp_multiplier_override: float = -1.0
) -> Dictionary:
	result_code = p_result
	kill_count = maxi(p_kills, 0)
	rescue_count = maxi(p_rescues, 0)
	var mult_lucci: float = maxf(bonus_multiplier, 1.0)
	var mult_exp: float = maxf(exp_multiplier_override if exp_multiplier_override > 0.0 else mult_lucci, 1.0)
	lucci_multiplier = mult_lucci
	exp_multiplier = mult_exp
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
	var raw_kill_exp: int = kill_count * 25 + rescue_count * 15
	var raw_kill_lucci: int = kill_count * 30 + rescue_count * 20
	if mult_exp > 1.0:
		bonus_exp = maxi(int(round(float(base_exp + raw_kill_exp) * mult_exp)) - base_exp, 0)
	else:
		bonus_exp = raw_kill_exp
	if mult_lucci > 1.0:
		bonus_lucci = maxi(int(round(float(base_lucci + raw_kill_lucci) * mult_lucci)) - base_lucci, 0)
	else:
		bonus_lucci = raw_kill_lucci
	create({"dialog_id": 8210, "modal": true, "z_order": 65}, true)
	return get_totals()


func get_totals() -> Dictionary:
	return {
		"result": result_code,
		"total_exp": base_exp + bonus_exp,
		"total_lucci": base_lucci + bonus_lucci,
		"kills": kill_count,
		"rescues": rescue_count,
		"lucci_mult": lucci_multiplier,
		"exp_mult": exp_multiplier,
	}
