# @orig_class: CUserPetMan
# @status: done
class_name UserPetMan
extends UserPetTable

var active_pet_id: int = -1
var owned_pets: Dictionary = {} # pet_id -> canonical account_schema.json pet record


# @orig_method: 0x009640BE CUserPetMan::CUserPetMan
func _init() -> void:
	super._init()
	active_pet_id = -1
	owned_pets = {}


# @orig_method: 0x009640E9 CUserPetMan::~CUserPetMan
func dispose() -> void:
	active_pet_id = -1
	owned_pets.clear()
	super.dispose()


func reset_owned_pets() -> void:
	active_pet_id = -1
	owned_pets.clear()


func equip_pet(pet_id: int) -> bool:
	if not pets_by_id.has(pet_id) and not owned_pets.has(pet_id):
		return false
	active_pet_id = pet_id
	return true


func load_from_account_pets(raw_pets: Variant, equipped_item_id: int = -1) -> void:
	owned_pets.clear()
	active_pet_id = -1
	if raw_pets is Array:
		for raw_p in (raw_pets as Array):
			if not (raw_p is Dictionary):
				continue
			var pd: Dictionary = raw_p as Dictionary
			var pid: int = int(pd.get("pet_id", 0))
			if pid <= 0:
				continue
			var item_id: int = 4000 + pid
			var rec: Dictionary = {
				"pet_id": pid,
				"pet_name": str(pd.get("pet_name", "Thú Cưng #%02d" % pid)),
				"pet_stage": clampi(int(pd.get("pet_stage", 1)), 0, 3),
				"is_limitless_unsealed": int(pd.get("is_limitless_unsealed", 0)),
				"feed_expire_time": str(pd.get("feed_expire_time", "2026-12-31T00:00:00Z")),
				"satiety_days": maxi(int(pd.get("satiety_days", 0)), 0),
			}
			owned_pets[pid] = rec
			if equipped_item_id == item_id:
				active_pet_id = pid
	if active_pet_id < 0 and equipped_item_id >= 4001 and equipped_item_id <= 4027:
		active_pet_id = equipped_item_id - 4000


func sync_from_inventory(inv: ItemInventoryNew) -> void:
	if inv == null:
		return
	var equipped_pid: int = -1
	for it: UserItem in inv.get_items_in_bag(ItemBagMapper.BAG_PET):
		if it == null or it.is_expired():
			continue
		var pid: int = it.item_id - 4000 if (it.item_id >= 4001 and it.item_id <= 4027) else it.item_id
		if pid <= 0:
			continue
		if not owned_pets.has(pid):
			owned_pets[pid] = {
				"pet_id": pid,
				"pet_name": it.item_name if not it.item_name.is_empty() else ("Thú Cưng #%02d" % pid),
				"pet_stage": 1,
				"is_limitless_unsealed": 1 if it.is_permanent() else 0,
				"feed_expire_time": "2026-12-31T00:00:00Z",
				"satiety_days": maxi(it.remaining_days, 10 if it.is_permanent() else 0),
			}
		if it.equipped:
			equipped_pid = pid
	if equipped_pid > 0:
		active_pet_id = equipped_pid


func feed_pet(pet_id: int = -1, add_days: int = 1) -> bool:
	var target_pid: int = pet_id if pet_id > 0 else active_pet_id
	if target_pid <= 0 or not owned_pets.has(target_pid):
		return false
	var rec: Dictionary = owned_pets[target_pid] as Dictionary
	rec["satiety_days"] = mini(int(rec.get("satiety_days", 0)) + maxi(add_days, 1), 365)
	owned_pets[target_pid] = rec
	return true


func unseal_limitless(pet_id: int = -1) -> bool:
	var target_pid: int = pet_id if pet_id > 0 else active_pet_id
	if target_pid <= 0 or not owned_pets.has(target_pid):
		return false
	var rec: Dictionary = owned_pets[target_pid] as Dictionary
	rec["is_limitless_unsealed"] = 1
	owned_pets[target_pid] = rec
	return true


func get_active_pet_record() -> Dictionary:
	if active_pet_id > 0 and owned_pets.has(active_pet_id):
		return (owned_pets[active_pet_id] as Dictionary).duplicate(true)
	if active_pet_id > 0 and pets_by_id.has(active_pet_id):
		return (pets_by_id[active_pet_id] as Dictionary).duplicate(true)
	return {}


func export_account_pets() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var pids: Array = owned_pets.keys()
	pids.sort()
	for pid in pids:
		var rec: Dictionary = owned_pets[pid] as Dictionary
		out.append(rec.duplicate(true))
	return out

