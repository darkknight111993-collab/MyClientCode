# @orig_class: CMagicBoxResultView
# @status: done
class_name MagicBoxResultView
extends UIDialog

var result_item: UserItem = null
var result_grade: int = 1
var reveal_ticks: int = 0


# @orig_method: 0x0094B2A4 CMagicBoxResultView::CMagicBoxResultView
func _init() -> void:
	super._init()
	result_item = null
	result_grade = 1
	reveal_ticks = 0


func show_result(item: UserItem, grade: int = 1, ticks: int = 30) -> void:
	result_item = item
	result_grade = maxi(grade, 1)
	reveal_ticks = maxi(ticks, 1)
	create({"modal": false}, false)


func step_reveal() -> bool:
	if not is_open:
		return false
	reveal_ticks -= 1
	if reveal_ticks <= 0:
		close()
		return false
	return true
