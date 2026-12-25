# @orig_class: CHiddenCatchCompetitionComponent
# @c_ref: ca_part1.c:sub_43F57C (0x0043F57C, L49891-49904 ctor), sub_43F5D9 (0x0043F5D9, L49907-49923 dtor), factory case 29 (sub_73D3C2, L674509-674517)
# @status: partial
class_name HiddenCatchCompetitionComponent
extends DefaultComponent

# Verified from sub_73D3C2 (L674509: a1 == 29, 72B) and sub_43F57C (L49900: sub_482AF2(7))
const FACTORY_CASE_ID: int = 29
const HANDLER_EVENT_ID: int = 7

var handler_event_id: int = HANDLER_EVENT_ID
# TODO_VERIFY: score_by_slot is not initialized in sub_43F57C; kept for existing caller compatibility.
var score_by_slot: Dictionary = {}


# @orig_method: 0x0043F57C CHiddenCatchCompetitionComponent::CHiddenCatchCompetitionComponent
# @c_ref: ca_part1.c:sub_43F57C (L49891-49904): calls sub_7DF28E() (CDefaultComponent), sub_482ACF(this+14), sub_482AF2(7), sub_4844F3
func _init() -> void:
	super._init(FACTORY_CASE_ID)
	component_name = "CHiddenCatchCompetitionComponent"
	handler_event_id = HANDLER_EVENT_ID
	score_by_slot = {}


# @c_ref: ca_part1.c:sub_43F63B (+12->sub_73D362), sub_43F64D (+20->sub_73C764), sub_43F644 (+64->sub_73C6B2) — pure thunks to CDefaultComponent/CComponent


# @orig_method: 0x0043F5D9 CHiddenCatchCompetitionComponent::~CHiddenCatchCompetitionComponent
# @c_ref: ca_part1.c:sub_43F5D9 (L49907-49923): unregisters this+14 via sub_484433, sub_482AE3, calls sub_7DEFC5()
func dispose() -> void:
	handler_event_id = 0
	super.dispose()

