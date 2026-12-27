# [TỰ ĐỊNH NGHĨA — Offline/Local Boss Mode Server Simulator]
# Drives the authentic C++ client packet protocol for StageClear / Boss mode:
#   Stage cleared -> emit stage_clear_result (CGOStageClearGlyph sub_7560FB)
#                 -> hold -> dispatch Packet 571 (CGameStage::sub_71ADEC)
#                 -> consume client Packet 140(1) ack
#                 -> emit stage_change_play (CGOStageChangeGlyph sub_755898)
#                 -> hold -> emit stage_load_ready (next stage map load -> sub_756621)
#   All humans dead -> dispatch Packet 572 (CGameStage::sub_709D5E)
#   Horde stage 3/6 -> request prompt -> consume client Packet 184 -> advance or finalize win
class_name MockBossServer
extends RefCounted

enum EServerPhase {
	IDLE = 0,
	WAIT_HORDE_CHOICE = 1,
	WAIT_STAGE_CLEAR_HOLD = 2,
	WAIT_CLIENT_ACK_140 = 3,
	WAIT_STAGE_CHANGE_HOLD = 4,
	DONE = 5,
}

# Verified against Boom Online reference video (WWe5SvG6-gI):
# - Clear hold (result board between stages): ~9s (270 ticks @ 30 Hz)
# - Change hold: 0 ticks so the map swaps immediately and CHUẨN BỊ renders on the NEW map (01:03 -> 01:04)
const DEFAULT_CLEAR_HOLD_TICKS: int = 270
const DEFAULT_CHANGE_HOLD_TICKS: int = 0

var phase: int = EServerPhase.IDLE
var phase_ticks: int = 0
var clear_hold_ticks: int = DEFAULT_CLEAR_HOLD_TICKS
var change_hold_ticks: int = DEFAULT_CHANGE_HOLD_TICKS

var pending_next_map_id: int = 0
var pending_next_map_code: String = ""
var pending_next_stage_idx: int = 0
var pending_next_is_final: bool = false
var pending_map_theme_id: int = 0
var dispatched_packets: Array[Dictionary] = []
var locked_bosses: Dictionary = {} # npc_id -> remaining_ticks ([TỰ ĐỊNH NGHĨA])
var clear_wait_ticks: int = 0      # Server-side gameEndWaitTime countdown (30 Hz ticks)


func reset() -> void:
	phase = EServerPhase.IDLE
	phase_ticks = 0
	pending_next_map_id = 0
	pending_next_map_code = ""
	pending_next_stage_idx = 0
	pending_next_is_final = false
	pending_map_theme_id = 0
	dispatched_packets.clear()
	locked_bosses.clear()
	clear_wait_ticks = 0


func is_busy() -> bool:
	return (phase != EServerPhase.IDLE and phase != EServerPhase.DONE) or not locked_bosses.is_empty() or clear_wait_ticks > 0


func register_boss_locked(mc: MatchController, boss: GONpcObject, duration_ticks: int = MatchController.TRAP_DURATION_TICKS) -> void:
	if mc == null or boss == null or locked_bosses.has(boss.npc_id):
		return
	locked_bosses[boss.npc_id] = maxi(duration_ticks, 1)
	dispatched_packets.append({
		"opcode": 573, # [TỰ ĐỊNH NGHĨA] offline boss lock-in event
		"event": "boss_locked",
		"npc_id": boss.npc_id,
		"duration_ticks": int(locked_bosses[boss.npc_id]),
	})


func request_pop_locked_boss(mc: MatchController, boss: GONpcObject, reason: String = "touch") -> bool:
	if mc == null or boss == null or not locked_bosses.has(boss.npc_id):
		return false
	locked_bosses.erase(boss.npc_id)
	if not boss.pop_boss_bubble():
		return false
	for other: GONpcObject in mc.monster_component.monsters:
		if other != null and other != boss and other.is_valid and not other.is_boss:
			other.hp = 0
			other.set_state_and_reset(1)
			other.set_valid(false)
	dispatched_packets.append({
		"opcode": 573, # [TỰ ĐỊNH NGHĨA] offline boss bubble pop event
		"event": "boss_bubble_pop",
		"npc_id": boss.npc_id,
		"reason": reason,
	})
	mc._on_boss_bubble_popped(boss)
	_trigger_stage_clear_bonus(mc)
	return true


