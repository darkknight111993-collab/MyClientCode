# @orig_class: CGOShopBomber
# @status: done
class_name GOShopBomber
extends GOBomber

var preview_state: int = GameplayEnums.EBomberState.BOMBER_IDLE
var preview_action_index: int = 0
var preview_item_id: int = -1
var preview_effect_id: int = -1
var preview_dir: int = DIR_DOWN
var action_queue: Array[ShopAction] = []
var is_shield_active: bool = false
var is_scanner_active: bool = false
var is_trapped_in_bubble: bool = false
var last_used_normal_item_id: int = AssetEnums.EItemCode.ITEM_BOMB
var last_used_special_item_id: int = AssetEnums.EItemCode.ITEM_SHIELD
var placed_bombs: Array[Dictionary] = []
var active_explosions: Array[Dictionary] = []
var _spring_active: bool = false
var _spring_start: Vector2 = Vector2.ZERO
var _spring_target: Vector2 = Vector2.ZERO
var _spring_elapsed_ticks: int = 0
var _spring_total_ticks: int = 14


# @orig_method: 0x007EECF2 CGOShopBomber::CGOShopBomber
func _init() -> void:
	super._init()
	preview_state = GameplayEnums.EBomberState.BOMBER_IDLE
	preview_action_index = 0
	preview_item_id = -1
	preview_effect_id = -1
	preview_dir = DIR_DOWN
	action_queue = []
	placed_bombs = []
	active_explosions = []


# @orig_method: 0x007EEA58 CGOShopBomber::~CGOShopBomber
func dispose() -> void:
	for act: ShopAction in action_queue:
		if act != null:
			act.dispose()
	action_queue.clear()
	placed_bombs.clear()
	active_explosions.clear()
	preview_item_id = -1
	preview_effect_id = -1


func set_preview_dir(p_dir: int) -> void:
	preview_dir = clampi(p_dir, DIR_LEFT, DIR_DOWN)
	move_dir = preview_dir
	facing_dir = preview_dir
	custom_state_name = ""
	if preview_state == GameplayEnums.EBomberState.BOMBER_WALK:
		set_state_and_reset(STATE_WALK_BASE + preview_dir)
	elif not is_trapped_in_bubble:
		set_state_and_reset(STATE_STOP_BASE + preview_dir)


func play_custom_preview_state(state_name: String, duration_ticks: int = 36) -> void:
	custom_state_name = state_name
	action_state_ticks = maxi(duration_ticks, 0)
	anim_index = 0
	anim_counter = 0


func get_bomb_deco_template() -> String:
	var tpl: String = str(cosmetic_loadout.get("bomb_tpl", ""))
	if not tpl.is_empty():
		return tpl
	var bomb_spec: Variant = cosmetic_loadout.get("bomb", null)
	if bomb_spec is Dictionary:
		var bdict: Dictionary = bomb_spec as Dictionary
		var nested_tpl: String = str(bdict.get("resolved_template", bdict.get("template", "")))
		if not nested_tpl.is_empty():
			return nested_tpl
	if bomb_deco_id > 0:
		return "BombDeco/Bomb%03d" % bomb_deco_id
	return "Bomb/BasicBomb"


func enqueue_action(action: ShopAction) -> void:
	if action != null:
		action_queue.append(action)


func reset_preview() -> void:
	action_queue.clear()
	preview_action_index = 0
	placed_bombs.clear()
	active_explosions.clear()
	is_shield_active = false
	is_scanner_active = false
	is_trapped_in_bubble = false
	is_trapped = false
	custom_state_name = ""
	preview_state = GameplayEnums.EBomberState.BOMBER_IDLE
	trap_bubble_state = -1
	buff_timers["shield"] = 0
	bomber_effects.clear()
	emitted_sounds.clear()
	_spring_active = false
	set_state_and_reset(STATE_STOP_BASE + preview_dir)


func is_spring_jumping() -> bool:
	return _spring_active


func start_preview_spring_jump(target_tile: Vector2i, duration_ticks: int = 14) -> void:
	_spring_active = true
	_spring_start = Vector2(float(pos_x), float(pos_y))
	_spring_target = Vector2(float(target_tile.x * 40), float(target_tile.y * 40 + 39))
	_spring_elapsed_ticks = 0
	_spring_total_ticks = maxi(1, duration_ticks)
	start_mount_hop(_spring_total_ticks)
	play_action_state(STATE_JUMP_BASE + DIR_DOWN, _spring_total_ticks)
	emitted_sounds.append(AssetEnums.ESoundId.SOUND_SPRING)


