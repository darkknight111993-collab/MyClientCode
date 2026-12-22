# @orig_class: CCharDecoWnd
# @c_ref: shop_myinfo_character_emote_matrix.md, myinfo_dialog_matrix.md (CCharDecoWnd 4x3 grid, 2 SlotViewer tables 5 & 10, right-click 13-color cycle)
# @status: done
class_name CharDecoWnd
extends UIDialog

const GRID_COLS: int = 4
const GRID_ROWS: int = 3
const GRID_SLOTS: int = 12
const SPRITE_BACK_CHAR_DECO: String = "MyInfo/MP_Back_CharDeco"
const SPRITE_ITEM_BAG: String = "MyInfo/MP_ItemBag"

var avatar_ctx: AvatarContextMyInfo = null
var avatar_viewer: SlotViewer = null    # Table 5 (AvatarDeco)
var char_deco_viewer: SlotViewer = null # Table 10 (CharDeco)
var active_char_id: int = 0


# @c_ref: CCharDecoWnd::CCharDecoWnd
func _init(p_ctx: AvatarContextMyInfo = null) -> void:
	super._init()
	avatar_ctx = p_ctx if p_ctx != null else AvatarContextMyInfo.new()
	avatar_viewer = SlotViewer.new(SlotViewerStrategyAvatar.new(), UserInventoryMan.TABLE_AVATAR, GRID_SLOTS)
	char_deco_viewer = SlotViewer.new(SlotViewerStrategyCharDeco.new(), UserInventoryMan.TABLE_CHAR_DECO, GRID_SLOTS)
	active_char_id = 0


# @c_ref: CCharDecoWnd::Refresh
func refresh_from_inventory(inv_man: UserInventoryMan, char_id: int) -> Dictionary:
	active_char_id = char_id
	var av_slots: Array[Dictionary] = []
	var cd_slots: Array[Dictionary] = []
	if inv_man != null:
		av_slots = avatar_viewer.refresh(inv_man.get_table(UserInventoryMan.TABLE_AVATAR), char_id)
		cd_slots = char_deco_viewer.refresh(inv_man.get_table(UserInventoryMan.TABLE_CHAR_DECO), char_id)
	return {"avatar_slots": av_slots, "char_deco_slots": cd_slots}


# @c_ref: CCharDecoWnd::OnRButtonDown (cycle 13 team colors % 13)
func on_right_click_rotate_color(player_idx: int = 0) -> int:
	if avatar_ctx != null:
		return avatar_ctx.cycle_team_color(player_idx, 1)
	return 0
