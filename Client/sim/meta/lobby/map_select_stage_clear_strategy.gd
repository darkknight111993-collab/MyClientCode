# @orig_class: CMapSelectStageClearStrategy
# @status: done
class_name MapSelectStageClearStrategy
extends MapSelectDialogStrategy


# @orig_method: 0x0064D5D0 CMapSelectStageClearStrategy::CMapSelectStageClearStrategy
# @c_ref: ca_part1.c:477810-477889 / code_0233.c (sub_64C890 draws map name + difficulty stars only; no theme string filter)
func _init() -> void:
	super._init("StageClearMapSelect")
	allowed_themes = []
