# @orig_class: CHiddenCatchNormalComponent
# @c_ref: ca_part1.c:sub_48A984 (0x0048A984, L111801-111814 ctor), sub_48A9E1 (0x0048A9E1, L111817-111833 dtor), factory case 28 (sub_73D3C2, L674499-674507)
# @status: partial
class_name HiddenCatchNormalComponent
extends DefaultComponent

# Verified from sub_73D3C2 (L674499: a1 == 28, 72B) and sub_48A984 (L111810: sub_482AF2(this + 14, 6))
const FACTORY_CASE_ID: int = 28
const HANDLER_EVENT_ID: int = 6

var handler_event_id: int = HANDLER_EVENT_ID
# TODO_VERIFY: found_count is not initialized in sub_48A984; kept for existing caller compatibility.
var found_count: int = 0


# @orig_method: 0x0048A984 CHiddenCatchNormalComponent::CHiddenCatchNormalComponent
# @c_ref: ca_part1.c:sub_48A984 (L111801-111814): calls sub_7DF28E() (CDefaultComponent), sub_482ACF(this+14), sub_482AF2(this+14, 6), sub_4844F3
func _init(p_mode_id: int = FACTORY_CASE_ID, p_event_id: int = HANDLER_EVENT_ID) -> void:
	super._init(p_mode_id)
	component_name = "CHiddenCatchNormalComponent"
	handler_event_id = p_event_id
	found_count = 0


# @c_ref: ca_part1.c:sub_48AA43 (+12->sub_73D362), sub_48AA55 (+20->sub_73C764), sub_48AA4C (+64->sub_73C6B2) — shared by Normal & Single


# @orig_method: 0x0048A9E1 CHiddenCatchNormalComponent::~CHiddenCatchNormalComponent
# @c_ref: ca_part1.c:sub_48A9E1 (L111817-111833): unregisters this+14 via sub_484433, sub_482AE3, calls sub_7DEFC5()
func dispose() -> void:
	handler_event_id = 0
	super.dispose()

