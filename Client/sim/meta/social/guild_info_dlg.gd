# @orig_class: CGuildInfoDlg
# @status: done
class_name GuildInfoDlg
extends UIDialog

var guild_id: int = 0
var guild_name: String = ""
var master_name: String = ""
var member_count: int = 0
var guild_level: int = 1


# @orig_method: 0x0083692D CGuildInfoDlg::CGuildInfoDlg
func _init() -> void:
	super._init()
	guild_id = 0
	guild_name = ""
	master_name = ""
	member_count = 0
	guild_level = 1


func inspect_guild(p_id: int, p_name: String, p_master: String, p_members: int, p_level: int = 1) -> void:
	guild_id = p_id
	guild_name = p_name
	master_name = p_master
	member_count = maxi(p_members, 0)
	guild_level = maxi(p_level, 1)
	create({"modal": true}, true)
