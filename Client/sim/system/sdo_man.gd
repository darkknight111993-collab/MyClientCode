# @orig_class: CSDOMan
# @status: done
class_name SDOMan
extends RefCounted

var initialized: bool = false
var region_id: int = 0
var active_ticket: String = ""


# @orig_method: 0x004F37B2 CSDOMan::CSDOMan
func _init() -> void:
	initialized = false
	region_id = 0
	active_ticket = ""


# @orig_method: 0x004F376E CSDOMan::~CSDOMan
func dispose() -> void:
	initialized = false
	active_ticket = ""


func initialize(p_region_id: int) -> bool:
	region_id = p_region_id
	initialized = true
	return true
