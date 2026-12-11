# @orig_class: CLogoMan
# @status: done
class_name LogoMan
extends RefCounted

var logos: Array[Dictionary] = []
var current_index: int = 0
var elapsed_ms: int = 0
var finished: bool = false


# @orig_method: 0x006559A0 CLogoMan::CLogoMan
func _init() -> void:
	logos = []
	current_index = 0
	elapsed_ms = 0
	finished = false


# @orig_method: 0x006559CC CLogoMan::~CLogoMan
func dispose() -> void:
	logos.clear()
	finished = true


func add_logo(asset_key: String, duration_ms: int = 1500) -> void:
	logos.append({"asset": asset_key, "duration_ms": maxi(duration_ms, 1)})


func update(delta_ms: int) -> bool:
	if finished or logos.is_empty():
		finished = true
		return true
	elapsed_ms += maxi(delta_ms, 0)
	var dur: int = int(logos[current_index].get("duration_ms", 1500))
	if elapsed_ms >= dur:
		elapsed_ms -= dur
		current_index += 1
		if current_index >= logos.size():
			finished = true
	return finished
