# @orig_class: CCreateOneGameTypeDialog
# @status: done
class_name CreateOneGameTypeDialog
extends CreateDlgRenew

var locked_game_mode: int = GameplayEnums.EGameMode.MODE_NORMAL


# @orig_method: 0x0061B7D5 CCreateOneGameTypeDialog::CCreateOneGameTypeDialog
func _init(p_locked_mode: int = GameplayEnums.EGameMode.MODE_NORMAL) -> void:
	super._init()
	locked_game_mode = p_locked_mode
	game_mode = p_locked_mode


func configure(p_title: String, _p_mode: int, p_max_players: int = -1, p_password: String = "") -> void:
	super.configure(p_title, locked_game_mode, p_max_players, p_password)
