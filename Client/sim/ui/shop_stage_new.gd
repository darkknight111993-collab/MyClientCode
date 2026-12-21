# @orig_class: CShopStageNew
# @c_ref: sub_807149, sub_8BDAD0, sub_802CAD (shop_charte_matrix.md, character_account_shop_matrix.md)
# @status: done
class_name ShopStageNew
extends Stage

const UNKNOWN_INVESTIGATION_FLAGS: String = "UNKNOWN_SHOP_INVESTIGATION_BITFLAGS"
const UNKNOWN_RDATA_E44F18_1C: String = "UNKNOWN_RDATA_DWORD_E44F18_E44F1C"

var context: ShopContext = null
var connection_man: ShopConnectionMan = null
var order_man: ShopOrderMan = null
var play_wnd: ShopPlayWnd = null
var slot_wnd: ShopSlotWnd = null
var portrait_wnd: PortraitWnd = null
var avatar_ctx: AvatarContextMyInfo = null
var inventory_man: UserInventoryMan = null


# @orig_method: 0x00807149 CShopStageNew::CShopStageNew
func _init() -> void:
	super._init(-1)
	context = ShopContext.new()
	connection_man = ShopConnectionMan.new()
	order_man = ShopOrderMan.new()
	play_wnd = ShopPlayWnd.new()
	slot_wnd = ShopSlotWnd.new()
	avatar_ctx = AvatarContextMyInfo.new()
	portrait_wnd = PortraitWnd.new(avatar_ctx)
	inventory_man = null


# @c_ref: sub_8BDAD0, sub_802CAD (purchase gate blocking Luxury items when char is not upgraded)
func can_purchase_item(item_type: int, item_char_id: int, base_char_slot: int = 0) -> Dictionary:
	if item_type == 19 and item_char_id >= 0:
		var eff_char: int = item_char_id
		if inventory_man != null:
			eff_char = inventory_man.get_effective_char(base_char_slot)
		if not GOAvatar.is_avatar_group_compatible(item_char_id, eff_char):
			var notice: UpgradeBomberNoticeDlg = UpgradeBomberNoticeDlg.new(GOAvatar.get_base_char_id(item_char_id))
			return {
				"ok": false,
				"reason": "upgrade_required",
				"notice_skin": notice.notice_skin_key,
			}
	return {"ok": true, "reason": ""}


# @c_ref: CShopStageNew::TryPreviewSync (syncs PortraitWnd & ShopPlayWnd simultaneously)
func preview_shop_item(char_id: int, item_type: int, item_char_id: int, slot: int, item_num: int) -> bool:
	var ok: bool = false
	if portrait_wnd != null:
		ok = portrait_wnd.sync_preview(char_id, item_type, item_char_id, slot, item_num)
	return ok


func on_leave() -> void:
	if play_wnd != null:
		play_wnd.close()
	if slot_wnd != null:
		slot_wnd.close()
	if portrait_wnd != null:
		portrait_wnd.close()
	if connection_man != null:
		connection_man.disconnect_shop()
	super.on_leave()
