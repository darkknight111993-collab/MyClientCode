# @orig_class: CGOGolemStone
# @c_ref: ca_part1.c:sub_75A9ED (L700918 ctor -> CGOSyncObject type 25, +188=500, Game/RPG_GolemStone), sub_75A887 (L700823 dtor)
# @status: done
class_name GOGolemStone
extends GameObject

const GOLEM_STONE_SPRITE: String = "Game/RPG_GolemStone" # strings.txt 0xC5B460 (aGameRpgGolemst, Drive OT)
const SYNC_OBJECT_TYPE_ID: int = 25                      # sub_888676(25)

var grid_col: int = 0
var grid_row: int = 0
var fall_ticks_left: int = 25
var just_landed: bool = false


# @orig_method: 0x0075A9ED CGOGolemStone::CGOGolemStone
# @c_ref: ca_part1.c:sub_75A9ED (L700918); dtor is sub_75A887 (L700823).
func _init() -> void:
	grid_col = 0
	grid_row = 0
	fall_ticks_left = 25
	just_landed = false
	set_draw_z_bias(70)
	bind_template(GOLEM_STONE_SPRITE, -1, [])


# TODO_VERIFY: exact drop entry helper (previously mis-anchored to ctor 0x0075A9ED).
func drop_at_cell(col: int, row: int, delay_ticks: int = 25) -> void:
	grid_col = col
	grid_row = row
	fall_ticks_left = maxi(delay_ticks, 1)
	just_landed = false
	var anchor: Vector2i = TileGrid.grid_to_pixel_anchor(col, row)
	set_pos(anchor.x, anchor.y)
	set_valid(true)
	sync_last_update_pos()
	set_state_and_reset(1)


func step_stone() -> bool:
	just_landed = false
	if not is_valid:
		return false
	step_anim()
	fall_ticks_left -= 1
	if fall_ticks_left <= 0:
		just_landed = true
		set_valid(false)
		return true
	return true
