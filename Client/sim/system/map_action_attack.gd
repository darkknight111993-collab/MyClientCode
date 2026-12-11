# @orig_class: CMapActionAttack
# @status: done
class_name MapActionAttack
extends MapAction

var attacker_id: int = -1
var attack_type: int = 0
var target_tiles: Array[Vector2i] = []
var damage: int = 1
var cooldown_ms: int = -1


# @orig_method: 0x0076BD4C CMapActionAttack::CMapActionAttack
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	attacker_id = -1
	attack_type = 0
	target_tiles = []
	damage = 1
	cooldown_ms = -1


# @orig_method: 0x0076BCBB CMapActionAttack::~CMapActionAttack
func dispose() -> void:
	is_bound_state = 0


func execute(delta_ms: int) -> bool:
	if cooldown_ms > 0:
		cooldown_ms = maxi(cooldown_ms - maxi(delta_ms, 0), 0)
		return false
	is_bound_state = 2
	return true
