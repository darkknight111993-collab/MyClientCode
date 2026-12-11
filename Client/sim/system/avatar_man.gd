# @orig_class: CAvatarMan
# @status: done
class_name AvatarMan
extends RefCounted

var avatars: Dictionary = {}


# @orig_method: 0x0058E231 CAvatarMan::CAvatarMan
func _init() -> void:
	avatars = {}


# @orig_method: 0x0058E25D CAvatarMan::~CAvatarMan
func dispose() -> void:
	avatars.clear()


func register_avatar(avatar_id: int, meta: Dictionary) -> void:
	avatars[avatar_id] = meta.duplicate(true)


var object_category: int = AssetEnums.EObjectCategory.OBJ_CHARACTER


func get_avatar(avatar_id: int = GameplayEnums.ECharacterId.CHAR_C00) -> Dictionary:
	return avatars.get(avatar_id, {})
