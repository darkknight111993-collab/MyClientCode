# @orig_class: CLevelIconDrawer, CLevelIconEffector
# @status: done
class_name LevelIconDrawer
extends RefCounted


static func get_sprite_key() -> String:
	return "Etc/LevelIcons"


# @orig_method: 0x00905BC0 CLevelIconEffector::SetLevel
static func get_composite_frames(player_level: int) -> Array[int]:
	var v11: int = maxi(player_level, 1) - 1
	var v9: int = int(v11 / 15)
	var v6: int = 23 * int(v9 / 15)
	var frame_bg: int = v6 + (int(v11 / 3) % 5) + 3
	var frame_pips: int = v6 + (v11 % 3)
	var frame_icon: int = v6 + (v9 % 15) + 8
	return [frame_bg, frame_pips, frame_icon]


# @orig_method: 0x0090575C CLevelIconDrawer::GetIconIndex
static func get_icon_index(player_level: int) -> int:
	return clampi(int((maxi(player_level, 1) - 1) / 5), 0, 19)


# @orig_method: 0x014FFB88 CLevelIconDrawer::GetIconKey
static func get_icon_key(player_level: int) -> String:
	return "UI/LevelIcon_%02d" % get_icon_index(player_level)