# [TỰ ĐỊNH NGHĨA — server-side <mapscriptoption clearbonus01..04 + gameEndWaitTime>]
func _trigger_stage_clear_bonus(mc: MatchController) -> void:
	if mc == null or mc.tile_grid == null or mc.stage_play_map == null or mc.stage_play_map.map_scripts.is_empty():
		return
	var sc: MapScriptStageClear = mc.stage_play_map.map_scripts[0] as MapScriptStageClear
	if sc == null:
		return
	if sc.game_end_wait_ms > 0:
		clear_wait_ticks = maxi(clear_wait_ticks, int(sc.game_end_wait_ms / 30))
	if sc.clear_bonuses.is_empty():
		return
	var occupied: Dictionary = {}
	for fi: Dictionary in mc.field_items:
		occupied[Vector2i(int(fi.get("col", -1)), int(fi.get("row", -1)))] = true
	var free_cells: Array[Vector2i] = []
	for r: int in range(mc.tile_grid.rows):
		for c: int in range(mc.tile_grid.cols):
			var cell := Vector2i(c, r)
			if not occupied.has(cell) and not mc.tile_grid.is_solid_blocked(c, r) and not mc.tile_grid.is_box_blocked(c, r):
				free_cells.append(cell)
	var spawned: int = 0
	for bonus: Dictionary in sc.clear_bonuses:
		var val: int = int(bonus.get("value", 0))
		var cnt: int = int(bonus.get("count", 0))
		var coin_code: int = AssetEnums.EItemCode.ITEM_COIN_BRONZE
		if val >= 500:
			coin_code = AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD
		elif val >= 200:
			coin_code = AssetEnums.EItemCode.ITEM_COIN_POCKET_SILVER
		elif val >= 100:
			coin_code = AssetEnums.EItemCode.ITEM_COIN_POCKET_BRONZE
		elif val >= 50:
			coin_code = AssetEnums.EItemCode.ITEM_COIN_GOLD
		elif val >= 20:
			coin_code = AssetEnums.EItemCode.ITEM_COIN_SILVER
		var tpl_name: String = MatchController._resolve_item_template_name(coin_code, "")
		for _i: int in range(cnt):
			if free_cells.is_empty():
				break
			var pick: int = mc._next_rand(free_cells.size())
			var cell: Vector2i = free_cells[pick]
			free_cells.remove_at(pick)
			mc.field_items.append({
				"col": cell.x,
				"row": cell.y,
				"item_code": coin_code,
				"name": tpl_name,
				"obj": mc._create_field_item_obj(cell.x, cell.y, coin_code, tpl_name),
			})
			spawned += 1
	dispatched_packets.append({
		"opcode": 573,
		"event": "boss_clear_bonus",
		"coin_count": spawned,
		"wait_ticks": clear_wait_ticks,
	})


func on_all_humans_dead(mc: MatchController) -> void:
	if phase != EServerPhase.IDLE or mc == null:
		return
	phase = EServerPhase.DONE
	var pkt572: Dictionary = {"opcode": 572, "reason_a": 1, "reason_b": 0}
	dispatched_packets.append(pkt572)
	mc.dispatch_boss_mode_packet(572, pkt572)


