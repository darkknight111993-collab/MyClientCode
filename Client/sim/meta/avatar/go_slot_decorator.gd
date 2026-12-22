# @orig_class: CGOSlotDecorator
# @c_ref: game_slot_matrix.md (CGOSlotDecorator Slot00..08, Slot00 cover/override rule)
# @status: done
class_name GOSlotDecorator
extends GameObject

const SLOT_LAYER_COUNT: int = 9 # Slot00..Slot08

var slot_index: int = 0
var frame_deco_id: int = -1
var emblem_id: int = -1
var slot_layers: Array[String] = [] # Index 0..8 -> emote/Slot/Slot00..08_*


# @orig_method: 0x005BCC4C CGOSlotDecorator::CGOSlotDecorator
func _init(p_slot: int = 0) -> void:
	super._init()
	slot_index = p_slot
	frame_deco_id = -1
	emblem_id = -1
	slot_layers = []
	slot_layers.resize(SLOT_LAYER_COUNT)
	slot_layers.fill("")
	set_valid(true)


func apply_slot_cosmetics(p_frame_id: int, p_emblem_id: int) -> void:
	frame_deco_id = p_frame_id
	emblem_id = p_emblem_id


func clear_slot_layers() -> void:
	slot_layers.resize(SLOT_LAYER_COUNT)
	slot_layers.fill("")


func set_slot_layer_path(layer_idx: int, path: String) -> void:
	if layer_idx < 0 or layer_idx >= SLOT_LAYER_COUNT:
		return
	slot_layers[layer_idx] = path.strip_edges()


# @c_ref: CGOSlotDecorator::SetSlotLayer (Slot00..08)
func set_slot_layer(layer_idx: int, item_num: int) -> String:
	if layer_idx < 0 or layer_idx >= SLOT_LAYER_COUNT:
		return ""
	if item_num <= 0:
		slot_layers[layer_idx] = ""
		return ""
	var path: String = "emote/Slot/Slot%02d_%04d" % [layer_idx, item_num]
	slot_layers[layer_idx] = path
	return path


# @c_ref: game_slot_matrix.md (Slot00 full-cover rule hides sub-layers when active)
func is_slot00_cover_active() -> bool:
	return not slot_layers[0].is_empty()


func get_visible_slot_layers() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if is_slot00_cover_active():
		out.append({"layer_idx": 0, "path": slot_layers[0]})
		return out
	for i in range(1, SLOT_LAYER_COUNT):
		if not slot_layers[i].is_empty():
			out.append({"layer_idx": i, "path": slot_layers[i]})
	return out
