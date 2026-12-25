# @orig_class: CPresentBombBox
# @status: done
class_name PresentBombBox
extends RefCounted

const MAX_REWARDS_PER_TIER: int = 10
const MAX_TIER_INDEX: int = 5
const TOOLTIP_SLOT_COUNT: int = 7

var target_count: int = 0
var unit_minutes: int = 0
var last_tick_ms: int = 0
var ready_count: int = 0
var claimed_count: int = 0
var is_enabled: bool = false
var tooltip_lines: Array[String] = []
var box_active: bool = false
var tier_index: int = -1
var rewards: Array[Dictionary] = []


static func u32(v: int) -> int:
	return v & 0xFFFFFFFF


# @orig_method: 0x00658BF2 CPresentBombBox::CPresentBombBox
func _init() -> void:
	target_count = 0
	unit_minutes = 0
	last_tick_ms = 0
	ready_count = 0
	claimed_count = 0
	is_enabled = false
	tooltip_lines.resize(TOOLTIP_SLOT_COUNT)
	for i: int in range(TOOLTIP_SLOT_COUNT):
		tooltip_lines[i] = ""
	box_active = false
	tier_index = -1
	rewards.clear()


# @orig_method: 0x00657CD1 CPresentBombBox::SetEnabled
func set_enabled(p_enabled: bool) -> void:
	is_enabled = p_enabled


# @orig_method: 0x00657CDD CPresentBombBox::IsActive
func is_active() -> bool:
	return is_enabled and unit_minutes != 0 and target_count != 0


func get_remaining_to_max() -> int:
	return GameObject.s32(target_count - ready_count - claimed_count)


# @orig_method: 0x00658CD9 CPresentBombBox::Setup
func setup(
	p_enabled: bool,
	p_tier_index: int,
	p_target_count: int,
	p_unit_minutes: int,
	elapsed_seconds: int,
	p_claimed_count: int,
	now_ms: int = 0,
	tier_reward_table: Array = []
) -> void:
	set_enabled(p_enabled)
	tier_index = GameObject.s32(p_tier_index)
	target_count = GameObject.s32(p_target_count)
	unit_minutes = GameObject.s32(p_unit_minutes)
	if unit_minutes > 0:
		var completed: int = mini(int(int(elapsed_seconds / 60) / unit_minutes), target_count)
		claimed_count = GameObject.s32(p_claimed_count)
		ready_count = GameObject.s32(completed - claimed_count)
		var rem_sec: int = elapsed_seconds % (60 * unit_minutes)
		last_tick_ms = u32(u32(now_ms) - 1000 * rem_sec)
	else:
		claimed_count = GameObject.s32(p_claimed_count)
		ready_count = 0
		last_tick_ms = u32(now_ms)

	if not is_active():
		claimed_count = target_count
		ready_count = 0
		box_active = false
	else:
		box_active = ready_count > 0

	rewards.clear()
	if tier_index >= 0 and tier_index <= MAX_TIER_INDEX:
		for i: int in range(mini(tier_reward_table.size(), MAX_REWARDS_PER_TIER)):
			var entry: Variant = tier_reward_table[i]
			if entry is Dictionary:
				rewards.append((entry as Dictionary).duplicate())
			else:
				rewards.append({"index": i, "value": entry})
	refresh_tooltip()


# @orig_method: 0x00657D41 CPresentBombBox::RefreshTooltip
func refresh_tooltip() -> String:
	var remaining: int = get_remaining_to_max()
	tooltip_lines[0] = "GlobalUI/Glob_ToolTip"
	tooltip_lines[1] = "tier=%d" % tier_index
	tooltip_lines[2] = "ready=%d" % ready_count
	tooltip_lines[3] = "claimed=%d" % claimed_count
	tooltip_lines[4] = "remaining=%d" % remaining
	return tooltip_lines[0]


# @orig_method: 0x00658E3B CPresentBombBox::MapItemIconCategory (ca_part1.c:487911-487982)
static func map_item_icon_category(item_id: int) -> int:
	match item_id:
		117, 132, 133, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143, 145, 157, 169, 225, 226, 251:
			return 0
		123, 158, 170, 252:
			return 1
		124, 146, 160, 172:
			return 2
		120, 147, 161, 173:
			return 3
		149, 162, 174:
			return 4
		122, 148:
			return 5
		200, 202, 203:
			return 6
		198:
			return 7
		118:
			return 8
		_:
			return -1
