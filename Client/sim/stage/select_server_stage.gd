# @orig_class: CSelectServerStage
# @status: done
class_name SelectServerStage
extends Stage

enum EGameMode {
	MODE_CA = 0,
	MODE_HC = 1,
}

const TAB_TYPES: Array[int] = [
	StageEnums.EChannelType.CHANNEL_NOVICE,
	StageEnums.EChannelType.CHANNEL_FREE,
	StageEnums.EChannelType.CHANNEL_LADDER,
	StageEnums.EChannelType.CHANNEL_SPECIAL,
	StageEnums.EChannelType.CHANNEL_EVENT,
]

var selected_server_id: int = -1
var selected_channel_id: int = -1
var selected_channel_type: int = StageEnums.EChannelType.CHANNEL_FREE
var servers: Array[Dictionary] = []
var channels: Array[Dictionary] = []
var active_tab_index: int = 1
var game_mode: int = EGameMode.MODE_CA
var recommended_channel_id: int = -1
var current_page: int = 0


# @orig_method: 0x0085817A CSelectServerStage::CSelectServerStage
func _init() -> void:
	super._init(StageEnums.EStageId.STAGE_SELECT_SERVER)
	selected_server_id = -1
	selected_channel_id = -1
	servers = []
	channels = []
	active_tab_index = 1
	game_mode = EGameMode.MODE_CA
	recommended_channel_id = -1
	current_page = 0


# @orig_method: 0x00857636 CSelectServerStage::~CSelectServerStage
func on_leave() -> void:
	servers.clear()
	channels.clear()
	super.on_leave()


func set_server_list(server_list: Array[Dictionary]) -> void:
	servers = server_list.duplicate(true)


func set_channels(channel_list: Array[Dictionary]) -> void:
	channels = channel_list.duplicate(true)


# @orig_method: 0x008580CB CSelectServerStage::UpdateRecommendedChannel
func compute_recommended_channel(player_level: int, auto_select_tab: bool = true) -> int:
	var lv: int = maxi(1, player_level)
	var want_tab: int = 1
	if lv <= 5:
		want_tab = 0
		recommended_channel_id = 1
	elif lv <= 15:
		want_tab = 1
		recommended_channel_id = 2
	elif lv <= 30:
		want_tab = 2
		recommended_channel_id = 3
		for cd: Dictionary in channels:
			if int(cd.get("channel_id", -1)) == 70:
				recommended_channel_id = 70
				break
	else:
		want_tab = 1
		recommended_channel_id = -1

	if auto_select_tab:
		active_tab_index = 1 # Default to Free ("Tự Do") tab per user request.
		current_page = 0
	return recommended_channel_id


# @orig_method: 0x00858A39 CSelectServerStage::ToggleGameMode
func set_game_mode(mode: int) -> void:
	game_mode = EGameMode.MODE_HC if mode == EGameMode.MODE_HC else EGameMode.MODE_CA
	if game_mode == EGameMode.MODE_HC:
		active_tab_index = 1
	current_page = 0


func toggle_game_mode() -> void:
	set_game_mode(EGameMode.MODE_HC if game_mode == EGameMode.MODE_CA else EGameMode.MODE_CA)


# @orig_method: 0x0085718D CSelectServerStage::SelectTab
func set_active_tab(tab_idx: int) -> bool:
	if tab_idx < 0 or tab_idx >= TAB_TYPES.size():
		return false
	if game_mode == EGameMode.MODE_HC and tab_idx != 1:
		return false
	active_tab_index = tab_idx
	current_page = 0
	return true


func get_filtered_channels() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if game_mode == EGameMode.MODE_HC:
		for cd: Dictionary in channels:
			if bool(cd.get("is_hc", false)):
				out.append(cd)
		return out

	var target_type: int = TAB_TYPES[clampi(active_tab_index, 0, TAB_TYPES.size() - 1)]
	for cd: Dictionary in channels:
		if not bool(cd.get("is_hc", false)) and int(cd.get("type", -1)) == target_type:
			out.append(cd)
	return out


func get_page_channels(slots_per_page: int) -> Array[Dictionary]:
	var list: Array[Dictionary] = get_filtered_channels()
	var per_page: int = maxi(1, slots_per_page)
	var total_pages: int = maxi(1, ceili(float(list.size()) / float(per_page)))
	current_page = clampi(current_page, 0, total_pages - 1)
	var start_idx: int = current_page * per_page
	var end_idx: int = mini(start_idx + per_page, list.size())
	var page: Array[Dictionary] = []
	for i: int in range(start_idx, end_idx):
		page.append(list[i])
	return page


# @orig_method: 0x00856BAC CSelectServerStage::OnChannelEnter
func validate_channel_entry(cd: Dictionary, player_level: int, is_two_player: bool) -> String:
	if not bool(cd.get("is_open", true)):
		return "Kênh hiện đang bảo trì."
	var users: int = int(cd.get("users", 0))
	var max_u: int = maxi(1, int(cd.get("max_users", 200)))
	if users >= max_u:
		return "Kênh đã đầy, vui lòng chọn kênh khác."
	var lv: int = maxi(1, player_level)
	var min_lv: int = int(cd.get("min_level", 0))
	var max_lv: int = int(cd.get("max_level", 0))
	if lv < min_lv or (max_lv > 0 and lv > max_lv):
		return "Cấp độ không phù hợp với kênh này."
	if is_two_player and bool(cd.get("is_rpg", false)):
		return "Chế độ 2 người chơi không hỗ trợ kênh RPG."
	return ""


func select_channel(server_id: int, channel_id: int, channel_type: int = StageEnums.EChannelType.CHANNEL_FREE) -> void:
	selected_server_id = server_id
	selected_channel_id = channel_id
	selected_channel_type = channel_type
	var next_id: int = StageEnums.EStageId.STAGE_LOBBY
	if channel_type == StageEnums.EChannelType.CHANNEL_LOBBY_SQUARE:
		next_id = StageEnums.EStageId.STAGE_LOBBY_SQUARE
	request_transition(next_id)
