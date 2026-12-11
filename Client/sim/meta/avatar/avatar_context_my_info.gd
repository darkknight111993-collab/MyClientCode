# @orig_class: CAvatarContextMyInfo
# @status: done
class_name AvatarContextMyInfo
extends RefCounted

var preview_data: DataI16Avatar = null
var preview_facing: int = GOBomberBase.DIR_DOWN
var dirty: bool = false


# @orig_method: 0x008D4CB4 CAvatarContextMyInfo::CAvatarContextMyInfo
func _init(p_char_id: int = 0) -> void:
	preview_data = DataI16Avatar.new(p_char_id)
	preview_facing = GOBomberBase.DIR_DOWN
	dirty = false


# @orig_method: 0x014CF0B4 CAvatarContextMyInfo::EquipPreview
func equip_preview(slot: int, item_id: int) -> void:
	preview_data.set_part(slot, item_id)
	dirty = true


func rotate_preview(step: int = 1) -> int:
	preview_facing = posmod(preview_facing + step, 4)
	return preview_facing
