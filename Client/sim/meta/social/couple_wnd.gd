# @orig_class: CCoupleWnd
# @c_ref: myinfo_dialog_matrix.md §4 (sub_80EDE2, sub_80C983)
# @status: done
class_name CoupleWnd
extends UIDialog

const SPRITE_ITEM_EVENT_ICON: String = "Item/ItemEventIcon"

var partner_display: String = ""
var couple_level: int = 1
var bonus_exp_pct: int = 0


# @orig_method: 0x0080C4EA CCoupleWnd::CCoupleWnd
func _init() -> void:
	super._init()
	partner_display = ""
	couple_level = 1
	bonus_exp_pct = 0


func sync_from_manager(mgr: CoupleManager) -> void:
	if mgr == null or not mgr.is_coupled():
		partner_display = ""
		couple_level = 0
		bonus_exp_pct = 0
		return
	partner_display = mgr.partner_name
	couple_level = CoupleHelper.compute_couple_level(mgr.love_points)
	bonus_exp_pct = CoupleHelper.get_bonus_exp_percent(mgr.love_points)
