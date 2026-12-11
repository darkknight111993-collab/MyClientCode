# @orig_class: CGuildNameChange
# @status: done
class_name GuildNameChange
extends UIDialog

var old_name: String = ""
var new_name: String = ""
var applied: bool = false


# @orig_method: 0x00453B2E CGuildNameChange::CGuildNameChange
func _init() -> void:
	super._init()
	old_name = ""
	new_name = ""
	applied = false


func rename_guild(info_wnd: GuildInfoWnd, p_new_name: String) -> bool:
	var clean: String = p_new_name.strip_edges()
	if info_wnd == null or clean.length() < 2:
		return false
	old_name = info_wnd.guild_name
	new_name = clean
	info_wnd.guild_name = clean
	applied = true
	close()
	return true
