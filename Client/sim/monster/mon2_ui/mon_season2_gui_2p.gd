# @orig_class: CMonSeason2GUI2P
# @c_ref: game_screen_matrix.md (CMonSeason2GUI2P)
# @status: done
class_name MonSeason2GUI2P
extends UIDialog

var portraits: Array[Mon2SeasonPortraitWnd] = []


func _init() -> void:
	super._init()
	portraits = [Mon2SeasonPortraitWnd.new(), Mon2SeasonPortraitWnd.new()]
