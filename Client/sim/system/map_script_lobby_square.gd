# @orig_class: CMapScriptLobbySquare
# @c_ref: ca_part1.c:sub_4C6198 (0x004C6198, L162390-162396 ctor), sub_4C6377 (0x004C6377, L162490-162510 dtor), sub_4C6218 (0x004C6218, L162430-162450 tick), sub_4C62E2 (0x004C62E2, L162465-162487 action factory)
# @status: verified
class_name MapScriptLobbySquare
extends MapScript

# Verified from ca_part1.c:sub_4C6198 (L162392): sub_71DD99(5, a2)
const SCRIPT_TYPE_ID: int = 5
# Verified from ca_part1.c:sub_4C62E2 (L162472-162485): 2 factory branches (200B sub_4C576C vs 28B CMapActionLobbySquareDefault sub_4C3829)
const FACTORY_ACTION_BRANCHES: int = 2

# Local wrapper field kept for caller compatibility (no extra subclass fields in sub_4C6198)
var active_zone_id: int = 0


# @orig_method: 0x004C6198 CMapScriptLobbySquare::CMapScriptLobbySquare
# @c_ref: ca_part1.c:sub_4C6198 (L162390-162396)
func _init() -> void:
	super._init("lobbysquarescript")
	active_zone_id = 0


# @orig_method: 0x004C6377 CMapScriptLobbySquare::~CMapScriptLobbySquare
# @c_ref: ca_part1.c:sub_4C6377 (L162490-162510): disposes and frees this[6..7] vector, calls sub_71DE8D
func dispose() -> void:
	for act: MapAction in actions:
		if act != null and act.has_method("dispose"):
			act.dispose()
	actions.clear()


# @orig_method: 0x004C6218 CMapScriptLobbySquare::Tick
# @c_ref: ca_part1.c:sub_4C6218 (L162430-162450): iterates this[6..7] and invokes vtable+20 on each entry
func tick_script(delta_ms: int) -> int:
	var count: int = 0
	for act: MapAction in actions:
		if act != null and act.has_method("execute"):
			act.execute(delta_ms)
			count += 1
	return count


func step(delta_ms: int) -> void:
	super.step(delta_ms)
	tick_script(delta_ms)
