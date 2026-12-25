# @orig_class: CMonSeason2ResultDlg
# @c_ref: game_screen_matrix.md (game_unknown_18: aMonsterseason2_2 0x00C29398 = MonsterSeason2/UI_Mon2Result_BG0, aGameresultrewa = GameResultRewardDlg)
# @status: done
class_name MonSeason2ResultDlg
extends UIDialog

const BG_SPRITE_0: String = "MonsterSeason2/UI_Mon2Result_BG0" # aMonsterseason2_2 @ 0x00C29398
const CWND_REWARD_DLG_TITLE: String = "GameResultRewardDlg"    # aGameresultrewa

var portrait_wnd: Mon2SeasonPortraitWnd = null
var components: Array[IMon2ResultUI] = []


# @orig_method: 0x00524976 CMonSeason2ResultDlg::CMonSeason2ResultDlg
func _init() -> void:
	super._init()
	portrait_wnd = Mon2SeasonPortraitWnd.new()
	components = [
		Mon2AvartarComponentUI.new(),
		Mon2PetComponentUI.new(),
		Mon2SelfPlayerNameComponentUI.new(),
		Mon2RankTextureComponentUI.new(),
		Mon2SimpleTextureComponentUI.new(),
		Mon2SelfNumberComponentUI.new(),
		Mon2SelfExpComponentUI.new(),
		Mon2BonusTextureComponentUI.new(),
		Mon2PlayerNameComponentUI.new(),
		Mon2SimpleNumberComponentUI.new(),
		Mon2OtherExpComponentUI.new(),
		Mon2LucciBoxComponentUI.new(),
		Mon2SimpleTextComponentUI.new(),
	]


func apply_result(result_data: Dictionary) -> void:
	for comp: IMon2ResultUI in components:
		if comp != null:
			comp.update_from_result(result_data)
	if portrait_wnd != null:
		portrait_wnd.bind_player(int(result_data.get("char_id", 0)), float(result_data.get("hp_ratio", 1.0)))
