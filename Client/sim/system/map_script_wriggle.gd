# @orig_class: CMapScriptWriggle
# @c_ref: ca_part1.c:sub_7A0F19 (0x007A0F19, L763673-763737 ctor), sub_7A105F (0x007A105F, L763746-763755 dtor), sub_7A116D (L763799-763824 script object XML), sub_7A127A (L763827-763926 full XML loader + CGOWriggleMon spawn)
# @status: partial
class_name MapScriptWriggle
extends MapScript

# Verified from ca_part1.c:sub_7A0F19 (L763680): sub_71DD99(this, 6, a2)
const SCRIPT_TYPE_ID: int = 6
# Verified from ca_part1.c:sub_7A127A (L763892-763923): (this[177] - this[176]) / 252
const SCRIPT_OBJECT_ENTRY_STRIDE: int = 252
# Verified C XML section symbols in sub_7A127A / sub_7A116D:
#   aMapscriptoptio, aWrigglescript, aSweeping, aDomains/aDomain, aMatches/aMatch,
#   aItemtables/aItemtable, aScriptobjects/aScriptobject, aInitinfo, aTriggertable, aActionlist

# Exact constants/fields initialized in sub_7A0F19 (L763683-763735)
var c_field_180: bool = false
var c_field_196: int = 0
var c_field_200: int = 15
var c_field_208: int = 0
var c_field_672: int = -1
var c_field_676: int = -1
var c_field_680: int = -1
var c_field_684: int = -1
var c_field_704: int = 0
var c_field_708: int = 0
var c_field_712: int = 0
var script_object_entries: Array[Dictionary] = [] # this[176..177] (252B entries)

# Local wrapper field kept for caller compatibility
var wriggle_spawn_count: int = 0


# @orig_method: 0x007A0F19 CMapScriptWriggle::CMapScriptWriggle
# @c_ref: ca_part1.c:sub_7A0F19 (L763673-763737)
func _init() -> void:
	super._init("wrigglescript")
	c_field_180 = false
	c_field_196 = 0
	c_field_200 = 15
	c_field_208 = 0
	c_field_672 = -1
	c_field_676 = -1
	c_field_680 = -1
	c_field_684 = -1
	c_field_704 = 0
	c_field_708 = 0
	c_field_712 = 0
	script_object_entries = []
	wriggle_spawn_count = 0


# @orig_method: 0x007A105F CMapScriptWriggle::~CMapScriptWriggle
# @c_ref: ca_part1.c:sub_7A105F (L763746-763755): frees this[44], sub_7A0DB7(this+176), sub_7A048A(this+172), sub_40121B(this+45), sub_71DE8D
func dispose() -> void:
	script_object_entries.clear()
	actions.clear()

var dispatched_wriggle_events: Array[Dictionary] = []


# @orig_method: 0x0079E199 CMapScriptWriggle::CreateAction (+12)
# @c_ref: ca_part1.c:sub_79E199: allocates CMapActionWrigglePattern (108B, sub_7A75B3) or CMapActionWriggleState (60B, sub_7A6C04)
func create_custom_action_c(tag: String) -> MapAction:
	var low: String = tag.to_lower()
	if low == "wrigglepattern" or low == "pattern":
		return MapActionWrigglePattern.new()
	if low == "wrigglestate" or low == "state":
		return MapActionWriggleState.new()
	return null


# @orig_method: 0x007A127A CMapScriptWriggle::LoadXml (+16)
# @c_ref: ca_part1.c:sub_7A127A: parses MapScriptOption (sub_79F41E) & <wrigglescript> sections (Sweeping/Domains/Matches/ItemTables/ScriptObjects)
func load_xml_c(xml_doc: Dictionary) -> bool:
	var w_node: Variant = xml_doc.get("wrigglescript", null)
	if not (w_node is Dictionary):
		return false
	var objs: Variant = (w_node as Dictionary).get("scriptobjects", [])
	if objs is Array:
		for obj: Variant in objs:
			if obj is Dictionary:
				script_object_entries.append((obj as Dictionary).duplicate())
	wriggle_spawn_count = script_object_entries.size()
	return true


# @orig_method: 0x0079D9E8 CMapScriptWriggle::StepActions (+28)
# @c_ref: ca_part1.c:sub_79D9E8: iterates actions (this[6..7]) and invokes vtable+20 on each
func step_actions_c(delta_ms: int) -> void:
	for act: MapAction in actions:
		if act != null and act.has_method("execute"):
			act.call("execute", delta_ms)


# @orig_method: 0x0079DA19 CMapScriptWriggle::DispatchEvent (+48) -> sub_79D448
# @c_ref: ca_part1.c:sub_79DA19: accepts event_id in 0..3 only; ignores others
func dispatch_wriggle_event_c(event_id: int, arg: Variant = null) -> bool:
	if event_id < 0 or event_id > 3:
		return false
	dispatched_wriggle_events.append({"event_id": event_id, "arg": arg})
	return true

