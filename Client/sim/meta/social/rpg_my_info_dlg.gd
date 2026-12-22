# @orig_class: CRPGMyInfoDlg
# @c_ref: game_slot_matrix.md, myinfo_dialog_matrix.md (CRPGMyInfoDlg)
# @status: done
class_name RPGMyInfoDlg
extends UIDialog

const SPRITE_BT_BUY_BAG: String = "MyInfo/MP_BtBuyBag"
const SPRITE_SCR_NUM_BACK: String = "MyInfo/MP_ScrNumBack"
const SPRITE_SKILL_ICONS: Array[String] = [
	"Item/SkillDirBomb",
	"Item/SkillCrossBomb",
	"Item/SkillNuclear",
	"Item/SkillFallingNuclear",
	"Item/SkillChargeDash",
	"Item/SkillBombMissile",
	"Item/SkillDodge",
	"Item/SkillDefenseUp",
	"Item/SkillPowerUp",
	"Item/SkillConfuse",
]
const SPRITE_SKILL_PLUS_MAX: String = "Item/RPG_ItemSkill_PlusMax"
const SPRITE_SKILL_PLUS_MIN: String = "Item/RPG_ItemSkill_PlusMin"

var game_slot: GameSlot = null
var rpg_level: int = 1
var rpg_exp: int = 0
var equipped_rpg_items: Array[RPGItem] = []


# @c_ref: CRPGMyInfoDlg::CRPGMyInfoDlg
func _init() -> void:
	super._init()
	game_slot = GameSlot.new(0)
	rpg_level = 1
	rpg_exp = 0
	equipped_rpg_items = []


func set_rpg_stats(p_level: int, p_exp: int) -> void:
	rpg_level = maxi(1, p_level)
	rpg_exp = maxi(0, p_exp)
