# @orig_class: CHiddenCatchBombOperator
# @status: done
class_name HiddenCatchBombOperator
extends RefCounted

const MAX_BOMBS: int = 16
const DEFAULT_FUSE_DURATION_MS: float = 3000.0

var bombs: Array[HiddenCatchBomb] = []
var fuse_start_ms: Array[int] = []
var local_side: int = 0
var selected_slot: int = 0
var fuse_duration_ms: float = DEFAULT_FUSE_DURATION_MS

var emitted_explosions: Array[Dictionary] = []
var emitted_competition_events: Array[Dictionary] = []


static func u32(v: int) -> int:
	return v & 0xFFFFFFFF


# @orig_method: 0x0043F160 CHiddenCatchBombOperator::CHiddenCatchBombOperator
func _init(now_ms: int = 0) -> void:
	bombs.clear()
	fuse_start_ms.clear()
	for _i: int in range(MAX_BOMBS):
		bombs.append(HiddenCatchBomb.new())
		fuse_start_ms.append(u32(now_ms))
	local_side = 0
	selected_slot = 0


# @orig_method: 0x0043F51A CHiddenCatchBombOperator::ValidateIndex
static func validate_index(idx: int) -> bool:
	return idx >= 0 and idx < MAX_BOMBS


# @orig_method: 0x0043EBEA CHiddenCatchBombOperator::ClearSlot
func clear_slot(idx: int, now_ms: int = 0) -> bool:
	if not validate_index(idx):
		return false
	bombs[idx].set_active_slot(false)
	bombs[idx].set_pos(0, 0)
	fuse_start_ms[idx] = u32(now_ms)
	return true


# @orig_method: 0x0043EB1B CHiddenCatchBombOperator::SpawnExplodeEffect
func spawn_explode_effect(idx: int, mode: int = 0) -> bool:
	if not validate_index(idx):
		return false
	var bomb: HiddenCatchBomb = bombs[idx]
	var should_spawn: bool = true
	if mode == 0:
		should_spawn = (bomb.get_side_index() == local_side)
	elif mode == 3:
		should_spawn = (idx == selected_slot)
	if not should_spawn:
		return false
	emitted_explosions.append({
		"slot": idx,
		"side_index": bomb.get_side_index(),
		"pos_x": bomb.pos_x,
		"pos_y": bomb.pos_y,
		"mode": mode,
	})
	return true


# @orig_method: 0x0043F36E CHiddenCatchBombOperator::Update
func update(now_ms: int, mode: int = 0) -> int:
	var detonated_count: int = 0
	var cur_ms: int = u32(now_ms)
	for i: int in range(MAX_BOMBS):
		var bomb: HiddenCatchBomb = bombs[i]
		if not bomb.is_active_slot():
			continue
		var elapsed: int = (cur_ms - fuse_start_ms[i]) & 0xFFFFFFFF
		if float(elapsed) >= fuse_duration_ms:
			var bx: int = bomb.pos_x
			var by: int = bomb.pos_y
			spawn_explode_effect(i, mode)
			clear_slot(i, cur_ms)
			if i == selected_slot:
				emitted_competition_events.append({
					"event_code": 4,
					"slot": i,
					"pos_x": bx,
					"pos_y": by,
				})
			detonated_count += 1
	return detonated_count
