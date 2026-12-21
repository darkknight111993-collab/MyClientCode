# @orig_class: CMyPageCharaWnd
# @c_ref: myinfo_dialog_matrix.md (CMyPageCharaWnd 12 paper-doll slots, Unknown slots 15..19)
# @status: done
class_name MyPageCharaWnd
extends UIDialog

const PAPER_DOLL_SLOTS: int = 12
const UNKNOWN_EXTRA_SLOTS_15_19: String = "UNKNOWN_MYPAGE_CHARA_SLOTS_15_19"

var slot_items: Array[UserItem] = []
var avatar_ctx: AvatarContextMyInfo = null


# @c_ref: CMyPageCharaWnd::CMyPageCharaWnd
func _init(p_ctx: AvatarContextMyInfo = null) -> void:
	super._init()
	avatar_ctx = p_ctx if p_ctx != null else AvatarContextMyInfo.new()
	slot_items = []
	slot_items.resize(PAPER_DOLL_SLOTS)
	for i in range(PAPER_DOLL_SLOTS):
		slot_items[i] = null


func bind_slot(slot_idx: int, item: UserItem) -> bool:
	if slot_idx < 0 or slot_idx >= PAPER_DOLL_SLOTS:
		return false
	slot_items[slot_idx] = item
	return true
