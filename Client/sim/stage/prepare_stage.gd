# @orig_class: CPrepareStage
# @status: done
class_name PrepareStage
extends SlotStage

const LAYOUT_PVP_8: int = 0
const LAYOUT_PVE_4: int = 1
const LAYOUT_AI_BATTLE: int = 2
const LAYOUT_PRACTICE: int = 3
const LAYOUT_HIDDEN_CATCH: int = 4
const LAYOUT_LADDER: int = 5

var room_id: int = -1
var room_title: String = ""
var room_password: String = ""
var room_private: bool = false
var room_rule_mode: int = 1 # 0=Free, 1=Manner, 2=Random
var room_state: int = StageEnums.ERoomState.ROOM_WAITING
var selected_map_id: int = 0
var selected_map_name: String = "Patrit01"
var selected_game_mode: int = GameplayEnums.EGameMode.MODE_NORMAL
var room_layout: int = LAYOUT_PVP_8
var max_player_slots: int = DEFAULT_SLOT_COUNT
var all_ready: bool = false
var event_widget: RefCounted = null
var map_select_dialog: MapSelectDialog = null
const PACKET_OP_PREPARE_START_88: int = 88
const GOLEM_RUN_THEME_ID: int = 247
const ANTARCTIC_THEME_ID: int = 244
const POPUP_2P_CANNOT_ENTER_GOLEM_RUN: String = "2PCannotEnterGolemRun"

var room_ticket_active: bool = false
var super_chief_active: bool = false
var ban_reflex_protected: bool = false
var user_title_active: bool = false
var outbound_prepare_packets: Array[Dictionary] = []
var last_gate_popup_key: String = ""


# @orig_method: 0x006CF82B CPrepareStage::CPrepareStage
func _init() -> void:
	super._init(StageEnums.EStageId.STAGE_PREPARE, DEFAULT_SLOT_COUNT)
	room_id = -1
	room_title = ""
	room_password = ""
	room_private = false
	room_rule_mode = 1
	room_state = StageEnums.ERoomState.ROOM_WAITING
	selected_map_id = 0
	selected_map_name = "Patrit01"
	selected_game_mode = GameplayEnums.EGameMode.MODE_NORMAL
	room_layout = LAYOUT_PVP_8
	max_player_slots = DEFAULT_SLOT_COUNT
	all_ready = false
	map_select_dialog = MapSelectDialog.new(MapSelectNormalStrategy.new())


func _init_slots(count: int) -> void:
	super._init_slots(count)
	for i: int in range(slots.size()):
		slots[i]["closed"] = true
		if i < id_slots.size() and id_slots[i] != null:
			id_slots[i].is_closed = true


func reset_room_slots() -> void:
	for i: int in range(slots.size()):
		vacate_slot(i)
		slots[i]["closed"] = true
		if i < id_slots.size() and id_slots[i] != null:
			id_slots[i].is_closed = true


func set_slot_closed(slot_idx: int, closed: bool) -> bool:
	if slot_idx < 0 or slot_idx >= slots.size():
		return false
	if bool(slots[slot_idx].get("locked", false)) or bool(slots[slot_idx].get("occupied", false)):
		return false
	slots[slot_idx]["closed"] = closed
	if slot_idx < id_slots.size() and id_slots[slot_idx] != null:
		id_slots[slot_idx].is_closed = closed
	return true


func toggle_slot_closed(slot_idx: int) -> bool:
	if slot_idx < 0 or slot_idx >= slots.size():
		return false
	if bool(slots[slot_idx].get("locked", false)) or bool(slots[slot_idx].get("occupied", false)):
		return false
	var next_closed: bool = not bool(slots[slot_idx].get("closed", true))
	slots[slot_idx]["closed"] = next_closed
	if slot_idx < id_slots.size() and id_slots[slot_idx] != null:
		id_slots[slot_idx].is_closed = next_closed
	return true


