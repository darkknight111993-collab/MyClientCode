# @orig_class: CLuckyCardSelectDlg
# @c_ref: game_screen_matrix.md (CLuckyCardSelectDlg)
# @status: done
class_name LuckyCardSelectDlg
extends UIDialog

var cards: Array[Dictionary] = []
var chosen_index: int = -1


func setup_cards(p_cards: Array[Dictionary]) -> void:
	cards = p_cards.duplicate(true)
	chosen_index = -1


func pick_card(idx: int) -> Dictionary:
	if idx < 0 or idx >= cards.size() or chosen_index >= 0:
		return {}
	chosen_index = idx
	return cards[idx]
