# @orig_class: CChattingStage
# @status: done
class_name ChattingStage
extends SlotStage

var preview_avatar_id: int = 0
var inventory_open: bool = false
var active_room_topic: String = ""


# @orig_method: 0x0068EE57 CChattingStage::CChattingStage
func _init() -> void:
	super._init(StageEnums.EStageId.STAGE_CHATTING, DEFAULT_SLOT_COUNT)
	preview_avatar_id = 0
	inventory_open = false
	active_room_topic = ""


# @orig_method: 0x0068E831 CChattingStage::~CChattingStage
func on_leave() -> void:
	inventory_open = false
	super.on_leave()


func set_inventory_open(open_flag: bool) -> void:
	inventory_open = open_flag
