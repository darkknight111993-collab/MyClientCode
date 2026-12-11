# @orig_class: CLobbyTopWnd
# @status: done
class_name LobbyTopWnd
extends UIDialog

var channel_title: String = ""
var online_users: int = 0
var quick_join_requested: bool = false
var create_room_requested: bool = false


# @orig_method: 0x004C3635 CLobbyTopWnd::CLobbyTopWnd
func _init() -> void:
	super._init()
	channel_title = ""
	online_users = 0
	quick_join_requested = false
	create_room_requested = false


func bind_channel(info: ChannelInfo) -> void:
	if info == null:
		return
	channel_title = info.channel_name
	online_users = info.user_count
