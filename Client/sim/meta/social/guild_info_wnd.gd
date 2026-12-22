# @orig_class: CGuildInfoWnd
# @c_ref: myinfo_dialog_matrix.md §2.7 (sub_83BD5F)
# @status: done
class_name GuildInfoWnd
extends UIDialog

const BTN_ID_WRITE_NOTICE: int = 9000
const SPRITE_BACK: String = "MyInfo/MP_Back_Guildinfo"
const SPRITE_BT_NOTICE_WRITE: String = "MyInfo/MP_Btnoticewrit"
const SPRITE_BAR_NOTICE: String = "MyInfo/MP_BarGuildNotice"
const SPRITE_MP_IMG: String = "MyInfo/MP_Img"

var guild_id: int = 0
var guild_name: String = ""
var guild_points: int = 0
var guild_rank: int = 0
var notice_text: String = ""


# @orig_method: 0x0083C32F CGuildInfoWnd::CGuildInfoWnd
func _init() -> void:
	super._init()
	guild_id = 0
	guild_name = ""
	guild_points = 0
	guild_rank = 0
	notice_text = ""


func update_info(p_id: int, p_name: String, p_points: int, p_rank: int, p_notice: String = "") -> void:
	guild_id = p_id
	guild_name = p_name
	guild_points = maxi(p_points, 0)
	guild_rank = maxi(p_rank, 0)
	notice_text = p_notice
