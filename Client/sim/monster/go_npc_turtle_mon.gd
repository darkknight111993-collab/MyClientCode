# @orig_class: CGONpcTurtleMon
# @c_ref: ca_part1.c:sub_768B1F (ctor, case 20 in sub_888B94), sub_768920 (dtor)
# @status: done
class_name GONpcTurtleMon
extends GONpcBasicMon

var shell_active: bool = false


# @orig_method: 0x00768B1F CGONpcTurtleMon::CGONpcTurtleMon
# @c_ref: ca_part1.c:sub_768B1F (case 20 in sub_888B94); dtor is sub_768920.
func _init(p_id: int = 0) -> void:
	super._init(p_id)
	npc_type_id = NpcObjectFactory.TYPE_NPC_TURTLE_MON
	monster_name = "TurtleMon"
	shell_active = false
	collide_strategy = BasicMonCollider.new()


# TODO_VERIFY: exact shell defense behavior in CGONpcTurtleMon C++ state methods
func toggle_shell(enable: bool) -> void:
	shell_active = enable
	if enable:
		move_speed = 0.0
	elif script_info != null and script_info.default_speed != -1:
		move_speed = float(script_info.default_speed)
