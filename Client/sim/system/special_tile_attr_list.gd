# @orig_class: CSpecialTileAttrList
# @status: done
class_name SpecialTileAttrList
extends RefCounted

var attrs_by_id: Dictionary = {}


# @orig_method: 0x004020A4 CSpecialTileAttrList::CSpecialTileAttrList (inherits IEventArgs)
func _init() -> void:
	attrs_by_id = {}


# @c_ref: 0x004022BC is copy constructor CSpecialTileAttrList(const CSpecialTileAttrList&), not destructor
func dispose() -> void:
	attrs_by_id.clear()


func set_tile_attr(tile_id: int, attr: Dictionary) -> void:
	attrs_by_id[tile_id] = attr.duplicate(true)


func get_tile_attr(tile_id: int) -> Dictionary:
	return attrs_by_id.get(tile_id, {})
