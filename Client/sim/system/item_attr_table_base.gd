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
