# @orig_class: CCreateLadderDlg
# @status: done
class_name CreateLadderDlg
extends CreateOneGameTypeDialog

var team_size: int = 2


# @orig_method: 0x0061A730 CCreateLadderDlg::CCreateLadderDlg
func _init(p_team_size: int = 2) -> void:
	super._init(GameplayEnums.EGameMode.MODE_LADDER)
	team_size = clampi(p_team_size, 1, 4)
	max_players = team_size * 2
