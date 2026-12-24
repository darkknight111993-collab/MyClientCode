# @orig_class: CGONpcGolemMon
# @c_ref: ca_part1.c:sub_763323 (L708319 ctor -> calls CGONpcAttackMon::sub_75AD93), sub_7632A9 (L708275 dtor), sub_7633B9 (L708345 stone/pattern queue)
# @status: done
class_name GONpcGolemMon
extends GONpcAttackMon

# Exact fields initialized to 0 in sub_763323 (this[378..383]):
var pending_stones: Array[GOGolemStone] = []
var stones_thrown: int = 0


# @orig_method: 0x00763323 CGONpcGolemMon::CGONpcGolemMon
# @c_ref: ca_part1.c:sub_763323 (L708319); dtor is sub_7632A9 (L708275).
# HP, Anger, speed, and image come from fx/MapScriptTemplate/MonInfo_* XML via init_from_script_info().
func _init(p_id: int = 0) -> void:
	super._init(p_id)
	npc_type_id = NpcObjectFactory.TYPE_NPC_GOLEM_MON
	monster_name = "GolemMon"
	is_boss = true
	collide_strategy = MiniGolemCollider.new()
	pending_stones = []
	stones_thrown = 0


# @orig_method: 0x007633B9 CGONpcGolemMon::PeekPendingStone
func peek_pending_stone() -> GOGolemStone:
	if pending_stones.is_empty():
		return null
	return pending_stones[0]


# Spawns a GOGolemStone (type 25 in sub_888B94) driven by ActionList / server command (no hardcoded cooldown).
func spawn_golem_stone(target_col: int, target_row: int, fall_ticks: int = 25) -> GOGolemStone:
	stones_thrown += 1
	var stone: GOGolemStone = GOGolemStone.new()
	stone.drop_at_cell(target_col, target_row, fall_ticks)
	pending_stones.append(stone)
	return stone
