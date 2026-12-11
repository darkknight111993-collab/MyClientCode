# @orig_class: CCreateDlgRenew
# @status: done
class_name CreateDlgRenew
extends UIDialog

var room_title: String = "Let's Play!"
var room_password: String = ""
var game_mode: int = GameplayEnums.EGameMode.MODE_NORMAL
var max_players: int = 8
var confirmed: bool = false


# @orig_method: 0x006172B8 CCreateDlgRenew::CCreateDlgRenew
func _init() -> void:
	super._init()
	room_title = "Let's Play!"
	room_password = ""
	game_mode = GameplayEnums.EGameMode.MODE_NORMAL
	max_players = 8
	confirmed = false


func configure(p_title: String, p_mode: int, p_max_players: int = -1, p_password: String = "") -> void:
	room_title = p_title.strip_edges() if not p_title.strip_edges().is_empty() else "Let's Play!"
	game_mode = p_mode
	var mode_cap: int = PrepareStage.get_max_slots_for_mode(p_mode)
	max_players = mode_cap if p_max_players <= 0 else clampi(p_max_players, 1, mode_cap)
	room_password = p_password


func confirm_create() -> Dictionary:
	confirmed = true
	close()
	return {
		"title": room_title,
		"game_mode": game_mode,
		"max_players": max_players,
		"room_layout": PrepareStage.get_layout_for_mode(game_mode),
		"has_password": not room_password.is_empty(),
	}
