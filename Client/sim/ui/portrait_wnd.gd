# @orig_class: CPortraitWnd
# @c_ref: shop_charte_matrix.md, shop_emote_matrix.md (CPortraitWnd synced with CShopPlayWnd)
# @status: done
class_name PortraitWnd
extends UIDialog

var avatar_ctx: AvatarContextMyInfo = null
var active_char_id: int = 0
var team_color_index: int = 0
var preview_emotion_id: int = -1


# @c_ref: CPortraitWnd::CPortraitWnd
func _init(p_ctx: AvatarContextMyInfo = null) -> void:
	super._init()
	avatar_ctx = p_ctx if p_ctx != null else AvatarContextMyInfo.new()
	active_char_id = 0
	team_color_index = 0
	preview_emotion_id = -1


# @c_ref: CPortraitWnd::SyncFromPreview
func sync_preview(p_char_id: int, item_type: int, item_char_id: int, slot: int, item_num: int) -> bool:
	active_char_id = p_char_id
	if avatar_ctx != null:
		avatar_ctx.player_char_ids[0] = p_char_id
		return avatar_ctx.apply_slot_live(0, item_type, item_char_id, slot, item_num)
	return false


func cycle_color(step: int = 1) -> int:
	if avatar_ctx != null:
		team_color_index = avatar_ctx.cycle_team_color(0, step)
	return team_color_index
