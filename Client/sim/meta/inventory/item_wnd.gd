# @orig_class: CItemWnd
# @status: done
class_name ItemWnd
extends UIDialog

var equipped_preview_ids: Array[int] = []
var active_tab: int = 0


# @orig_method: 0x008113D6 CItemWnd::CItemWnd
func _init() -> void:
	super._init()
	equipped_preview_ids = []
	active_tab = 0


func sync_from_inventory(inventory: ItemInventoryNew) -> void:
	equipped_preview_ids.clear()
	if inventory == null:
		return
	for sn_val in inventory.equipped_sn_by_slot.values():
		var it: UserItem = inventory.find_by_sn(int(sn_val))
		if it != null:
			equipped_preview_ids.append(it.item_id)
