# @orig_class: CUserDynamicInfo (compatibility wrapper; consolidated in UserDynamicInfo)
# @status: deprecated_alias
class_name ClientProfileMgr
extends ProfileMgr

var player_nickname: String:
	get:
		return _dyn.player_nickname if _dyn != null else _local_nickname
	set(v):
		if _dyn != null:
			_dyn.player_nickname = v
		else:
			_local_nickname = v

var status_message: String:
	get:
		return _dyn.status_message if _dyn != null else _local_status_message
	set(v):
		if _dyn != null:
			_dyn.status_message = v
		else:
			_local_status_message = v

var preferred_character_id: int:
	get:
		return _dyn.selected_character_id if _dyn != null else _local_pref_char
	set(v):
		if _dyn != null:
			_dyn.selected_character_id = v
		else:
			_local_pref_char = v

var _local_nickname: String = "Player1"
var _local_status_message: String = ""
var _local_pref_char: int = GameplayEnums.ECharacterId.CHAR_C00


func _init(p_nick: String = "Player1", p_dyn: UserDynamicInfo = null) -> void:
	super._init(p_dyn)
	player_nickname = p_nick
	if p_dyn == null:
		_local_status_message = ""
		_local_pref_char = GameplayEnums.ECharacterId.CHAR_C00


func export_summary() -> Dictionary:
	if _dyn != null:
		return _dyn.export_summary()
	return {
		"nickname": _local_nickname,
		"level": level,
		"exp": exp,
		"wins": wins,
		"losses": losses,
		"draws": draws,
		"title_id": equipped_title_id,
	}
