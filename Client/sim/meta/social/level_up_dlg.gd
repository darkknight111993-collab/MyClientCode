# @orig_class: CLevelUpDlg
# @status: done
class_name LevelUpDlg
extends UIDialog

var reached_level: int = 1
var reward_lucci: int = 0


# @orig_method: 0x005E796B CLevelUpDlg::CLevelUpDlg
func _init() -> void:
	super._init()
	reached_level = 1
	reward_lucci = 0


func open_for_level(new_level: int, bonus_lucci: int = 300) -> void:
	reached_level = maxi(new_level, 1)
	reward_lucci = maxi(bonus_lucci, 0)
	create({"modal": true}, true)
