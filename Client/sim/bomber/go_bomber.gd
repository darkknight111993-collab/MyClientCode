# @orig_class: CGOBomber
# @status: done
class_name GOBomber
extends GOCharacter

const POS_HISTORY_SIZE: int = 18
const SHIELD_FX_COUNT: int = 4
const MOTION_BLUR_FX_COUNT: int = 6
const SHINY_BLUR_FX_COUNT: int = 12
const FLOOR_BLUR_POOL_SIZE: int = 10
const TRAP_OVERLAP_MIN_AREA: int = 400
const BOMB_CORE_INSET: int = 15                # 0x0059DA6F: 10x10 inner bomb core [x+15..x+24, y-24..y-15]
const FLAME_OVERLAP_PERCENT: int = 66          # 0x005951F6: 66% of 32x15 feet hitbox (= 316 px^2)
const AI_FLAME_OVERLAP_NUM: int = 2            # 0x00798E02: 2/3 of 32x15 feet hitbox (= 320 px^2)
const AI_FLAME_OVERLAP_DEN: int = 3
const DEFAULT_SHIP_FUEL: int = 680
const LOW_FUEL_THRESHOLD: int = 240
const SFX_SLOW_TILE_EXIT: int = 48
const SFX_SLOW_TILE_ENTER: int = 49

# Authentic Character/C00_A..C07_A state indices from ObjectTable/objecttable.json
const STATE_BLINK: int = 0
const STATE_DIE: int = 1
const STATE_FAINT: int = 2
const STATE_HURRAH: int = 3
const STATE_RIDE_BASE: int = 4        # 4..7: Ride Left/Up/Right/Down
const STATE_STOP_RIDE_BASE: int = 8   # 8..11: Stop Ride Left/Up/Right/Down
const STATE_STOP_BASE: int = 12       # 12..15: Stop Left/Up/Right/Down
const STATE_THROW_BASE: int = 16      # 16..19: Throw Left/Up/Right/Down
const STATE_WALK_BASE: int = 20       # 20..23: Walk Left/Up/Right/Down
const STATE_START: int = 24           # 24: Match Start Intro
const STATE_LOCKED_IN: int = 25       # 25: Trapped in Water Bubble
const STATE_RELEASE: int = 26         # 26: Bubble Release / Dismount Hop
const STATE_SLIDE_BASE: int = 27      # 27..30: Slide Left/Up/Right/Down (Banana)
const STATE_JUMP_BASE: int = 31       # 31..34: Jump Left/Up/Right/Down (Spring/Hop)
const STATE_DRILL_BASE: int = 35      # 35..38: Drill Left/Up/Right/Down
const STATE_SLIDE_RIDE_BASE: int = 39 # 39..42: Slide Ride Left/Up/Right/Down
const STATE_GHOST_APPEAR: int = 43    # 43: Ghost Cloak Appear
const STATE_GHOST_WALK_BASE: int = 44 # 44..47: Ghost Walk Left/Up/Right/Down
const STATE_GHOST_STOP_BASE: int = 48 # 48..51: Ghost Stop Left/Up/Right/Down
const STATE_GHOST_DISAPPEAR: int = 57 # 57: Ghost Cloak Disappear

# @c_ref: CGOBomber ctor (ca_part1.c:348114-348115) — this[2623]=15 (mount), this[2626]=50 (dismount)
const SHIP_RIDE_MOUNT_TICKS: int = 15
const SHIP_RIDE_DISMOUNT_TICKS: int = 50

const SHIELD_FX_TEMPLATES: Array[String] = [
	"Item/ShieldOn",
	"Item/ShieldFlash",
	"Item/TeamShieldOn",
	"Item/TeamShieldFlash",
]

# @c_ref: ca_unpacked.exe .rdata tables for absorbed/held CGOFieldItem (0x005A700B, 0x0059900F)
const ABSORB_ITEM_MAX_FRAME: int = 8
const ABSORB_ITEM_CLEAR_FRAME: int = 9
const HELD_ITEM_SCALE: float = 0.55        # dbl_C34088 (0x00C34088)
const HELD_ITEM_OFFSET_X: int = 12         # sub_59900F: v16 += 12
const HELD_ITEM_ALPHA: int = 153           # sub_59900F: alpha = 153 (sub_A270D0)

const ABSORB_ITEM_BEHIND_TABLE: Array = [  # byte_E2E8E8 (4x9): 1=behind, 0=front
	[1, 1, 1, 1, 1, 0, 0, 0, 0],
	[1, 1, 1, 1, 1, 1, 1, 1, 1],
	[1, 1, 1, 1, 1, 0, 0, 0, 0],
	[1, 1, 1, 1, 1, 0, 0, 0, 0],
]
const ABSORB_ITEM_TRANSLUCENT_TABLE: Array = [ # byte_E2E8C4 (4x9): 1=alpha 153, 0=alpha 255
	[1, 1, 1, 1, 1, 1, 1, 0, 0],
	[1, 1, 1, 1, 1, 1, 1, 1, 1],
	[1, 1, 1, 1, 1, 1, 1, 0, 0],
	[1, 1, 1, 1, 1, 1, 1, 0, 0],
]
const ABSORB_ITEM_OFFSET_X_TABLE: Array = [ # dword_E2E810 (4x9): signed int32 X offset
	[12, 12, 12, 5, 5, -8, -8, -16, -16],
	[12, 12, 12, 10, 10, 7, 7, 5, 5],
	[12, 12, 12, 13, 13, 20, 20, 27, 27],
	[12, 12, 12, 10, 10, 7, 7, 5, 5],
]
const ABSORB_ITEM_SCALE_TABLE: Array[float] = [ # dbl_E2E910 (9)
	0.55, 0.55, 0.55, 0.65, 0.65, 0.9, 0.9, 1.0, 1.0,
]

var external_ctx: IBomberExternalContext = null
var bomb_owner: RefCounted = null
var stage: RefCounted = null
var map_grid: TileGrid = null

var is_dead: bool = false
var player_slot: int = 0
var trap_bubble_state: int = -1
var is_popped: bool = false
var is_trapped: bool:
	get:
		return trap_bubble_state >= 0
	set(v):
		trap_bubble_state = 0 if v else -1
		if v:
			stop_emotion()
var team_color: int = -1
var is_mounted_ship: bool = false
var buff_timers: Dictionary = {}
var in_slow_tile: bool = false
var trap_protected: bool = false

var snap_target_x: int = 0
var snap_target_y: int = 0
var is_snapping: bool = false

var ship: GOShip = null
var ship_turbo_override: bool = false
var emotion_actor: GOEmotionActor = null
var emotion_block_flag: bool = false # @orig_field: this[2333] (sub_594D4A; exact C++ name [UNKNOWN])
var char_decorator_set: GOCharDecoratorSet = null
var held_item_id: int = -1           # @orig_field: this[2335] (sub_59900F / sub_598F08)
var held_item_template: String = ""
var held_item_queue_count: int = 0   # @orig_field: this[2460] (sub_414543 / sub_413F32)
var absorbed_item_active: bool = false
var absorbed_item_template: String = "" # @orig_field: this[2474] (sub_595F46)
var absorbed_item_dir: int = 0
var absorbed_item_frame: int = 0     # @orig_field: this[2473] (sub_595F46 / sub_5A63D6)
var absorbed_item_pop_flag: bool = false # @orig_field: this[2336] (sub_594DAF / sub_594866)
var field_item: GOFieldItem = null     # @orig_field: this[2474] (+9896, CGOFieldItem)
var ginseng_effect: GOGinsengEffect = null # @orig_field: this+3352 (CGOGinsengEffect)
var elec_display: GOElecDisplay = null     # @orig_field: this+6868 (CGOElecDisplay)
var bubble_fx: GameObject = null
var shield_fx: Array[GameObject] = []
var bomber_effects: Array[GOBomberEffect] = []
var overhead_icon_fx: GOBomberIconEffect = null
var motion_blur_fx: Array[GameObject] = []
var shiny_blur_fx: Array[GameObject] = []
var floor_blur_effects: Array[GOMotionBlur] = []

var jump_row: int = -1
var jump_col: int = -1
var jump_half_dur: int = 0
var jump_step: int = 0
var jump_duration: int = 0
var jump_dir: int = 0
var jump_tile_hops: int = 0
var jump_denom: int = 1
var jump_peak: int = 0
var jump_timer: int = 0
var jump_target_x: int = 0
var jump_target_y: int = 0
var action_state_ticks: int = 0
var idle_ticks: int = 0
var mount_hop_ticks: int = 0
var mount_hop_duration: int = 0
# @c_ref: m_nShipRideCounter (this+2380 / this[595]) — >0 mounting (15..1), <0 dismounting (-50..-1), 0 idle
var ship_ride_counter: int = 0
var ship_ride_target_x: int = 0
var ship_ride_target_y: int = 0

var active_item_id: int = -1
var active_item_charges: int = 0
var active_item_aux: int = 0

var prev_cell_x: int = -1
var prev_cell_y: int = -1
var pos_history: Array[Vector2i] = []
var pos_history_idx: int = 0

var char_id: int = 255
var can_kick_bombs: bool = false
var custom_state_name: String = ""
var cosmetic_loadout: Dictionary = {}
var bomb_deco_id: int = 0
var exp_deco_id: int = 0
var char_deco_type: int = 0
var blur_type: int = GOMotionBlur.BLUR_NONE
var adv_motion_blur: bool = false
var last_eff_speed: int = 5
var _floor_blur_pool_cursor: int = 0
var _floor_blur_step_cd: int = 0
var _last_trail_pos: Vector2i = Vector2i(-1, -1)
var pos_history_count: int = 0
var char_speed_bonus: bool = false
var ghost_flag: bool = false
var anim_tick: int = 0
var locked_in_ticks: int = 0
var ship_fuel: int = DEFAULT_SHIP_FUEL
var fuel_warn_low_sent: bool = false
var fuel_warn_empty_sent: bool = false
var fuel_drain_toggle: bool = false
var _rail_tile_cb: Callable = Callable()
# @c_ref: sub_89B0D4 / sub_599BAC..sub_599CB5 — active CShipAttr ability flags (1..6)
var ship_ability_flags: Dictionary = {1: false, 2: false, 3: false, 4: false, 5: false, 6: false}
# @c_ref: ca_part1.c:630876-630887 — shield flash threshold in ticks derived from ItemAttr p4 / 30
var shield_flash_ticks: int = 33
var team_shield_flash_ticks: int = 33
var invuln_timer: int = 0
var rescue_timer: int = 0
var state_snapshot: Dictionary = {}
var tile_effect_flag: bool = false
var overlay_hidden: bool = false
var is_ice_sliding: bool = false

