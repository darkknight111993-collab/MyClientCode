# @orig_class: CSimpleModifyRoomInfoDlg
# @status: done
class_name SimpleModifyRoomInfoDlg
extends ModifyRoomInfoDlg


# @orig_method: 0x00630769 CSimpleModifyRoomInfoDlg::CSimpleModifyRoomInfoDlg
func _init() -> void:
	super._init()


func rename_room(new_title: String) -> Dictionary:
	return apply_changes(new_title, room_password, allow_items)
