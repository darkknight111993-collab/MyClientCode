# @orig_class: CForbiddanceReasonTable
# @status: done
class_name ForbiddanceReasonTable
extends RefCounted

var reasons: Dictionary = {}


# @orig_method: 0x00986959 CForbiddanceReasonTable::~CForbiddanceReasonTable
func dispose() -> void:
	reasons.clear()


func set_reason(code: int, message: String) -> void:
	reasons[code] = message


func get_reason(code: int) -> String:
	return String(reasons.get(code, ""))
