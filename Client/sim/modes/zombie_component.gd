# @orig_class: CZombieComponent
# @c_ref: ca_part1.c:sub_7A99A9 (0x007A99A9 ctor, L771549-771573), sub_7A9A85 (0x007A9A85 dtor, L771582-771595)
# @status: partial
class_name ZombieComponent
extends GameComponent

# @c_ref: ca_part1.c:sub_7A99A9 (0x007A99A9) — mode 6
const MODE_ID: int = 6

var enabled: bool = false
var states_by_slot: Dictionary = {} # slot -> ZombieState
var display: GOZombieDisplay = null
var booster_ui: ZombieBoosterGaugeUI = null
var seed_fx: GOSeedZombieEffect = null

# @c_ref: ca_part1.c:sub_7A99A9 (0x007A99A9) — raw ctor scalar initializations
var c_field_14: int = 0
var c_field_15: int = 0
var c_field_25: int = 0
var c_field_2464: int = 0
var c_field_2465: int = 0
var c_field_2466: int = 0
var c_field_2468: int = 0
var c_field_2469: int = 0
var c_field_2470: int = 0
var c_field_2475: int = 0
var c_field_2476: int = 0
var c_field_2483: int = 0


# @orig_method: 0x007A99A9 CZombieComponent::CZombieComponent
# @c_ref: ca_part1.c:sub_7A99A9 (L771549-771573)
func _init() -> void:
	super._init(MODE_ID, "CZombieComponent")
	enabled = false
	states_by_slot = {}
	display = GOZombieDisplay.new()
	booster_ui = ZombieBoosterGaugeUI.new()
	seed_fx = GOSeedZombieEffect.new()
	c_field_14 = 0
	c_field_15 = 0
	c_field_25 = 0
	c_field_2464 = 0
	c_field_2465 = 0
	c_field_2466 = 0
	c_field_2468 = 0
	c_field_2469 = 0
	c_field_2470 = 0
	c_field_2475 = 0
	c_field_2476 = 0
	c_field_2483 = 0


# @orig_method: 0x007A9A85 CZombieComponent::~CZombieComponent
# @c_ref: ca_part1.c:sub_7A9A85 (L771582-771595)
func dispose() -> void:
	states_by_slot.clear()
	display = null
	booster_ui = null
	seed_fx = null
	addons.clear()


# TODO_VERIFY: init_mode is a sim wrapper; exact host/seed initialization not yet mapped to C
func init_mode(bombers: Array[GOBomber], seed_slot: int = 1) -> void:
	enabled = true
	states_by_slot.clear()
	for b: GOBomber in bombers:
		if b == null:
			continue
		if b.player_slot == seed_slot:
			var st: SeedZombieState = SeedZombieState.new(b.player_slot)
			st.empower_host(b)
			states_by_slot[b.player_slot] = st
			seed_fx.trigger_at(b.player_slot, b.pos_x, b.pos_y, 35)
			if b is GOZombieBomber:
				(b as GOZombieBomber).set_role_state(ZombieBomberState.ROLE_SEED_ZOMBIE)
		else:
			states_by_slot[b.player_slot] = ZombieState.new(b.player_slot, ZombieState.ROLE_HUMAN)
			if b is GOZombieBomber:
				(b as GOZombieBomber).set_role_state(ZombieBomberState.ROLE_HUMAN)
	_refresh_counts(bombers)


# TODO_VERIFY: sim helper; role threshold check not yet mapped to C
func is_zombie(slot: int) -> bool:
	var st: ZombieState = states_by_slot.get(slot, null) as ZombieState
	return st != null and st.role >= ZombieState.ROLE_ZOMBIE


