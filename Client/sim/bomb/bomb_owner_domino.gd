# @orig_class: CBombOwnerDomino
# @status: done
class_name BombOwnerDomino
extends BombOwner

const DOMINO_POOL_DEFAULT_SIZE: int = 200

var domino_extra_flag: int = 0
var domino_texts: Array[String] = []


# @orig_method: 0x008742DF CBombOwnerDomino::CBombOwnerDomino
func _init(p_stage: RefCounted = null) -> void:
	super._init(p_stage)
	domino_extra_flag = 0
	domino_texts.clear()


func _create_pool_bomb() -> GOBomb:
	return GOBombDomino.new()


# @orig_method: 0x00874342 CBombOwnerDomino::AllocateBombPool
func allocate_bomb_pool(pool_size: int) -> void:
	super.allocate_bomb_pool(pool_size)
	domino_texts.resize(bomb_pool.size())
	domino_texts.fill("")
