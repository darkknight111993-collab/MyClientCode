# @orig_class: CEmotionWnd
# @c_ref: shop_emote_matrix.md, shop_myinfo_character_emote_matrix.md (UNK_03: sub_40176C()==0 -> always 8 slots in VN)
# @status: done
class_name EmotionWnd
extends UIDialog

const VN_HOTKEY_SLOT_COUNT: int = 8 # Resolved UNK_03 (sub_40176C() == 0 in VN binary)
const UNKNOWN_VN_EMOTION_DESC_TEXT: String = "unknown_fxlang_mp_emotion_desc_00_07"
const DESC_KEYS: Array[String] = [
	"MP_EmotionDesc00", "MP_EmotionDesc01", "MP_EmotionDesc02", "MP_EmotionDesc03",
	"MP_EmotionDesc04", "MP_EmotionDesc05", "MP_EmotionDesc06", "MP_EmotionDesc07",
]
const SPRITE_BACK_EMOTION: String = "MyInfo/MP_Back_Emotion"
const SPRITE_ITEM_BAG: String = "MyInfo/MP_ItemBag"

var emotion_man: EmotionMan = null
var slot_viewer: SlotViewer = null
var hotkey_emotion_ids: Array[int] = [-1, -1, -1, -1, -1, -1, -1, -1]
var active_char_id: int = 0


# @c_ref: CEmotionWnd::CEmotionWnd
func _init(p_emotion_man: EmotionMan = null) -> void:
	super._init()
	emotion_man = p_emotion_man if p_emotion_man != null else EmotionMan.new()
	slot_viewer = SlotViewer.new(SlotViewerStrategyEmotion.new(), UserInventoryMan.TABLE_EMOTION, get_hotkey_slot_count())
	hotkey_emotion_ids = [-1, -1, -1, -1, -1, -1, -1, -1]


func get_hotkey_slot_count() -> int:
	return emotion_man.get_slot_count() if emotion_man != null else VN_HOTKEY_SLOT_COUNT


func bind_hotkey(slot_idx: int, emotion_id: int) -> bool:
	if slot_idx < 0 or slot_idx >= get_hotkey_slot_count():
		return false
	hotkey_emotion_ids[slot_idx] = emotion_id
	return true


func refresh_items(items: Array, char_id: int) -> Array[Dictionary]:
	active_char_id = char_id
	return slot_viewer.refresh(items, char_id)
