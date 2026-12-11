# @orig_class: CPermissionMan
# @status: done
class_name PermissionMan
extends RefCounted

var permission_mask: int = 0
var role_level: int = 0


# @orig_method: 0x0065761C CPermissionMan::CPermissionMan
func _init() -> void:
	permission_mask = 0
	role_level = 0


# @orig_method: 0x006577C7 CPermissionMan::~CPermissionMan
func dispose() -> void:
	permission_mask = 0
	role_level = 0


func grant_flag(flag_bit: int) -> void:
	permission_mask |= flag_bit


func revoke_flag(flag_bit: int) -> void:
	permission_mask &= ~flag_bit


func has_flag(flag_bit: int) -> bool:
	return (permission_mask & flag_bit) == flag_bit
