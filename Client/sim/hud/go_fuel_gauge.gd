# @orig_class: CGOFuelGauge
# @c_ref: game_screen_matrix.md (CGOFuelGauge — Kart fuel gauge 168 ticks)
# @status: done
class_name GOFuelGauge
extends GameObject

const MAX_FUEL_TICKS: int = 168

var current_fuel: int = MAX_FUEL_TICKS
var max_fuel: int = MAX_FUEL_TICKS


func set_fuel(p_fuel: int, p_max: int = MAX_FUEL_TICKS) -> void:
	max_fuel = maxi(1, p_max)
	current_fuel = clampi(p_fuel, 0, max_fuel)


func get_fill_ratio() -> float:
	return float(current_fuel) / float(maxi(1, max_fuel))
