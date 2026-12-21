# @orig_class: IAIAbleObject
# @c_ref: game_screen_matrix.md (game_unknown_11: CAIBattleComponent vtable+196 sub_785BB2, vtable+20 sub_784954->7860CC->7929E9, action bitmask)
# @status: done
class_name IAIAbleObject
extends RefCounted

# Resolved game_unknown_11: CAIBattleComponent AI vtable slots & tick call chain
const VTABLE_196_BIND_AI_PLAYERS_ADDR: int = 0x00785BB2
const VTABLE_20_TICK_UPDATE_ADDR: int = 0x00784954
const AI_TICK_CHAIN: Array[String] = ["sub_784954", "sub_7860CC", "sub_7929E9"]

# Verified .rdata vtable addresses (AnalizeVNClient/ca_unpacked.exe)
const VTABLE_PURE_ADDR: int = 0x00C33AEC
const VTABLE_BOMBER_ADDR: int = 0x00C34834
const VTABLE_AI_BATTLE_BOMBER_ADDR: int = 0x00C60254
const VTABLE_TUTORIAL_BOMBER_ADDR: int = 0x00C613AC
const VTABLE_AI_NPC_BASIC_MON_ADDR: int = 0x00C5B0B4
const VTABLE_ZZOLMAN_AI_MONSTER_ADDR: int = 0x00C65EA4

# Verified .rdata constants (dbl_C33EF8, dbl_C25DE0)
const TICK_DURATION_MS: float = 33.33333206176758
const TILE_WIDTH_PX: float = 40.0

# Resolved AI action bitmask flags
const ACTION_MASK_DIR: int = 0x000F         # direction nibble (1..4 -> 0..3; 0 = stop)
const ACTION_FLAG_BOMB: int = 0x0010        # place bomb (CAIGoalBomb)
const ACTION_FLAG_VTABLE_116: int = 0x0020  # special item / vtable+116
const ACTION_FLAG_VTABLE_16: int = 0x1000   # provocation / emote / vtable+16 (CAIGoalProvocation)
const ACTION_FLAG_LOCK: int = 0x2000        # action lock bit (CAIGoalMoveOneDir)


# @orig_method: 0x00594E2C IAIAbleObject::GetTicksPerTile (also 0x007578CE)
static func calc_ticks_per_tile(speed: int) -> int:
	if speed <= 0:
		return 0
	var v2_buf := PackedFloat32Array([float(speed) / TICK_DURATION_MS])
	var v2: float = v2_buf[0]
	if v2 <= 0.0:
		return 0
	return int(TILE_WIDTH_PX / v2)


# @c_ref: sub_7929E9 (decode CAIBattleComponent action bitmask)
static func decode_ai_action_bits(action_mask: int) -> Dictionary:
	return {
		"dir_bits": action_mask & ACTION_MASK_DIR,
		"place_bomb": (action_mask & ACTION_FLAG_BOMB) != 0,
		"trigger_vtable_116": (action_mask & ACTION_FLAG_VTABLE_116) != 0,
		"trigger_vtable_16": (action_mask & ACTION_FLAG_VTABLE_16) != 0,
		"locked": (action_mask & ACTION_FLAG_LOCK) != 0,
	}


func get_ai_tile() -> Vector2i:
	return Vector2i.ZERO


func is_ai_targetable() -> bool:
	return true


# ===== 44-slot IAIAbleObject vtable interface stubs (vt+0..vt+172) =====

# vt+0
func dispose() -> void:
	pass


# vt+4
func start_move() -> void:
	pass


# vt+8
func stop_move() -> void:
	pass


# vt+12
func move_dir(_dir: int) -> void:
	pass


# vt+16
func do_provocation() -> void:
	pass


# vt+20
func sync_move() -> void:
	pass


# vt+24
func place_bomb() -> int:
	return -1


# vt+28
# @orig_method: 0x005A01B2 IAIAbleObject::GetGridX
func get_grid_x() -> int:
	return 0


# vt+32
# @orig_method: 0x005A01A0 IAIAbleObject::GetGridY
func get_grid_y() -> int:
	return 0


# vt+36
func get_bomb_power() -> int:
	return 0


# vt+40
func get_player_id() -> int:
	return -1


# vt+44
func get_equipped_slot_item_count() -> int:
	return 0


# vt+48
func get_special_item_count(_attr: int = 0) -> int:
	return 0


# vt+52
func get_max_speed() -> int:
	return 0


# vt+56
func get_current_speed(_flag: int = 0) -> int:
	return 0


# vt+60
func get_equipped_active_item_type() -> int:
	return -1


# vt+64
func get_bubble_escape_threshold() -> int:
	return 0


# vt+68
func get_trap_time_a() -> int:
	return 0


# vt+72
func get_trap_time_b() -> int:
	return 0


# vt+76
func get_npc_id() -> int:
	return -1


# vt+80
func get_invuln_remain_a() -> int:
	return 0


# vt+84
func get_invuln_remain_b() -> int:
	return 0


# vt+88
# @orig_method: 0x00594E2C IAIAbleObject::GetTicksPerTile
func get_ticks_per_tile() -> int:
	return calc_ticks_per_tile(get_current_speed(0))


# vt+92
# @orig_method: 0x00594B2D IAIAbleObject::GetFeetHitboxRect
func get_feet_hitbox_rect() -> Rect2i:
	return Rect2i()


# vt+96
# @orig_method: 0x00594881 IAIAbleObject::GetCenterPos
func get_center_pos() -> Vector2i:
	return Vector2i.ZERO


# vt+100
func get_grid_pos() -> Vector2i:
	return Vector2i.ZERO


# vt+104
func get_screen_draw_pos() -> Vector2i:
	return Vector2i.ZERO


# vt+108
func get_world_pos() -> Vector2i:
	return Vector2i.ZERO


# vt+112
func has_equipped_active_item() -> bool:
	return false


# vt+116
func do_secondary_action() -> void:
	pass


# vt+120
func use_special_item(_slot: int = 0, _attr: int = 0) -> bool:
	return false


# vt+124
func is_pending_event_5() -> bool:
	return false


# vt+128
func is_item_pickup_disabled() -> bool:
	return false


# vt+132
func is_invincible_or_protected(_arg: int = 0) -> bool:
	return false


# vt+136
# @orig_method: 0x00594876 IAIAbleObject::IsAlive
func is_alive() -> bool:
	return false


# vt+140
# @orig_method: 0x00599CAA CGOBomber::GetBomberAttrB8 (also 0x00757995)
func get_bomber_attr_b8() -> int:
	return 0


# vt+144
# @orig_method: 0x00599726 CGOBomber::IsState70NoMount580 (also 0x00757998)
func is_state_70_no_mount_580() -> bool:
	return false


# vt+148
func is_cannot_move_or_provoke() -> bool:
	return false


# vt+152
func is_trapped_in_bubble() -> bool:
	return false


# vt+156
func is_dead_or_disabled() -> bool:
	return false


# vt+160
func get_ai_level() -> int:
	return 0


# vt+164
# @orig_method: 0x0059C2B2 IAIAbleObject::CheckItemPickup (also 0x005B12D8, 0x00758CD3)
func check_item_pickup() -> bool:
	return false


# vt+168
# @orig_method: 0x0041E601 IAIAbleObject::OnPushBlockTick (also 0x00758E88)
func on_push_block_tick() -> void:
	pass


# vt+172
# @orig_method: 0x0041E602 IAIAbleObject::CanPickItem (also 0x00757F48)
func can_pick_item(_item_id: int = -1) -> bool:
	return true
