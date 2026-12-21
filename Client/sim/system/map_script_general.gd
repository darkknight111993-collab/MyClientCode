# @orig_class: CMapScriptGeneral
# @c_ref: sub_72BD92 (game_screen_matrix.md: CMapScriptGeneral including <snowyfieldscript>)
# @status: done
class_name MapScriptGeneral
extends MapScript

var event_triggers: Array[Dictionary] = []


func _init() -> void:
	super._init("generalscript")
	event_triggers = []


func is_snowy_field_script() -> bool:
	return script_tag == "snowyfieldscript"
