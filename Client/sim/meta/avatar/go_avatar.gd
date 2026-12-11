# @orig_class: CGOAvatar
# @status: done
class_name GOAvatar
extends GameObject

var avatar_data: DataI16Avatar = null
var facing_dir: int = GOBomberBase.DIR_DOWN
var layer_templates: Array[String] = []


# @orig_method: 0x0058E548 CGOAvatar::CGOAvatar
func _init() -> void:
	avatar_data = DataI16Avatar.new(0)
	facing_dir = GOBomberBase.DIR_DOWN
	layer_templates = []
	set_valid(true)


func bind_avatar(data: DataI16Avatar) -> void:
	avatar_data = data if data != null else DataI16Avatar.new(0)
	layer_templates.clear()
	for s in range(DataI16Avatar.SLOT_COUNT):
		var pid: int = avatar_data.get_part(s)
		if pid >= 0:
			layer_templates.append("Avatar/Slot%d_%d" % [s, pid])
