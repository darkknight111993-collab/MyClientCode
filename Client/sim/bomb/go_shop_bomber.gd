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


func reset_preview() -> void:
	action_queue.clear()
	preview_action_index = 0
	placed_bombs.clear()
	is_shield_active = false
	is_scanner_active = false
	is_trapped_in_bubble = false
	preview_state = GameplayEnums.EBomberState.BOMBER_IDLE
	trap_bubble_state = -1
	buff_timers["shield"] = 0
	bomber_effects.clear()
	set_state_and_reset(STATE_STOP_BASE + DIR_DOWN)


func lock_in_bubble() -> void:
	is_trapped_in_bubble = true
	trap_bubble_state = 0
	preview_state = GameplayEnums.EBomberState.BOMBER_TRAPPED
	set_state_and_reset(STATE_LOCKED_IN)
	emitted_sounds.append(AssetEnums.ESoundId.SOUND_LOCKED_IN)


func release_from_bubble() -> void:
	is_trapped_in_bubble = false
	trap_bubble_state = -1
	preview_state = GameplayEnums.EBomberState.BOMBER_IDLE
	play_action_state(STATE_RELEASE, 12)
	emitted_sounds.append(AssetEnums.ESoundId.SOUND_RELEASE)


func activate_shield() -> void:
	is_shield_active = true
	buff_timers["shield"] = 120
	emitted_sounds.append(AssetEnums.ESoundId.SOUND_SHIELD_ON)


func activate_scanner() -> void:
	is_scanner_active = true
	attach_bomber_effect("Item/Scanner", false)


func place_preview_bomb(tile_pos: Vector2i, bomb_length: int, is_remote: bool = false) -> void:
	placed_bombs.append({
		"tile": tile_pos,
		"length": bomb_length,
		"remote": is_remote,
		"fuse_ms": 2100,
	})
	play_action_state(STATE_THROW_BASE + get_facing_dir(), 10)
	emitted_sounds.append(AssetEnums.ESoundId.SOUND_BOMB_IGNITE)


func update_actions(delta_ms: int) -> void:
	while preview_action_index < action_queue.size():
		var current: ShopAction = action_queue[preview_action_index]
		if current == null or current.execute(delta_ms):
			preview_action_index += 1
		else:
			break
	if delta_ms > 0:
		var kept_bombs: Array[Dictionary] = []
		for b: Dictionary in placed_bombs:
			var rem: int = int(b.get("fuse_ms", 2100)) - delta_ms
			if rem > 0:
				b["fuse_ms"] = rem
				kept_bombs.append(b)
		placed_bombs = kept_bombs
	if int(buff_timers.get("shield", 0)) <= 0:
		is_shield_active = false
	if not is_trapped_in_bubble and action_state_ticks <= 0 and mount_hop_ticks <= 0:
		if preview_state == GameplayEnums.EBomberState.BOMBER_WALK:
			if state < STATE_WALK_BASE or state > STATE_WALK_BASE + 3:
				set_state_and_reset(STATE_WALK_BASE + DIR_DOWN)
		elif state != STATE_STOP_BASE + DIR_DOWN and state != STATE_BLINK:
			set_state_and_reset(STATE_STOP_BASE + DIR_DOWN)
	step_anim()
