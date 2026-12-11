# @orig_class: CDenyWhisperListDlg
# @status: done
class_name DenyWhisperListDlg
extends UIDialog

var deny_all_whispers: bool = false
var denied_senders: Array[String] = []


# @orig_method: 0x005CCDFD CDenyWhisperListDlg::CDenyWhisperListDlg
func _init() -> void:
	super._init()
	deny_all_whispers = false
	denied_senders = []


func block_sender(sender: String) -> void:
	if not sender.is_empty() and not denied_senders.has(sender):
		denied_senders.append(sender)


func can_receive_whisper(sender: String) -> bool:
	return not deny_all_whispers and not denied_senders.has(sender)
