# @orig_class: CPracticeDlg
# @status: done
class_name PracticeDlg
extends UIDialog

var selected_map: String = "Patrit01"
var bot_count: int = 1
var bot_difficulty: int = 1
var start_requested: bool = false


# @orig_method: 0x0061D254 CPracticeDlg::CPracticeDlg
func _init() -> void:
	super._init()
	selected_map = "Patrit01"
	bot_count = 1
	bot_difficulty = 1
	start_requested = false


func configure_practice(p_map: String, p_bots: int = 1, p_diff: int = 1) -> void:
	selected_map = p_map if not p_map.is_empty() else "Patrit01"
	bot_count = clampi(p_bots, 1, 7)
	bot_difficulty = clampi(p_diff, 1, 5)


func confirm_start() -> Dictionary:
	start_requested = true
	close()
	return {
		"map_name": selected_map,
		"bot_count": bot_count,
		"difficulty": bot_difficulty,
		"game_mode": GameplayEnums.EGameMode.MODE_PRACTICE,
	}
