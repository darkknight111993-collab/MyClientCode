# @orig_class: CGOSuperFighterBomber
# @status: done
class_name GOSuperFighterBomber
extends GOGameBomber

var fighter_power_level: int = 0
var super_gauge: int = 0
var is_super_mode: bool = false


# @orig_method: 0x007B6F1D CGOSuperFighterBomber::CGOSuperFighterBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	fighter_power_level = 0
	super_gauge = 0
	is_super_mode = false


# @orig_method: 0x007B6F9B CGOSuperFighterBomber::~CGOSuperFighterBomber
func dispose() -> void:
	is_super_mode = false
	super_gauge = 0


func charge_super_gauge(amount: int) -> bool:
	super_gauge = clampi(super_gauge + maxi(amount, 0), 0, 100)
	if super_gauge >= 100:
		is_super_mode = true
		return true
	return false
