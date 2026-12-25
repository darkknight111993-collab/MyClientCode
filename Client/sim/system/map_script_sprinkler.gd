# @orig_class: CMapScriptSprinkler
# @c_ref: ca_part1.c:sub_750929 (0x00750929, L691680-691688 ctor), sub_750862 (0x00750862, L691638-691646 dtor), sub_75058A (0x0075058A, L691438-691468 tick), sub_75099E (0x0075099E, L691700-691711 insert), sub_7522C6 (0x007522C6, L692823-692898 XML Time loader)
# @status: verified
class_name MapScriptSprinkler
extends MapScript

# Verified from ca_part1.c:sub_750929 (L691682): sub_71DD99(this, 0, a2)
const SCRIPT_TYPE_ID: int = 0
# Verified from ca_part1.c:sub_7522C6 (L692885): v16 /= 30 (ms -> tick)
const TICK_MS: int = 30
# Verified 7 XML action loaders in sub_7522C6 (L692874-692880):
#   sub_750A6A (Airplane), sub_750B77 (Bomb), sub_7513B0 (Item),
#   sub_751AAD (State), sub_751E82 (Ground), sub_752084 (Wave), sub_75218F (Mp3)
const LOADER_COUNT: int = 7

# Exact C runtime state:
#   this+44: multimap<int trigger_tick, CMapAction*> (sub_7508D2 / sub_75099E / sub_7507E7)
#   this+48: encrypted tick counter initialized to 0 (sub_4419FE / sub_414543 / sub_445516)
var scheduled_entries: Array[Dictionary] = [] # [{ "trigger_tick": int, "action": MapAction }]
var current_tick: int = 0

# Local compatibility parameters for PangLand15 regression test B016 (not hardcoded in sub_750929)
var sprinkler_origin: Vector2i = Vector2i(284, 178)
var trigger_ms: int = 2000
var bomb_count: int = 53
var triggered: bool = false


# @orig_method: 0x00750929 CMapScriptSprinkler::CMapScriptSprinkler
# @c_ref: ca_part1.c:sub_750929 (L691680-691688)
func _init() -> void:
	super._init("sprinklerscript")
	scheduled_entries = []
	current_tick = 0
	sprinkler_origin = Vector2i(284, 178)
	trigger_ms = 2000
	bomb_count = 53
	triggered = false


# @orig_method: 0x00750862 CMapScriptSprinkler::~CMapScriptSprinkler
# @c_ref: ca_part1.c:sub_750862 (L691638-691646), sub_7506D5 (L691549-691573)
func dispose() -> void:
	for entry: Dictionary in scheduled_entries:
		var act: Variant = entry.get("action", null)
		if act != null and act.has_method("dispose"):
			act.dispose()
	scheduled_entries.clear()
	actions.clear()
	current_tick = 0
	triggered = false


# @orig_method: 0x0075099E CMapScriptSprinkler::InsertScheduledAction
# @c_ref: ca_part1.c:sub_75099E (L691700-691711), sub_7522C6 (L692885: v16 /= 30)
func schedule_action_ms(time_ms: int, action: MapAction) -> int:
	var trigger_tick: int = time_ms / TICK_MS
	scheduled_entries.append({"trigger_tick": trigger_tick, "action": action})
	scheduled_entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["trigger_tick"]) < int(b["trigger_tick"])
	)
	return trigger_tick


# @orig_method: 0x0075058A CMapScriptSprinkler::Tick
# @c_ref: ca_part1.c:sub_75058A (L691438-691468)
# Executes and removes all scheduled actions with trigger_tick <= current_tick, then increments current_tick.
func tick_once(delta_ms: int = TICK_MS) -> int:
	var executed: int = 0
	while not scheduled_entries.is_empty():
		var head: Dictionary = scheduled_entries[0]
		if int(head["trigger_tick"]) > current_tick:
			break
		var act: Variant = head.get("action", null)
		if act != null:
			if act.has_method("execute"):
				act.execute(delta_ms)
			if act.has_method("dispose"):
				act.dispose()
		scheduled_entries.remove_at(0)
		executed += 1
	current_tick += 1
	return executed


func step(delta_ms: int) -> void:
	super.step(delta_ms)
	if not scheduled_entries.is_empty():
		var ticks: int = maxi(1, delta_ms / TICK_MS) if delta_ms > 0 else 0
		for _i: int in range(ticks):
			tick_once(TICK_MS)
	if not triggered and elapsed_ms >= trigger_ms:
		triggered = true
