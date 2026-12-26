# @orig_class: CRPGFieldItem
# @c_ref: sub_8C8C55 (ctor, vftable 0x00C78EAC), inherits CRPGPlayItem (sub_8C8091) -> CRPGItem (sub_8C7C98)
# @status: done
class_name RPGFieldItem
extends RPGItem

const ORIG_VTABLE_ADDR: int = 0x00C78EAC
const ORIG_RTTI_TD_ADDR: int = 0x00E488DC

var field_name: String = ""      # std::string at this+2 (returned by sub_8C8F2B)
var icon_name: String = ""       # std::string at this+9 (returned by sub_8C8F5D)
var field_param: int = 0         # this[45] (a3 in sub_8C8C55)
var item_attr: ItemAttr = null   # embedded CItemAttr at this+46 (copied by sub_8C80E0)
var state_value: int = 0         # this[107] (written by sub_8C7708)


# @orig_method: 0x008C8C55 CRPGFieldItem::CRPGFieldItem
func _init(
	p_item_id: int = 0,
	p_field_param: int = 0,
	p_attr: ItemAttr = null,
	p_char_id: int = 0,
	p_slot: int = -1,
	p_count: int = 1
) -> void:
	super._init(p_item_id, p_char_id, p_slot, p_count)
	field_param = p_field_param
	item_attr = p_attr


# @orig_method: 0x008C8C9D CRPGFieldItem::~CRPGFieldItem
func dispose() -> void:
	item_attr = null
	field_name = ""
	icon_name = ""


# @orig_method: 0x008C8F2B CRPGFieldItem::GetName
func get_field_name() -> String:
	return field_name


# @orig_method: 0x008C8F5D CRPGFieldItem::GetIconName
func get_icon_name() -> String:
	return icon_name


# @orig_method: 0x008C76C6 CRPGFieldItem::GetRPGItemType
func get_rpg_item_type() -> int:
	return 4


# @orig_method: 0x008C7708 CRPGFieldItem::SetStateValue
func set_state_value(p_value: int) -> int:
	state_value = p_value
	return state_value