func on_stage_monsters_cleared(mc: MatchController) -> void:
	if phase != EServerPhase.IDLE or mc == null:
		return
	var next_info: Dictionary = mc.dyn_map_db.get_next_stage_map(mc.map_name) if mc.dyn_map_db != null else {}
	var next_code: String = str(next_info.get("map_code", ""))
	if next_code.is_empty():
		phase = EServerPhase.DONE
		mc.boss_stage_clear_received.emit(mc.current_stage_idx, true)
		mc._finalize_match(GameplayEnums.EGameResult.RESULT_WIN, "boss_clear")
		return

	pending_next_map_code = next_code
	pending_next_map_id = int(next_info.get("map_id", 0))
	pending_next_stage_idx = mc.current_stage_idx + 1
	pending_next_is_final = bool(next_info.get("is_final_stage", false))
	pending_map_theme_id = mc.match_map_theme_id

	var stage_no_1based: int = mc.current_stage_idx + 1
	var is_horde_map: bool = ("horde" in mc.map_name.to_lower()) or mc.match_map_theme_id == 254
	if mc.monster_component == mc.stage_clear_component and is_horde_map and (stage_no_1based == 3 or stage_no_1based == 6):
		phase = EServerPhase.WAIT_HORDE_CHOICE
		mc.horde_challenge_pending = true
		mc.pending_next_stage_map_code = next_code
		mc.horde_challenge_prompt_requested.emit(stage_no_1based, next_code)
		return

	_begin_stage_clear_hold(mc)


func on_horde_choice_accepted(mc: MatchController) -> void:
	if mc == null:
		return
	if phase == EServerPhase.WAIT_HORDE_CHOICE or phase == EServerPhase.IDLE:
		_begin_stage_clear_hold(mc)


func _begin_stage_clear_hold(mc: MatchController) -> void:
	phase = EServerPhase.WAIT_STAGE_CLEAR_HOLD
	phase_ticks = 0
	mc.boss_stage_clear_received.emit(mc.current_stage_idx, false)


func step(mc: MatchController) -> void:
	if mc == null:
		return
	if clear_wait_ticks > 0:
		clear_wait_ticks -= 1
		if clear_wait_ticks == 0:
			on_stage_monsters_cleared(mc)
			return
	if not locked_bosses.is_empty():
		var expired_ids: Array[int] = []
		for id_key: Variant in locked_bosses.keys():
			var rem: int = int(locked_bosses[id_key]) - 1
			locked_bosses[id_key] = rem
			if rem <= 0:
				expired_ids.append(int(id_key))
		for eid: int in expired_ids:
			for m: GONpcObject in mc.monster_component.monsters:
				if m != null and m.npc_id == eid:
					request_pop_locked_boss(mc, m, "timeout")
					break
			locked_bosses.erase(eid)
	if phase == EServerPhase.IDLE or phase == EServerPhase.DONE:
		return

	if phase == EServerPhase.WAIT_STAGE_CLEAR_HOLD:
		phase_ticks += 1
		if phase_ticks >= clear_hold_ticks:
			var pkt571: Dictionary = {
				"opcode": 571,
				"action_code": 2,
				"next_map_id": pending_next_map_id,
				"next_map_code": pending_next_map_code,
			}
			dispatched_packets.append(pkt571)
			phase = EServerPhase.WAIT_CLIENT_ACK_140
			phase_ticks = 0
			mc.dispatch_boss_mode_packet(571, pkt571)
			_consume_client_ack_140(mc)
	elif phase == EServerPhase.WAIT_CLIENT_ACK_140:
		_consume_client_ack_140(mc)
	elif phase == EServerPhase.WAIT_STAGE_CHANGE_HOLD:
		phase_ticks += 1
		if phase_ticks >= change_hold_ticks:
			var next_code: String = pending_next_map_code
			var next_id: int = pending_next_map_id
			phase = EServerPhase.DONE
			mc.boss_stage_load_ready.emit(next_code, next_id)


func _consume_client_ack_140(mc: MatchController) -> void:
	for i: int in range(mc.outbound_boss_packets.size() - 1, -1, -1):
		var pkt: Dictionary = mc.outbound_boss_packets[i]
		if int(pkt.get("opcode", 0)) == 140 and int(pkt.get("sub_op", 0)) == 1:
			phase = EServerPhase.WAIT_STAGE_CHANGE_HOLD
			phase_ticks = 0
			mc.boss_stage_change_received.emit(pending_map_theme_id, pending_next_stage_idx, pending_next_is_final)
			return
