# @orig_class: CGODisplayBomber
# @status: done
class_name GODisplayBomber
extends GameObject

var avatar_character_id: int = GameplayEnums.ECharacterId.CHAR_C00
var avatar_color_id: int = GameplayEnums.ETeamColor.TEAM_NONE
var equipped_items: Dictionary = {}
var decorator_ids: Array[int] = []
var motion_id: int = 0
var direction: int = GameplayEnums.EDirection.DIR_DOWN
var frame_index: int = 0
var anim_elapsed_ms: int = 0


# @orig_method: 0x0044ECDE CGODisplayBomber::CGODisplayBomber
func _init() -> void:
	super._init()
	equipped_items = {}
	decorator_ids = []


# @orig_method: 0x0044ED1C CGODisplayBomber::~CGODisplayBomber
func dispose() -> void:
	decorator_ids.clear()
	equipped_items.clear()


func set_avatar(char_id: int, color_id: int = GameplayEnums.ETeamColor.TEAM_NONE) -> void:
	avatar_character_id = char_id
	avatar_color_id = color_id


func equip_decorator(slot_id: int, item_id: int) -> void:
	equipped_items[slot_id] = item_id
	if item_id > 0 and not decorator_ids.has(item_id):
		decorator_ids.append(item_id)


func clear_decorator(slot_id: int) -> void:
	if equipped_items.has(slot_id):
		var old_id: int = int(equipped_items[slot_id])
		equipped_items.erase(slot_id)
		decorator_ids.erase(old_id)


func set_motion(new_motion_id: int, new_direction: int = GameplayEnums.EDirection.DIR_DOWN) -> void:
	motion_id = new_motion_id
	direction = new_direction
	frame_index = 0
	anim_elapsed_ms = 0


func update(delta_ms: int) -> void:
	if delta_ms <= 0:
		return
	anim_elapsed_ms += delta_ms
	frame_index = int(anim_elapsed_ms / 100)
