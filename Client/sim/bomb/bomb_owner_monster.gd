# @orig_class: CBombOwnerMonster
# @status: done
class_name BombOwnerMonster
extends BombOwner

var monster_unk0: int = 0
var monster_slot: int = -1
var monster_flags_a: int = 0
var monster_flags_b: int = 0
var monster_target_row: int = -1
var monster_target_col: int = -1
var monster_flags_c: int = 0
var monster_flags_d: int = 0


# @orig_method: 0x006E390C CBombOwnerMonster::CBombOwnerMonster
func _init(p_stage: RefCounted = null) -> void:
	super._init(p_stage)
	monster_unk0 = 0
	monster_slot = -1
	monster_flags_a = 0
	monster_flags_b = 0
	monster_target_row = -1
	monster_target_col = -1
	monster_flags_c = 0
	monster_flags_d = 0


# @orig_method: 0x006ED5A1 GetOrCreateMonsterBombOwner
static func get_or_create(registry: Dictionary, monster_idx: int, p_stage: RefCounted = null) -> BombOwnerMonster:
	if monster_idx < 0:
		return null
	if registry.has(monster_idx):
		return registry[monster_idx] as BombOwnerMonster
	var owner := BombOwnerMonster.new(p_stage)
	owner.monster_slot = monster_idx
	registry[monster_idx] = owner
	return owner
