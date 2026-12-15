# @orig_class: CGOSealBomb
# @status: done
class_name GOSealBomb
extends GameObject

const TILE_SIZE: int = 40
const SPAWN_ALTITUDE_OFFSET: int = 200

var sync_type: int = 9
var sync_id: int = -1
var sync_flags: int = 0
var target_x: int = -1
var target_y: int = -1
var fall_speed: int = 0
var shadow_template: String = "Shadow/Shadow"
var power: int = 1
var owner_id: int = 0

var is_remote_mirror: bool = false
var has_pending_sync: bool = false
var emitted_explosions: Array[Dictionary] = []
var emitted_sync_removals: Array[Dictionary] = []

var _explosion_cb: Callable = Callable()


# @orig_method: 0x00769AE4 CGOSealBomb::CGOSealBomb
func _init() -> void:
	sync_type = 9
	sync_id = -1
	sync_flags = 0
	target_x = -1
	target_y = -1
	fall_speed = 0
	shadow_template = "Shadow/Shadow"
	power = 1
	owner_id = 0
	is_remote_mirror = false
	has_pending_sync = false
	emitted_explosions.clear()
	emitted_sync_removals.clear()
	bind_template("Game/MonSealBomb", -1, [])
	set_state_and_reset(0)


func set_explosion_callback(cb: Callable) -> void:
	_explosion_cb = cb


# @orig_method: 0x00769B75 CGOSealBomb::SpawnFromPacket
func spawn_from_packet(
	p_target_x: int,
	p_target_y: int,
	p_power: int = 1,
	p_owner_id: int = 0,
	p_sync_id: int = -1
) -> void:
	target_x = s32(p_target_x)
	target_y = s32(p_target_y)
	power = s32(p_power)
	owner_id = s32(p_owner_id)
	sync_id = s32(p_sync_id)
	fall_speed = 0
	shadow_template = "Shadow/Shadow"
	set_pos(target_x, s32(target_y - SPAWN_ALTITUDE_OFFSET))
	set_state_and_reset(0)
	set_valid(true)
	sync_last_update_pos()


# @orig_method: 0x00769A7B CGOSealBomb::Render
func get_render_info() -> Dictionary:
	return {
		"visible": is_valid,
		"pos": Vector2i(pos_x, pos_y),
		"shadow_template": shadow_template,
		"shadow_pos": Vector2i(pos_x, target_y),
	}


# @orig_method: 0x00769BE0 CGOSealBomb::Tick
func step_anim() -> int:
	var anim_res: int = super.step_anim()
	if not is_valid:
		return anim_res
	if state == 0:
		if pos_y >= target_y:
			set_state_and_reset(1)
			set_pos(target_x, target_y)
			if not is_remote_mirror:
				var col: int = int((target_x + 20) / TILE_SIZE)
				var row: int = int((target_y - 20) / TILE_SIZE)
				emitted_explosions.append({
					"sync_id": sync_id,
					"col": col,
					"row": row,
					"power": power,
					"owner_id": owner_id,
				})
				if _explosion_cb.is_valid():
					_explosion_cb.call(sync_id, col, row, power, owner_id)
		else:
			fall_speed = s32(fall_speed + 1)
			set_pos(target_x, s32(pos_y + fall_speed))
	elif state == 1 and anim_res == 2 and not has_pending_sync:
		if not is_remote_mirror:
			emitted_sync_removals.append({"sync_id": sync_id, "flag": 1})
		set_valid(false)
	return anim_res