# TODO_VERIFY: sim helper; infection transition not yet mapped to C
func infect_slot(victim: GOBomber, attacker_slot: int = -1) -> bool:
	if victim == null or is_zombie(victim.player_slot):
		return false
	var st: ZombieState = ZombieState.new(victim.player_slot, ZombieState.ROLE_ZOMBIE)
	st.apply_to_bomber(victim)
	states_by_slot[victim.player_slot] = st
	if victim is GOZombieBomber:
		(victim as GOZombieBomber).set_role_state(ZombieBomberState.ROLE_ZOMBIE)
	var atk: ZombieState = states_by_slot.get(attacker_slot, null) as ZombieState
	if atk != null:
		atk.infections_caused += 1
	return true


# TODO_VERIFY: sim wrapper; tick infection/win condition not yet mapped to C
func step_mode(bombers: Array[GOBomber]) -> int:
	if not enabled:
		return -1
	booster_ui.step_charge(2)
	seed_fx.step_effect()
	for z: GOBomber in bombers:
		if z == null or z.is_dead or not is_zombie(z.player_slot):
			continue
		var zc: Vector2i = z.get_grid_cell()
		for h: GOBomber in bombers:
			if h == null or h.is_dead or is_zombie(h.player_slot):
				continue
			if h.get_grid_cell() == zc:
				infect_slot(h, z.player_slot)
	_refresh_counts(bombers)
	if display.human_count <= 0:
		return GameplayEnums.EGameResult.RESULT_LOSE if not is_zombie(0) else GameplayEnums.EGameResult.RESULT_WIN
	return -1


# @c_ref: ca_part1.c:sub_7AAD9B (opcode 207 sub_cmd 0..8), sub_7AB253 (vtable+20 step -> sub_7A95B7..sub_7A9138 + sub_73C764), sub_7A95B7/7AA8C7/7AAE6F/7AB101 (outbound pkt 172), sub_7A9138 (sounds 63/64), sub_7AA8C7 (sound 62), sub_7A8CA6 (sound 246)
const PKT_ZOMBIE_OUT_172: int = 172
const PKT_ZOMBIE_IN_207: int = 207
const PKT_207_MAX_SUB_CMD: int = 8
const SOUND_ZOMBIE_ACTION_62: int = 62
const SOUND_ZOMBIE_63: int = 63
const SOUND_ZOMBIE_64: int = 64
const SOUND_ZOMBIE_246: int = 246

var handled_zombie_packets: Array[Dictionary] = []
var is_observer_paused: bool = false # sub_9B6F75(4) == 1 gate in sub_7AB253


# @orig_method: 0x007AB253 CZombieComponent::Step (vtable+20)
func step(delta_ms: int) -> void:
	if is_observer_paused:
		return
	if enabled:
		if booster_ui != null:
			booster_ui.step_charge(2)
		if seed_fx != null:
			seed_fx.step_effect()
	super.step(delta_ms)


# @orig_method: 0x007AAD9B CZombieComponent::OnPacket207
# @c_ref: ca_part1.c:sub_7AAD9B: opcode 207 dispatches sub_cmd 0..8 (sub_7AAC23..sub_7AA77F)
func on_packet(opcode: int, payload: Variant = null) -> bool:
	if opcode == PKT_ZOMBIE_IN_207:
		var data: Dictionary = payload as Dictionary if payload is Dictionary else {}
		var sub_cmd: int = int(data.get("sub_cmd", -1))
		if sub_cmd >= 0 and sub_cmd <= PKT_207_MAX_SUB_CMD:
			handled_zombie_packets.append({"opcode": opcode, "sub_cmd": sub_cmd})
			return true
		return false
	return super.on_packet(opcode, payload)


# TODO_VERIFY: sim helper; HUD count sync not yet mapped to C
func _refresh_counts(bombers: Array[GOBomber]) -> void:
	var humans: int = 0
	var zombies: int = 0
	for b: GOBomber in bombers:
		if b == null or b.is_dead:
			continue
		if is_zombie(b.player_slot):
			zombies += 1
		else:
			humans += 1
	display.update_counts(humans, zombies)

