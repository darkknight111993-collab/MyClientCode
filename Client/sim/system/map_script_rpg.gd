# @orig_class: CMapScriptRPG
# @c_ref: ca_part1.c:sub_7B1C44 (0x007B1C44, L778611-778618 ctor), sub_7B1B5B (0x007B1B5B, L778505-778510 dtor), sub_7B1B86 (L778513-778516 get_rpg_data +176), sub_7B1BA0 (L778543-778574 reset 4 groups x 4 pairs), sub_7B1C0C (L778586-778608 init struct), sub_7B1C89 (L778621+ XML parser)
# @status: partial
class_name MapScriptRPG
extends MapScript

# Verified from ca_part1.c:sub_7B1C44 (L778613): sub_71DD99(this, 8, a2)
const SCRIPT_TYPE_ID: int = 8
# Verified from ca_part1.c:sub_7B1BA0 / sub_7B1C0C (L778550-778607):
#   4 groups (this[0..3]), 4 x 4-dword group headers (this[4..19]), 16 x 2-dword slot pairs (this[20..51])
const RPG_DATA_OFFSET_BYTES: int = 176 # sub_7B1B86: return this + 176 (this + 44 dwords)
const RPG_GROUP_COUNT: int = 4
const RPG_SLOTS_PER_GROUP: int = 4
const RPG_SLOT_PAIR_COUNT: int = 16

var c_group_flags: Array[int] = []
var c_group_headers: Array[Array] = []   # 4 x 4 ints zeroed in sub_7B1BA0
var c_slot_pairs: Array[Vector2i] = []   # 16 x (u32, u32) zeroed in sub_7B1C0C / sub_7B1BA0

# Local wrapper field kept for caller compatibility
var wave_index: int = 0


# @orig_method: 0x007B1C44 CMapScriptRPG::CMapScriptRPG
# @c_ref: ca_part1.c:sub_7B1C44 (L778611-778618), sub_7B1C0C (L778586-778608)
func _init() -> void:
	super._init("rpgscript")
	reset_rpg_data()
	wave_index = 0


# @orig_method: 0x007B1BA0 CMapScriptRPG::ResetRPGData
# @c_ref: ca_part1.c:sub_7B1BA0 (L778543-778574)
func reset_rpg_data() -> void:
	c_group_flags = [0, 0, 0, 0]
	c_group_headers = [
		[0, 0, 0, 0],
		[0, 0, 0, 0],
		[0, 0, 0, 0],
		[0, 0, 0, 0],
	]
	c_slot_pairs = []
	for _i: int in range(RPG_SLOT_PAIR_COUNT):
		c_slot_pairs.append(Vector2i.ZERO)


# @orig_method: 0x007B1B86 CMapScriptRPG::GetRPGData
# @c_ref: ca_part1.c:sub_7B1B86 (L778513-778516)
func get_rpg_data() -> Dictionary:
	return {
		"group_flags": c_group_flags,
		"group_headers": c_group_headers,
		"slot_pairs": c_slot_pairs,
	}


# @orig_method: 0x007B1B5B CMapScriptRPG::~CMapScriptRPG
# @c_ref: ca_part1.c:sub_7B1B5B (L778505-778510)
func dispose() -> void:
	actions.clear()
	c_group_flags.clear()
	c_group_headers.clear()
	c_slot_pairs.clear()

# @orig_method: 0x007B1B90 CMapScriptRPG::CreateAction (+12)
func create_custom_action_c(_tag: String) -> MapAction:
	return null


# @orig_method: 0x007B24AC CMapScriptRPG::LoadXml (+16) -> sub_7B1C89
# @c_ref: ca_part1.c:sub_7B24AC: looks up <rpgscript> -> <movemap>, populates 4 groups & 16 slot pairs via sub_7B1C89
func load_xml_c(xml_doc: Dictionary) -> bool:
	var rpg_node: Variant = xml_doc.get("rpgscript", null)
	if not (rpg_node is Dictionary):
		return false
	var movemap_node: Variant = (rpg_node as Dictionary).get("movemap", null)
	if not (movemap_node is Dictionary):
		return false
	reset_rpg_data()
	var groups: Variant = (movemap_node as Dictionary).get("groups", [])
	if groups is Array:
		for g_idx: int in range(mini((groups as Array).size(), RPG_GROUP_COUNT)):
			var grp: Variant = (groups as Array)[g_idx]
			if grp is Dictionary:
				var gdict: Dictionary = grp as Dictionary
				c_group_flags[g_idx] = int(gdict.get("flag", 1))
				var hdr: Variant = gdict.get("header", [])
				if hdr is Array:
					for h_idx: int in range(mini((hdr as Array).size(), RPG_SLOTS_PER_GROUP)):
						c_group_headers[g_idx][h_idx] = int((hdr as Array)[h_idx])
				var slots: Variant = gdict.get("slots", [])
				if slots is Array:
					for s_idx: int in range(mini((slots as Array).size(), RPG_SLOTS_PER_GROUP)):
						var pair: Variant = (slots as Array)[s_idx]
						var flat_idx: int = g_idx * RPG_SLOTS_PER_GROUP + s_idx
						if pair is Vector2i:
							c_slot_pairs[flat_idx] = pair as Vector2i
						elif pair is Dictionary:
							c_slot_pairs[flat_idx] = Vector2i(int((pair as Dictionary).get("x", 0)), int((pair as Dictionary).get("y", 0)))
	return true

