# @orig_class: CGameResultDocument
# @c_ref: off_C54B6C, TD 0x00E3E70C (game_screen_matrix.md: 58.040 B match result frame, game_unknown_18)
# @status: done
class_name GameResultDocument
extends UIDialog

const ORIG_VTABLE_ADDR: int = 0x00C54B6C
const ORIG_RTTI_TD_ADDR: int = 0x00E3E70C
const ORIG_SIZE_BYTES: int = 58040

# Resolved assets & CWnd title from game_screen_matrix.md (game_unknown_18)
const CWND_REWARD_DLG_TITLE: String = "GameResultRewardDlg" # aGameresultrewa
const RESULT_ASSETS: Array[String] = [
	"Game/PatResultDlg",
	"Game/ResultImg",
	"Game/ZombieImg",
	"Game/ResultImg2",
	"Game/WriggleResult",
	"Game/LadderResult",
	"Game/ResultInfo",
]

var player_rows: Array[Dictionary] = []
var winning_team: int = -1


# @c_ref: CGameResultDocument::CGameResultDocument
func _init() -> void:
	super._init()
	player_rows = []
	winning_team = -1


func populate_result(rows: Array[Dictionary], p_winning_team: int) -> void:
	player_rows = rows.duplicate(true)
	winning_team = p_winning_team
	open()
