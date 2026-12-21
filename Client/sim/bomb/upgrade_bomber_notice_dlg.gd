# @orig_class: CUpgradeBomberNoticeDlg
# @c_ref: sub_63E895, sub_63E7F7 (character_account_shop_matrix.md: 5 cases / 7 real disk folders)
# @status: done
class_name UpgradeBomberNoticeDlg
extends UIDialog

const CHAR_ID_DAO: int = 0
const CHAR_ID_MARID: int = 4
const CHAR_ID_KEPHI: int = 7
const CHAR_ID_SUE: int = 8
const CHAR_ID_HOOU: int = 9

# Unknown condition flag a3 != 0 distinguishing Notice vs Notice02 for Sue & HooU
const UNKNOWN_VARIANT_FLAG_A3: String = "UNKNOWN_SUB_63E895_A3_FLAG"

var target_character_id: int = GameplayEnums.ECharacterId.CHAR_C00
var upgrade_tier: int = 0
var variant_flag_a3: int = 0
var notice_skin_key: String = ""
var confirmed: bool = false


# @orig_method: 0x0063E895 CUpgradeBomberNoticeDlg::CUpgradeBomberNoticeDlg
func _init(p_char_id: int = GameplayEnums.ECharacterId.CHAR_C00, p_upgrade_tier: int = 0, p_variant_flag_a3: int = 0) -> void:
	super._init()
	target_character_id = p_char_id
	upgrade_tier = p_upgrade_tier
	variant_flag_a3 = p_variant_flag_a3
	notice_skin_key = resolve_skin_key(p_char_id, p_variant_flag_a3)
	confirmed = false


# @orig_method: 0x0063E7F7 CUpgradeBomberNoticeDlg::~CUpgradeBomberNoticeDlg
func close() -> void:
	confirmed = false
	super.close()


func confirm_notice() -> void:
	confirmed = true
	close()


# @c_ref: sub_63E895 (exact 5 char cases -> 7 real disk folders; returns "" for unsupported chars)
static func resolve_skin_key(char_id: int, p_a3: int = 0) -> String:
	match char_id:
		CHAR_ID_DAO:
			return "fx/Shop/S_DlgDaoNotice"
		CHAR_ID_MARID:
			return "fx/Shop/S_DlgMaridNotice"
		CHAR_ID_KEPHI:
			return "fx/Shop/S_DlgKephiNotice"
		CHAR_ID_SUE:
			return "fx/Dialog/S_DlgSueNotice02" if p_a3 != 0 else "fx/Dialog/S_DlgSueNotice"
		CHAR_ID_HOOU:
			return "fx/Dialog/S_DlgHooUNotice02" if p_a3 != 0 else "fx/Dialog/S_DlgHooUNotice"
		_:
			return ""
