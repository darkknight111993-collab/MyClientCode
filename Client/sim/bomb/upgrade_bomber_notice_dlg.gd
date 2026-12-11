# @orig_class: CUpgradeBomberNoticeDlg
# @status: done
class_name UpgradeBomberNoticeDlg
extends UIDialog

const CHAR_ID_MARID: int = 4

var target_character_id: int = GameplayEnums.ECharacterId.CHAR_C00
var upgrade_tier: int = 0
var notice_skin_key: String = ""
var confirmed: bool = false


# @orig_method: 0x0063E895 CUpgradeBomberNoticeDlg::CUpgradeBomberNoticeDlg
func _init(p_char_id: int = GameplayEnums.ECharacterId.CHAR_C00, p_upgrade_tier: int = 0) -> void:
	super._init()
	target_character_id = p_char_id
	upgrade_tier = p_upgrade_tier
	notice_skin_key = _resolve_skin_key(p_char_id)
	confirmed = false


# @orig_method: 0x0063E7F7 CUpgradeBomberNoticeDlg::~CUpgradeBomberNoticeDlg
func close() -> void:
	confirmed = false
	super.close()


func confirm_notice() -> void:
	confirmed = true
	close()


func _resolve_skin_key(char_id: int) -> String:
	match char_id:
		CHAR_ID_MARID:
			return "Shop/s_DlgMaridNotice"
		_:
			return "Shop/s_DlgUpgradeNotice_%d" % char_id
