# @orig_class: CUpgradeBomberNoticeDlg
# @c_ref: sub_63E895, sub_63E7F7 (character_account_shop_matrix.md §5, UNK_07: exact 5 cases / 7 real disk folders)
# @status: done
class_name UpgradeBomberNoticeDlg
extends UIDialog

const CHAR_ID_DAO: int = 0
const CHAR_ID_MARID: int = 4
const CHAR_ID_KEPHI: int = 7
const CHAR_ID_SUE: int = 8
const CHAR_ID_HOOU: int = 9

# Resolved UNK_07 (sub_63E895): ONLY Sue (8) and HooU (9) branch on a3 != 0 vs a3 == 0;
# Dao (0), Marid (4), Kephi (7) always use their single Shop/ notice sprite regardless of a3.
const VARIANT_NOTICE_DEFAULT: int = 0
const VARIANT_NOTICE_02: int = 1

const SKIN_DAO: String = "Shop/S_DlgDaoNotice"
const SKIN_MARID: String = "Shop/S_DlgMaridNotice"
const SKIN_KEPHI: String = "Shop/S_DlgKephiNotice"
const SKIN_SUE_DEFAULT: String = "Dialog/S_DlgSueNotice"
const SKIN_SUE_02: String = "Dialog/S_DlgSueNotice02"
const SKIN_HOOU_DEFAULT: String = "Dialog/S_DlgHooUNotice"
const SKIN_HOOU_02: String = "Dialog/S_DlgHooUNotice02"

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
			return "fx/%s" % SKIN_DAO
		CHAR_ID_MARID:
			return "fx/%s" % SKIN_MARID
		CHAR_ID_KEPHI:
			return "fx/%s" % SKIN_KEPHI
		CHAR_ID_SUE:
			return "fx/%s" % (SKIN_SUE_02 if p_a3 != 0 else SKIN_SUE_DEFAULT)
		CHAR_ID_HOOU:
			return "fx/%s" % (SKIN_HOOU_02 if p_a3 != 0 else SKIN_HOOU_DEFAULT)
		_:
			return ""
