# @orig_class: CSeasonLadderWnd
# @c_ref: myinfo_dialog_matrix.md §2.4, §3 (sub_8268BB: sub_9432CD()==0 VN active vs KR dead branch)
# @status: done
class_name SeasonLadderWnd
extends UIDialog

# VN active branch (sub_9432CD() == 0):
const SPRITE_BG_VN: String = "MyInfo/MP_BackLadderSn"
const SPRITE_SLOT_VN: String = "MyInfo/MP_BackLadderSnSlot"
# KR dead branch (sub_9432CD() != 0; NoSeason & SlotKorea are missing_on_disk in VN):
const SPRITE_BG_KR: String = "MyInfo/MP_BackLadderSnKorea"
const SPRITE_BG_KR_NO_SEASON: String = "MyInfo/MP_BackLadderSnKoreaNoSeason"
const SPRITE_SLOT_KR: String = "MyInfo/MP_BackLadderSnSlotKorea"
const SPRITE_REWARD_ICON: String = "MyInfo/MP_SeasonLadderRewardIcon"
const SPRITE_PAGE_NUM: String = "Etc/PageNum"

var season_title: String = ""
var top_entries: Array[LadderInfo] = []
var local_rank: int = -1


# @orig_method: 0x00825BAD CSeasonLadderWnd::CSeasonLadderWnd
func _init() -> void:
	super._init()
	season_title = ""
	top_entries = []
	local_rank = -1


# @c_ref: sub_8268BB
static func get_background_sprite(is_korea_branch: bool = false, has_active_season: bool = true) -> String:
	if not is_korea_branch:
		return SPRITE_BG_VN
	return SPRITE_BG_KR if has_active_season else SPRITE_BG_KR_NO_SEASON


# @c_ref: sub_8268BB
static func get_slot_sprite(is_korea_branch: bool = false) -> String:
	return SPRITE_SLOT_KR if is_korea_branch else SPRITE_SLOT_VN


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
