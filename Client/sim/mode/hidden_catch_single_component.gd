# @orig_class: CHiddenCatchSingleComponent
# @c_ref: ca_part1.c:sub_440872 (0x00440872, L51031-51038 ctor), sub_4408AC (0x004408AC, L51041-51044 dtor), factory case 31 (sub_73D3C2, L674519-674525)
# @status: partial
class_name HiddenCatchSingleComponent
extends HiddenCatchNormalComponent

# Verified from sub_73D3C2 (L674519: a1 == 31, 72B) and sub_440872 (L51033: calls sub_48A984 CHiddenCatchNormalComponent)
const SINGLE_FACTORY_CASE_ID: int = 31

# TODO_VERIFY: remaining_targets is not initialized in sub_440872; kept for existing caller compatibility.
var remaining_targets: int = 0


# @orig_method: 0x00440872 CHiddenCatchSingleComponent::CHiddenCatchSingleComponent
# @c_ref: ca_part1.c:sub_440872 (L51031-51038)
func _init() -> void:
	super._init(SINGLE_FACTORY_CASE_ID, HANDLER_EVENT_ID)
	component_name = "CHiddenCatchSingleComponent"
	remaining_targets = 0


# @orig_method: 0x004408AC CHiddenCatchSingleComponent::~CHiddenCatchSingleComponent
# @c_ref: ca_part1.c:sub_4408AC (L51041-51044): delegates to sub_48A9E1()
func dispose() -> void:
	super.dispose()
