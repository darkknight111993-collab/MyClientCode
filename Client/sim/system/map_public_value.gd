# @orig_class: CMapPublicValue
# @c_ref: game_screen_matrix.md (CMapPublicValue — shared key-value blackboard for MapScript/MapAction)
# @status: done
class_name MapPublicValue
extends RefCounted

var values: Dictionary = {}


# @c_ref: CMapPublicValue::CMapPublicValue
func _init() -> void:
	values = {}


func set_value(key: String, val: Variant) -> void:
	values[key] = val


func get_value(key: String, default_val: Variant = 0) -> Variant:
	return values.get(key, default_val)
