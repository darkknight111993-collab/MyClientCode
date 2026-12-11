# @orig_class: CMapSelectStageClearStrategy
# @status: done
class_name MapSelectStageClearStrategy
extends MapSelectDialogStrategy


# @orig_method: 0x0064D5D0 CMapSelectStageClearStrategy::CMapSelectStageClearStrategy
func _init() -> void:
	super._init("StageClearMapSelect")
	allowed_themes = ["stage", "season2", "mon", "boss"]
