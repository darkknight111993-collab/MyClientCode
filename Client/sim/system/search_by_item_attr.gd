# @orig_class: CSearchByItemAttr
# @status: done
class_name SearchByItemAttr
extends ShopSearchInfo

var required_attr_key: String = ""
var required_attr_value: Variant = null


# @orig_method: 0x008FA6E0 CSearchByItemAttr::CSearchByItemAttr
func _init(p_attr_key: String = "", p_attr_value: Variant = null) -> void:
	super._init()
	required_attr_key = p_attr_key
	required_attr_value = p_attr_value


func matches(entry: Dictionary) -> bool:
	if not super.matches(entry):
		return false
	if not required_attr_key.is_empty():
		return entry.get(required_attr_key) == required_attr_value
	return true
