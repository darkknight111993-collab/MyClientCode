# @orig_class: CGONpcTurtleMon
# @c_ref: ca_part1.c:sub_768B1F (L713375 ctor -> CGONpcAttackMon::sub_75AD93, case 20 in sub_888B94), sub_768920 (L713285 dtor -> sub_75BB54)
# @status: partial
class_name GONpcTurtleMon
extends GONpcAttackMon

var shell_active: bool = false


# @orig_method: 0x00768B1F CGONpcTurtleMon::CGONpcTurtleMon
# @c_ref: ca_part1.c:sub_768B1F (case 20 in sub_888B94); dtor is sub_768920.
func _init(p_id: int = 0) -> void:
	super._init(p_id)
	npc_type_id = NpcObjectFactory.TYPE_NPC_TURTLE_MON
	monster_name = "TurtleMon"
	shell_active = false


# TODO_VERIFY: exact shell defense behavior in CGONpcTurtleMon C++ state methods
func toggle_shell(enable: bool) -> void:
	shell_active = enable
	if enable:
		move_speed = 0.0
	elif script_info != null and script_info.default_speed != -1:
		move_speed = float(script_info.default_speed)
