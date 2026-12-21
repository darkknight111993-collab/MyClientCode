# @orig_class: CMonSeason2ResultDlg
# @c_ref: game_screen_matrix.md (CMonSeason2ResultDlg aggregating all 13 Mon2*ComponentUI + Mon2SeasonPortraitWnd)
# @status: done
class_name MonSeason2ResultDlg
extends UIDialog

const UNKNOWN_RESULT_STRING_KEY: String = "game_unknown_18_aMonsterseason2_2"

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
