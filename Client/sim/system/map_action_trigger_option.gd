# @orig_class: CMapActionTriggerOption
# @c_ref: ca_part1.c:sub_777422 (L724362-724375 ctor), sub_777392 (L724323-724327 dtor), sub_7773B6 (L724330-724359 execute cmds 29..32), sub_777499 (L724387-724481 XML parser)
# @status: verified
class_name MapActionTriggerOption
extends MapAction

# Verified from sub_7773B6 (ca_part1.c:724334-724357)
const TRIGGER_TYPE_24: int = 24
const TRIGGER_TYPE_25: int = 25
const NPC_CMD_29: int = 29
const NPC_CMD_30: int = 30
const NPC_CMD_31_INTERVAL: int = 31
const NPC_CMD_32_RECT: int = 32

# Exact C layout (this[7..14] in sub_777422)
var trigger_type: int = -1      # this[7] = -1
var param_29: int = 0           # this[8] = 0
var param_30: int = -1          # this[9] = -1
var trigger_interval: int = 0   # this[10] = 0 ("triggerinterval" in sub_777499)
var trigger_rect: Rect2i = Rect2i(0, 0, 0, 0) # this[11..14] = left, top, width, height

# Local wrapper fields
var option_key: int = 0
var option_enabled: bool = false
var applied: bool = false
var npc_cmd_cb: Callable = Callable() # vtable+44(cmd_id, value)


# @orig_method: 0x00777422 CMapActionTriggerOption::CMapActionTriggerOption
# @c_ref: ca_part1.c:sub_777422 (L724362-724375)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	trigger_type = -1
	param_29 = 0
	param_30 = -1
	trigger_interval = 0
	trigger_rect = Rect2i(0, 0, 0, 0)
	option_key = 0
	option_enabled = false
	applied = false


# @orig_method: 0x00777392 CMapActionTriggerOption::~CMapActionTriggerOption
# @c_ref: ca_part1.c:sub_777392 (L724323-724327)
func dispose() -> void:
	is_bound_state = 0


# @orig_method: 0x007773B6 CMapActionTriggerOption::Execute
# @c_ref: ca_part1.c:sub_7773B6 (L724330-724359)
func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	if npc_cmd_cb.is_valid():
		if trigger_type == TRIGGER_TYPE_24:
			if param_29 != -1:
				npc_cmd_cb.call(NPC_CMD_29, param_29)
			if param_30 != -1:
				npc_cmd_cb.call(NPC_CMD_30, param_30)
		elif trigger_type == TRIGGER_TYPE_25:
			if trigger_interval != 0:
				npc_cmd_cb.call(NPC_CMD_31_INTERVAL, trigger_interval)
			if trigger_rect.size.x != 0 or trigger_rect.size.y != 0:
				npc_cmd_cb.call(NPC_CMD_32_RECT, trigger_rect)
	applied = true
	is_bound_state = 2
	return true
