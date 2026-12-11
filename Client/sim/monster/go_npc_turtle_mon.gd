# @orig_class: CGONpcTurtleMon
# @status: done
class_name GONpcTurtleMon
extends GONpcObject

var shell_active: bool = false


# @orig_method: 0x00768920 CGONpcTurtleMon::CGONpcTurtleMon
func _init(p_id: int = 14) -> void:
	super._init(p_id, "TurtleMon", 3, 1.4, false)
	shell_active = false
	collide_strategy = BasicMonCollider.new()
	bind_template("Monster/TurtleMon", -1, [])


# @orig_method: 0x00768B1F CGONpcTurtleMon::ToggleShell
func toggle_shell(enable: bool) -> void:
	shell_active = enable
	addon.shield_hits = 1 if enable else 0
	move_speed = 0.0 if enable else 1.4
