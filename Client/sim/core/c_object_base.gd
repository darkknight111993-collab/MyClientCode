# @orig_class: CObject
# @c_ref: game_slot_matrix.md (CObject base class; named CObjectBase to avoid Godot Object collision)
# @status: done
class_name CObjectBase
extends RefCounted

# Root MFC/engine base object representation in C++ inheritance diagrams.
var runtime_class_name: String = "CObject"


# @c_ref: CObject::CObject
func _init(p_class_name: String = "CObject") -> void:
	runtime_class_name = p_class_name


# @c_ref: CObject::IsKindOf
func is_kind_of(target_name: String) -> bool:
	return runtime_class_name == target_name or target_name == "CObject"
