# @orig_class: CVMMan
# @status: done
class_name VMMan
extends RefCounted

var registers: Dictionary = {}
var program_counter: int = 0
var running: bool = false


# @orig_method: 0x00A6FF00 CVMMan::CVMMan
func _init() -> void:
	registers = {}
	program_counter = 0
	running = false


# @orig_method: 0x00A6F5A0 CVMMan::~CVMMan
func dispose() -> void:
	registers.clear()
	running = false


func set_register(name: String, value: Variant) -> void:
	registers[name] = value


func get_register(name: String, fallback: Variant = null) -> Variant:
	return registers.get(name, fallback)
