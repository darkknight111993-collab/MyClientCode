# @orig_class: CGOGameId
# @status: done
class_name GOGameId
extends GameObject

var player_slot: int = -1
var id_text: String = ""
var team_color: int = GameplayEnums.ETeamColor.TEAM_NONE
var y_offset: int = -48


# @orig_method: 0x005B2426 CGOGameId::CGOGameId
func _init(p_slot: int = -1, p_text: String = "") -> void:
	player_slot = p_slot
	id_text = p_text
	team_color = GameplayEnums.ETeamColor.TEAM_NONE
	y_offset = -48
	set_draw_z_bias(900)
	set_valid(not p_text.is_empty())


# @orig_method: 0x005B273E CGOGameId::FollowBomber
func follow_bomber(bomber: GOBomber) -> void:
	if bomber == null or bomber.is_dead:
		set_valid(false)
		return
	team_color = bomber.team_color
	set_pos(bomber.pos_x, bomber.pos_y + y_offset)
	set_valid(true)