var base_speed: int = 5
var max_speed_override: int = 5
var curse_override_active: bool = false
var slow_curse_active: bool = false
var speed_boost_active: bool = false
var speed_cap: int = 9
var black_devil_ticks: int = 0
var move_dir: int = -1
var move_input_dir: int = -1
var max_height_bound: int = 0

var emitted_sounds: Array[int] = []
var emitted_events: Array[Dictionary] = []

var _bomb_blocked_cb: Callable = Callable()
var _tile_passable_cb: Callable = Callable()
var _tile_move_check_cb: Callable = Callable()
var _slow_tile_cb: Callable = Callable()
var _item_pickup_cb: Callable = Callable()


# @orig_method: 0x005A3F7D CGOBomber::CGOBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init()
	stage = p_stage
	external_ctx = p_ctx
	ship = GOShip.new(self)
	emotion_actor = GOEmotionActor.new()
	char_decorator_set = GOCharDecoratorSet.new()
	field_item = GOFieldItem.new()
	ginseng_effect = GOGinsengEffect.new()
	elec_display = GOElecDisplay.new()
	bubble_fx = GameObject.new()

	shield_fx.clear()
	for _i in range(SHIELD_FX_COUNT):
		shield_fx.append(GameObject.new())

	motion_blur_fx.clear()
	for _i in range(MOTION_BLUR_FX_COUNT):
		motion_blur_fx.append(GameObject.new())

	shiny_blur_fx.clear()
	for _i in range(SHINY_BLUR_FX_COUNT):
		shiny_blur_fx.append(GameObject.new())

	floor_blur_effects.clear()
	for _i in range(FLOOR_BLUR_POOL_SIZE):
		floor_blur_effects.append(GOMotionBlur.new())

	pos_history.resize(POS_HISTORY_SIZE)
	reset_attrs()


# @orig_method: 0x005A09AB CGOBomber::ResetAttrs
func reset_attrs() -> void:
	is_dead = false
	player_slot = 0
	trap_bubble_state = -1
	is_popped = false
	team_color = -1
	is_mounted_ship = false
	ship_turbo_override = false
	curse_override_active = false
	slow_curse_active = false
	speed_boost_active = false
	black_devil_ticks = 0
	buff_timers = {
		"reverse_curse": 0,
		"slow_curse": 0,
		"no_bomb_curse": 0,
		"min_power_curse": 0,
		"moonwalk": 0,
		"ghost_cloak": 0,
		"red_devil": 0,
		"snow_bomb": 0,
		"shield": 0,
		"team_shield": 0,
		"devil": 0,
		"superman": 0,
		"superstar": 0,
		"clone_bomber": 0,
		"dive": 0,
		"mask": 0,
	}
	ship_ability_flags = {1: false, 2: false, 3: false, 4: false, 5: false, 6: false}
	shield_flash_ticks = 33
	team_shield_flash_ticks = 33
	in_slow_tile = false
	trap_protected = false

	snap_target_x = pos_x
	snap_target_y = pos_y
	is_snapping = false

	jump_row = -1
	jump_col = -1
	jump_half_dur = 0
	jump_step = 0
	jump_duration = 0
	jump_dir = 0
	jump_tile_hops = 0
	jump_denom = 1
	jump_peak = 0
	jump_timer = 0
	jump_target_x = 0
	jump_target_y = 0

	active_item_id = -1
	active_item_charges = 0
	active_item_aux = 0

	prev_cell_x = -1
	prev_cell_y = -1
	pos_history_idx = 0
	pos_history_count = 0
	pos_history.fill(Vector2i.ZERO)
	_last_trail_pos = Vector2i(-1, -1)
	_floor_blur_pool_cursor = 0
	_floor_blur_step_cd = 0
	blur_type = GOMotionBlur.BLUR_NONE
	adv_motion_blur = false
	last_eff_speed = base_speed

	char_id = 255
	custom_state_name = ""
	bomb_deco_id = 0
	exp_deco_id = 0
	char_deco_type = 0
	char_speed_bonus = false
	ghost_flag = false
	anim_tick = 0
	locked_in_ticks = 0
	ship_fuel = DEFAULT_SHIP_FUEL
	invuln_timer = 0
	rescue_timer = 0
	state_snapshot.clear()
	tile_effect_flag = false
	overlay_hidden = false
	is_ice_sliding = false
	move_dir = -1
	move_input_dir = -1
	emitted_sounds.clear()
	emitted_events.clear()

	# @orig_method: 0x005A0F21 CGOBomber::InitBubble
	emotion_block_flag = false
	if emotion_actor != null:
		emotion_actor.stop_emotion()
	held_item_id = -1
	held_item_template = ""
	held_item_queue_count = 0
	absorbed_item_active = false
	absorbed_item_template = ""
	absorbed_item_dir = 0
	absorbed_item_frame = 0
	absorbed_item_pop_flag = false
	if field_item != null:
		field_item.stop_absorb()
	if ginseng_effect != null:
		ginseng_effect.deactivate()
	if elec_display != null:
		elec_display.stop()
	if char_decorator_set != null:
		char_decorator_set.enabled = true
		for si in range(GOCharDecoratorSet.MAX_SLOTS):
			char_decorator_set.clear_slot(si)
	if bubble_fx != null:
		bubble_fx.bind_template("Bomb/Bubble", -1, [])
		bubble_fx.set_valid(false)

	for i in range(mini(shield_fx.size(), SHIELD_FX_TEMPLATES.size())):
		shield_fx[i].bind_template(SHIELD_FX_TEMPLATES[i], -1, [])
		shield_fx[i].set_valid(false)
	bomber_effects.clear()
	overhead_icon_fx = null

	for mb in floor_blur_effects:
		mb.reset_blur()


func set_map_grid(grid: TileGrid) -> void:
	map_grid = grid


func set_bomb_blocked_callback(cb: Callable) -> void:
	_bomb_blocked_cb = cb


func set_tile_passable_callback(cb: Callable) -> void:
	_tile_passable_cb = cb


func set_tile_move_check_callback(cb: Callable) -> void:
	_tile_move_check_cb = cb


func set_slow_tile_callback(cb: Callable) -> void:
	_slow_tile_cb = cb


func set_item_pickup_callback(cb: Callable) -> void:
	_item_pickup_cb = cb


func is_flying_mount() -> bool:
	return (
		is_mounted_ship
		and ship != null
		and ship.is_valid
		and (
			ship.ship_id == AssetEnums.EShipId.SHIP_AIRSHIP
			or ship.ship_id == AssetEnums.EShipId.SHIP_AIRSHIP_BROKEN
			or ship.ship_id == AssetEnums.EShipId.SHIP_CHICKEN
			or bool(ActiveItemMan.get_ship_spec(ship.ship_id).get("can_fly", false))
		)
	)


# @orig_method: 0x0059C5CF CGOBomber::IsNormalAlive
func is_normal_alive() -> bool:
	return trap_bubble_state < 0 and not is_popped


# @orig_method: 0x005950BB CGOBomber::GetGridCell / 0x00594AE3
func get_grid_cell() -> Vector2i:
	return Vector2i(int((pos_x + 20) / TILE_SIZE), int((pos_y - 15) / TILE_SIZE))


func get_mount_dir() -> int:
	if move_dir >= 0 and move_dir <= 3:
		return move_dir
	return DIR_DOWN


# @orig_method: 0x00594B68 CGOBomber::GetTileHitbox
func get_tile_hitbox() -> Rect2i:
	return Rect2i(pos_x, pos_y - TILE_BOTTOM_OFFSET, TILE_SIZE, TILE_SIZE)


# @orig_method: 0x00594B2D CGOBomber::GetFlameHitbox
func get_body_hitbox() -> Rect2i:
	return Rect2i(pos_x + 4, pos_y - 15, 32, 15)


# @orig_method: 0x00594B2D CGOBomber::GetFlameHitbox
func get_flame_hitbox() -> Rect2i:
	return get_body_hitbox()


# @orig_method: 0x005951F6 CGOBomber::GetFlameOverlapPercent
func get_flame_overlap_percent() -> int:
	return FLAME_OVERLAP_PERCENT


# @orig_method: 0x005A6184 CGOBomber::CanBeHitByFlame
func can_be_hit_by_flame() -> bool:
	if not is_valid or is_dead or is_trapped or invuln_timer > 0 or jump_duration > 0 or is_ship_transitioning():
		return false
	if int(buff_timers.get("shield", 0)) > 0 or int(buff_timers.get("team_shield", 0)) > 0:
		return false
	return true


# @orig_method: 0x005A0083 CGOBomber::GetCoreHitbox / 0x005A02DF sub_5A02DF
func get_core_hitbox(pickup_mode: bool = false, is_tiny: bool = false) -> Rect2i:
	var base := Rect2i(pos_x + 17, pos_y - 22, 6, 6) if is_tiny else Rect2i(pos_x + 10, pos_y - 29, 20, 20)
	if pickup_mode:
		return Rect2i(base.position.x, base.position.y - 15, base.size.x, base.size.y + 15)
	return base


# @orig_method: 0x0059DA6F CGOBomber::CollideAndPush (10x10 inner bomb core)
func get_bomb_core_hitbox() -> Rect2i:
	return Rect2i(
		pos_x + BOMB_CORE_INSET,
		pos_y - TILE_BOTTOM_OFFSET + BOMB_CORE_INSET,
		TILE_SIZE - BOMB_CORE_INSET * 2,
		TILE_SIZE - BOMB_CORE_INSET * 2
	)


