# @orig_class: CSlotStage
# @status: done
class_name SlotStage
extends SessionStage

const DEFAULT_SLOT_COUNT: int = 8

var slots: Array[Dictionary] = []
var game_slots: Array[GameSlotFanfare] = []
var id_slots: Array[IDSlot] = []
var active_slot_count: int = 0
var host_slot_index: int = 0


# @orig_method: 0x006915C5 CSlotStage::CSlotStage
func _init(p_stage_id: int = StageEnums.EStageId.STAGE_SLOT, p_slot_count: int = DEFAULT_SLOT_COUNT) -> void:
	super._init(p_stage_id)
	_init_slots(maxi(p_slot_count, 1))


# @orig_method: 0x006916DF CSlotStage::~CSlotStage
func on_leave() -> void:
	for i: int in range(slots.size()):
		var s: Dictionary = slots[i]
		s["occupied"] = false
		s["ready"] = false
		s["user_id"] = -1
		if i < id_slots.size() and id_slots[i] != null:
			id_slots[i].clear_slot()
		if i < game_slots.size() and game_slots[i] != null:
			game_slots[i].active = false
			game_slots[i].fanfare_type = 0
			game_slots[i].remaining_ticks = 0
	active_slot_count = 0
	super.on_leave()


func _init_slots(count: int) -> void:
	slots.clear()
	game_slots.clear()
	id_slots.clear()
	for i: int in range(count):
		var default_team: int = GameplayEnums.ETeamColor.TEAM_RED if (i % 2) == 0 else GameplayEnums.ETeamColor.TEAM_BLUE
		slots.append({
			"index": i,
			"occupied": false,
			"locked": false,
			"ready": false,
			"team": default_team,
			"user_id": -1,
		})
		var gf := GameSlotFanfare.new()
		game_slots.append(gf)
		var ids := IDSlot.new(i)
		ids.team_color = default_team
		id_slots.append(ids)
	active_slot_count = 0


func occupy_slot(slot_idx: int, user_id: int, team_id: int = GameplayEnums.ETeamColor.TEAM_NONE) -> bool:
	if slot_idx < 0 or slot_idx >= slots.size():
		return false
	var s: Dictionary = slots[slot_idx]
	if bool(s["locked"]) or bool(s["occupied"]):
		return false
	s["occupied"] = true
	s["user_id"] = user_id
	s["team"] = team_id
	s["ready"] = false
	if slot_idx < id_slots.size() and id_slots[slot_idx] != null:
		id_slots[slot_idx].team_color = team_id
		id_slots[slot_idx].is_ready = false
		id_slots[slot_idx].is_closed = false
	active_slot_count += 1
	return true


func sync_slot_metadata(slot_idx: int, p_name: String, p_char_id: int = 0, p_is_host: bool = false, p_is_ai: bool = false) -> void:
	if slot_idx < 0 or slot_idx >= id_slots.size() or id_slots[slot_idx] == null:
		return
	id_slots[slot_idx].assign_player(p_name, p_char_id, p_is_host, p_is_ai)
	if slot_idx < slots.size():
		id_slots[slot_idx].is_ready = bool(slots[slot_idx].get("ready", false))
		id_slots[slot_idx].team_color = int(slots[slot_idx].get("team", GameplayEnums.ETeamColor.TEAM_RED))


func trigger_slot_fanfare(slot_idx: int, p_type: int = 1, duration_ticks: int = 60) -> void:
	if slot_idx < 0 or slot_idx >= game_slots.size() or game_slots[slot_idx] == null:
		return
	game_slots[slot_idx].play_fanfare(p_type, duration_ticks)


func step_slot_fanfares() -> void:
	for gf: GameSlotFanfare in game_slots:
		if gf != null:
			gf.step_tick()


func vacate_slot(slot_idx: int) -> void:
	if slot_idx < 0 or slot_idx >= slots.size():
		return
	var s: Dictionary = slots[slot_idx]
	if bool(s["occupied"]):
		s["occupied"] = false
		s["user_id"] = -1
		s["ready"] = false
		active_slot_count = maxi(active_slot_count - 1, 0)
	if slot_idx < id_slots.size() and id_slots[slot_idx] != null:
		id_slots[slot_idx].clear_slot()


func set_slot_ready(slot_idx: int, ready: bool) -> bool:
	if slot_idx < 0 or slot_idx >= slots.size():
		return false
	if not bool(slots[slot_idx]["occupied"]):
		return false
	slots[slot_idx]["ready"] = ready
	if slot_idx < id_slots.size() and id_slots[slot_idx] != null:
		id_slots[slot_idx].is_ready = ready
	return true


func set_slot_team(slot_idx: int, team_id: int) -> bool:
	if slot_idx < 0 or slot_idx >= slots.size():
		return false
	slots[slot_idx]["team"] = team_id
	if slot_idx < id_slots.size() and id_slots[slot_idx] != null:
		id_slots[slot_idx].team_color = team_id
	return true


func set_slot_locked(slot_idx: int, locked: bool) -> void:
	if slot_idx < 0 or slot_idx >= slots.size():
		return
	if locked and bool(slots[slot_idx]["occupied"]):
		vacate_slot(slot_idx)
	slots[slot_idx]["locked"] = locked
	if locked and slot_idx < id_slots.size() and id_slots[slot_idx] != null:
		id_slots[slot_idx].is_closed = true
