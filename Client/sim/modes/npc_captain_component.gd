# @orig_class: CNpcCaptainComponent
# @c_ref: ca_part1.c:52475-52500 (code_0025.c: sub_441F7F ctor -> sub_7DF28E, sub_441FD7 dtor -> sub_7DEFC5)
# @status: partial
class_name NpcCaptainComponent
extends DefaultComponent

var c_field_55: Variant = null # this[55] = 0 in sub_441F7F, deleted in sub_441FD7

# TODO_VERIFY: local NPC captain HP simulation helpers (distinct from native timer at this+14).
var enabled: bool = false
var captain_npc_id: int = 0
var captain_hp: int = 10
var captain_max_hp: int = 10


# @orig_method: 0x00441F7F CNpcCaptainComponent::CNpcCaptainComponent
# @c_ref: ca_part1.c:52475-52484 (sub_441F7F -> DefaultComponent::sub_7DF28E)
func _init() -> void:
	super._init(30)
	component_name = "CNpcCaptainComponent"
	c_field_55 = null
	enabled = false
	captain_npc_id = 0
	captain_hp = 10
	captain_max_hp = 10


# @orig_method: 0x00441FD7 CNpcCaptainComponent::~CNpcCaptainComponent
# @c_ref: ca_part1.c:52487-52500 (sub_441FD7 -> sub_6D710C, sub_7DEFC5)
func dispose() -> void:
	c_field_55 = null
	super.dispose()


var respawn_timers_ms: Dictionary = {} # slot -> remaining_ms (this + 14 via sub_442065 -> sub_6D721B)


# @orig_method: 0x00441E1E CNpcCaptainComponent::ShouldBlinkShow
# @c_ref: ca_part1.c:sub_441E1E: blink frame modulo 5 < 2
static func is_blink_visible_c(timer_tick: int) -> bool:
	return timer_tick > 0 and (timer_tick % 5) < 2


# @orig_method: 0x00442065 CNpcCaptainComponent::StartRespawnTimer
# @c_ref: ca_part1.c:sub_442065 -> sub_6D721B(this + 14, ...)
func start_respawn_timer_c(slot: int, delay_ms: int) -> void:
	respawn_timers_ms[slot] = maxi(delay_ms, 0)


func step(delta_ms: int) -> void:
	var expired: Array[int] = []
	for s: int in respawn_timers_ms.keys():
		var rem: int = int(respawn_timers_ms[s]) - maxi(delta_ms, 0)
		if rem <= 0:
			expired.append(s)
		else:
			respawn_timers_ms[s] = rem
	for s: int in expired:
		respawn_timers_ms.erase(s)
	super.step(delta_ms)


# TODO_VERIFY: local helper (NOT dtor 0x00441FD7).
func init_npc_captain(p_npc_id: int, p_hp: int = 10) -> void:
	enabled = true
	captain_npc_id = p_npc_id
	captain_max_hp = maxi(p_hp, 1)
	captain_hp = captain_max_hp


func damage_captain(amount: int = 1) -> bool:
	captain_hp = maxi(captain_hp - maxi(amount, 1), 0)
	return captain_hp <= 0

