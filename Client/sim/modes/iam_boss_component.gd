# @orig_class: CIamBossComponent
# @status: done
class_name IamBossComponent
extends RefCounted

var enabled: bool = false
var boss_slot: int = -1
var states_by_slot: Dictionary = {}
var display: GOIamBossDisplay = null


# @orig_method: 0x004A962B CIamBossComponent::CIamBossComponent
func _init() -> void:
	enabled = false
	boss_slot = -1
	states_by_slot = {}
	display = GOIamBossDisplay.new()


# @orig_method: 0x004A979F CIamBossComponent::InitMode
func init_mode(bombers: Array[GOBomber], p_boss_slot: int = 1, p_boss_hp: int = 10) -> void:
	enabled = true
	boss_slot = p_boss_slot
	states_by_slot.clear()
	for b: GOBomber in bombers:
		if b == null:
			continue
		if b.player_slot == boss_slot:
			var bst: SeedIamBossState = SeedIamBossState.new(b.player_slot, p_boss_hp)
			bst.empower_boss(b)
			states_by_slot[b.player_slot] = bst
		else:
			states_by_slot[b.player_slot] = HumanStateIamBoss.new(b.player_slot)
	sync_hud()


func damage_boss(amount: int = 1) -> bool:
	var bst: SeedIamBossState = states_by_slot.get(boss_slot, null) as SeedIamBossState
	if bst == null:
		return false
	var dead: bool = bst.take_hit(amount)
	sync_hud()
	return dead


func convert_human_to_infectee(bomber: GOBomber) -> void:
	if bomber == null or bomber.player_slot == boss_slot:
		return
	var inf: InfecteeStateIamBoss = InfecteeStateIamBoss.new(bomber.player_slot)
	inf.apply_minion_buff(bomber)
	states_by_slot[bomber.player_slot] = inf
	sync_hud()


func sync_hud() -> void:
	var bst: SeedIamBossState = states_by_slot.get(boss_slot, null) as SeedIamBossState
	var surv: int = 0
	for st_val in states_by_slot.values():
		var st: IamBossState = st_val as IamBossState
		if st != null and st.kind == IamBossState.KIND_HUMAN and st.hp > 0:
			surv += 1
	display.update_boss_hud(bst.hp if bst != null else 0, bst.max_hp if bst != null else 1, surv)
