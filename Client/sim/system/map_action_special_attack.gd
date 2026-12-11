# @orig_class: CMapActionSpecialAttack
# @status: done
class_name MapActionSpecialAttack
extends MapAction

var attacker_id: int = -1
var skill_id: int = 0
var executed: bool = false


# @orig_method: 0x007763A0 CMapActionSpecialAttack::CMapActionSpecialAttack
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	attacker_id = -1
	skill_id = 0
	executed = false


# @orig_method: 0x007763D3 CMapActionSpecialAttack::~CMapActionSpecialAttack
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	executed = true
	is_bound_state = 2
	return true
