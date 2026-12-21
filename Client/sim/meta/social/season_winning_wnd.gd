# @orig_class: CSeasonWinningWnd
# @c_ref: myinfo_dialog_matrix.md §2.4, §3 (sub_9432CD()==0 VN active vs KR dead branch)
# @status: done
class_name SeasonWinningWnd
extends UIDialog

# Resolved from myinfo_dialog_matrix.md §2.4 & §3:
# VN active branch (sub_9432CD() == 0):
const SPRITE_BG_VN: String = "MyInfo/MP_BackLadderSn"
const SPRITE_SLOT_VN: String = "MyInfo/MP_BackLadderSnSlot"
# KR dead branch (sub_9432CD() != 0; NoSeason & SlotKorea are missing_on_disk in VN):
const SPRITE_BG_KR: String = "MyInfo/MP_BackLadderSnKorea"
const SPRITE_BG_KR_NO_SEASON: String = "MyInfo/MP_BackLadderSnKoreaNoSeason"
const SPRITE_SLOT_KR: String = "MyInfo/MP_BackLadderSnSlotKorea"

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


static func get_background_sprite(is_korea_branch: bool = false, has_active_season: bool = true) -> String:
	if not is_korea_branch:
		return SPRITE_BG_VN
	return SPRITE_BG_KR if has_active_season else SPRITE_BG_KR_NO_SEASON


static func get_slot_sprite(is_korea_branch: bool = false) -> String:
	return SPRITE_SLOT_KR if is_korea_branch else SPRITE_SLOT_VN


func update_season(p_season_id: int, p_streak: int, p_best: int, p_wins: int, p_losses: int) -> void:
	season_id = p_season_id
	winning_streak = maxi(0, p_streak)
	best_streak = maxi(winning_streak, p_best)
	season_record.wins = maxi(0, p_wins)
	season_record.losses = maxi(0, p_losses)
