# @orig_class: CGOItemBird
# @c_ref: off_C3601C, TD 0x00E2FFC4 (game_screen_matrix.md: 380 B airplane/Santa entity, 8 px/tick, drop -119 px, SFX 70/71/110, game_unknown_08)
# @status: done
class_name GOItemBird
extends GameObject

const ORIG_VTABLE_ADDR: int = 0x00C3601C
const ORIG_RTTI_TD_ADDR: int = 0x00E2FFC4
const ORIG_SIZE_BYTES: int = 380

const SPEED_PX_PER_TICK: int = 8
const DROP_OFFSET_Y_PX: int = -119
const SFX_AIRPLANE_FLY_A: int = 70
const SFX_AIRPLANE_FLY_B: int = 71
const SFX_AIRPLANE_DROP: int = 110
const SANTA_COOLDOWN_MS: int = 2000
const MAX_SANTA_WAVES: int = 10
const TOOLTIP_BIG_SANTA: String = "Etc/BigSantaEventTooltip"
const TOOLTIP_RECT: Rect2i = Rect2i(123, 42, 195, 50)

var is_santa_variant: bool = false
var direction_x: int = 1
var drop_target_x: int = 0
var has_dropped: bool = false
var last_played_sfx_ids: Array[int] = []


# @c_ref: CGOItemBird::CGOItemBird (off_C3601C, 380 B)
func _init(p_start_x: int = 0, p_start_y: int = 120, p_dir_x: int = 1, p_santa: bool = false) -> void:
	super._init()
	pos_x = p_start_x
	pos_y = p_start_y
	direction_x = 1 if p_dir_x >= 0 else -1
	is_santa_variant = p_santa
	drop_target_x = 300
	has_dropped = false
	last_played_sfx_ids = [SFX_AIRPLANE_FLY_B if p_santa else SFX_AIRPLANE_FLY_A]
	set_valid(true)


# @c_ref: CGOItemBird::Step (moves 8 px/tick, drops item at drop_offset -119 px with SFX 110)
func step_flight() -> Dictionary:
	if not is_valid:
		return {"dropped": false}
	pos_x += direction_x * SPEED_PX_PER_TICK
	var dropped_now: bool = false
	if not has_dropped:
		if (direction_x > 0 and pos_x >= drop_target_x) or (direction_x < 0 and pos_x <= drop_target_x):
			has_dropped = true
			dropped_now = true
			last_played_sfx_ids.append(SFX_AIRPLANE_DROP)
	return {
		"dropped": dropped_now,
		"drop_pos": Vector2i(pos_x, pos_y + DROP_OFFSET_Y_PX),
		"sfx_id": SFX_AIRPLANE_DROP if dropped_now else -1,
	}
