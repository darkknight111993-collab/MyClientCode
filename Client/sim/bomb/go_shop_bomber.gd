# @orig_class: CGOShopBomber
# @status: done
class_name GOShopBomber
extends GOBomber

var preview_state: int = GameplayEnums.EBomberState.BOMBER_IDLE
var preview_action_index: int = 0
var preview_item_id: int = -1
var preview_effect_id: int = -1
var action_queue: Array[ShopAction] = []
var is_shield_active: bool = false
var is_scanner_active: bool = false
var is_trapped_in_bubble: bool = false
var last_used_normal_item_id: int = AssetEnums.EItemCode.ITEM_BOMB
var last_used_special_item_id: int = AssetEnums.EItemCode.ITEM_SHIELD
var placed_bombs: Array[Dictionary] = []


# @orig_method: 0x007EECF2 CGOShopBomber::CGOShopBomber
func _init() -> void:
	super._init()
	preview_state = GameplayEnums.EBomberState.BOMBER_IDLE
	preview_action_index = 0
	preview_item_id = -1
	preview_effect_id = -1
	action_queue = []
	placed_bombs = []


# @orig_method: 0x007EEA58 CGOShopBomber::~CGOShopBomber
func dispose() -> void:
	for act: ShopAction in action_queue:
		if act != null:
			act.dispose()
	action_queue.clear()
	placed_bombs.clear()
	preview_item_id = -1
	preview_effect_id = -1


func enqueue_action(action: ShopAction) -> void:
	if action != null:
		action_queue.append(action)


func lock_in_bubble() -> void:
	is_trapped_in_bubble = true
	preview_state = GameplayEnums.EBomberState.BOMBER_TRAPPED
	emitted_sounds.append(AssetEnums.ESoundId.SOUND_LOCKED_IN)


func release_from_bubble() -> void:
	is_trapped_in_bubble = false
	preview_state = GameplayEnums.EBomberState.BOMBER_IDLE
	emitted_sounds.append(AssetEnums.ESoundId.SOUND_RELEASE)


func activate_shield() -> void:
	is_shield_active = true
	emitted_sounds.append(AssetEnums.ESoundId.SOUND_SHIELD_ON)


func activate_scanner() -> void:
	is_scanner_active = true


func place_preview_bomb(tile_pos: Vector2i, bomb_length: int, is_remote: bool = false) -> void:
	placed_bombs.append({
		"tile": tile_pos,
		"length": bomb_length,
		"remote": is_remote,
	})
	emitted_sounds.append(AssetEnums.ESoundId.SOUND_BOMB_IGNITE)


func update_actions(delta_ms: int) -> void:
	if preview_action_index >= action_queue.size():
		return
	var current: ShopAction = action_queue[preview_action_index]
	if current == null or current.execute(delta_ms):
		preview_action_index += 1
