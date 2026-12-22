# @orig_class: CMakeGuildDlg
# @status: done
class_name MakeGuildDlg
extends UIDialog

const CREATION_FEE_LUCCI: int = 2000
const BTN_ID_CHECK_DUP: int = 8500
const BTN_ID_EXIT: int = 8501
const BTN_ID_MAKE: int = 8502
const SPRITE_DLG: String = "MyInfo/MP_DlgGuildMake"
const SPRITE_BT_DOUBLE_CONFIRM: String = "MyInfo/MP_Btdoubleconfirm"
const SPRITE_BT_MAKE: String = "MyInfo/MP_BtGuildMake"
const SPRITE_BT_EXIT: String = "MyInfo/MP_BtGuildEXIT"
const SPRITE_MP_IMG: String = "MyInfo/MP_Img"

var proposed_name: String = ""
var created_guild_id: int = 0


# @orig_method: 0x0082DDA4 CMakeGuildDlg::CMakeGuildDlg
func _init() -> void:
	super._init()
	proposed_name = ""
	created_guild_id = 0


func confirm_create(guild_name: String, inventory: ItemInventoryNew) -> bool:
	var clean: String = guild_name.strip_edges()
	if clean.length() < 2 or inventory == null or inventory.lucci_balance < CREATION_FEE_LUCCI:
		return false
	inventory.lucci_balance -= CREATION_FEE_LUCCI
	proposed_name = clean
	created_guild_id = 1001
	close()
	return true
