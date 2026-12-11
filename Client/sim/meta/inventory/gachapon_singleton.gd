# @orig_class: CGachaponSingleton
# @status: done
class_name GachaponSingleton
extends RefCounted

var reward_pool: Array[Dictionary] = []
var roll_cost_lucci: int = 500
var rng_state: int = 2025
var handlers: Array[IGachaponHandler] = []


# @orig_method: 0x0091D97B CGachaponSingleton::CGachaponSingleton
func _init() -> void:
	roll_cost_lucci = 500
	rng_state = 2025
	handlers = []
	reward_pool = [
		{"item_id": 5001, "item_name": "Golden Needle x5", "weight": 45, "grade": 1, "category": UserItem.CATEGORY_CONSUME, "qty": 5},
		{"item_id": 5002, "item_name": "Crystal Hat", "weight": 35, "grade": 2, "category": UserItem.CATEGORY_AVATAR, "qty": 1, "slot": 1},
		{"item_id": 5003, "item_name": "Starlight Wings", "weight": 20, "grade": 3, "category": UserItem.CATEGORY_DECO, "qty": 1, "slot": 5},
	]


func register_handler(handler: IGachaponHandler) -> void:
	if handler != null and not handlers.has(handler):
		handlers.append(handler)


func _next_rand(modulus: int) -> int:
	if modulus <= 1:
		return 0
	rng_state = (rng_state * 1103515245 + 12345) & 0x7FFFFFFF
	return rng_state % modulus


# @orig_method: 0x01517D7B CGachaponSingleton::Roll
func roll(inventory: ItemInventoryNew) -> UserItem:
	if inventory == null or inventory.lucci_balance < roll_cost_lucci or reward_pool.is_empty():
		return null
	inventory.lucci_balance -= roll_cost_lucci
	var total_w: int = 0
	for entry: Dictionary in reward_pool:
		total_w += maxi(int(entry.get("weight", 1)), 1)
	var pick: int = _next_rand(total_w)
	var acc: int = 0
	var chosen: Dictionary = reward_pool[0]
	for entry: Dictionary in reward_pool:
		acc += maxi(int(entry.get("weight", 1)), 1)
		if pick < acc:
			chosen = entry
			break
	var u: UserItem = inventory.add_user_item(
		int(chosen["item_id"]),
		str(chosen["item_name"]),
		int(chosen.get("category", UserItem.CATEGORY_CONSUME)),
		int(chosen.get("qty", 1)),
		int(chosen.get("slot", UserItem.SLOT_NONE))
	)
	for h: IGachaponHandler in handlers:
		h.on_gachapon_result(int(chosen["item_id"]), str(chosen["item_name"]), int(chosen.get("grade", 1)))
	return u
