# @orig_class: CZombieComponent
# @status: done
class_name ZombieComponent
extends GameComponent

var enabled: bool = false
var states_by_slot: Dictionary = {} # slot -> ZombieState
var display: GOZombieDisplay = null
var booster_ui: ZombieBoosterGaugeUI = null
var seed_fx: GOSeedZombieEffect = null


# @orig_method: 0x007A99A9 CZombieComponent::CZombieComponent
func _init() -> void:
	enabled = false
	states_by_slot = {}
	display = GOZombieDisplay.new()
	booster_ui = ZombieBoosterGaugeUI.new()
	seed_fx = GOSeedZombieEffect.new()


# @orig_method: 0x007A9A85 CZombieComponent::InitMode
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


func is_zombie(slot: int) -> bool:
	var st: ZombieState = states_by_slot.get(slot, null) as ZombieState
	return st != null and st.role >= ZombieState.ROLE_ZOMBIE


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