# @orig_method: 0x0059979F CGOBomber::IsReverseControlCurse
func is_reverse_control_curse() -> bool:
	return int(buff_timers.get("reverse_curse", 0)) > 0 or int(buff_timers.get("devil", 0)) > 0


func has_any_curse() -> bool:
	return (
		is_reverse_control_curse()
		or slow_curse_active
		or curse_override_active
		or black_devil_ticks > 0
		or int(buff_timers.get("no_bomb_curse", 0)) > 0
		or int(buff_timers.get("min_power_curse", 0)) > 0
		or int(buff_timers.get("moonwalk", 0)) > 0
	)


func clear_all_curses() -> void:
	for ck in ["reverse_curse", "devil", "slow_curse", "no_bomb_curse", "min_power_curse", "moonwalk"]:
		buff_timers[ck] = 0
	slow_curse_active = false
	curse_override_active = false
	black_devil_ticks = 0


# @orig_method: 0x0059EC93 CGOBomber::GetBaseSpeed
func get_base_speed(on_water_or_slow_tile: bool = false) -> int:
	if curse_override_active:
		if is_mounted_ship and ship != null and ship.is_valid and jump_timer >= 0:
			return ship.get_secondary_speed() if on_water_or_slow_tile else ship.attr_speed[0]
		return max_speed_override
	if slow_curse_active:
		return 2
	if is_mounted_ship and ship != null and ship.is_valid and jump_timer >= 0:
		return ship.get_secondary_speed() if on_water_or_slow_tile else ship.attr_speed[0]
	if speed_boost_active:
		return mini(base_speed + 4, speed_cap)
	if int(buff_timers.get("superstar", 0)) > 0:
		# Item/SuperStarEffect (144 ticks, SFX 444/445; sub_5751B9)
		return mini(base_speed + 2, speed_cap)
	return base_speed


# @c_ref: sub_89B0D4 (ca_part2.c:66858-66879) + sub_599BAC..sub_599CB5 (ca_part1.c:340215-340306)
func apply_ship_abilities(abilities: Array, enable: bool) -> void:
	for raw_code in abilities:
		var code: int = int(raw_code)
		if code >= 1 and code <= 6:
			ship_ability_flags[code] = enable
			if code == 4:
				# sub_599C0F (ca_unpacked.exe 0x599C23): push 0x2A8 (680); ca.exe.c truncated char arg to 168.
				ship_fuel = DEFAULT_SHIP_FUEL
				fuel_warn_low_sent = false
				fuel_warn_empty_sent = false
				fuel_drain_toggle = false


func set_rail_tile_callback(cb: Callable) -> void:
	_rail_tile_cb = cb


func has_ship_ability(code: int) -> bool:
	return bool(ship_ability_flags.get(code, false))


# @orig_method: 0x0058ED4D CGOAvatar::SetCharacter (via CGOBomber)
func set_char_id_and_avatar(p_char_id: int, p_team_color: int = -1) -> void:
	char_id = p_char_id
	if p_team_color >= 0:
		team_color = p_team_color
		avatar_color_id = p_team_color
	var code: String = CharacterCatalog.get_char_code(char_id)
	set_character_prefix("Character/%s" % code, char_id)
	if not avatar_layer_paths.is_empty():
		template_name = avatar_layer_paths[0]
	if not cosmetic_loadout.is_empty():
		apply_cosmetic_loadout_to_avatar_slots(cosmetic_loadout, char_id)
	if emotion_actor != null:
		emotion_actor.set_char_id(char_id)
		emotion_actor.set_team_color(team_color)


# @orig_method: 0x00594CA9 CGOBomber::IsEmotionActive
func is_emotion_active() -> bool:
	return emotion_actor != null and emotion_actor.is_active()


# @orig_method: 0x00594CB4 CGOBomber::StopEmotion
func stop_emotion() -> void:
	if emotion_actor != null:
		emotion_actor.stop_emotion()


# @orig_method: 0x00595D7A CGOBomber::PlayEmotion
func play_emotion(
	p_cat: int,
	p_anim_id: int,
	p_loop: bool = false,
	p_char_id: int = -1,
	template_validator: Callable = Callable()
) -> bool:
	if is_mounted_ship or is_dead or not is_normal_alive() or emotion_block_flag:
		return false
	if emotion_actor == null:
		return false
	var eff_char_id: int = p_char_id if p_char_id >= 0 else (char_id if char_id != 255 else avatar_char_id)
	return emotion_actor.play_emotion(eff_char_id, team_color, p_cat, p_anim_id, p_loop, template_validator)


func apply_cosmetic_loadout(loadout: Dictionary) -> void:
	cosmetic_loadout = loadout
	bomb_deco_id = int(loadout.get("bomb_deco_id", 0))
	exp_deco_id = int(loadout.get("exp_deco_id", CosmeticRegistry.resolve_exp_deco_id_for_bomb_deco(bomb_deco_id, loadout)))
	char_deco_type = int(loadout.get("char_deco_type", 0))
	blur_type = int(loadout.get("blur_type", GOMotionBlur.BLUR_NONE))
	adv_motion_blur = bool(loadout.get("adv_motion_blur", false))
	if avatar_prefix.is_empty() and char_id != 255:
		set_character_prefix("Character/%s" % CharacterCatalog.get_char_code(char_id), char_id)
	apply_cosmetic_loadout_to_avatar_slots(loadout, char_id if char_id != 255 else avatar_char_id)


func attach_bomber_effect(tpl: String, persist: bool = true) -> GOBomberEffect:
	if tpl.is_empty():
		return null
	var fx := GOBomberEffect.new(self, tpl, persist)
	fx.init_bomber_effect(self, tpl, [{"frames": [{"delay": 4}]}])
	bomber_effects.append(fx)
	return fx


func attach_overhead_icon(path: String) -> void:
	if path.is_empty():
		overhead_icon_fx = null
		return
	overhead_icon_fx = GOBomberIconEffect.new(self, path)
	overhead_icon_fx.init_icon(true)


func set_overhead_icon(path: String) -> void:
	attach_overhead_icon(path)


# @orig_method: 0x005A700B CGOBomber::Draw (legacy CharDeco behind/front helper; distinct from byte_E2E8E8 absorbed-item table)
func is_char_deco_behind_dir(p_dir: int = -1) -> bool:
	var d: int = p_dir if (p_dir >= 0 and p_dir <= 3) else get_facing_dir()
	# Standard wing/aura CharDecos draw behind when facing Down/Left/Right
	# and in front when facing Up (char_deco_type == 0 default).
	if char_deco_type == 1:
		return d == DIR_UP
	return d != DIR_UP


# @orig_method: 0x005A700B CGOBomber::Draw (legacy CharDeco per-direction X offset helper; distinct from dword_E2E810 absorbed-item table)
func get_char_deco_dir_offset(p_dir: int = -1) -> Vector2i:
	var d: int = p_dir if (p_dir >= 0 and p_dir <= 3) else get_facing_dir()
	match d:
		DIR_LEFT:
			return Vector2i(2, 0)
		DIR_RIGHT:
			return Vector2i(-2, 0)
		_:
			return Vector2i.ZERO


# @orig_method: 0x005A700B CGOBomber::Draw (0x005A71B0..0x005A72AA, 0x005A7544..0x005A763E)
static func get_absorbed_item_draw_params(p_dir: int, p_frame: int) -> Dictionary:
	if p_dir < 0 or p_dir > 3 or p_frame < 0 or p_frame > ABSORB_ITEM_MAX_FRAME:
		return {"valid": false}
	var behind: bool = int(ABSORB_ITEM_BEHIND_TABLE[p_dir][p_frame]) != 0
	var translucent: bool = int(ABSORB_ITEM_TRANSLUCENT_TABLE[p_dir][p_frame]) != 0
	var alpha: int = 153 if translucent else 255
	var offset_x: int = s32(int(ABSORB_ITEM_OFFSET_X_TABLE[p_dir][p_frame]))
	var scale: float = float(ABSORB_ITEM_SCALE_TABLE[p_frame])
	return {
		"valid": true,
		"behind": behind,
		"translucent": translucent,
		"alpha": alpha,
		"offset_x": offset_x,
		"scale": scale,
	}


# @orig_method: 0x0059900F CGOBomber::DrawHeldItem
static func get_held_item_draw_params() -> Dictionary:
	return {
		"offset_x": HELD_ITEM_OFFSET_X,
		"offset_y": 0,
		"scale": HELD_ITEM_SCALE,
		"alpha": HELD_ITEM_ALPHA,
	}


# @orig_method: 0x00595F46 CGOBomber::StartAbsorbedFieldItem
func start_absorbed_field_item(p_template: String, p_dir: int) -> bool:
	if not emotion_block_flag:
		return false
	absorbed_item_frame = 0
	absorbed_item_dir = clampi(p_dir, 0, 3)
	absorbed_item_template = p_template
	absorbed_item_active = not p_template.is_empty()
	if field_item != null:
		if absorbed_item_active:
			field_item.start_absorb(absorbed_item_dir, p_template)
		else:
			field_item.stop_absorb()
	return absorbed_item_active


# @orig_method: 0x005A63D6 CGOBomber::ClearAbsorbedFieldItem
func clear_absorbed_field_item() -> void:
	absorbed_item_active = false
	absorbed_item_template = ""
	absorbed_item_frame = 0
	if field_item != null:
		field_item.stop_absorb()


# @orig_method: 0x0059923A CGOBomber::DrawShip (ca_part1.c:339701-339715)
func is_ship_blink_visible() -> bool:
	if not is_mounted_ship or ship == null or not ship.is_valid:
		return false
	if ship_ride_counter < 0:
		return ship_ride_counter <= -10 and ((-ship_ride_counter) % 8) >= 4
	if ship_ride_counter > 0:
		return true
	if invuln_timer > 0 and (invuln_timer % 8) >= 4:
		return false
	return true


