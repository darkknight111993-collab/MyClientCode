# @orig_class: CTitleMissionView
# @status: done
class_name TitleMissionView
extends UIDialog

const SPRITE_BACK: String = "MyInfo/MP_Back_MyTitleMission"
const SPRITE_GAUGE: String = "MyInfo/MP_MyTitle_gauge"
const SPRITE_STAR: String = "MyInfo/MP_MyTitle_Star"
const SPRITE_STAMP: String = "MyInfo/MP_MyTitle_Stamp"
const SPRITE_LIST_BACK_LIST: Array[String] = [
	"MyInfo/MP_MyTitle_List_Back00",
	"MyInfo/MP_MyTitle_List_Back01",
	"MyInfo/MP_MyTitle_List_Back02",
]
const SPRITE_BT_ADMIN: String = "MyInfo/MP_MyTitle_Admin"
const SPRITE_BAR_BT_LIST: Array[String] = [
	"MyInfo/MP_BarMyTitle_Bt01",
	"MyInfo/MP_BarMyTitle_Bt02",
	"MyInfo/MP_BarMyTitle_Bt03",
	"MyInfo/MP_BarMyTitle_Bt04",
	"MyInfo/MP_BarMyTitle_Bt05",
]
const SPRITE_LISTBOX_BT_LIST: Array[String] = [
	"MyInfo/MP_MyTitle_ListBoxBt01",
	"MyInfo/MP_MyTitle_ListBoxBt02",
	"MyInfo/MP_MyTitle_ListBoxBt03",
	"MyInfo/MP_MyTitle_ListBoxBt04",
]
const SPRITE_BT_SCR_LEFT: String = "MyInfo/MP_BtScrLeft"
const SPRITE_BT_SCR_RIGHT: String = "MyInfo/MP_BtScrRight"
const SPRITE_BT_SCR_NUM_BACK: String = "MyInfo/MP_BtTitleScrNumBack"

var title_id: int = 0
var title_name: String = ""
var progress: int = 0
var goal: int = 1
var unlocked: bool = false


# @orig_method: 0x0050C5A6 CTitleMissionView::CTitleMissionView
func _init(p_id: int = 0, p_name: String = "", p_goal: int = 1) -> void:
	super._init()
	title_id = p_id
	title_name = p_name
	progress = 0
	goal = maxi(p_goal, 1)
	unlocked = false


func advance(delta: int = 1) -> bool:
	if unlocked:
		return false
	progress = mini(progress + maxi(delta, 1), goal)
	if progress >= goal:
		unlocked = true
		return true
	return false
