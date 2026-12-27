# @orig_class: CIamBossComponent
# @c_ref: ca_part1.c:137948-137985 (code_0064.c: sub_4A962B ctor), 138000-138020 (sub_4A979F dtor), 138023-138070 (sub_4A9860 pkt 173)
# @status: partial
class_name IamBossComponent
extends GameComponent

const TIMER_INTERVAL_MS: int = 4500 # sub_6D7113(4500) in sub_4A962B
# Verified via Drive strings.txt / globals.txt (0xC1F224/210/1F8) & assets_compact.txt (fx/IamBoss/SealSkill1.._Bar/ [FIMST]):
const SEAL_SKILL_KEY_SYMBOLS: Array[String] = [
	"IamBoss/SealSkill1",    # this[96] (0xC1F224 aIambossSealski)
	"IamBoss/SealSkill2",    # this[97] (0xC1F210 aIambossSealski_0)
	"IamBoss/SealSkill_Bar", # this[98] (0xC1F1F8 aIambossSealski_1)
]

var c_field_112: int = -1 # this[112] = -1 in sub_4A962B
var c_field_113: int = -1 # this[113] = -1 in sub_4A962B
var c_slot_buf_39: Array[int] = [] # memset(this + 39, 0, 0x40u) -> 16 dwords
var c_slot_buf_100: Array[int] = [] # memset(this + 100, 0, 0x30u) -> 12 dwords

var enabled: bool = false
var boss_slot: int = -1
var states_by_slot: Dictionary = {}
var display: GOIamBossDisplay = null
var skill_addon: ComponentAddOnSkill = null # sub_4A8995 -> sub_7C83DB (AddOn ID 4, 12 slots in c_slot_buf_100)
var _boss_bomber_ref: WeakRef = null


# @orig_method: 0x004A962B CIamBossComponent::CIamBossComponent
# @c_ref: ca_part1.c:137948-137985 (sub_4A962B, case 27 in sub_73D4B0)
func _init() -> void:
	super._init(27, "CIamBossComponent")
	c_field_112 = -1
	c_field_113 = -1
	c_slot_buf_39 = []
	c_slot_buf_39.resize(16)
	c_slot_buf_39.fill(0)
	c_slot_buf_100 = []
	c_slot_buf_100.resize(12)
	c_slot_buf_100.fill(0)
	enabled = false
	boss_slot = -1
	states_by_slot = {}
	display = GOIamBossDisplay.new()
	skill_addon = ComponentAddOnSkill.new(0, 4)
	add_addon(skill_addon)
	_boss_bomber_ref = null


# @orig_method: 0x004A979F CIamBossComponent::~CIamBossComponent
# @c_ref: ca_part1.c:138000-138020 (sub_4A979F)
func dispose() -> void:
	if skill_addon != null:
		addons.erase(skill_addon)
		skill_addon.dispose()
		skill_addon = null
	states_by_slot.clear()
	outbound_packets.clear()
	send_count_by_slot.clear()
	_boss_bomber_ref = null


# TODO_VERIFY: server-authoritative IamBoss role assignment & boss HP (0x004A979F is ~CIamBossComponent dtor)
func init_mode(bombers: Array[GOBomber], p_boss_slot: int = 1, p_boss_hp: int = 10) -> void:
	enabled = true
	boss_slot = p_boss_slot
	if skill_addon != null:
		c_slot_buf_100 = skill_addon.init_skill_slots(12) # sub_4A8995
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


var respawn_timers_ms: Dictionary = {} # slot -> remaining_ms (this + 220, TIMER_INTERVAL_MS = 4500)


# @orig_method: 0x004A9860 CIamBossComponent::Step (vtable+20)
# @c_ref: ca_part1.c:sub_4A9860: ticks 4500ms respawn timers (this+220); on expiry triggers anim 200, SFX 131, increments slot counter, emits pkt 173 sub_op=3
func step(delta_ms: int) -> void:
	var expired: Array[int] = []
	for slot: int in respawn_timers_ms.keys():
		var rem: int = int(respawn_timers_ms[slot]) - maxi(delta_ms, 0)
		if rem <= 0:
			expired.append(slot)
		else:
			respawn_timers_ms[slot] = rem
	for s: int in expired:
		respawn_timers_ms.erase(s)
		build_packet_173_sub3(s)
	super.step(delta_ms)


func on_packet(opcode: int, payload: Variant = null) -> bool:
	if opcode == PACKET_OP_IAM_BOSS_173 and payload is Dictionary:
		return handle_packet_173(payload as Dictionary)
	if skill_addon != null and payload is Dictionary and skill_addon.handle_skill_packet(opcode, payload as Dictionary):
		return true
	return super.on_packet(opcode, payload)


func sync_hud() -> void:
	var bst: SeedIamBossState = states_by_slot.get(boss_slot, null) as SeedIamBossState
	var surv: int = 0
	for st_val in states_by_slot.values():
		var st: IamBossState = st_val as IamBossState
		if st != null and st.kind == IamBossState.KIND_HUMAN and st.hp > 0:
			surv += 1
	display.update_boss_hud(bst.hp if bst != null else 0, bst.max_hp if bst != null else 1, surv)

