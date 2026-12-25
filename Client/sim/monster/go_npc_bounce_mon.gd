# @orig_class: CGONpcBounceMon
# @c_ref: ca_part1.c:sub_7620F2 (L707393 ctor -> CGONpcBasicMon::sub_75F186), sub_762328 (L707490 dtor), sub_73F484 (CBounceMonCollider)
# @status: partial
class_name GONpcBounceMon
extends GONpcBasicMon

const BOUNCE_MON_SPRITE: String = "Game/BounceMon" # Drive fx/ObjectTable

var bounce_count: int = 0


# @orig_method: 0x007620F2 CGONpcBounceMon::CGONpcBounceMon
func _init(p_id: int = 4) -> void:
	super._init(p_id)
	npc_type_id = NpcObjectFactory.TYPE_BOUNCE_MON
	monster_name = "BounceMon"
	max_hp = 2
	hp = 2
	move_speed = 3.0
	pass_bomb = 0
	bounce_count = 0
	register_collide_strategy(NpcCollideStrategyFactory.create_for_bounce_mon(self))
	bind_template(BOUNCE_MON_SPRITE, -1, [])


# TODO_VERIFY: exact bounce reverse helper (previously mis-anchored to dtor 0x00762328).
func bounce_reverse() -> int:
	bounce_count += 1
	match move_dir:
		GOBomberBase.DIR_LEFT:
			move_dir = GOBomberBase.DIR_RIGHT
		GOBomberBase.DIR_RIGHT:
			move_dir = GOBomberBase.DIR_LEFT
		GOBomberBase.DIR_UP:
			move_dir = GOBomberBase.DIR_DOWN
		_:
			move_dir = GOBomberBase.DIR_UP
	return move_dir
