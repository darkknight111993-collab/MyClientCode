# @orig_class: CMagicBookMarketSlotWnd
# @c_ref: game_slot_matrix.md, shop_charte_matrix.md (CMagicBookMarketSlotWnd)
# @status: done
class_name MagicBookMarketSlotWnd
extends MarketSlotWnd

var spell_grade_filter: int = -1


# @c_ref: CMagicBookMarketSlotWnd::CMagicBookMarketSlotWnd
func _init() -> void:
	super._init()
	spell_grade_filter = -1


func set_grade_filter(grade: int) -> void:
	spell_grade_filter = grade
