# @orig_class: CGOTileStaticLucci
# @status: done
class_name GOTileStaticLucci
extends GOTileStatic

const LOOT_TABLE_SIZE: int = 100
const PACKET_LUCCI_DROP: int = 144
const SFX_LUCCI_DROP: int = 146

var lucci_ready_flag: int = 1
var return_state: int = 0
var loot_table: Array[int] = []
var has_lucci_drop: bool = false

var emitted_sounds: Array[int] = []
var emitted_packets: Array[Dictionary] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


# @orig_method: 0x00752606 CGOTileStaticLucci::CGOTileStaticLucci
func _init() -> void:
	super._init()
	lucci_ready_flag = 1
	return_state = 0
	has_lucci_drop = false
	loot_table.resize(LOOT_TABLE_SIZE)
	loot_table.fill(AssetEnums.EItemCode.ITEM_COIN_BRONZE)


# @orig_method: 0x007526F2 CGOTileStaticLucci::SetStateAndReset
func set_state_and_reset(new_state: int) -> int:
	lucci_ready_flag = 1
	return super.set_state_and_reset(new_state)


# @orig_method: 0x007526AC CGOTileStaticLucci::StepAnim
func step_anim() -> int:
	var ret: int = step_fixed_anim()
	if ret == 2:
		if has_lucci_drop and get_state() == 2:
			set_state_and_reset(1)
		elif lucci_ready_flag == 0:
			set_state_and_reset(return_state)
	return ret


# @orig_method: 0x00752743 CGOTileStaticLucci::BuildLootTable
func build_loot_table(
	bronze_cnt: int,
	silver_cnt: int,
	gold_cnt: int,
	bronze_id: int = AssetEnums.EItemCode.ITEM_COIN_BRONZE,
	silver_id: int = AssetEnums.EItemCode.ITEM_COIN_SILVER,
	gold_id: int = AssetEnums.EItemCode.ITEM_COIN_GOLD
) -> void:
	if loot_table.size() != LOOT_TABLE_SIZE:
		loot_table.resize(LOOT_TABLE_SIZE)
	loot_table.fill(bronze_id)
	var c0: int = clampi(bronze_cnt, 0, LOOT_TABLE_SIZE)
	for i in range(c0):
		loot_table[i] = bronze_id
	var c1: int = clampi(c0 + maxi(silver_cnt, 0), 0, LOOT_TABLE_SIZE)
	for i in range(c0, c1):
		loot_table[i] = silver_id
	var c2: int = clampi(c1 + maxi(gold_cnt, 0), 0, LOOT_TABLE_SIZE)
	for i in range(c1, c2):
		loot_table[i] = gold_id


# @orig_method: 0x00752705 CGOTileStaticLucci::RollLucciItemId
func roll_lucci_item_id(roll_index: int = -1) -> int:
	if loot_table.is_empty():
		return AssetEnums.EItemCode.ITEM_COIN_BRONZE
	var idx: int = (roll_index % LOOT_TABLE_SIZE) if roll_index >= 0 else (_rng.randi() % LOOT_TABLE_SIZE)
	return loot_table[idx]


# @orig_method: 0x00752827 CGOTileStaticLucci::InitLucci
func init_lucci(
	ctx: Variant,
	tpl_name: String,
	row: int,
	col: int,
	param_b: int = 0,
	param_a: int = 0,
	states: Array = [],
	p_tile_info: Dictionary = {}
) -> void:
	init_static_tile(ctx, tpl_name, row, col, param_b, param_a, states, p_tile_info)
	lucci_ready_flag = 1
	has_lucci_drop = int(p_tile_info.get("has_lucci_drop", p_tile_info.get("u8_24", 0))) == 1
	if has_lucci_drop:
		set_state_and_reset(0)
		build_loot_table(
			int(p_tile_info.get("bronze_cnt", 0)),
			int(p_tile_info.get("silver_cnt", 0)),
			int(p_tile_info.get("gold_cnt", 0))
		)


# @orig_method: 0x007528A6 CGOTileStaticLucci::TriggerLucciDrop
func trigger_lucci_drop(
	is_host: bool = true,
	spawn_cells: Array[Vector2i] = [],
	roll_index: int = -1
) -> int:
	if not has_lucci_drop or get_state() != 1:
		return -1
	set_state_and_reset(2)
	var item_id: int = roll_lucci_item_id(roll_index)
	if is_host:
		emitted_packets.append({
			"packet_id": PACKET_LUCCI_DROP,
			"item_id": item_id,
			"pos_x": pos_x,
			"pos_y": pos_y,
			"spawn_cells": spawn_cells,
		})
	emitted_sounds.append(SFX_LUCCI_DROP)
	return item_id
