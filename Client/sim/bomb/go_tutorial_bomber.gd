# @orig_class: CGOTutorialBomber
# @c_ref: ca_part1.c:sub_79C1CF, sub_79BFF9, sub_79BF71
# @status: done
class_name GOTutorialBomber
extends GOGameBomber

## Verified from sub_79C1CF / sub_79BFF9 / sub_79BF71:
## - this[3150] = 0
## - 3 protected ints at this+3151, this+3154, this+3157 initialized to -1 (sub_4419FE(..., -1))
## - tutorial event listener list at this+3160 (sub_75A3F4 / sub_75A14A), notified in sub_79BF71

var game_mode: int = GameplayEnums.EGameMode.MODE_PRACTICE
var tutorial_state_3150: int = 0             # this[3150] = 0 in sub_79C1CF
var tutorial_slots: Array[int] = [-1, -1, -1]  # this+3151, this+3154, this+3157 (all -1 in sub_79C1CF)
var tutorial_listeners: Array[Callable] = []  # this+3160 list iterated in sub_79BF71


# @orig_method: 0x0079C1CF CGOTutorialBomber::CGOTutorialBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	tutorial_state_3150 = 0
	tutorial_slots = [-1, -1, -1]
	tutorial_listeners = []


# @orig_method: 0x0079BFF9 CGOTutorialBomber::~CGOTutorialBomber
func dispose() -> void:
	tutorial_state_3150 = 0
	tutorial_slots = [-1, -1, -1]
	tutorial_listeners.clear()


func register_tutorial_listener(cb: Callable) -> void:
	if cb.is_valid() and not tutorial_listeners.has(cb):
		tutorial_listeners.append(cb)


# @orig_method: 0x0079BF71 CGOTutorialBomber::NotifyActionEvent
func notify_tutorial_action(arg_a: int, arg_b: int, arg_c: int) -> void:
	if arg_c == 0:
		return
	for cb: Callable in tutorial_listeners:
		if cb.is_valid():
			cb.call(arg_a, arg_b, arg_c)
