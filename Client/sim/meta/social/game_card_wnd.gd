# @orig_class: CGameCardWnd
# @c_ref: myinfo_dialog_matrix.md (CGameCardWnd)
# @status: done
class_name GameCardWnd
extends UIDialog

const SPRITE_BACK_PREMIUM_DECO: String = "MyInfo/MP_Back_PremiumDeco"
const SPRITE_ITEM_BAG: String = "MyInfo/MP_ItemBag"

var cards: Array[Dictionary] = []
var selected_card_index: int = -1


# @c_ref: CGameCardWnd::CGameCardWnd
func _init() -> void:
	super._init()
	cards = []
	selected_card_index = -1


func set_cards(p_cards: Array[Dictionary]) -> void:
	cards = p_cards.duplicate(true)
	selected_card_index = 0 if not cards.is_empty() else -1
