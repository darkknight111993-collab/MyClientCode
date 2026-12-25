# @orig_class: CLuckyCardSelectDlg
# @c_ref: ca_part1.c:404554-404586 (code_0193.c: sub_5E905B ctor)
# @status: partial
class_name LuckyCardSelectDlg
extends UIDialog

const CARD_COUNT: int = 3 # sub_9DC18E(this + 52, 712, 3, ...) and (this + 982, 28, 3, ...)
const SLOT_COUNT: int = 2 # sub_9DC18E(this + 1018, 28, 2, ...)
const DEFAULT_TIMER_VALUE: int = 5 # this[975] = 5 in sub_5E905B

const CARD_POSITIONS: Array[Vector2i] = [
	Vector2i(71, 211),  # this[1006..1007] in sub_5E8F31
	Vector2i(198, 211), # this[1008..1009] in sub_5E8F31
	Vector2i(325, 211), # this[1010..1011] in sub_5E8F31
]

var c_field_974: int = 0 # this[974]
var timer_value: int = DEFAULT_TIMER_VALUE # this[975] = 5
var c_field_976_978: Array[int] = [0, 0, 0] # this[976..978]
var card_labels: Array[String] = ["", "", ""] # this+982 (3 strings)
var slot_labels: Array[String] = ["", ""] # this+1018 (2 strings)
var card_positions: Array[Vector2i] = [Vector2i(71, 211), Vector2i(198, 211), Vector2i(325, 211)]
var player_pick_flags: Array[int] = [0, 0] # this[1012..1013] in sub_5E89A3
var player_pick_cards: Array[int] = [-1, -1] # this[1014..1015] in sub_5E89A3
var slot_card_ids: Array[int] = [-1, -1] # this[1016..1017] in sub_5E8F31
var c_field_1032_1035: Array[int] = [0, 0, 0, 0] # this[1032..1035]

# Local helper state for card selection simulation.
var cards: Array[Dictionary] = []
var chosen_index: int = -1


# @orig_method: 0x005E905B CLuckyCardSelectDlg::CLuckyCardSelectDlg
# @c_ref: ca_part1.c:404554-404586 (sub_5E905B -> sub_5E8F31, sub_5E89A3)
func _init() -> void:
	super._init()
	c_field_974 = 0
	timer_value = DEFAULT_TIMER_VALUE
	c_field_976_978 = [0, 0, 0]
	c_field_1032_1035 = [0, 0, 0, 0]
	cards = []
	chosen_index = -1
	reset_layout_c()
	reset_picks_c()


# @orig_method: 0x005E8F31 CLuckyCardSelectDlg::ResetLayout
# @c_ref: ca_part1.c:404478-404551 (sub_5E8F31)
func reset_layout_c() -> void:
	card_labels = ["", "", ""]
	slot_labels = ["", ""]
	slot_card_ids = [-1, -1]
	card_positions = CARD_POSITIONS.duplicate()
	c_field_1032_1035[0] = 0


# @orig_method: 0x005E89A3 CLuckyCardSelectDlg::ResetPicks
# @c_ref: ca_part1.c:404106-404121 (sub_5E89A3)
func reset_picks_c() -> void:
	player_pick_flags = [0, 0]
	player_pick_cards = [-1, -1]


func setup_cards(p_cards: Array[Dictionary]) -> void:
	cards = p_cards.duplicate(true)
	chosen_index = -1


func pick_card(idx: int, player_idx: int = 0) -> Dictionary:
	if idx < 0 or idx >= cards.size() or chosen_index >= 0:
		return {}
	chosen_index = idx
	if player_idx >= 0 and player_idx < SLOT_COUNT:
		player_pick_flags[player_idx] = 1
		player_pick_cards[player_idx] = idx
	return cards[idx]
