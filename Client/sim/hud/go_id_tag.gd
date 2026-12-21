# @orig_class: CGOIdTag
# @status: done
class_name GOIdTag
extends GameObject

# Resolved game_unknown_16 (game_screen_matrix.md): CGOIdTag vftable 0x00C7C8C4, sub_904045 loads Game/IconCoupleMatch
const ORIG_VFTABLE_ADDR: int = 0x00C7C8C4
const COUPLE_MATCH_ICON_SPRITE: String = "Game/IconCoupleMatch"

var nickname: String = ""
var badge_id: int = 0
var team_color: int = GameplayEnums.ETeamColor.TEAM_NONE


# @orig_method: 0x00904045 CGOIdTag::CGOIdTag
func _init(p_name: String = "", p_badge: int = 0) -> void:
	nickname = p_name
	badge_id = p_badge
	team_color = GameplayEnums.ETeamColor.TEAM_NONE
	set_draw_z_bias(910)
	set_valid(not p_name.is_empty())


# @orig_method: 0x009040EB CGOIdTag::BindToBomber
func bind_to_bomber(bomber: GOBomber) -> void:
	if bomber == null or bomber.is_dead:
		set_valid(false)
		return
	team_color = bomber.team_color
	set_pos(bomber.pos_x, bomber.pos_y - 52)
	set_valid(true)
