# @orig_class: CSearchByItemSN
# @status: done
class_name SearchByItemSN
extends RefCounted

var target_sn: int = 0


# @orig_method: 0x008FA3A7 CSearchByItemSN::CSearchByItemSN
func _init(p_sn: int = 0) -> void:
	target_sn = p_sn


# @orig_method: 0x008F9F76 CSearchByItemSN::Matches
# @c_ref: vftable 0x00C7BF7C: [1]=0x008F9F76 Matches, [2]=0x008FA979 ToStrings("SN%d"), [3]=0x008F9A68 GetPriority
func matches(item: UserItem) -> bool:
	return item != null and item.item_sn == target_sn


static func find_in_list(items: Array[UserItem], sn: int) -> UserItem:
	var pred: SearchByItemSN = SearchByItemSN.new(sn)
	for it: UserItem in items:
		if pred.matches(it):
			return it
	return null
