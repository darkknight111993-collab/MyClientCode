# @orig_class: CCreateHiddenCatchDlg
# @status: done
class_name CreateHiddenCatchDlg
extends CreateOneGameTypeDialog

var single_mode: bool = false


# @orig_method: 0x00424E6E CCreateHiddenCatchDlg::CCreateHiddenCatchDlg
func _init(p_single: bool = false) -> void:
	var mode: int = GameplayEnums.EGameMode.MODE_HIDDEN_CATCH_SINGLE if p_single else GameplayEnums.EGameMode.MODE_HIDDEN_CATCH
	super._init(mode)
	single_mode = p_single
	max_players = 1 if p_single else 4
