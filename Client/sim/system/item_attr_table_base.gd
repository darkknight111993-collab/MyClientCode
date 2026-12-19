# @orig_class: CItemAttrTableBase
# @status: done
class_name ItemAttrTableBase
extends RefCounted

var rows_by_id: Dictionary = {}


# @orig_method: 0x0089EB8E CItemAttrTableBase::CItemAttrTableBase
func _init() -> void:
	rows_by_id = {}


func put_row(attr_id: int, row: Dictionary) -> void:
	rows_by_id[attr_id] = row.duplicate(true)


func get_row(attr_id: int) -> Dictionary:
	return rows_by_id.get(attr_id, {})


func clear_rows() -> void:
	rows_by_id.clear()


# @orig_method: 0x0089EFF8 CItemAttrTableBase::GetItemCount
func get_item_count() -> int:
	return rows_by_id.size()


# @orig_method: 0x0089F000 CItemAttrTableBase::GetDropWeight
func get_drop_weight(item_id: int) -> int:
	var row: Dictionary = get_row(item_id)
	return int(row.get("drop_rate", 0))


# @orig_method: 0x0089F057 CItemAttrTableBase::GetItemParams
func get_item_params(item_id: int) -> Dictionary:
	var row: Dictionary = get_row(item_id)
	if row.is_empty():
		return {}
	return {
		"charges": int(row.get("charges", 0)),
		"group": int(row.get("group", 0)),
		"params": [
			int(row.get("p3", 0)),
			int(row.get("p4", 0)),
			int(row.get("p5", 0)),
			int(row.get("p6", 0)),
		],
		"p7": int(row.get("p7", 0)),
	}
