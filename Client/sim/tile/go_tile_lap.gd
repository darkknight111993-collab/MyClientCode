# @orig_class: CGOTileLap
# @status: done
class_name GOTileLap
extends GOTileGround

var slot_count_0: int = 0
var slot_count_1: int = 0
var lap_mask: int = 0
var lap_mode: int = -2


# @orig_method: 0x005C0424 CGOTileLap::CGOTileLap
func _init() -> void:
	super._init()
	slot_count_0 = 0
	slot_count_1 = 0
	lap_mask = 0
	lap_mode = -2


# @orig_method: 0x005C049F CGOTileLap::StepAnim
func step_anim() -> int:
	var ret: int = super.step_anim()
	if ret == 2:
		var st: int = get_state()
		if st == 4 or st == 9:
			set_state_and_reset(lap_mask)
	return ret


# @orig_method: 0x005C04D9 CGOTileLap::TriggerSlot
func trigger_slot(slot: int) -> void:
	var slot_u32: int = u32(slot)
	if slot_u32 > 1:
		return
	lap_mask = s32(lap_mask | (1 << slot_u32))
	var count: int = 0
	if slot_u32 == 0:
		slot_count_0 = s32(slot_count_0 + 1)
		count = slot_count_0
	else:
		slot_count_1 = s32(slot_count_1 + 1)
		count = slot_count_1
	if count <= 1 or lap_mode != 0:
		set_state_and_reset(lap_mask)
	else:
		set_state_and_reset(lap_mask + 5)


# @orig_method: 0x005C0525 CGOTileLap::ClearSlot
func clear_slot(slot: int) -> void:
	var slot_u8: int = u8(slot)
	lap_mask = s32(lap_mask & ~(1 << slot_u8))
	set_state_and_reset(4)


# @orig_method: 0x005C056E CGOTileLap::ResetSlot
func reset_slot(slot: int) -> void:
	var slot_u8: int = u8(slot)
	lap_mask = s32(lap_mask & ~(1 << slot_u8))
	var st: int = get_state()
	if st < 6 or st > 8:
		set_state_and_reset(4)
	else:
		set_state_and_reset(9)
	emitted_sounds.append(AssetEnums.ESoundId.SOUND_SMALL_BIRD)



# @orig_method: 0x005C05BF CGOTileLap::InitLap
func init_lap(
	ctx: Variant,
	tpl_name: String,
	row: int,
	col: int,
	param_b: int = 0,
	param_a: int = 0,
	states: Array = [],
	p_tile_info: Dictionary = {}
) -> void:
	init_ground(ctx, tpl_name, row, col, param_b, param_a, states, p_tile_info)
	slot_count_0 = 0
	slot_count_1 = 0
	lap_mask = 0
	if p_tile_info.has("lap_mode"):
		lap_mode = s16(int(p_tile_info["lap_mode"]))
	elif p_tile_info.has("extra_s16"):
		lap_mode = s16(int(p_tile_info["extra_s16"]))
	else:
		lap_mode = -2
