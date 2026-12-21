# @orig_class: CShopStageNew
# @c_ref: sub_807149, sub_8BDAD0, sub_802CAD, dword_E44F18/1C (game_slot_matrix.md §5.1)
# @status: done
class_name ShopStageNew
extends Stage

# Server-side shop investigation bitflags remain Unknown (no server binary)
const UNKNOWN_SERVER_INVESTIGATION_FLAGS: String = "UNKNOWN_SHOP_INVESTIGATION_BITFLAGS"

# Resolved .rdata dword_E44F18/1C (0x00E44F18..0x00E44F67, 10 catalog slots)
# Small slots 0..5: S_BtItemSlot01, dx=75, slot +(28,2), buy +(14,71), button IDs 5750..5755
# Large slots 6..9: S_BtItemSlot02, dx=114, slot +(11,11), buy +(39,112)/(17,112), button IDs 5756..5759
const SMALL_SLOT_SPRITE: String = "Shop/S_BtItemSlot01"
const LARGE_SLOT_SPRITE: String = "Shop/S_BtItemSlot02"
const SMALL_SLOT_OFFSET: Vector2i = Vector2i(28, 2)
const SMALL_BUY_OFFSET: Vector2i = Vector2i(14, 71)
const LARGE_SLOT_OFFSET: Vector2i = Vector2i(11, 11)
const LARGE_BUY_OFFSET_PRIMARY: Vector2i = Vector2i(39, 112)
const LARGE_BUY_OFFSET_ALT: Vector2i = Vector2i(17, 112)
const BUY_BTN_ID_BASE: int = 5750

const CATALOG_SLOTS_E44F18_1C: Array[Vector2i] = [
	Vector2i(33, 295), Vector2i(108, 295), Vector2i(183, 295),
	Vector2i(258, 295), Vector2i(333, 295), Vector2i(408, 295),
	Vector2i(25, 407), Vector2i(139, 407), Vector2i(253, 407), Vector2i(367, 407),
]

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


# @c_ref: dword_E44F18/1C (game_slot_matrix.md §5.1)
static func get_catalog_slot_layout(slot_idx: int) -> Dictionary:
	if slot_idx < 0 or slot_idx >= CATALOG_SLOTS_E44F18_1C.size():
		return {}
	var is_large: bool = slot_idx >= 6
	return {
		"index": slot_idx,
		"pos": CATALOG_SLOTS_E44F18_1C[slot_idx],
		"sprite": LARGE_SLOT_SPRITE if is_large else SMALL_SLOT_SPRITE,
		"slot_offset": LARGE_SLOT_OFFSET if is_large else SMALL_SLOT_OFFSET,
		"buy_offset": LARGE_BUY_OFFSET_PRIMARY if is_large else SMALL_BUY_OFFSET,
		"buy_button_id": BUY_BTN_ID_BASE + slot_idx,
		"is_large": is_large,
	}


# @c_ref: sub_8BDAD0, sub_802CAD (purchase gate blocking Luxury items when char is not upgraded)
func can_purchase_item(item_type: int, item_char_id: int, base_char_slot: int = 0) -> Dictionary:
	if item_type == 19 and item_char_id >= 0:
		var eff_char: int = base_char_slot
		if inventory_man != null:
			eff_char = inventory_man.get_effective_char_id(0, base_char_slot)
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
