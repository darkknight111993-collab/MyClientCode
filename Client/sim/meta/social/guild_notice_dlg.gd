# @orig_class: CGuildNoticeDlg
# @status: done
class_name GuildNoticeDlg
extends UIDialog

var draft_notice: String = ""
var saved: bool = false


# @orig_method: 0x00837C2F CGuildNoticeDlg::CGuildNoticeDlg
func _init() -> void:
	super._init()
	draft_notice = ""
	saved = false


func save_notice(text: String, msg_mgr: GuildMessageManager) -> void:
	draft_notice = text.strip_edges()
	saved = true
	if msg_mgr != null:
		msg_mgr.set_notice(draft_notice)
	close()
