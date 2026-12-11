# @orig_class: CCoupleProposeDlg
# @status: done
class_name CoupleProposeDlg
extends UIDialog

var target_player: String = ""
var proposal_message: String = ""
var sent: bool = false


# @orig_method: 0x0090FE87 CCoupleProposeDlg::CCoupleProposeDlg
func _init() -> void:
	super._init()
	target_player = ""
	proposal_message = ""
	sent = false


# @orig_method: 0x0150A287 CCoupleProposeDlg::SendProposal
func send_proposal(p_target: String, p_msg: String, mgr: CoupleManager = null) -> bool:
	if p_target.strip_edges().is_empty():
		return false
	target_player = p_target.strip_edges()
	proposal_message = p_msg
	sent = true
	if mgr != null:
		mgr.form_couple(target_player)
	close()
	return true
