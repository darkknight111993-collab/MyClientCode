# @orig_class: CMapScriptGeneral
# @c_ref: ca_part1.c:sub_7E3094 (0x007E3094, L823423-823435 ctor), sub_7E30FF (0x007E30FF, L823444-823468 dtor), sub_7E3194/sub_7E3207 (L823471-823522 52B vector), sub_7E36A2 (L823708-823720 XML entry), sub_7E3288 (L823525-823705 aSpecialitem parser), sub_72BD92 (factory)
# @status: partial
class_name MapScriptGeneral
extends MapScript

# Verified from ca_part1.c:sub_7E3094 (L823425): sub_71DD99(this, 7, a2)
const SCRIPT_TYPE_ID: int = 7
# Verified from ca_part1.c:sub_7E3194/sub_7E3207 (L823480, L823510): 52B (13 dwords) entry stride, max 0x4EC4EC4
const SPECIAL_ITEM_ENTRY_STRIDE: int = 52
const SPECIAL_ITEM_MAX_ENTRIES: int = 0x4EC4EC4

# Exact zeroed fields in sub_7E3094 (L823428-823433):
#   this+44..46: 52B-entry vector freed via sub_7E2F6E
#   this+48..50: secondary vector freed via sub_4127DD
var c_field_44: int = 0
var c_field_45: int = 0
var c_field_46: int = 0
var c_field_48: int = 0
var c_field_49: int = 0
var c_field_50: int = 0
var special_item_entries: Array[Dictionary] = [] # this+44..46 (52B entries)

# Local wrapper array kept for caller compatibility
var event_triggers: Array[Dictionary] = []


# @orig_method: 0x007E3094 CMapScriptGeneral::CMapScriptGeneral
# @c_ref: ca_part1.c:sub_7E3094 (L823423-823435)
func _init() -> void:
	super._init("generalscript")
	c_field_44 = 0
	c_field_45 = 0
	c_field_46 = 0
	c_field_48 = 0
	c_field_49 = 0
	c_field_50 = 0
	special_item_entries = []
	event_triggers = []


# @orig_method: 0x007E30FF CMapScriptGeneral::~CMapScriptGeneral
# @c_ref: ca_part1.c:sub_7E30FF (L823444-823468): disposes this[6..7], sub_4127DD(this+48), sub_7E2F6E(this+44), sub_71DE8D
func dispose() -> void:
	for act: MapAction in actions:
		if act != null and act.has_method("dispose"):
			act.dispose()
	actions.clear()
	special_item_entries.clear()
	event_triggers.clear()


# @orig_method: 0x007E299D CMapScriptGeneral::CreateAction (+12)
func create_custom_action_c(_tag: String) -> MapAction:
	return null


# @orig_method: 0x007E36A2 CMapScriptGeneral::LoadXml (+16) -> sub_7E3288
# @c_ref: ca_part1.c:sub_7E36A2 (L823708-823720): parses <generalscript> -> <globalscript> -> <specialitem> entries (52B stride)
func load_xml_c(xml_doc: Dictionary) -> bool:
	var gen_node: Variant = xml_doc.get("generalscript", null)
	if not (gen_node is Dictionary):
		return false
	var global_node: Variant = (gen_node as Dictionary).get("globalscript", null)
	if not (global_node is Dictionary):
		return false
	var items: Variant = (global_node as Dictionary).get("specialitem", [])
	if items is Array:
		for item: Variant in items:
			if item is Dictionary and special_item_entries.size() < SPECIAL_ITEM_MAX_ENTRIES:
				special_item_entries.append((item as Dictionary).duplicate())
	return true


# @orig_method: 0x007E2A8E CMapScriptGeneral::StepActions (+28)
# @c_ref: ca_part1.c:sub_7E2A8E: iterates actions (this[6..7]) and invokes vtable+20 on each
func step_actions_c(delta_ms: int) -> void:
	for act: MapAction in actions:
		if act != null and act.has_method("execute"):
			act.call("execute", delta_ms)


func is_snowy_field_script() -> bool:
	return script_tag == "snowyfieldscript"

