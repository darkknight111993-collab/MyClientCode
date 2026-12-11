# @orig_class: CSlotViewerStrategyAvatar
# @status: done
class_name SlotViewerStrategyAvatar
extends RefCounted

var show_pet: bool = true
var show_set_aura: bool = true


# @orig_method: 0x00827F2E CSlotViewerStrategyAvatar::CSlotViewerStrategyAvatar
func _init() -> void:
	show_pet = true
	show_set_aura = true


func build_slot_preview(ctx: AvatarContextGame) -> Dictionary:
	if ctx == null or ctx.avatar_data == null:
		return {"char_id": 0, "parts": 0, "set_aura": false}
	return {
		"char_id": ctx.avatar_data.char_id,
		"parts": ctx.avatar_data.count_equipped_parts(),
		"set_aura": show_set_aura and ctx.active_set_id >= 0,
		"show_pet": show_pet,
	}