func occupy_slot(slot_idx: int, user_id: int, team_id: int = GameplayEnums.ETeamColor.TEAM_NONE) -> bool:
	var ok: bool = super.occupy_slot(slot_idx, user_id, team_id)
	if ok and slot_idx >= 0 and slot_idx < slots.size():
		slots[slot_idx]["closed"] = false
		if slot_idx < id_slots.size() and id_slots[slot_idx] != null:
			id_slots[slot_idx].is_closed = false
	return ok


func get_bgm_name() -> String:
	# CPrepareStage::OnEnter (sub_6CBE14 -> sub_673773(..., 37, 1)): ALL modes play Mp3/Prepare;
	# ONLY Hidden Catch (CHiddenCatchPrepareStage::OnEnter sub_475E21 -> 38) plays Mp3/hiddencatch_prepare.
	if selected_game_mode == GameplayEnums.EGameMode.MODE_HIDDEN_CATCH or selected_game_mode == GameplayEnums.EGameMode.MODE_HIDDEN_CATCH_SINGLE:
		return "Mp3/hiddencatch_prepare"
	return "Mp3/Prepare"


static func get_layout_for_mode(mode_id: int) -> int:
	match mode_id:
		GameplayEnums.EGameMode.MODE_MONSTER, GameplayEnums.EGameMode.MODE_MONSTER_SEASON2, GameplayEnums.EGameMode.MODE_RPG:
			return LAYOUT_PVE_4
		GameplayEnums.EGameMode.MODE_AI_BATTLE:
			return LAYOUT_AI_BATTLE
		GameplayEnums.EGameMode.MODE_LADDER:
			return LAYOUT_LADDER
		GameplayEnums.EGameMode.MODE_PRACTICE, GameplayEnums.EGameMode.MODE_SQUARE, GameplayEnums.EGameMode.MODE_BONUS:
			return LAYOUT_PRACTICE
		GameplayEnums.EGameMode.MODE_HIDDEN_CATCH, GameplayEnums.EGameMode.MODE_HIDDEN_CATCH_SINGLE:
			return LAYOUT_HIDDEN_CATCH
		_:
			return LAYOUT_PVP_8


static func get_max_slots_for_mode(mode_id: int) -> int:
	if mode_id == GameplayEnums.EGameMode.MODE_HIDDEN_CATCH_SINGLE:
		return 1
	match get_layout_for_mode(mode_id):
		LAYOUT_PVE_4, LAYOUT_HIDDEN_CATCH:
			return 4
		LAYOUT_LADDER:
			return 3
		LAYOUT_PRACTICE:
			return 2
		_:
			return DEFAULT_SLOT_COUNT


func configure_for_mode(mode_id: int) -> int:
	var mode_changed: bool = (mode_id != selected_game_mode)
	selected_game_mode = mode_id
	room_layout = get_layout_for_mode(mode_id)
	max_player_slots = get_max_slots_for_mode(mode_id)
	if auto_load_bgm:
		active_bgm = get_bgm_name()
	for i: int in range(slots.size()):
		var should_lock: bool = (i >= max_player_slots)
		set_slot_locked(i, should_lock)
		if should_lock or (mode_changed and not bool(slots[i].get("occupied", false))):
			slots[i]["closed"] = true
			if i < id_slots.size() and id_slots[i] != null:
				id_slots[i].is_closed = true
	if map_select_dialog != null:
		map_select_dialog.mode_id = mode_id
		if mode_id == GameplayEnums.EGameMode.MODE_RPG:
			map_select_dialog.strategy = MapSelectRPGStrategy.new()
		elif mode_id == GameplayEnums.EGameMode.MODE_MONSTER:
			# @c_ref: CPrepareStage::sub_6D0A68 (ca_part1.c:580789-580920 / code_0290.c): only mode 14 uses sub_6477A8; mode 19 uses sub_647774.
			map_select_dialog.strategy = MapSelectStageClearStrategy.new()
		else:
			map_select_dialog.strategy = MapSelectNormalStrategy.new()
		map_select_dialog.strategy.target_mode_id = mode_id
	return room_layout


