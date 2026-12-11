# @orig_class: CMagicBoxDlg
# @status: done
class_name MagicBoxDlg
extends UIDialog

const REQUIRED_MATERIALS: int = 2

var material_sns: Array[int] = []
var result_view: MagicBoxResultView = null
var synthesis_count: int = 0


# @orig_method: 0x00948C7E CMagicBoxDlg::CMagicBoxDlg
func _init() -> void:
	super._init()
	material_sns = []
	result_view = MagicBoxResultView.new()
	synthesis_count = 0


func add_material_sn(sn: int) -> bool:
	if material_sns.size() >= REQUIRED_MATERIALS or material_sns.has(sn):
		return false
	material_sns.append(sn)
	return true


# @orig_method: 0x0154307E CMagicBoxDlg::Synthesize
func synthesize(inventory: ItemInventoryNew) -> UserItem:
	if inventory == null or material_sns.size() < REQUIRED_MATERIALS:
		return null
	for sn: int in material_sns:
		var it: UserItem = inventory.find_by_sn(sn)
		if it == null or it.locked or it.equipped:
			return null
	for sn: int in material_sns:
		inventory.remove_item_by_sn(sn, 1)
	material_sns.clear()
	synthesis_count += 1
	var reward: UserItem = inventory.add_user_item(
		6000 + synthesis_count,
		"MagicBox Aura #%d" % synthesis_count,
		UserItem.CATEGORY_DECO,
		1,
		5
	)
	result_view.show_result(reward, 2, 30)
	return reward
