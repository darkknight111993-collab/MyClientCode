# @orig_class: CClientProfileMgr
# @status: done
class_name ClientProfileMgr
extends ProfileMgr

var player_nickname: String = "Player1"
var status_message: String = ""
var preferred_character_id: int = GameplayEnums.ECharacterId.CHAR_C00


# @orig_method: 0x008E5F2C CClientProfileMgr::CClientProfileMgr
func _init(p_nick: String = "Player1") -> void:
	super._init()
	player_nickname = p_nick
	status_message = ""
	preferred_character_id = GameplayEnums.ECharacterId.CHAR_C00


# @orig_method: 0x014E032C CClientProfileMgr::ExportSummary
func export_summary() -> Dictionary:
	return {
		"nickname": player_nickname,
		"level": level,
		"exp": exp,
		"wins": wins,
		"losses": losses,
		"draws": draws,
		"title_id": equipped_title_id,
	}
