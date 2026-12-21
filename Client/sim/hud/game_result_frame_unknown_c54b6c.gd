# @orig_class: GameResultFrameUnknownC54B6C
# @c_ref: off_C54B6C (game_screen_matrix.md: 58.040 B match result frame, Unknown RTTI, game_unknown_18)
# @status: done
class_name GameResultFrameUnknownC54B6C
extends UIDialog

const UNKNOWN_RTTI_OFF_C54B6C: String = "UNKNOWN_RTTI_OFF_C54B6C_58040B"
const UNKNOWN_RESULT_STRINGS: String = "game_unknown_18_aGameresultrewa"

var player_rows: Array[Dictionary] = []
var winning_team: int = -1


func populate_result(rows: Array[Dictionary], p_winning_team: int) -> void:
	player_rows = rows.duplicate(true)
	winning_team = p_winning_team
	open()
