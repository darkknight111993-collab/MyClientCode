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


const PACKET_OP_IAM_BOSS_173: int = 173
const PACKET_173_SUB_TRIGGER: int = 3
const SFX_IAM_BOSS_TRIGGER: int = 131

var send_count_by_slot: Dictionary = {}
var outbound_packets: Array[Dictionary] = []
var role_assigned_by_server: bool = false


# @orig_method: 0x004A9860 CIamBossComponent::SendTriggerPacket173
# @c_ref: ca_part1.c:138023-138065 / code_0064.c:
#   plays anim 200 (vtable+516), SFX 131 (sub_6734D5(131, 1, 0)), increments slot counter,
#   and sends client->server Packet 173(sub_op=3, slot=v2).
func build_packet_173_sub3(slot_idx: int) -> Dictionary:
	var prev: int = int(send_count_by_slot.get(slot_idx, 0))
	send_count_by_slot[slot_idx] = prev + 1
	var pkt: Dictionary = {
		"opcode": PACKET_OP_IAM_BOSS_173,
		"sub_op": PACKET_173_SUB_TRIGGER,
		"slot": slot_idx,
		"anim_id": 200,
		"sfx_id": SFX_IAM_BOSS_TRIGGER,
		"send_count": prev + 1,
	}
	outbound_packets.append(pkt)
	return pkt


# @orig_method: 0x0071B0xx CGameStage::case 173 -> CIamBossComponent::OnPacket173
# @c_ref: ca_part1.c:645466-645470 (case 173 dispatches to vtable+596 when !sub_8DB058())
func handle_packet_173(payload: Dictionary, bombers: Array[GOBomber] = []) -> bool:
	var sub_op: int = int(payload.get("sub_op", 0))
	if payload.has("boss_slot"):
		var srv_slot: int = int(payload.get("boss_slot", -1))
		var srv_hp: int = maxi(1, int(payload.get("boss_hp", 10)))
		role_assigned_by_server = true
		init_mode(bombers, srv_slot, srv_hp)
		return true
	if payload.has("infectee_slot"):
		var inf_slot: int = int(payload.get("infectee_slot", -1))
		for b: GOBomber in bombers:
			if b != null and b.player_slot == inf_slot:
				convert_human_to_infectee(b)
				return true
	if payload.has("boss_hp"):
		var bst: SeedIamBossState = states_by_slot.get(boss_slot, null) as SeedIamBossState
		if bst != null:
			bst.hp = clampi(int(payload.get("boss_hp", bst.hp)), 0, bst.max_hp)
			if _boss_bomber_ref != null:
				var ib: GOIamBossBomber = _boss_bomber_ref.get_ref() as GOIamBossBomber
				if ib != null:
					ib.hp = bst.hp
			sync_hud()
			return true
	return sub_op == PACKET_173_SUB_TRIGGER


func sync_hud() -> void:
	var bst: SeedIamBossState = states_by_slot.get(boss_slot, null) as SeedIamBossState
	var surv: int = 0
	for st_val in states_by_slot.values():
		var st: IamBossState = st_val as IamBossState
		if st != null and st.kind == IamBossState.KIND_HUMAN and st.hp > 0:
			surv += 1
	display.update_boss_hud(bst.hp if bst != null else 0, bst.max_hp if bst != null else 1, surv)
