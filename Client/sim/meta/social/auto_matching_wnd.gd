# @orig_class: CAutoMatchingWnd
# @c_ref: myinfo_dialog_matrix.md, game_slot_matrix.md (CAutoMatchingWnd)
# @status: done
class_name AutoMatchingWnd
extends UIDialog

const SPRITE_TAB_MYINFO_00: String = "MyInfo/MP_Tab_MyInfo" # IDA 0x4b8192 / 0xc20878

var matching_active: bool = false
var elapsed_ms: int = 0
var selected_mode: int = 0


# @c_ref: CAutoMatchingWnd::CAutoMatchingWnd
func _init() -> void:
	super._init()
	matching_active = false
	elapsed_ms = 0
	selected_mode = 0


func start_matching(p_mode: int) -> void:
	selected_mode = p_mode
	matching_active = true
	elapsed_ms = 0
	open()


func cancel_matching() -> void:
	matching_active = false
	close()
