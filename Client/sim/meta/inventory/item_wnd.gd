# @orig_class: CItemWnd
# @status: done
class_name ItemWnd
extends UIDialog

const BTN_ID_CAT_BASE: int = 5100
const SPRITE_BACK_ITEM_DECO: String = "MyInfo/MP_Back_ItemDeco"
const SPRITE_ITEM_BAG: String = "MyInfo/MP_ItemBag"
const SPRITE_BT_ITEM_BACK_LIST: Array[String] = [
	"MyInfo/MP_BtItemBack00",
	"MyInfo/MP_BtItemBack01",
	"MyInfo/MP_BtItemBack02",
	"MyInfo/MP_BtItemBack03",
]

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
	var seen: Dictionary = {}
	for sn_val in inventory.equipped_sn_by_slot.values():
		var sn_i: int = int(sn_val)
		if seen.has(sn_i):
			continue
		var it: UserItem = inventory.find_by_sn(sn_i)
		if it != null:
			seen[sn_i] = true
			equipped_preview_ids.append(it.item_id)
	for layer_sn_val in inventory.equipped_slot_deco_sn_by_layer.values():
		var lsn: int = int(layer_sn_val)
		if seen.has(lsn):
			continue
		var lit: UserItem = inventory.find_by_sn(lsn)
		if lit != null:
			seen[lsn] = true
			equipped_preview_ids.append(lit.item_id)
