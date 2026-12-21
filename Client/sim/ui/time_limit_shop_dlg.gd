# @orig_class: CTimeLimitShopDlg
# @c_ref: game_slot_matrix.md (CTimeLimitShopDlg positioned at (510, 120))
# @status: done
class_name TimeLimitShopDlg
extends UIDialog

const DIALOG_POS: Vector2i = Vector2i(510, 120)
const UNKNOWN_SERVER_TIME_LIMIT_FLAGS: String = "UNKNOWN_SERVER_TIME_LIMIT_FLAGS"

var game_slot: GameSlot = null
var preview_avatar: GOAvatar = null
var remaining_seconds: int = 0
var offer_items: Array[Dictionary] = []


# @c_ref: CTimeLimitShopDlg::CTimeLimitShopDlg
func _init() -> void:
	super._init()
	game_slot = GameSlot.new(0)
	preview_avatar = GOAvatar.new()
	remaining_seconds = 0
	offer_items = []


func set_offers(p_offers: Array[Dictionary], p_remaining_sec: int) -> void:
	offer_items = p_offers.duplicate(true)
	remaining_seconds = maxi(0, p_remaining_sec)


func preview_offer(item_type: int, item_char_id: int, slot: int, item_num: int) -> bool:
	if item_type == 19:
		return preview_avatar.equip_from_tuple(item_char_id, slot, item_num)
	if item_type == 4:
		return not game_slot.slot_decorator.set_slot_layer(slot, item_num).is_empty()
	if item_type == 18:
		return game_slot.fanfare_actor.play(item_num)
	return false
