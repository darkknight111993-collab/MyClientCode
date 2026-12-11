# @orig_class: CGOMonSeason2PlayerMissile
# @status: done
class_name GOMonSeason2PlayerMissile
extends MonSeason2PlayerMissile

var trail_ticks: int = 0


# @orig_method: 0x0057B3D9 CGOMonSeason2PlayerMissile::CGOMonSeason2PlayerMissile
func _init() -> void:
	super._init()
	trail_ticks = 0
	bind_template("MonsterSeason2/PlayerMissileGO", -1, [])


func step_with_trail(grid: TileGrid) -> bool:
	trail_ticks += 1
	return step_missile(grid)