func get_active_state_name() -> String:
	if is_trapped and not is_dead:
		return "Locking"
	if not custom_state_name.is_empty():
		return custom_state_name
	var dirs: Array[String] = ["Left", "Up", "Right", "Down"]
	if state == STATE_BLINK:
		return "Blink"
	if state == STATE_DIE:
		return "Die"
	if state == STATE_FAINT:
		return "Faint"
	if state == STATE_HURRAH:
		return "Hurrah"
	if state == STATE_START:
		return "Start"
	if state == STATE_LOCKED_IN:
		return "Locking"
	if state == STATE_RELEASE:
		return "Release"
	if state >= STATE_RIDE_BASE and state <= STATE_RIDE_BASE + 3:
		return "Ride" + dirs[state - STATE_RIDE_BASE]
	if state >= STATE_STOP_RIDE_BASE and state <= STATE_STOP_RIDE_BASE + 3:
		return "StopRide" + dirs[state - STATE_STOP_RIDE_BASE]
	if state >= STATE_STOP_BASE and state <= STATE_STOP_BASE + 3:
		return "Stop" + dirs[state - STATE_STOP_BASE]
	if state >= STATE_THROW_BASE and state <= STATE_THROW_BASE + 3:
		return "Throw" + dirs[state - STATE_THROW_BASE]
	if state >= STATE_WALK_BASE and state <= STATE_WALK_BASE + 3:
		return "Walk" + dirs[state - STATE_WALK_BASE]
	if state >= STATE_SLIDE_BASE and state <= STATE_SLIDE_BASE + 3:
		return "SlideJump_" + dirs[state - STATE_SLIDE_BASE]
	if state >= STATE_JUMP_BASE and state <= STATE_JUMP_BASE + 3:
		return "Jump_" + dirs[state - STATE_JUMP_BASE]
	if state >= STATE_DRILL_BASE and state <= STATE_DRILL_BASE + 3:
		return "Dril_" + dirs[state - STATE_DRILL_BASE]
	if state >= STATE_SLIDE_RIDE_BASE and state <= STATE_SLIDE_RIDE_BASE + 3:
		return "SlideRide_" + dirs[state - STATE_SLIDE_RIDE_BASE]
	if state == STATE_GHOST_APPEAR:
		return "GhostAppear"
	if state >= STATE_GHOST_WALK_BASE and state <= STATE_GHOST_WALK_BASE + 3:
		return "GhostWalk" + dirs[state - STATE_GHOST_WALK_BASE]
	if state >= STATE_GHOST_STOP_BASE and state <= STATE_GHOST_STOP_BASE + 3:
		return "GhostStop" + dirs[state - STATE_GHOST_STOP_BASE]
	if state == STATE_GHOST_DISAPPEAR:
		return "GhostDisappear"
	return "StopDown"


func _step_attached_effects() -> void:
	if bubble_fx != null:
		var want_bubble: bool = is_trapped and not is_dead
		if want_bubble:
			var target_bst: int = clampi(trap_bubble_state, 0, 2)
			if not bubble_fx.is_valid:
				bubble_fx.set_valid(true)
				bubble_fx.set_pos(pos_x, pos_y)
				bubble_fx.sync_last_update_pos()
				bubble_fx.set_state_and_reset(target_bst)
			else:
				bubble_fx.sync_last_update_pos()
				bubble_fx.set_pos(pos_x, pos_y)
				if bubble_fx.state != target_bst:
					bubble_fx.set_state_and_reset(target_bst)
			if bubble_fx.step_anim() <= 0:
				bubble_fx.anim_counter = s32(bubble_fx.anim_counter + 1)
		elif bubble_fx.is_valid:
			if bubble_fx.state == 1 or bubble_fx.state == 2:
				var exp_res: int = bubble_fx.step_anim()
				if exp_res == 2 or exp_res == ANIM_FINISHED or exp_res <= 0:
					bubble_fx.set_valid(false)
			else:
				bubble_fx.set_valid(false)
	var sh_ticks: int = int(buff_timers.get("shield", 0))
	var tsh_ticks: int = int(buff_timers.get("team_shield", 0))
	if shield_fx.size() >= 4:
		var use_flash: bool = sh_ticks > 0 and sh_ticks <= shield_flash_ticks
		var use_team_flash: bool = tsh_ticks > 0 and tsh_ticks <= team_shield_flash_ticks
		var want_shields: Array[bool] = [
			sh_ticks > 0 and not use_flash,
			use_flash,
			tsh_ticks > 0 and not use_team_flash,
			use_team_flash,
		]
		for si in range(4):
			var sfx: GameObject = shield_fx[si]
			if want_shields[si]:
				if not sfx.is_valid:
					sfx.set_valid(true)
					sfx.set_pos(pos_x, pos_y)
					sfx.sync_last_update_pos()
				else:
					sfx.sync_last_update_pos()
					sfx.set_pos(pos_x, pos_y)
				sfx.step_anim()
			elif sfx.is_valid:
				sfx.set_valid(false)
	var kept: Array[GOBomberEffect] = []
	for bfx: GOBomberEffect in bomber_effects:
		if bfx == null:
			continue
		bfx.sync_last_update_pos()
		bfx.step_anim()
		if bfx.is_valid:
			kept.append(bfx)
	bomber_effects = kept


# @orig_method: 0x005A2960 CGOBomber::GetMotionBlurTrailCount
func get_motion_blur_trail_count(eff_speed: int) -> int:
	if blur_type == GOMotionBlur.BLUR_NONE or blur_type == GOMotionBlur.BLUR_OFF:
		return 0
	if eff_speed < 6:
		return 0
	if eff_speed >= 8:
		return 12 if adv_motion_blur else 4
	return 10 if adv_motion_blur else 3


# @orig_method: 0x00595CB6 CGOBomber::GetEffectiveSpeed
func get_effective_speed(on_water_or_slow_tile: bool = false) -> int:
	var spd: int = get_base_speed(on_water_or_slow_tile)
	var has_adv_blur_bonus: bool = adv_motion_blur and blur_type != GOMotionBlur.BLUR_NONE
	if ((char_id != 255 and char_speed_bonus) or has_adv_blur_bonus) and spd >= 6:
		spd += 1 if (anim_tick % 3) != 0 else 0
	return s32(spd)


func apply_ship_speed_modifiers(speed: int) -> int:
	var spd: int = speed
	# Matches C++ sub_5A6244 (ca.exe.c:349464): fuel/turbo modifier applies ONLY when sub_599C5D (ability 4 / Kart) is active.
	if is_mounted_ship and bool(ship_ability_flags.get(4, false)):
		if ship_fuel < LOW_FUEL_THRESHOLD:
			spd = int(spd / 2)
		elif ship_fuel == 0:
			# Intentional parity with ca.exe sub_5A6244: original binary checks `if (fuel >= 240) { if (!fuel) v58 = 2; } else v58 /= 2;`.
			spd = 2
		var turbo: bool = ship_turbo_override or (ship != null and ship.is_special_mount_anim())
		if turbo:
			spd *= 2
	return s32(spd)


# @orig_method: 0x00598C9F CGOBomber::SnapToTileCenter
func snap_to_tile_center(speed: int) -> int:
	if not is_normal_alive():
		return 0
	var dx: int = absi(pos_x - snap_target_x)
	var dy: int = absi(pos_y - snap_target_y)
	var total: int = dx + dy
	if total == 0:
		is_snapping = false
		return 0
	var step_budget: int = int(5 * speed / 4)
	var step_x: int = mini(dx, maxi(1, int(dx * step_budget / total) + 1)) if dx > 0 else 0
	var step_y: int = mini(dy, maxi(1, int(dy * step_budget / total) + 1)) if dy > 0 else 0
	if step_x > 0:
		pos_x = s32(pos_x + (step_x if pos_x < snap_target_x else -step_x))
	if step_y > 0:
		pos_y = s32(pos_y + (step_y if pos_y < snap_target_y else -step_y))
	if pos_x == snap_target_x and pos_y == snap_target_y:
		is_snapping = false
	return step_x + step_y


# @orig_method: 0x00598B26 CGOBomber::StartSpringJump
func start_spring_jump(target_col: int, target_row: int, tile_hops: int = 1, p_dir: int = 0) -> void:
	jump_col = s32(target_col)
	jump_row = s32(target_row)
	jump_tile_hops = s32(tile_hops)
	jump_dir = s32(p_dir)
	jump_target_x = s32(TILE_SIZE * jump_col)
	jump_target_y = s32(TILE_SIZE * jump_row + TILE_BOTTOM_OFFSET)
	var dist: int = maxi(
		absi(TILE_SIZE * jump_col - pos_x),
		absi(TILE_SIZE * jump_row - pos_y + TILE_BOTTOM_OFFSET)
	)
	var half_dur: int = int((dist + 6) / 7) - 1
	var denom: int = int((half_dur * half_dur) / maxi(1, 5 * (tile_hops + 6)))
	if p_dir == DIR_UP:
		half_dur += 2
		denom = int((half_dur * half_dur) / maxi(1, 5 * (tile_hops + 7)))
	if denom == 0:
		denom = 1
	jump_half_dur = s32(half_dur)
	jump_denom = s32(denom)
	jump_peak = s32(int((half_dur * half_dur) / denom))
	jump_duration = maxi(1, half_dur * 2)
	jump_step = 0
	stop_emotion()
	set_state_and_reset(STATE_JUMP_BASE + clampi(p_dir, 0, 3))


func set_state(new_state: int) -> int:
	if is_trapped and not is_dead and new_state != STATE_LOCKED_IN and new_state != STATE_DIE:
		idle_ticks = 0
		action_state_ticks = 0
		custom_state_name = ""
		if state != STATE_LOCKED_IN:
			locked_in_ticks = 0
			return super.set_state_and_reset(STATE_LOCKED_IN)
		return state
	if new_state == STATE_LOCKED_IN and state != STATE_LOCKED_IN:
		locked_in_ticks = 0
	return super.set_state(new_state)


func set_state_and_reset(new_state: int) -> int:
	if is_trapped and not is_dead and new_state != STATE_LOCKED_IN and new_state != STATE_DIE:
		idle_ticks = 0
		action_state_ticks = 0
		custom_state_name = ""
		if state != STATE_LOCKED_IN:
			locked_in_ticks = 0
			return super.set_state_and_reset(STATE_LOCKED_IN)
		return state
	if new_state == STATE_LOCKED_IN:
		locked_in_ticks = 0
	return super.set_state_and_reset(new_state)


