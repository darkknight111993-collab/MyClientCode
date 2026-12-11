# @orig_class: CGONpcGolemMon
# @status: done
class_name GONpcGolemMon
extends GONpcObject

var stones_thrown: int = 0


# @orig_method: 0x007632A9 CGONpcGolemMon::CGONpcGolemMon
func _init(p_id: int = 10) -> void:
	super._init(p_id, "GolemBoss", 12, 1.5, true)
	stones_thrown = 0
	collide_strategy = MiniGolemCollider.new()
	addon.shield_hits = 2
	bind_template("Monster/GolemBoss", -1, [])


# @orig_method: 0x00763323 CGONpcGolemMon::ThrowGolemStone
func throw_golem_stone(target_col: int, target_row: int) -> GOGolemStone:
	if skill_cooldown_ticks > 0:
		return null
	skill_cooldown_ticks = 60
	stones_thrown += 1
	var stone: GOGolemStone = GOGolemStone.new()
	stone.drop_at_cell(target_col, target_row, 25)
	return stone