# @orig_method: 0x006CE111 CPrepareStage::~CPrepareStage
func on_leave() -> void:
	all_ready = false
	super.on_leave()
	for i: int in range(slots.size()):
		slots[i]["closed"] = true
		if i < id_slots.size() and id_slots[i] != null:
			id_slots[i].is_closed = true


func check_all_ready() -> bool:
	if active_slot_count <= 0:
		all_ready = false
		return false
	for i: int in range(slots.size()):
		var s: Dictionary = slots[i]
		if bool(s["occupied"]) and i != host_slot_index and not bool(s["ready"]):
			all_ready = false
			return false
	all_ready = true
	return true


func apply_map_selection(map_name: String) -> bool:
	if map_select_dialog != null and map_select_dialog.select_map(map_name):
		selected_map_name = map_select_dialog.selected_map_name
		return true
	return false


func apply_context_privileges(priv_summary: Dictionary) -> void:
	room_ticket_active = bool(priv_summary.get("room_ticket", false))
	super_chief_active = bool(priv_summary.get("super_chief", false))
	ban_reflex_protected = bool(priv_summary.get("ban_reflex", false))
	user_title_active = bool(priv_summary.get("user_title", false))


func can_kick_slot(slot_idx: int) -> bool:
	if slot_idx == 0 and ban_reflex_protected:
		return false
	return slot_idx >= 0 and slot_idx < slots.size() and slot_idx != host_slot_index


# [TU DINH NGHIA]: Item/UserTitle reverses kick back onto host_slot_index.
func resolve_kick_target(slot_idx: int) -> int:
	if slot_idx < 0 or slot_idx >= slots.size() or slot_idx == host_slot_index:
		return -1
	if slot_idx == 0 and user_title_active:
		return host_slot_index
	if slot_idx == 0 and ban_reflex_protected:
		return -1
	return slot_idx


func start_room_match() -> bool:
	if not check_all_ready():
		return false
	room_state = StageEnums.ERoomState.ROOM_PLAYING
	request_transition(StageEnums.EStageId.STAGE_GAME)
	return true


static func resolve_map_theme_id(map_name: String) -> int:
	var low: String = map_name.strip_edges().to_lower()
	if low.is_empty():
		return -1
	if "antarctic" in low:
		return ANTARCTIC_THEME_ID
	if "golemrun" in low:
		return GOLEM_RUN_THEME_ID
	var db: DynMapInfoDB = DynMapInfoDB.get_shared()
	if db != null:
		var gid: int = db.get_group_id_for_map(map_name, -1)
		if gid > 0:
			return gid
	return -1


# @orig_method: 0x006C3557 CPrepareStage::OnStartPressed_CheckGolemRun2P
# @c_ref: ca_part1.c:571834-571874: calls sub_88849F(88) BEFORE checking
#   (sub_6DC339(a3) == 247 && sub_9B6F3B(dword_E60848) >= 2).
# When blocked, triggers popup key "2PCannotEnterGolemRun" (0xC195C8) and skips start flag,
# while still having sent Packet 88.
static func evaluate_golem_run_2p_gate(map_theme_id: int, local_player_count: int) -> Dictionary:
	var pkt88: Dictionary = {
		"opcode": PACKET_OP_PREPARE_START_88,
		"map_theme_id": map_theme_id,
		"local_players": local_player_count,
	}
	var blocked: bool = (map_theme_id == GOLEM_RUN_THEME_ID and local_player_count >= 2)
	return {
		"allowed": not blocked,
		"blocked": blocked,
		"popup_key": POPUP_2P_CANNOT_ENTER_GOLEM_RUN if blocked else "",
		"packet_88_sent": true,
		"packet": pkt88,
	}


func check_golem_run_2p_gate(map_theme_id: int, local_player_count: int) -> Dictionary:
	var res: Dictionary = evaluate_golem_run_2p_gate(map_theme_id, local_player_count)
	outbound_prepare_packets.append(res["packet"])
	last_gate_popup_key = str(res["popup_key"])
	return res

