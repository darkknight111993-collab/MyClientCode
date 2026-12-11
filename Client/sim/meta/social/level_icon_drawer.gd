# @orig_class: CLevelIconDrawer
# @status: done
class_name LevelIconDrawer
extends RefCounted


# @orig_method: 0x0090575C CLevelIconDrawer::GetIconIndex
static func get_icon_index(player_level: int) -> int:
	return clampi(int((maxi(player_level, 1) - 1) / 5), 0, 19)


# @orig_method: 0x014FFB88 CLevelIconDrawer::GetIconKey
static func get_icon_key(player_level: int) -> String:
	return "UI/LevelIcon_%02d" % get_icon_index(player_level)
