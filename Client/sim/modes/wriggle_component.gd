# @orig_class: CWriggleComponent
# @status: done
class_name WriggleComponent
extends GameComponent

var enabled: bool = false
var target_kills: int = 6
var wriggles: Array[GOWriggleMon] = []
var defeated_count: int = 0
var display: GOWriggleDisplay = null


# @orig_method: 0x007A2B66 CWriggleComponent::CWriggleComponent
func _init(p_target: int = 6) -> void:
	enabled = false
	target_kills = maxi(p_target, 1)
	wriggles = []
	defeated_count = 0
	display = GOWriggleDisplay.new()


# @orig_method: 0x007A2C27 CWriggleComponent::SpawnWriggle
func spawn_wriggle(col: int, row: int, is_golden: bool = false) -> GOWriggleMon:
	enabled = true
	var w: GOWriggleMon = GOWriggleMon.new(90 + wriggles.size(), is_golden)
	w.spawn_at_cell(col, row)
	wriggles.append(w)
	display.update_count(defeated_count, target_kills)
	return w


func hit_at_cell(col: int, row: int, dmg: int = 1) -> int:
	for w: GOWriggleMon in wriggles:
		if w.is_valid and w.get_grid_cell() == Vector2i(col, row):
			if w.take_damage(dmg):
				defeated_count += 1
	display.update_count(defeated_count, target_kills)
	if defeated_count >= target_kills:
		return GameplayEnums.EGameResult.RESULT_WIN
	return -1
