# @orig_class: CUser
# @c_ref: sub_6798C9
# @status: done
class_name User
extends RefCounted

var user_id: int = 0
var nickname: String = ""
var active_char_id: int = 0
var color_id: int = 0
var dynamic_info: UserDynamicInfo = null
var avatar_data: DataI16Avatar = null
var attribute_vectors: Dictionary = {}


# @c_ref: sub_6798C9
func _init(p_user_id: int = 0, p_nickname: String = "", p_char_id: int = 0) -> void:
	user_id = p_user_id
	nickname = p_nickname
	active_char_id = p_char_id
	color_id = 0
	dynamic_info = UserDynamicInfo.new()
	avatar_data = DataI16Avatar.new(p_char_id)
	attribute_vectors = {}
