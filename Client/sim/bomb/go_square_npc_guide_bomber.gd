# @orig_class: CGOSquareNPCGuideBomber
# @c_ref: ca_part1.c:sub_8665C5, sub_866672 (extends CGOSquareBomber sub_8651F6)
# @status: done
class_name GOSquareNPCGuideBomber
extends GOSquareBomber

## Verified ctor sub_8665C5:
## - calls CGOSquareBomber::CGOSquareBomber (sub_8651F6)
## - this[3182] = 0, this[3185] = 0
## - embeds 2 CGameObjects (144 bytes each) at this+3186 via sub_9DC18E(..., 144, 2, sub_58D298, sub_58D1C9)
## - embeds guide UI object at this+3258 via sub_A7BFDD / sub_A7BF1C

var game_mode: int = GameplayEnums.EGameMode.MODE_SQUARE
var npc_flag_3182: int = 0               # this[3182] = 0 in sub_8665C5
var npc_flag_3185: int = 0               # this[3185] = 0 in sub_8665C5
var guide_objects: Array[GameObject] = []  # this+3186: 2 embedded CGameObjects


# @orig_method: 0x008665C5 CGOSquareNPCGuideBomber::CGOSquareNPCGuideBomber
func _init() -> void:
	super._init()
	npc_flag_3182 = 0
	npc_flag_3185 = 0
	guide_objects = [GameObject.new(), GameObject.new()]
	for obj: GameObject in guide_objects:
		obj.set_valid(false)


# @orig_method: 0x00866672 CGOSquareNPCGuideBomber::~CGOSquareNPCGuideBomber
func dispose() -> void:
	for obj: GameObject in guide_objects:
		if obj != null:
			obj.set_valid(false)
	guide_objects.clear()
	npc_flag_3182 = 0
	npc_flag_3185 = 0
