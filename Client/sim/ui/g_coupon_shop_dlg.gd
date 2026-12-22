# @orig_class: CGCouponShopDlg
# @c_ref: shop_charte_matrix.md, shop_emote_matrix.md, game_slot_matrix.md (CGCouponShopDlg embeds IDSlot, GameSlot, GOAvatar)
# @status: done
class_name GCouponShopDlg
extends UIDialog

const UNKNOWN_SERVER_COUPON_FLAGS: String = "UNKNOWN_SERVER_COUPON_FLAGS"
const BTN_ID_EXIT: int = 2
const SPRITE_BT_SEL_CHA_DOWN: String = "MyInfo/MP_BtSelChaDown"
const SPRITE_BT_SEL_CHA_UP: String = "MyInfo/MP_BtSelChaUp"
const SPRITE_BAR_SEL_CHA: String = "MyInfo/MP_BarSelCha"
const SPRITE_CHA_MEMO: String = "MyInfo/Cha_memo"
const SPRITE_SEL_ZERO: String = "MyInfo/Selzero"
const SPRITE_BT_EXIT: String = "MyInfo/MP_BtExit"

var id_slot: IDSlot = null
var game_slot: GameSlot = null
var preview_avatar: GOAvatar = null
var coupon_balance: int = 0
var selected_coupon_item_id: int = -1


# @c_ref: CGCouponShopDlg::CGCouponShopDlg
func _init() -> void:
	super._init()
	id_slot = IDSlot.new()
	game_slot = GameSlot.new(0)
	preview_avatar = GOAvatar.new()
	coupon_balance = 0
	selected_coupon_item_id = -1


# @c_ref: CGCouponShopDlg::PreviewCouponItem (AvatarDeco / Slot / Fanfare preview)
func preview_item(item_type: int, item_char_id: int, slot: int, item_num: int) -> bool:
	selected_coupon_item_id = item_num
	match item_type:
		19: # AvatarDeco
			return preview_avatar.equip_from_tuple(item_char_id, slot, item_num)
		4: # Slot deco
			return not game_slot.slot_decorator.set_slot_layer(slot, item_num).is_empty()
		18: # Fanfare
			return game_slot.fanfare_actor.play(item_num)
		_:
			return false
