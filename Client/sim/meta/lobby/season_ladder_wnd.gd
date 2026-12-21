# @orig_class: CSeasonLadderWnd
# @status: done
class_name SeasonLadderWnd
extends UIDialog

const SPRITE_BG_VN: String = SeasonWinningWnd.SPRITE_BG_VN
const SPRITE_SLOT_VN: String = SeasonWinningWnd.SPRITE_SLOT_VN
const SPRITE_BG_KR: String = SeasonWinningWnd.SPRITE_BG_KR
const SPRITE_BG_KR_NO_SEASON: String = SeasonWinningWnd.SPRITE_BG_KR_NO_SEASON
const SPRITE_SLOT_KR: String = SeasonWinningWnd.SPRITE_SLOT_KR

var season_title: String = ""
var top_entries: Array[LadderInfo] = []
var local_rank: int = -1


# @orig_method: 0x00825BAD CSeasonLadderWnd::CSeasonLadderWnd
func _init() -> void:
	super._init()
	season_title = ""
	top_entries = []
	local_rank = -1


func refresh_from_manager(mgr: LadderManager, local_name: String = "Player1") -> void:
	if mgr == null:
		return
	season_title = mgr.current_season.season_title if mgr.current_season != null else ""
	top_entries = mgr.get_leaderboard()
	local_rank = -1
	for i in range(top_entries.size()):
		if top_entries[i].player_name == local_name:
			local_rank = i + 1
			break
