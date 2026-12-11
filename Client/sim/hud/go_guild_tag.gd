# @orig_class: CGOGuildTag
# @status: done
class_name GOGuildTag
extends GameObject

var guild_name: String = ""
var emblem_id: int = 0


# @orig_method: 0x004AEE06 CGOGuildTag::CGOGuildTag
func _init(p_guild: String = "", p_emblem: int = 0) -> void:
	guild_name = p_guild
	emblem_id = p_emblem
	set_draw_z_bias(915)
	set_valid(not p_guild.is_empty())


# @orig_method: 0x004AEE69 CGOGuildTag::FollowPos
func follow_pos(x: int, y: int) -> void:
	set_pos(x, y - 64)
	set_valid(not guild_name.is_empty())
