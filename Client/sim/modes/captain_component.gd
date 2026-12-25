# @orig_class: CCaptainComponent
# @c_ref: ca_part1.c:684624-684644 (code_0340.c: sub_748885 ctor, sub_7488BD dtor)
# @status: partial
class_name CaptainComponent
extends GameComponent

# TODO_VERIFY: local captain assignment & evaluation helpers (server-authoritative in ca.exe).
var enabled: bool = false
var red_captain_slot: int = 0
var blue_captain_slot: int = 1
var display: GOCaptainDisplay = null


# @orig_method: 0x00748885 CCaptainComponent::CCaptainComponent
# @c_ref: ca_part1.c:684624-684630 (sub_748885 -> sub_73D1FF(12))
func _init() -> void:
	super._init(12, "CCaptainComponent")
	enabled = false
	red_captain_slot = 0
	blue_captain_slot = 1
	display = GOCaptainDisplay.new()


# @orig_method: 0x007488BD CCaptainComponent::~CCaptainComponent
# @c_ref: ca_part1.c:684639-684644 (sub_7488BD -> sub_73D26E)
func dispose() -> void:
	display = null


# @c_ref: Drive vtables.txt 0xC581F4 (CCaptainComponent):
#   +20 = sub_73C764 (base GameComponent::Step), +64 = sub_73C6B2 (base OnPacket), +100 = sub_73B7A8 (base 0)
#   +40 = sub_748944 (delegates sub_6F966E), +44 = sub_7488EE (212B result sub_748E8F), +48 = sub_748A80 (180B strategy sub_7489FD)
const RESULT_OBJ_SIZE_BYTES: int = 212
const STRATEGY_OBJ_SIZE_BYTES: int = 180


# TODO_VERIFY: local helper (NOT dtor 0x007488BD).
func assign_captains(p_red: int, p_blue: int) -> void:
	enabled = true
	red_captain_slot = p_red
	blue_captain_slot = p_blue
	if display != null:
		display.set_captains(red_captain_slot, blue_captain_slot)


func evaluate_captains(bombers: Array[GOBomber]) -> int:
	if not enabled:
		return -1
	var red_alive: bool = red_captain_slot >= 0 and red_captain_slot < bombers.size() and not bombers[red_captain_slot].is_dead
	var blue_alive: bool = blue_captain_slot >= 0 and blue_captain_slot < bombers.size() and not bombers[blue_captain_slot].is_dead
	if not red_alive and not blue_alive:
		return GameplayEnums.EGameResult.RESULT_DRAW
	if not red_alive:
		return GameplayEnums.EGameResult.RESULT_LOSE
	if not blue_alive:
		return GameplayEnums.EGameResult.RESULT_WIN
	return -1

