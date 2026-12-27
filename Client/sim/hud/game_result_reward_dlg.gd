# @orig_class: CGameResultRewardDlg
# @c_ref: ca_part1.c:619844-619975 (code_0308.c: sub_6FC884 dtor, sub_6FC976 open, sub_6FCA4C, sub_6FCACF, sub_6FCB22), 621374-621470 (code_0309.c: sub_6FEB99 ctor)
# @status: verified
class_name GameResultRewardDlg
extends UIDialog

const DLG_TITLE: String = "GameResultRewardDlg" # aGameresultrewa (strings.txt:C29384)
const AUTO_CLOSE_TIMER_MS: int = 9000 # this[58] = 9000 in sub_6FC976
const DLG_PARAM_Z_OR_ID: int = 600 # v11[10] = 600 in sub_6FC976
const DLG_SIZE: Vector2i = Vector2i(560, 250) # v11[11]=560, v11[12]=250 in sub_6FC976
const MAX_PLAYERS: int = 2 # this[55] = (v5 == 2) + 1 in sub_6FEB99
const REWARD_BOX_COUNT: int = 5 # sub_9DC18E(this + 117, 784, 5, sub_6FC015, sub_6FC083) in sub_6FEB99

var context_id: int = 0 # this[52] = a2
var result_code: int = -1 # this[53] = *(sub_6F5EB4(a4) + 6)
var result_sub_code: int = 0 # this[54] = *(sub_6F5EB4(a4) + 7)
var player_count: int = 1 # this[55] = (sub_6F5E25(a4) == 2) + 1

var display_timer_ms: int = 0 # this[58]
var field_59: int = 0 # this[59]
var field_60: int = 0 # this[60]
var open_param_a4: int = 0 # this[61]
var field_62: int = 0 # this[62]
var is_showing: int = 0 # this[116]

# Server-provided 28-byte reward entries copied verbatim per player (this[77 + 7*i] <- sub_6F5ED2(a4, i) + 320).
# No client-side EXP/Lucci reward formula exists in CGameResultRewardDlg.
var server_rewards: Array[Dictionary] = []
var slot_display_modes: Array[int] = [0, 0] # this[93..94]
var slot_offsets: Array[int] = [0, 0] # this[95..96]
# 5 RewardBoxSlot entries at this+117 (stride 784 bytes, sub_6FC015/sub_6FC083)
var reward_boxes: Array[Dictionary] = []


# @orig_method: 0x006FEB99 CGameResultRewardDlg::CGameResultRewardDlg
# @c_ref: ca_part1.c:621374-621470 (sub_6FEB99)
func _init(p_context_id: int = 0, p_result_doc: Dictionary = {}) -> void:
	super._init()
	context_id = p_context_id
	result_code = int(p_result_doc.get("result_code", -1))
	result_sub_code = int(p_result_doc.get("result_sub_code", 0))
	var raw_player_count: int = int(p_result_doc.get("player_count", 1))
	player_count = 2 if raw_player_count == 2 else 1
	display_timer_ms = 0
	field_59 = 0
	field_60 = 0
	open_param_a4 = 0
	field_62 = 0
	is_showing = 0
	server_rewards = []
	var raw_rewards: Array = p_result_doc.get("server_rewards", []) as Array
	for i: int in range(player_count):
		if i < raw_rewards.size() and raw_rewards[i] is Dictionary:
			server_rewards.append((raw_rewards[i] as Dictionary).duplicate(true))
		else:
			server_rewards.append({})
	slot_display_modes = [0, 0]
	slot_offsets = [0, 0]
	for m: int in range(player_count):
		if result_code == 0:
			slot_display_modes[m] = 1
		elif result_code > 0 and result_code <= 2:
			slot_display_modes[m] = 2
		elif result_code == 3:
			slot_display_modes[m] = 0
		if m == 0:
			slot_offsets[0] = 0
		elif m == 1:
			slot_offsets[1] = 4
	reward_boxes = []
	for _bi: int in range(REWARD_BOX_COUNT):
		reward_boxes.append({
			"item_id": -1,      # this[0] = -1 (sub_6FC015 0x6FC026)
			"state": 0,         # this[179] = 0 (0x6FC038)
			"flags": 0,         # this[180] = 0 (0x6FC03E)
			"label_a": "",      # this[181..187]
			"label_b": "",      # this[188..194]
			"selected_flag": 0, # this[195] = 0 (0x6FC071)
		})


# @orig_method: 0x006FC884 CGameResultRewardDlg::~CGameResultRewardDlg
# @c_ref: ca_part1.c:619844-619856 (sub_6FC884)
func dispose() -> void:
	server_rewards.clear()
	reward_boxes.clear()
	slot_display_modes = [0, 0]
	slot_offsets = [0, 0]
	is_showing = 0
	close()


# @orig_method: 0x006FC976 CGameResultRewardDlg::OpenRewardDialog
# @c_ref: ca_part1.c:619865-619907 (sub_6FC976)
func open_reward_dialog(p_param_a3: int = 0, p_param_a4: int = 0, p_param_a5: int = 0) -> bool:
	if result_code == -1:
		return false
	is_showing = 1
	display_timer_ms = AUTO_CLOSE_TIMER_MS
	field_59 = 0
	field_60 = 0
	open_param_a4 = p_param_a4
	create({
		"title": DLG_TITLE,
		"param_a3": p_param_a3,
		"param_z_or_id": DLG_PARAM_Z_OR_ID,
		"width": DLG_SIZE.x,
		"height": DLG_SIZE.y,
		"param_a5": p_param_a5,
		"flags": 0x20,
		"mode": 2,
	}, true)
	return true


# @orig_method: 0x006FCA4C CGameResultRewardDlg::SelectByResultCode
# @c_ref: ca_part1.c:619910-619937 (sub_6FCA4C)
func select_by_result_code(s0: String, s1: String, s2: String, s3: String) -> String:
	match result_code:
		0:
			return s0
		1:
			return s1
		2:
			return s2
		3:
			return s3
		_:
			return ""


# @orig_method: 0x006FCACF CGameResultRewardDlg::SelectByPlayerCount
# @c_ref: ca_part1.c:619940-619955 (sub_6FCACF)
func select_by_player_count(s_one: String, s_two: String) -> String:
	if player_count == 1:
		return s_one
	if player_count == 2:
		return s_two
	return ""


# @c_ref: sub_6FD60B (0x6FDDDA..0x6FDE40) -> sub_6FCA4C (result_code 0..3 -> LuckyReward01/02/03/03)
func get_lucky_reward_sprite() -> String:
	return select_by_result_code(
		"Item/LuckyReward01",
		"Item/LuckyReward02",
		"Item/LuckyReward03",
		"Item/LuckyReward03"
	)


# @orig_method: 0x006FCB22 CGameResultRewardDlg::SelectByPlayerSlot
# @c_ref: ca_part1.c:619958-619975 (sub_6FCB22)
func select_by_player_slot(slot_idx: int, s_solo: String, s_p0: String, s_p1: String) -> String:
	if player_count == 1:
		return s_solo
	if player_count == 2:
		if slot_idx == 0:
			return s_p0
		if slot_idx == 1:
			return s_p1
	return ""
