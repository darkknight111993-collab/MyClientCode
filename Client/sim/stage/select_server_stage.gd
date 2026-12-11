# @orig_class: CSelectServerStage
# @status: done
class_name SelectServerStage
extends Stage

var selected_server_id: int = -1
var selected_channel_id: int = -1
var selected_channel_type: int = StageEnums.EChannelType.CHANNEL_FREE
var servers: Array[Dictionary] = []
var channels: Array[Dictionary] = []
var active_tab_index: int = 0


# @orig_method: 0x0085817A CSelectServerStage::CSelectServerStage
func _init() -> void:
	super._init(StageEnums.EStageId.STAGE_SELECT_SERVER)
	selected_server_id = -1
	selected_channel_id = -1
	servers = []
	channels = []
	active_tab_index = 0


# @orig_method: 0x00857636 CSelectServerStage::~CSelectServerStage
func on_leave() -> void:
	servers.clear()
	channels.clear()
	super.on_leave()


func set_server_list(server_list: Array[Dictionary]) -> void:
	servers = server_list.duplicate(true)


func select_channel(server_id: int, channel_id: int, channel_type: int = StageEnums.EChannelType.CHANNEL_FREE) -> void:
	selected_server_id = server_id
	selected_channel_id = channel_id
	selected_channel_type = channel_type
	var next_id: int = StageEnums.EStageId.STAGE_LOBBY
	if channel_type == StageEnums.EChannelType.CHANNEL_LOBBY_SQUARE:
		next_id = StageEnums.EStageId.STAGE_LOBBY_SQUARE
	request_transition(next_id)
