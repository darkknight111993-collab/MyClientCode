# @orig_class: CIamBossComponent
# @status: done
class_name IamBossComponent
extends GameComponent

var enabled: bool = false
var boss_slot: int = -1
var states_by_slot: Dictionary = {}
var display: GOIamBossDisplay = null
var _boss_bomber_ref: WeakRef = null


# @orig_method: 0x004A962B CIamBossComponent::CIamBossComponent
# @c_ref: ca_part1.c:sub_4A962B (ctor, case 27 in sub_73D4B0); dtor is sub_4A979F.
func _init() -> void:
	super._init(27, "CIamBossComponent")
	enabled = false
	boss_slot = -1
	states_by_slot = {}
	display = GOIamBossDisplay.new()
	_boss_bomber_ref = null


# TODO_VERIFY: server-authoritative IamBoss role assignment & boss HP (0x004A979F is ~CIamBossComponent dtor)
func init_mode(bombers: Array[GOBomber], p_boss_slot: int = 1, p_boss_hp: int = 10) -> void:
	enabled = true
	boss_slot = p_boss_slot
	states_by_slot.clear()
	_boss_bomber_ref = null
	for b: GOBomber in bombers:
		if b == null:
			continue
		if b.player_slot == boss_slot:
			var bst: SeedIamBossState = SeedIamBossState.new(b.player_slot, p_boss_hp)
			bst.empower_boss(b)
			states_by_slot[b.player_slot] = bst
			if b is GOIamBossBomber:
				var ib: GOIamBossBomber = b as GOIamBossBomber
				ib.set_role_state(IamBossBomberState.ROLE_SEED_IAM_BOSS)
				ib.max_hp = bst.max_hp
				ib.hp = bst.hp
				ib.show_gauge = true
				_boss_bomber_ref = weakref(ib)
		else:
			states_by_slot[b.player_slot] = HumanStateIamBoss.new(b.player_slot)
			if b is GOIamBossBomber:
				var hb: GOIamBossBomber = b as GOIamBossBomber
				hb.set_role_state(IamBossBomberState.ROLE_HUMAN)
				hb.max_hp = 1
				hb.hp = 1
				hb.show_gauge = false
	sync_hud()


func damage_boss(amount: int = 1) -> bool:
	var bst: SeedIamBossState = states_by_slot.get(boss_slot, null) as SeedIamBossState
	if bst == null:
		return false
	var dead: bool = bst.take_hit(amount)
	if _boss_bomber_ref != null:
		var ib: GOIamBossBomber = _boss_bomber_ref.get_ref() as GOIamBossBomber
		if ib != null:
			ib.hp = bst.hp
			ib.max_hp = bst.max_hp
	sync_hud()
	return dead


func convert_human_to_infectee(bomber: GOBomber) -> void:
	if bomber == null or bomber.player_slot == boss_slot:
		return
	var inf: InfecteeStateIamBoss = InfecteeStateIamBoss.new(bomber.player_slot)
	inf.apply_minion_buff(bomber)
	states_by_slot[bomber.player_slot] = inf
	if bomber is GOIamBossBomber:
		(bomber as GOIamBossBomber).set_role_state(IamBossBomberState.ROLE_INFECTEE)
	sync_hud()


func sync_hud() -> void:
	var bst: SeedIamBossState = states_by_slot.get(boss_slot, null) as SeedIamBossState
	var surv: int = 0
	for st_val in states_by_slot.values():
		var st: IamBossState = st_val as IamBossState
		if st != null and st.kind == IamBossState.KIND_HUMAN and st.hp > 0:
			surv += 1
	display.update_boss_hud(bst.hp if bst != null else 0, bst.max_hp if bst != null else 1, surv)
