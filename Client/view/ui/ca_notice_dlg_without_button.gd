# @orig_class: CNoticeDlgWithoutButton
# @c_ref: sub_5FEA40, sub_5FEB1E
# @port_phase: P2_UI_CORE
class_name CANoticeDlgWithoutButton
extends CANoticeDlg

# Direct port of CNoticeDlgWithoutButton (ca_part1.c:421245-421358).
# Verified C constants:
#   - Background: Etc/Dlg_Notice_NoBt (verified in assets_compact.txt)
#   - Embeds CCtrlMsgView, 0 buttons
#   - Uses same < 7 lines vertical centering rule (sub_5FEB1E)

const ASSET_BG_NOTICE_NO_BT: String = "Etc/Dlg_Notice_NoBt"


# @c_ref: sub_5FEA40 (ca_part1.c:421245)
func _init(p_id: int = 0) -> void:
	super._init(p_id, ENoticeLayout.LAYOUT_NONE, ASSET_BG_NOTICE_NO_BT)
