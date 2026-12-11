# @orig_class: CAskBanPlayerDialog
# @status: done
class_name AskBanPlayerDialog
extends UIDialog

var target_slot: int = -1
var target_name: String = ""
var confirmed_kick: bool = false


# @orig_method: 0x004655F0 CAskBanPlayerDialog::CAskBanPlayerDialog
func _init() -> void:
	super._init()
	target_slot = -1
	target_name = ""
	confirmed_kick = false


func prompt_kick(slot: int, p_name: String) -> void:
	target_slot = slot
	target_name = p_name
	confirmed_kick = false
	create({"modal": true}, true)


func confirm() -> int:
	confirmed_kick = true
	close()
	return target_slot