func play_action_state(p_state: int, p_ticks: int) -> void:
	if is_trapped and not is_dead and p_state != STATE_DIE:
		idle_ticks = 0
		action_state_ticks = 0
		custom_state_name = ""
		if state != STATE_LOCKED_IN:
			locked_in_ticks = 0
			super.set_state_and_reset(STATE_LOCKED_IN)
		return
	set_state_and_reset(p_state)
	action_state_ticks = maxi(p_ticks, 0)
	idle_ticks = 0


func is_ship_transitioning() -> bool:
	if ship_ride_counter != 0 or mount_hop_ticks > 0:
		return true
	if is_mounted_ship and ship != null and ship.is_valid and not ship._template_states.is_empty():
		# Tank states 8..11 are its firing recoil anim, not a mount/dismount transition — do not block continuous fire/move.
		var is_tank: bool = (
			ship.ship_id == AssetEnums.EShipId.SHIP_TANK
			or ship.ship_id == AssetEnums.EShipId.SHIP_MON_S2_TANK
			or ship.ship_id == AssetEnums.EShipId.SHIP_MON_S2_UPGRADE_TANK
		)
		return ship.is_special_mount_anim() or (not is_tank and ship.is_mount_anim())
	return false


# @c_ref: sub_5992A0 (ca_part1.c:339718-339744)
func start_ship_mount(p_target_x: int, p_target_y: int, p_duration: int = SHIP_RIDE_MOUNT_TICKS) -> void:
	stop_emotion()
	var dur: int = maxi(p_duration, 1)
	ship_ride_target_x = p_target_x
	ship_ride_target_y = p_target_y
	ship_ride_counter = s32(dur)
	mount_hop_duration = dur
	mount_hop_ticks = dur


# @c_ref: sub_59F248 (ca_part1.c:344380-344425)
func start_ship_dismount(p_duration: int = SHIP_RIDE_DISMOUNT_TICKS) -> void:
	stop_emotion()
	var dur: int = maxi(p_duration, 1)
	ship_ride_counter = s32(-dur)
	mount_hop_duration = dur
	mount_hop_ticks = dur


# @c_ref: sub_59937D (ca_part1.c:339747-339781)
func finalize_ship_dismount() -> void:
	stop_emotion()
	ship_ride_counter = 0
	mount_hop_ticks = 0
	ship_turbo_override = false
	if ship != null:
		apply_ship_abilities(ship.attr_stats, false)
		if ship.is_valid:
			ship.set_valid(false)
	is_mounted_ship = false
	if state >= STATE_STOP_RIDE_BASE and state <= STATE_STOP_RIDE_BASE + 3:
		set_state_and_reset(state + 4)
	action_state_ticks = 0


func start_mount_hop(p_duration: int = 12) -> void:
	mount_hop_duration = maxi(p_duration, 1)
	mount_hop_ticks = mount_hop_duration


# @c_ref: sub_5990D6 (ca_part1.c:339661-339698)
func get_jump_z_offset() -> int:
	if jump_duration > 0 and jump_step < jump_duration:
		var dt: int = jump_step - jump_half_dur
		var h: int = jump_peak - int((dt * dt) / maxi(jump_denom, 1))
		return maxi(h, 0)
	if ship_ride_counter > 0:
		var t_m: int = int((3 * ship_ride_counter) / 2) - 13
		var dy_m: int = int((16 * t_m * t_m) / 169) - 16
		return maxi(-dy_m, 0)
	if ship_ride_counter < 0:
		if ship_ride_counter <= -30:
			return 0
		var t_d: int = ship_ride_counter + 17
		var dy_d: int = int((36 * t_d * t_d) / 169) - 36
		return maxi(-dy_d, 0)
	if mount_hop_ticks > 0 and mount_hop_duration > 0:
		var t: float = 1.0 - float(mount_hop_ticks) / float(mount_hop_duration + 1)
		return int(round(4.0 * 22.0 * t * (1.0 - t)))
	return 0


# @orig_method: 0x0059DA6F CGOBomber::CollideAndPush
func is_cell_blocked(col: int, row: int) -> bool:
	if _is_terrain_cell_blocked(col, row):
		return true
	return _is_bomb_cell_blocked(col, row)


func _is_terrain_cell_blocked(col: int, row: int) -> bool:
	if map_grid == null:
		return false
	if not map_grid.is_in_bounds(col, row):
		return true
	var is_flying: bool = is_flying_mount()
	return map_grid.is_blocked(col, row, not is_flying, false, false, false, false)


func _is_bomb_cell_blocked(col: int, row: int) -> bool:
	if is_flying_mount():
		return false
	if _bomb_blocked_cb.is_valid():
		return bool(_bomb_blocked_cb.call(col, row))
	return false


# @orig_method: 0x0059DA6F CGOBomber::CollideAndPush (10x10 inner core bomb boundary check)
func _is_bomb_core_crossing_blocked(next_x: int, next_y: int, eff_dir: int) -> bool:
	if is_flying_mount() or not _bomb_blocked_cb.is_valid():
		return false
	var old_left_c: int = int((pos_x + BOMB_CORE_INSET) / TILE_SIZE)
	var old_right_c: int = int((pos_x + TILE_BOTTOM_OFFSET - BOMB_CORE_INSET) / TILE_SIZE)
	var old_top_r: int = int((pos_y - TILE_BOTTOM_OFFSET + BOMB_CORE_INSET) / TILE_SIZE)
	var old_bot_r: int = int((pos_y - BOMB_CORE_INSET) / TILE_SIZE)
	if eff_dir == DIR_LEFT:
		var new_left_c: int = int((next_x + BOMB_CORE_INSET) / TILE_SIZE)
		if new_left_c != old_left_c:
			var new_top_r: int = int((next_y - TILE_BOTTOM_OFFSET + BOMB_CORE_INSET) / TILE_SIZE)
			var new_bot_r: int = int((next_y - BOMB_CORE_INSET) / TILE_SIZE)
			return _is_bomb_cell_blocked(new_left_c, new_top_r) or _is_bomb_cell_blocked(new_left_c, new_bot_r)
	elif eff_dir == DIR_RIGHT:
		var new_right_c: int = int((next_x + TILE_BOTTOM_OFFSET - BOMB_CORE_INSET) / TILE_SIZE)
		if new_right_c != old_right_c:
			var new_top_r: int = int((next_y - TILE_BOTTOM_OFFSET + BOMB_CORE_INSET) / TILE_SIZE)
			var new_bot_r: int = int((next_y - BOMB_CORE_INSET) / TILE_SIZE)
			return _is_bomb_cell_blocked(new_right_c, new_top_r) or _is_bomb_cell_blocked(new_right_c, new_bot_r)
	elif eff_dir == DIR_UP:
		var new_top_r: int = int((next_y - TILE_BOTTOM_OFFSET + BOMB_CORE_INSET) / TILE_SIZE)
		if new_top_r != old_top_r:
			var new_left_c: int = int((next_x + BOMB_CORE_INSET) / TILE_SIZE)
			var new_right_c: int = int((next_x + TILE_BOTTOM_OFFSET - BOMB_CORE_INSET) / TILE_SIZE)
			return _is_bomb_cell_blocked(new_left_c, new_top_r) or _is_bomb_cell_blocked(new_right_c, new_top_r)
	elif eff_dir == DIR_DOWN:
		var new_bot_r: int = int((next_y - BOMB_CORE_INSET) / TILE_SIZE)
		if new_bot_r != old_bot_r:
			var new_left_c: int = int((next_x + BOMB_CORE_INSET) / TILE_SIZE)
			var new_right_c: int = int((next_x + TILE_BOTTOM_OFFSET - BOMB_CORE_INSET) / TILE_SIZE)
			return _is_bomb_cell_blocked(new_left_c, new_bot_r) or _is_bomb_cell_blocked(new_right_c, new_bot_r)
	return false


func _can_cross_tile_boundary(from_col: int, from_row: int, to_col: int, to_row: int, eff_dir: int) -> bool:
	if _is_terrain_cell_blocked(to_col, to_row):
		return false
	if not is_flying_mount() and _tile_move_check_cb.is_valid():
		return bool(_tile_move_check_cb.call(from_col, from_row, to_col, to_row, eff_dir))
	return true


# @orig_method: 0x005931E3 CGOBomber::CornerSlideHoriz
func corner_slide_horiz(dir: int, budget: int) -> int:
	if (dir != DIR_LEFT and dir != DIR_RIGHT) or budget <= 0:
		return 0
	var top_y: int = pos_y - TILE_BOTTOM_OFFSET
	var top_row: int = int(top_y / TILE_SIZE)
	var bot_row: int = int(pos_y / TILE_SIZE)
	if top_row == bot_row:
		return 0
	var src_col: int = int(pos_x / TILE_SIZE) if dir == DIR_LEFT else int((pos_x + TILE_BOTTOM_OFFSET) / TILE_SIZE)
	var target_col: int = src_col - 1 if dir == DIR_LEFT else src_col + 1
	var top_open: bool = _can_cross_tile_boundary(src_col, top_row, target_col, top_row, dir)
	var bot_open: bool = _can_cross_tile_boundary(src_col, bot_row, target_col, bot_row, dir)
	if top_open and not bot_open:
		if top_y + 30 < TILE_SIZE * bot_row + 14:
			var delta: int = mini(top_y % TILE_SIZE, budget)
			var moved: int = 0
			while moved < delta:
				if _is_bomb_core_crossing_blocked(pos_x, pos_y - 1, DIR_UP):
					break
				pos_y = s32(pos_y - 1)
				moved += 1
			return moved
	elif bot_open and not top_open:
		if top_y + 30 >= TILE_SIZE * top_row + 26:
			var delta: int = mini(TILE_SIZE * bot_row - top_y, budget)
			var moved: int = 0
			while moved < delta:
				if _is_bomb_core_crossing_blocked(pos_x, pos_y + 1, DIR_DOWN):
					break
				pos_y = s32(pos_y + 1)
				moved += 1
			return moved
	return 0