func lock_in_bubble() -> void:
	is_trapped_in_bubble = true
	is_trapped = true
	trap_bubble_state = 0
	custom_state_name = ""
	action_state_ticks = 0
	idle_ticks = 0
	preview_state = GameplayEnums.EBomberState.BOMBER_TRAPPED
	set_state_and_reset(STATE_LOCKED_IN)
	emitted_sounds.append(AssetEnums.ESoundId.SOUND_LOCKED_IN)


func release_from_bubble() -> void:
	is_trapped_in_bubble = false
	is_trapped = false
	trap_bubble_state = -1
	custom_state_name = ""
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


const MAX_PREVIEW_BOMBS: int = 3 # sub_7EEB0A (0x7eeb74): < 3
const PREVIEW_BOMB_FUSE_MS: int = 2000 # sub_7EEB0A (0x7eeba2): GetTickCount() + 2000
const PREVIEW_EXPLOSION_MS: int = 660 # covers max 19 arm frames + stagger delay at 30ms/tick


func place_preview_bomb(tile_pos: Vector2i, bomb_length: int, is_remote: bool = false, p_fuse_ms: int = PREVIEW_BOMB_FUSE_MS) -> void:
	if placed_bombs.size() >= MAX_PREVIEW_BOMBS:
		return
	for existing: Dictionary in placed_bombs:
		if existing.get("tile", Vector2i(-1, -1)) == tile_pos:
			return
	placed_bombs.append({
		"tile": tile_pos,
		"length": bomb_length,
		"remote": is_remote,
		"fuse_ms": maxi(p_fuse_ms, 1),
		"template": get_bomb_deco_template(),
	})
	custom_state_name = ""
	emitted_sounds.append(AssetEnums.ESoundId.SOUND_BOMB_IGNITE)


func update_actions(delta_ms: int) -> void:
	while preview_action_index < action_queue.size():
		var current: ShopAction = action_queue[preview_action_index]
		if current == null or current.execute(delta_ms):
			preview_action_index += 1
		else:
			break
	if delta_ms > 0:
		if _spring_active:
			_spring_elapsed_ticks += 1
			var t: float = clampf(float(_spring_elapsed_ticks) / float(_spring_total_ticks), 0.0, 1.0)
			var p: Vector2 = _spring_start.lerp(_spring_target, t)
			set_pos(int(roundf(p.x)), int(roundf(p.y)))
			if t >= 1.0:
				_spring_active = false
		var kept_exps: Array[Dictionary] = []
		for ex: Dictionary in active_explosions:
			var erem: int = int(ex.get("rem_ms", 0)) - delta_ms
			if erem > 0:
				ex["rem_ms"] = erem
				kept_exps.append(ex)
		active_explosions = kept_exps
		var kept_bombs: Array[Dictionary] = []
		for b: Dictionary in placed_bombs:
			var rem: int = int(b.get("fuse_ms", PREVIEW_BOMB_FUSE_MS)) - delta_ms
			if rem > 0:
				b["fuse_ms"] = rem
				kept_bombs.append(b)
			else:
				active_explosions.append({
					"tile": b.get("tile", Vector2i.ZERO),
					"length": maxi(1, int(b.get("length", 1))),
					"rem_ms": PREVIEW_EXPLOSION_MS,
				})
				emitted_sounds.append(AssetEnums.ESoundId.SOUND_BOMB_EXPLODE)
		placed_bombs = kept_bombs
	if int(buff_timers.get("shield", 0)) <= 0:
		is_shield_active = false
	if action_state_ticks <= 0 and not custom_state_name.is_empty():
		custom_state_name = ""
	if not is_trapped_in_bubble and not is_trapped and action_state_ticks <= 0 and mount_hop_ticks <= 0:
		var d: int = clampi(preview_dir, DIR_LEFT, DIR_DOWN)
		if preview_state == GameplayEnums.EBomberState.BOMBER_WALK:
			if state != STATE_WALK_BASE + d:
				set_state_and_reset(STATE_WALK_BASE + d)
		elif state != STATE_STOP_BASE + d and state != STATE_BLINK:
			set_state_and_reset(STATE_STOP_BASE + d)
	step_anim()
