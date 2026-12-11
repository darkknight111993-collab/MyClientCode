# @orig_class: CSelectServerMan
# @status: done
class_name SelectServerMan
extends RefCounted

var server_entries: Array[Dictionary] = []
var selected_server_index: int = -1


# @orig_method: 0x0085491F CSelectServerMan::CSelectServerMan
func _init() -> void:
	server_entries = []
	selected_server_index = -1


# @orig_method: 0x008680B0 CSelectServerMan::ParseServerList
func load_servers(entries: Array[Dictionary]) -> void:
	server_entries = entries.duplicate(true)
	selected_server_index = 0 if not server_entries.is_empty() else -1


func select_server(index: int) -> bool:
	if index < 0 or index >= server_entries.size():
		return false
	selected_server_index = index
	return true
