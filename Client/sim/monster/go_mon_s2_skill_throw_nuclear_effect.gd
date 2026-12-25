# @orig_class: CGOMonS2SkillThrowNuclearEffect
# @c_ref: ca_part1.c:sub_5764FF (L309106 ctor -> aMonster2ndEffe_5), sub_57584E (L308294 dtor)
# @status: done
class_name GOMonS2SkillThrowNuclearEffect
extends GameObject

const NUCLEAR_EFFECT_SPRITE: String = "Monster2nd/Effect_SkillThrowNuclear" # strings.txt 0xC2F6F8 (Drive OT)

var target_col: int = 0
var target_row: int = 0
var blast_radius: int = 2
var impact_countdown: int = 30
var detonated: bool = false


# @orig_method: 0x005764FF CGOMonS2SkillThrowNuclearEffect::CGOMonS2SkillThrowNuclearEffect
# @c_ref: ca_part1.c:sub_5764FF (L309106); dtor is sub_57584E (L308294).
func _init() -> void:
	target_col = 0
	target_row = 0
	blast_radius = 2
	impact_countdown = 30
	detonated = false
	set_draw_z_bias(1100)
	bind_template(NUCLEAR_EFFECT_SPRITE, -1, [])


# TODO_VERIFY: exact cast helper (previously mis-anchored to ctor 0x005764FF).
func cast_at(col: int, row: int, p_radius: int = 2, p_delay_ticks: int = 30) -> void:
	target_col = col
	target_row = row
	blast_radius = maxi(p_radius, 1)
	impact_countdown = maxi(p_delay_ticks, 1)
	detonated = false
	var anchor: Vector2i = TileGrid.grid_to_pixel_anchor(col, row)
	set_pos(anchor.x, anchor.y)
	set_valid(true)
	sync_last_update_pos()
	set_state_and_reset(1)


func step_nuclear() -> Array[Vector2i]:
	var impact_cells: Array[Vector2i] = []
	if not is_valid:
		return impact_cells
	step_anim()
	impact_countdown -= 1
	if impact_countdown <= 0:
		detonated = true
		set_valid(false)
		for dy in range(-blast_radius, blast_radius + 1):
			for dx in range(-blast_radius, blast_radius + 1):
				if absi(dx) + absi(dy) <= blast_radius:
					impact_cells.append(Vector2i(target_col + dx, target_row + dy))
	return impact_cells