# @orig_method: 0x005933A6 CGOBomber::CornerSlideVert
func corner_slide_vert(dir: int, budget: int) -> int:
	if (dir != DIR_UP and dir != DIR_DOWN) or budget <= 0:
		return 0
	var left_col: int = int(pos_x / TILE_SIZE)
	var right_col: int = int((pos_x + TILE_BOTTOM_OFFSET) / TILE_SIZE)
	if left_col == right_col:
		return 0
	var top_y: int = pos_y - TILE_BOTTOM_OFFSET
	var src_row: int = int(top_y / TILE_SIZE) if dir == DIR_UP else int(pos_y / TILE_SIZE)
	var target_row: int = src_row - 1 if dir == DIR_UP else src_row + 1
	var left_open: bool = _can_cross_tile_boundary(left_col, src_row, left_col, target_row, dir)
	var right_open: bool = _can_cross_tile_boundary(right_col, src_row, right_col, target_row, dir)
	if left_open and not right_open:
		if pos_x + 20 < TILE_SIZE * right_col + 14:
			var delta: int = mini(pos_x % TILE_SIZE, budget)
			var moved: int = 0
			while moved < delta:
				if _is_bomb_core_crossing_blocked(pos_x - 1, pos_y, DIR_LEFT):
					break
				pos_x = s32(pos_x - 1)
				moved += 1
			return moved
	elif right_open and not left_open:
		if pos_x + 20 >= TILE_SIZE * left_col + 26:
			var delta: int = mini(TILE_SIZE * right_col - pos_x, budget)
			var moved: int = 0
			while moved < delta:
				if _is_bomb_core_crossing_blocked(pos_x + 1, pos_y, DIR_RIGHT):
					break
				pos_x = s32(pos_x + 1)
				moved += 1
			return moved
	return 0


func _should_suppress_corner_slide_for_push(eff_dir: int) -> bool:
	if map_grid == null:
		return false
	if eff_dir == DIR_LEFT or eff_dir == DIR_RIGHT:
		var dx: int = -1 if eff_dir == DIR_LEFT else 1
		var cur_col: int = int(pos_x / TILE_SIZE) if dx < 0 else int((pos_x + TILE_BOTTOM_OFFSET) / TILE_SIZE)
		var box_col: int = cur_col + dx
		var lane_row: int = int((pos_y - 19) / TILE_SIZE)
		var lane_offset_y: int = (pos_y - TILE_BOTTOM_OFFSET) - lane_row * TILE_SIZE
		if absi(lane_offset_y) > 10:
			return false
		if can_kick_bombs and not is_flying_mount() and _bomb_blocked_cb.is_valid() and bool(_bomb_blocked_cb.call(box_col, lane_row)):
			return true
		if not map_grid.is_box_movable(box_col, lane_row):
			return false
		var dest_col: int = box_col + dx
		if not map_grid.is_in_bounds(dest_col, lane_row):
			return false
		var dest_type: int = map_grid.get_tile_type(dest_col, lane_row)
		if (
			(
				dest_type != MapEnums.ETileType.TILE_GROUND
				and dest_type != MapEnums.ETileType.TILE_PASSABLE
				and dest_type != MapEnums.ETileType.TILE_DECORATOR
			)
			or map_grid.is_ground_blocked(dest_col, lane_row)
		):
			return false
		if _bomb_blocked_cb.is_valid() and bool(_bomb_blocked_cb.call(dest_col, lane_row)):
			return false
		return true
	elif eff_dir == DIR_UP or eff_dir == DIR_DOWN:
		var dy: int = -1 if eff_dir == DIR_UP else 1
		var cur_row: int = int((pos_y - TILE_BOTTOM_OFFSET) / TILE_SIZE) if dy < 0 else int(pos_y / TILE_SIZE)
		var box_row: int = cur_row + dy
		var lane_col: int = int((pos_x + 20) / TILE_SIZE)
		var lane_offset_x: int = pos_x - lane_col * TILE_SIZE
		if absi(lane_offset_x) > 10:
			return false
		if can_kick_bombs and not is_flying_mount() and _bomb_blocked_cb.is_valid() and bool(_bomb_blocked_cb.call(lane_col, box_row)):
			return true
		if not map_grid.is_box_movable(lane_col, box_row):
			return false
		var dest_row: int = box_row + dy
		if not map_grid.is_in_bounds(lane_col, dest_row):
			return false
		var dest_type: int = map_grid.get_tile_type(lane_col, dest_row)
		if (
			(
				dest_type != MapEnums.ETileType.TILE_GROUND
				and dest_type != MapEnums.ETileType.TILE_PASSABLE
				and dest_type != MapEnums.ETileType.TILE_DECORATOR
			)
			or map_grid.is_ground_blocked(lane_col, dest_row)
		):
			return false
		if _bomb_blocked_cb.is_valid() and bool(_bomb_blocked_cb.call(lane_col, dest_row)):
			return false
		return true
	return false


# @orig_method: 0x0059D894 CGOBomber::MoveInDirection
func move_in_direction(dir: int, px_budget: int) -> int:
	if dir < 0 or dir > 3 or px_budget <= 0:
		return 0
	var eff_dir: int = (dir + 2) % 4 if is_reverse_control_curse() else dir
	move_dir = eff_dir
	var remaining: int = px_budget
	while remaining > 0:
		if eff_dir == DIR_LEFT or eff_dir == DIR_RIGHT:
			var dx: int = -1 if eff_dir == DIR_LEFT else 1
			var next_x: int = pos_x + dx
			if map_grid != null:
				if next_x < 0 or next_x + TILE_BOTTOM_OFFSET >= map_grid.cols * TILE_SIZE:
					break
				var cur_col: int = int(pos_x / TILE_SIZE) if dx < 0 else int((pos_x + TILE_BOTTOM_OFFSET) / TILE_SIZE)
				var check_col: int = int(next_x / TILE_SIZE) if dx < 0 else int((next_x + TILE_BOTTOM_OFFSET) / TILE_SIZE)
				var top_row: int = int((pos_y - TILE_BOTTOM_OFFSET) / TILE_SIZE)
				var bot_row: int = int(pos_y / TILE_SIZE)
				if check_col != cur_col and (not _can_cross_tile_boundary(cur_col, top_row, check_col, top_row, eff_dir) or not _can_cross_tile_boundary(cur_col, bot_row, check_col, bot_row, eff_dir)):
					if _should_suppress_corner_slide_for_push(eff_dir):
						break
					var slid: int = corner_slide_horiz(eff_dir, remaining)
					if slid > 0:
						remaining -= slid
						continue
					break
			if _is_bomb_core_crossing_blocked(next_x, pos_y, eff_dir):
				break
			pos_x = s32(next_x)
			remaining -= 1
		else:
			var dy: int = -1 if eff_dir == DIR_UP else 1
			var next_y: int = pos_y + dy
			if map_grid != null:
				if next_y - TILE_BOTTOM_OFFSET < 0 or next_y >= map_grid.rows * TILE_SIZE:
					break
				var cur_row: int = int((pos_y - TILE_BOTTOM_OFFSET) / TILE_SIZE) if dy < 0 else int(pos_y / TILE_SIZE)
				var check_row: int = int((next_y - TILE_BOTTOM_OFFSET) / TILE_SIZE) if dy < 0 else int(next_y / TILE_SIZE)
				var left_col: int = int(pos_x / TILE_SIZE)
				var right_col: int = int((pos_x + TILE_BOTTOM_OFFSET) / TILE_SIZE)
				if check_row != cur_row and (not _can_cross_tile_boundary(left_col, cur_row, left_col, check_row, eff_dir) or not _can_cross_tile_boundary(right_col, cur_row, right_col, check_row, eff_dir)):
					if _should_suppress_corner_slide_for_push(eff_dir):
						break
					var slid: int = corner_slide_vert(eff_dir, remaining)
					if slid > 0:
						remaining -= slid
						continue
					break
			if _is_bomb_core_crossing_blocked(pos_x, next_y, eff_dir):
				break
			pos_y = s32(next_y)
			remaining -= 1

		var cell: Vector2i = get_grid_cell()
		if cell.x != prev_cell_x or cell.y != prev_cell_y:
			var old_x: int = prev_cell_x
			var old_y: int = prev_cell_y
			prev_cell_x = cell.x
			prev_cell_y = cell.y
			if _tile_passable_cb.is_valid():
				_tile_passable_cb.call(cell.x, cell.y, eff_dir, old_x, old_y)
	var moved: int = px_budget - remaining
	if moved > 0:
		stop_emotion()
	return moved


# @orig_method: 0x005C2141 CGOBomber::SnapshotState
func capture_state_snapshot() -> Dictionary:
	state_snapshot = {
		"is_null": false,
		"bomber_slot_flag": player_slot,
		"hitbox": get_tile_hitbox(),
		"ghost_flag": ghost_flag,
		"team_color": team_color,
		"is_hidden_flag": overlay_hidden,
		"mount_dir": get_mount_dir(),
		"char_id": char_id,
		"is_dead": is_dead,
		"state": state,
		"is_mounted_ship": is_mounted_ship,
		"trap_bubble_state": trap_bubble_state,
		"has_stage_mode": stage != null,
		"jump_timer": jump_timer,
		"trap_protected": trap_protected if is_popped else false,
	}
	return state_snapshot


# @orig_method: 0x00716B75 CGameStage::CheckTrapOverlap
func check_trap_overlap(other: GOBomber) -> int:
	if other == null or other == self or is_dead or not is_normal_alive():
		return 0
	if other.trap_bubble_state < 0 or other.is_dead or other.is_popped:
		return 0
	var has_prev: bool = other.last_update_y > 0 and other.last_update_x != GameObject.INTERP_SNAP_SENTINEL
	var prev_x: int = other.last_update_x if has_prev else other.pos_x
	var prev_y: int = other.last_update_y if has_prev else other.pos_y
	var min_x: int = mini(other.pos_x, prev_x)
	var max_x: int = maxi(other.pos_x, prev_x) + TILE_SIZE
	var min_y: int = mini(other.pos_y, prev_y) - TILE_BOTTOM_OFFSET
	var max_y: int = maxi(other.pos_y, prev_y) + 1
	var swept_rect := Rect2i(min_x, min_y, max_x - min_x, max_y - min_y)
	var inter: Rect2i = get_tile_hitbox().intersection(swept_rect)
	var area: int = inter.size.x * inter.size.y if (inter.size.x > 0 and inter.size.y > 0) else 0
	if area < TRAP_OVERLAP_MIN_AREA:
		return 0
	if team_color != -1 and team_color == other.team_color:
		other.trap_bubble_state = -1
		emitted_events.append({"type": "rescue", "target": other})
		return 1
	other.trap_bubble_state = -1
	other.is_popped = true
	other.is_dead = true
	emitted_events.append({"type": "pop", "target": other})
	return 2


