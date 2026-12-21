# @orig_class: CMonSeason2ResultDlg
# @c_ref: game_screen_matrix.md (game_unknown_18: aMonsterseason2_2 0x00C29398 = MonsterSeason2/UI_Mon2Result_BG0, aGameresultrewa = GameResultRewardDlg)
# @status: done
class_name MonSeason2ResultDlg
extends UIDialog

const BG_SPRITE_0: String = "MonsterSeason2/UI_Mon2Result_BG0" # aMonsterseason2_2 @ 0x00C29398
const CWND_REWARD_DLG_TITLE: String = "GameResultRewardDlg"    # aGameresultrewa

var portrait_wnd: Mon2SeasonPortraitWnd = null
var components: Array[IMon2ResultUI] = []


# @c_ref: CMonSeason2ResultDlg::CMonSeason2ResultDlg (14 Mon2 UI components)
func _init() -> void:
	super._init()
	portrait_wnd = Mon2SeasonPortraitWnd.new()
	components = [
		Mon2DamageComponentUI.new(),
		Mon2DeathComponentUI.new(),
		Mon2DeathTotalComponentUI.new(),
		Mon2ExpComponentUI.new(),
		Mon2GuildPointComponentUI.new(),
		Mon2KillComponentUI.new(),
		Mon2KillTotalComponentUI.new(),
		Mon2LucciComponentUI.new(),
		Mon2MissionComponentUI.new(),
		Mon2PlayerInfoComponentUI.new(),
		Mon2PlayTimeComponentUI.new(),
		Mon2RescueComponentUI.new(),
		Mon2ResultComponentUI.new(),
	]


func apply_result(result_data: Dictionary) -> void:
	for comp: IMon2ResultUI in components:
		if comp != null:
			comp.update_from_result(result_data)
	if portrait_wnd != null:
		portrait_wnd.bind_player(int(result_data.get("char_id", 0)), float(result_data.get("hp_ratio", 1.0)))
