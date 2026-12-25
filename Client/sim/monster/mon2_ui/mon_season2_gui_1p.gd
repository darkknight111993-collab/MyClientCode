# @orig_class: CMonSeason2GUI1P
# @c_ref: ca_part1.c:sub_7E834E (L827731 ctor -> IMonSeaon2GameUI)
# @status: partial
class_name MonSeason2GUI1P
extends UIDialog

var portraits: Array[Mon2SeasonPortraitWnd] = []


# @orig_method: 0x007E834E CMonSeason2GUI1P::CMonSeason2GUI1P
func _init() -> void:
	super._init()
	portraits = [Mon2SeasonPortraitWnd.new()]