# @orig_method: 0x005A5F74 CGOBomber::TriggerBombOrAction
func trigger_bomb_or_action() -> bool:
	if is_dead or not is_normal_alive():
		return false
	var cell: Vector2i = get_grid_cell()
	emitted_events.append({"type": "bomb_place", "col": cell.x, "row": cell.y})
	return true


# @orig_method: 0x0059AF45 CGOBomber::OnItemPickup
func on_pickup_item(item_id: int, a3: int = 1, a4: int = 0) -> bool:
	if trap_bubble_state >= 0:
		emitted_events.append({"type": "pickup_fail", "slot": -1, "reason": 5, "param": -1})
		return false
	if item_id < 0 or (a3 + a4) <= 0:
		return false
	if _item_pickup_cb.is_valid():
		if not bool(_item_pickup_cb.call(item_id, a3 + a4)):
			return false
	if active_item_id == item_id:
		active_item_charges = s32(active_item_charges - a3)
		if active_item_charges < 0:
			emitted_events.append({"type": "pickup_fail", "slot": player_slot, "reason": 7, "param": -1})
			return false
		if active_item_charges == 0:
			active_item_aux = 0
			active_item_id = -1
			active_item_charges = 0
	emitted_events.append({"type": "item_pickup", "item_code": item_id, "amount": a3 + a4})
	return true


# @orig_method: 0x00590236 CGameObject::ClampPosAndSetBound
func clamp_pos_and_set_bound(x: int, y: int, map_rows: int = -1) -> void:
	set_pos(x, y)
	var rows_val: int = map_rows if map_rows >= 0 else (map_grid.rows if map_grid != null else 0)
	max_height_bound = s32(TILE_SIZE * rows_val)


func _record_pos_history() -> void:
	pos_history[pos_history_idx] = Vector2i(pos_x, pos_y)
	pos_history_idx = (pos_history_idx + 1) % POS_HISTORY_SIZE
	if pos_history_count < POS_HISTORY_SIZE:
		pos_history_count += 1


func _step_motion_blur_trail(eff_speed: int, moved_this_tick: bool) -> void:
	if _floor_blur_step_cd > 0:
		_floor_blur_step_cd -= 1
	if not moved_this_tick or is_dead or not is_normal_alive():
		return
	if not GOMotionBlur.is_floor_effect_type(blur_type):
		return
	if eff_speed < 6 or _floor_blur_step_cd > 0:
		return
	if floor_blur_effects.is_empty():
		return
	var mb: GOMotionBlur = floor_blur_effects[_floor_blur_pool_cursor]
	_floor_blur_pool_cursor = (_floor_blur_pool_cursor + 1) % floor_blur_effects.size()
	var fdir: int = get_facing_dir()
	var floor_var: int = (_floor_blur_pool_cursor % 2) + 1
	var tpl: String = GOMotionBlur.get_manifest_template(blur_type, fdir, adv_motion_blur, eff_speed, floor_var)
	mb.fade_speed = 15
	mb.trigger(pos_x, pos_y, tpl, [], true)
	mb.state = 0
	_floor_blur_step_cd = 2 if eff_speed >= 8 else 3


func _tick_buff_timers() -> void:
	for k in buff_timers.keys():
		var val: int = int(buff_timers[k])
		if val > 0:
			var next_val: int = val - 1
			buff_timers[k] = next_val
			if next_val == 0:
				if k == "slow_curse":
					slow_curse_active = false
				elif k == "ghost_cloak":
					ghost_flag = false
				elif k == "superstar":
					emitted_events.append({"type": "superstar_power_down"})
				elif k == "superman":
					emitted_events.append({"type": "superman_end"})
	if black_devil_ticks > 0:
		black_devil_ticks = s32(black_devil_ticks - 1)


func _step_toward_jump_target_4px() -> void:
	if jump_target_x < pos_x:
		pos_x = s32(maxi(jump_target_x, pos_x - 4))
	elif jump_target_x > pos_x:
		pos_x = s32(mini(jump_target_x, pos_x + 4))
	if jump_target_y < pos_y:
		pos_y = s32(maxi(jump_target_y, pos_y - 4))
	elif jump_target_y > pos_y:
		pos_y = s32(mini(jump_target_y, pos_y + 4))


# @orig_method: 0x005A6244 CGOBomber::StepAnim
func step_anim() -> int:
	if invuln_timer > 0:
		invuln_timer = s32(invuln_timer - 1)
	if action_state_ticks > 0:
		action_state_ticks = s32(action_state_ticks - 1)
	var was_ship_transitioning: bool = is_ship_transitioning()
	if mount_hop_ticks > 0:
		mount_hop_ticks = s32(mount_hop_ticks - 1)
	var before_pos := Vector2i(pos_x, pos_y)
	_record_pos_history()

	# @c_ref: sub_5A6244 (ca_part1.c:349542-349549, 349757-349775)
	if ship_ride_counter > 0:
		ship_ride_counter = s32(ship_ride_counter - 1)
		if ship_ride_counter == 0:
			set_pos(ship_ride_target_x, ship_ride_target_y)
			mount_hop_ticks = 0
		else:
			if ship_ride_target_x > pos_x:
				pos_x = s32(mini(pos_x + 4, ship_ride_target_x))
			elif ship_ride_target_x < pos_x:
				pos_x = s32(maxi(pos_x - 4, ship_ride_target_x))
			if ship_ride_target_y > pos_y:
				pos_y = s32(mini(pos_y + 4, ship_ride_target_y))
			elif ship_ride_target_y < pos_y:
				pos_y = s32(maxi(pos_y - 4, ship_ride_target_y))
	elif ship_ride_counter < 0:
		ship_ride_counter = s32(ship_ride_counter + 1)
		if ship_ride_counter == 0:
			finalize_ship_dismount()

	if _slow_tile_cb.is_valid():
		var cell: Vector2i = get_grid_cell()
		var now_slow: bool = bool(_slow_tile_cb.call(cell.x, cell.y))
		if now_slow != in_slow_tile:
			if not in_slow_tile:
				emitted_sounds.append(SFX_SLOW_TILE_ENTER)
			else:
				emitted_sounds.append(SFX_SLOW_TILE_EXIT)
			in_slow_tile = now_slow

	var use_alt_speed: bool = in_slow_tile
	if is_mounted_ship and ship != null and ship.is_valid and _rail_tile_cb.is_valid():
		var rcell: Vector2i = get_grid_cell()
		use_alt_speed = bool(_rail_tile_cb.call(rcell.x, rcell.y))
	var spd: int = apply_ship_speed_modifiers(get_effective_speed(use_alt_speed))
	last_eff_speed = spd
	var ship_locked: bool = was_ship_transitioning or is_ship_transitioning()
	if is_snapping and not ship_locked:
		spd = maxi(0, spd - snap_to_tile_center(spd))

	if jump_timer > 0:
		jump_timer = s32(jump_timer - 1)
		if jump_timer == 0:
			set_pos(jump_target_x, jump_target_y)
		else:
			_step_toward_jump_target_4px()
	elif jump_duration > 0 and jump_step < jump_duration:
		jump_step = s32(jump_step + 1)
		if jump_step >= jump_duration:
			set_pos(jump_target_x, jump_target_y)
			jump_duration = 0
		else:
			_step_toward_jump_target_4px()
	elif not ship_locked and move_input_dir >= 0 and move_input_dir <= 3 and not is_dead and is_normal_alive():
		move_in_direction(move_input_dir, spd)

	var moved_now: bool = (pos_x != before_pos.x or pos_y != before_pos.y)
	_last_trail_pos = Vector2i(pos_x, pos_y)
	_step_motion_blur_trail(spd, moved_now)

	_tick_buff_timers()
	_step_attached_effects()
	for mb in floor_blur_effects:
		if mb.is_valid:
			mb.step_anim()
	# @orig_method: 0x005A6244 (0x005A63D6..0x005A6420): absorbed field item lifecycle & held-item queue pop
	if emotion_block_flag and absorbed_item_active:
		absorbed_item_frame = s32(absorbed_item_frame + 1)
		if field_item != null and field_item.active:
			field_item.step_absorb()
		if absorbed_item_frame == ABSORB_ITEM_CLEAR_FRAME:
			clear_absorbed_field_item()
			if absorbed_item_pop_flag:
				if held_item_queue_count > 0:
					held_item_queue_count = s32(held_item_queue_count - 1)
				else:
					held_item_id = -1
					held_item_template = ""
	if ginseng_effect != null and ginseng_effect.active:
		ginseng_effect.update(TICK_MS)
	if elec_display != null and elec_display.active:
		elec_display.update(TICK_MS)
	# @orig_method: 0x005A6244 (0x005A6781..0x005A67B4): step emotion_actor right BEFORE ship
	if is_trapped or is_dead or ghost_flag:
		stop_emotion()
	elif emotion_actor != null and emotion_actor.is_active():
		emotion_actor.step_anim()
	if char_decorator_set != null:
		char_decorator_set.step_all()
	if is_mounted_ship and ship != null and ship.is_valid:
		ship.step_anim()

	anim_tick = s32(anim_tick + 1)
	if is_trapped and not is_dead:
		idle_ticks = 0
		action_state_ticks = 0
		custom_state_name = ""
		if state != STATE_LOCKED_IN:
			set_state_and_reset(STATE_LOCKED_IN)
	if state == STATE_LOCKED_IN:
		locked_in_ticks = s32(locked_in_ticks + 1)
	else:
		locked_in_ticks = 0
	var anim_res: int = _step_base_game_object_anim()
	# Authentic C++ state transitions (ca_part1.c:345898-345928, 345950-345967) when template states exist.
	if not _template_states.is_empty():
		var cycle_ended: bool = (anim_res == 2 or anim_res == GameObject.ANIM_FINISHED)
		if state == STATE_START:
			if anim_index <= 20:
				move_dir = 3 - (anim_index % 4)
			if cycle_ended:
				action_state_ticks = 0
				move_dir = DIR_DOWN
				set_state_and_reset(STATE_STOP_BASE + DIR_DOWN)
		elif state >= STATE_STOP_BASE and state <= STATE_STOP_BASE + 3:
			if cycle_ended and not is_emotion_active() and get_facing_dir() == DIR_DOWN:
				set_state_and_reset(STATE_BLINK)
	return anim_res


