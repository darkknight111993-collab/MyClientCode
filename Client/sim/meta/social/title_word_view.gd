# @orig_class: CTitleWordView
# @c_ref: myinfo_dialog_matrix.md (CTitleWordView)
# @status: done
class_name TitleWordView
extends UIDialog

const BTN_ID_VIEW_MISSION: int = 2000
const BTN_ID_UNDO: int = 2011
const BTN_ID_SAVE: int = 2012
const BTN_ID_CLEAR: int = 2013
const SPRITE_BACK: String = "MyInfo/MP_Back_MyTitleSee"
const SPRITE_STAMP: String = "MyInfo/MP_MyTitle_Stamp"
const SPRITE_BAR_SEE: String = "MyInfo/MP_BarMyTitleSee"
const SPRITE_SEE_STAR: String = "MyInfo/MP_Back_MyTitleSee_Star"
const SPRITE_LIST_BACK_LIST: Array[String] = [
	"MyInfo/MP_MyTitle_List_Back00",
	"MyInfo/MP_MyTitle_List_Back01",
	"MyInfo/MP_MyTitle_List_Back02",
]
const SPRITE_BT_SEE: String = "MyInfo/MP_MyTitle_See"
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
const SPRITE_BT_UNDO: String = "MyInfo/MP_MyTitle_BtUndo"
const SPRITE_BT_SAVE: String = "MyInfo/MP_MyTitle_BtSave"
const SPRITE_BT_CLEAR: String = "MyInfo/MP_MyTitle_BtClear"

var title_id: int = -1
var title_word: String = ""
var unlocked: bool = false


# @c_ref: CTitleWordView::CTitleWordView
func _init(p_title_id: int = -1, p_word: String = "", p_unlocked: bool = false) -> void:
	super._init()
	title_id = p_title_id
	title_word = p_word
	unlocked = p_unlocked
