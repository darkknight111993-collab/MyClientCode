# @orig_class: CSeasonWinningWnd
# @c_ref: myinfo_dialog_matrix.md (CSeasonWinningWnd — VN season winning record)
# @status: done
class_name SeasonWinningWnd
extends UIDialog

const UNKNOWN_KR_BACK_LADDER_SN: String = "UNKNOWN_KR_MP_BACKLADDERSN"

var season_id: int = 0
var winning_streak: int = 0
var best_streak: int = 0
var season_record: MyRecord = null


# @c_ref: CSeasonWinningWnd::CSeasonWinningWnd
func _init() -> void:
	super._init()
	season_id = 0
	winning_streak = 0
	best_streak = 0
	season_record = MyRecord.new()


func update_season(p_season_id: int, p_streak: int, p_best: int, p_wins: int, p_losses: int) -> void:
	season_id = p_season_id
	winning_streak = maxi(0, p_streak)
	best_streak = maxi(winning_streak, p_best)
	season_record.wins = maxi(0, p_wins)
	season_record.losses = maxi(0, p_losses)