func get_facing_dir() -> int:
	if state == STATE_HURRAH:
		return DIR_DOWN
	if move_dir >= 0 and move_dir <= 3:
		return move_dir
	for base_s in [STATE_WALK_BASE, STATE_STOP_BASE, STATE_RIDE_BASE, STATE_STOP_RIDE_BASE, STATE_THROW_BASE, STATE_SLIDE_BASE, STATE_JUMP_BASE, STATE_DRILL_BASE, STATE_SLIDE_RIDE_BASE, STATE_GHOST_WALK_BASE, STATE_GHOST_STOP_BASE]:
		if state >= base_s and state <= base_s + 3:
			return state - base_s
	return 3 # Down default


func get_recent_trail_positions(max_count: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var avail: int = mini(pos_history_count, POS_HISTORY_SIZE)
	var limit: int = mini(max_count, avail)
	if limit <= 0:
		return out
	var cur := Vector2i(pos_x, pos_y)
	var last_seen: Vector2i = cur
	for offset in range(1, avail + 1):
		var idx: int = posmod(pos_history_idx - offset, POS_HISTORY_SIZE)
		var pt: Vector2i = pos_history[idx]
		if pt == last_seen:
			continue
		out.append(pt)
		last_seen = pt
		if out.size() >= limit:
			break
	return out


func get_mode_render_extras() -> Dictionary:
	return {}


# @c_ref: 0x00599864 (ca_part1.c:340034, 344878) — m_nDiveTimer (this+1840) > 0
func is_diving() -> bool:
	return int(buff_timers.get("dive", 0)) > 0


# @c_ref: 0x00599864 + 0x005BFE05 (ca_part1.c:346297..346490) — diving unmounted on water ground hides from enemies & renders 128/255 for allies
func is_water_stealth(on_water_ground: bool) -> bool:
	return is_diving() and not is_mounted_ship and on_water_ground


# @orig_method: 0x005A700B CGOBomber::Draw
func get_render_state(elapsed_ms: int = 0) -> Dictionary:
	var trail_count: int = get_motion_blur_trail_count(last_eff_speed)
	var sh_ticks: int = int(buff_timers.get("shield", 0))
	var tsh_ticks: int = int(buff_timers.get("team_shield", 0))
	var fx_list: Array = []
	for bfx: GOBomberEffect in bomber_effects:
		if bfx != null and bfx.is_valid:
			fx_list.append({
				"template": bfx.effect_template,
				"state": bfx.state,
				"anim_index": bfx.anim_index,
				"x": bfx.pos_x,
				"y": bfx.pos_y,
			})
	var eff_char_id: int = char_id if char_id != 255 else avatar_char_id
	var char_code: String = CharacterCatalog.get_char_code(eff_char_id)
	if avatar_prefix.is_empty():
		set_character_prefix("Character/%s" % char_code, eff_char_id)
	var state_name_str: String = get_active_state_name()
	var fdir: int = get_facing_dir()
	var emo_active: bool = is_emotion_active()
	if emo_active and is_mounted_ship:
		stop_emotion()
		emo_active = false
	var out: Dictionary = {
		"visible": is_valid and not overlay_hidden,
		"pos": get_interpolated_pos(elapsed_ms),
		"jump_z_offset": get_jump_z_offset(),
		"invuln_blink": invuln_timer > 0 and (invuln_timer & 1) == 1,
		"shield_active": sh_ticks > 0,
		"team_shield_active": tsh_ticks > 0,
		"shield_flash": (sh_ticks > 0 and sh_ticks <= shield_flash_ticks) or (tsh_ticks > 0 and tsh_ticks <= team_shield_flash_ticks),
		"slow_curse_active": slow_curse_active,
		"reverse_curse_active": is_reverse_control_curse(),
		"black_devil_active": black_devil_ticks > 0,
		"red_devil_active": int(buff_timers.get("red_devil", 0)) > 0,
		"superman_active": int(buff_timers.get("superman", 0)) > 0,
		"superstar_active": int(buff_timers.get("superstar", 0)) > 0,
		"clone_bomber_active": int(buff_timers.get("clone_bomber", 0)) > 0,
		"dive_active": is_diving(),
		"mask_active": int(buff_timers.get("mask", 0)) > 0,
		"moonwalk_active": int(buff_timers.get("moonwalk", 0)) > 0,
		"speed_boost_active": speed_boost_active or int(buff_timers.get("speed_boost", 0)) > 0,
		"no_bomb_curse_active": int(buff_timers.get("no_bomb_curse", 0)) > 0,
		"min_power_curse_active": int(buff_timers.get("min_power_curse", 0)) > 0,
		"ghost_flag": ghost_flag,
		"is_mounted_ship": is_mounted_ship,
		"ship_blink_visible": is_ship_blink_visible(),
		"is_trapped": is_trapped,
		"trap_bubble_state": trap_bubble_state,
		"bubble_visible": bubble_fx != null and bubble_fx.is_valid,
		"bubble_template": bubble_fx.template_name if bubble_fx != null else "Bomb/Bubble",
		"bubble_state": bubble_fx.state if bubble_fx != null else 0,
		"bubble_anim_index": bubble_fx.anim_index if bubble_fx != null else 0,
		"bubble_anim_counter": bubble_fx.anim_counter if bubble_fx != null else 0,
		"locked_in_ticks": locked_in_ticks,
		"is_popped": is_popped,
		"is_dead": is_dead,
		"team_color": team_color,
		"team_color_allowed": GOAvatar.should_apply_team_color_for_state(state_name_str),
		"char_id": char_id,
		"char_code": char_code,
		"state_name": state_name_str,
		"custom_state_name": custom_state_name,
		"avatar_slots": avatar_layer_paths.duplicate(),
		"emotion_active": emo_active,
		"emotion_template": emotion_actor.template_name if emo_active else "",
		"emotion_anim_index": emotion_actor.anim_index if emo_active else 0,
		"emotion_sound_path": emotion_actor.sound_path if emo_active else "",
		"char_deco_behind": is_char_deco_behind_dir(fdir),
		"char_deco_dir_offset": get_char_deco_dir_offset(fdir),
		"char_deco_back_slots": char_decorator_set.get_back_slots() if char_decorator_set != null else [],
		"char_deco_front_slots": char_decorator_set.get_front_slots() if char_decorator_set != null else [],
		"held_item_draw": _build_held_item_render_dict(),
		"absorbed_item_draw": _build_absorbed_item_render_dict(),
		"ginseng_effect_active": ginseng_effect != null and ginseng_effect.active,
		"ginseng_effect_draw": ginseng_effect.get_draw_state(is_mounted_ship and ship != null and ship.is_valid) if (ginseng_effect != null and not is_trapped and not emotion_block_flag and not is_hedgehog_form_active()) else {"visible": false},
		"elec_display_active": elec_display != null and elec_display.active,
		"elec_display_draw": elec_display.get_draw_state() if elec_display != null else {"visible": false},
		"hide_costumes": should_hide_costumes(),
		"emotion_block_flag": emotion_block_flag,
		"avatar_alpha_override": 153 if emotion_block_flag else 255,
		"shadow_visible": is_valid and not overlay_hidden and not is_dead,
		"shadow_alpha": 0.5 if ghost_flag else 1.0,
		"facing_dir": fdir,
		"anim_tick": anim_tick,
		"bomb_deco_id": bomb_deco_id,
		"exp_deco_id": exp_deco_id,
		"cosmetic_loadout": cosmetic_loadout,
		"blur_type": blur_type,
		"adv_motion_blur": adv_motion_blur,
		"effective_speed": last_eff_speed,
		"blur_trail_count": trail_count,
		"bomber_effects": fx_list,
		"overhead_icon": overhead_icon_fx.get_icon_draw_pos(elapsed_ms) if overhead_icon_fx != null else {},
	}
	var extras: Dictionary = get_mode_render_extras()
	if not extras.is_empty():
		for ek in extras.keys():
			out[ek] = extras[ek]
	return out


func _build_held_item_render_dict() -> Dictionary:
	var active: bool = emotion_block_flag and not held_item_template.is_empty()
	var params: Dictionary = get_held_item_draw_params()
	params["active"] = active
	params["template"] = held_item_template if active else ""
	params["item_id"] = held_item_id if active else -1
	return params


func _build_absorbed_item_render_dict() -> Dictionary:
	if not emotion_block_flag or not absorbed_item_active or absorbed_item_template.is_empty():
		return {
			"valid": false,
			"active": false,
			"template": "",
			"dir": absorbed_item_dir,
			"frame": absorbed_item_frame,
		}
	var params: Dictionary = get_absorbed_item_draw_params(absorbed_item_dir, absorbed_item_frame)
	params["active"] = bool(params.get("valid", false))
	params["template"] = absorbed_item_template
	params["dir"] = absorbed_item_dir
	params["frame"] = absorbed_item_frame
	return params


# @c_ref: CGOBomber::vtable+392 (slot 98, sub_594DE1, game_screen_matrix.md game_unknown_09)
# Returns false on CGOBomber and 25 subclasses; overridden ONLY by GOHedgehogBomber (sub_749AF5).
func is_hedgehog_form_active() -> bool:
	return false


# Overridden by transformed modes (Hedgehog, Zombie Z01, IamBoss B01) to hide CharDeco & AvatarDeco.
func should_hide_costumes() -> bool:
	return false

