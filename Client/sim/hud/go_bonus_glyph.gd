# @orig_class: CGOBonusGlyph
# @c_ref: game_screen_matrix.md (CGOBonusGlyph -> fx/Bonus/BONUSSTAGE!!)
# @status: done
class_name GOBonusGlyph
extends GameObject

const TEMPLATE_BONUS_STAGE: String = "Bonus/BONUSSTAGE!!"

var remaining_ticks: int = 0


func _init() -> void:
	super._init()
	remaining_ticks = 0
	set_draw_z_bias(1220)
	bind_template(TEMPLATE_BONUS_STAGE, -1, [])


func play_bonus(duration_ticks: int = 60) -> void:
	remaining_ticks = maxi(1, duration_ticks)
	set_valid(true)
