# @orig_class: CUIConfig
# @status: done
class_name UIConfig
extends RefCounted

var entries: Dictionary = {}
var default_opacity: int = 255
var loaded: bool = false


# @orig_method: 0x00963AC5 CUIConfig::Load
func load_config(data: Dictionary) -> bool:
	entries = data.duplicate(true)
	default_opacity = int(entries.get("EtcDlgOpacity", 255))
	loaded = true
	return true


# @orig_method: 0x00963ED2 CUIConfig::GetValue
func get_int(key: String, fallback: int = 0) -> int:
	return int(entries.get(key, fallback))


func get_string(key: String, fallback: String = "") -> String:
	return String(entries.get(key, fallback))


func set_value(key: String, value: Variant) -> void:
	entries[key] = value
