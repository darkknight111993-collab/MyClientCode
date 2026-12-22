# @orig_class: CSquareUserList
# @c_ref: myinfo_dialog_matrix.md (CSquareUserList)
# @status: done
class_name SquareUserList
extends UIDialog

const BTN_ID_LEFT: int = 6007
const BTN_ID_RIGHT: int = 6008
const SPRITE_BT_EVENT_LEFT: String = "MyInfo/MP_BtEventLeft"
const SPRITE_BT_EVENT_RIGHT: String = "MyInfo/MP_BtEventRight"

var users: Array[User] = []


# @c_ref: CSquareUserList::CSquareUserList
func _init() -> void:
	super._init()
	users = []


func add_user(p_user: User) -> void:
	if p_user != null:
		users.append(p_user)


func remove_user_by_id(p_user_id: int) -> bool:
	for i in range(users.size()):
		if users[i] != null and users[i].user_id == p_user_id:
			users.remove_at(i)
			return true
	return false
