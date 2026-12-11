# @orig_class: CChannelInfo
# @status: done
class_name ChannelInfo
extends RefCounted

const TYPE_NORMAL: int = 0
const TYPE_FREE: int = 1
const TYPE_LADDER: int = 2
const TYPE_RPG: int = 3
const TYPE_TOURNAMENT: int = 4

var channel_id: int = 0
var channel_name: String = ""
var channel_type: int = TYPE_NORMAL
var user_count: int = 0
var max_users: int = 200
var min_level: int = 1
var max_level: int = 999


# @orig_method: 0x00994DC7 CChannelInfo::CChannelInfo
func _init(
	p_id: int = 0,
	p_name: String = "Channel 1",
	p_type: int = TYPE_NORMAL,
	p_users: int = 0,
	p_max: int = 200
) -> void:
	channel_id = p_id
	channel_name = p_name
	channel_type = p_type
	user_count = maxi(p_users, 0)
	max_users = maxi(p_max, 1)
	min_level = 1
	max_level = 999


# @orig_method: 0x0158F1C7 CChannelInfo::CanEnter
func can_enter(player_level: int) -> bool:
	return user_count < max_users and player_level >= min_level and player_level <= max_level


func get_load_ratio() -> float:
	return clampf(float(user_count) / float(max_users), 0.0, 1.0)
