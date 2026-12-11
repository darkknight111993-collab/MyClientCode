# @orig_class: CPetBagDialog
# @status: done
class_name PetBagDialog
extends UIDialog

var pet_items: Array[UserItem] = []
var equipped_pet_sn: int = -1


# @orig_method: 0x004EA8BE CPetBagDialog::CPetBagDialog
func _init() -> void:
	super._init()
	pet_items = []
	equipped_pet_sn = -1


func load_from_inventory(inventory: ItemInventoryNew) -> void:
	pet_items.clear()
	equipped_pet_sn = -1
	if inventory == null:
		return
	pet_items = inventory.get_items_in_bag(ItemBagMapper.BAG_PET)
	for it: UserItem in pet_items:
		if it.equipped:
			equipped_pet_sn = it.item_sn
			break


func equip_pet(inventory: ItemInventoryNew, sn: int) -> bool:
	if inventory == null:
		return false
	if inventory.equip_by_sn(sn):
		equipped_pet_sn = sn
		return true
	return false
