# @orig_class: CSeasonWinningWnd
# @c_ref: myinfo_dialog_matrix.md §2.4 (sub_4F63F9: MP_BackWinnigSeason / MP_BackWinnigSeasonOff, Etc/PageNum)
# @status: done
class_name SeasonWinningWnd
extends UIDialog

const SPRITE_BG_ACTIVE: String = "MyInfo/MP_BackWinnigSeason"      # this[4], sub_943178 != 0
const SPRITE_BG_INACTIVE: String = "MyInfo/MP_BackWinnigSeasonOff" # this[374], sub_943178 == 0
const SPRITE_PAGE_NUM: String = "Etc/PageNum"                      # this[6]

var season_id: int = 0
var winning_streak: int = 0
var best_streak: int = 0
var season_record: MyRecord = null


# @c_ref: CSeasonWinningWnd::CSeasonWinningWnd (sub_4F63F9)
func _init() -> void:
	super._init()
	season_id = 0
	winning_streak = 0
	best_streak = 0
	season_record = MyRecord.new()


static func get_background_sprite(has_active_season: bool = true) -> String:
	return SPRITE_BG_ACTIVE if has_active_season else SPRITE_BG_INACTIVE


func update_season(p_season_id: int, p_streak: int, p_best: int, p_wins: int, p_losses: int) -> void:
	season_id = p_season_id
	winning_streak = maxi(0, p_streak)
	best_streak = maxi(winning_streak, p_best)
	season_record.wins = maxi(0, p_wins)
	season_record.losses = maxi(0, p_losses)
