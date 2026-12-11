# @orig_class: CGuildMarkDrawer
# @status: done
class_name GuildMarkDrawer
extends RefCounted

var mark_cache: Dictionary = {} # guild_id -> mark_key


# @orig_method: 0x0092BE54 CGuildMarkDrawer::CGuildMarkDrawer
func _init() -> void:
	mark_cache = {}


# @orig_method: 0x01526280 CGuildMarkDrawer::RegisterMark
func register_mark(guild_id: int, mark_key: String) -> void:
	if guild_id > 0 and not mark_key.is_empty():
		mark_cache[guild_id] = mark_key


func get_mark_key(guild_id: int) -> String:
	return str(mark_cache.get(guild_id, ""))
