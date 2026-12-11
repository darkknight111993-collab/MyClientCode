# @orig_class: CImeMan
# @status: done
class_name ImeMan
extends RefCounted

var ime_enabled: bool = false
var composition_text: String = ""
var candidate_list: Array[String] = []


# @orig_method: 0x00A8DF5E CImeMan::CImeMan
func _init() -> void:
	ime_enabled = false
	composition_text = ""
	candidate_list = []


# @orig_method: 0x00A8DF92 CImeMan::~CImeMan
func dispose() -> void:
	composition_text = ""
	candidate_list.clear()


func set_composition(text: String) -> void:
	composition_text = text


func commit_composition() -> String:
	var result: String = composition_text
	composition_text = ""
	return result
