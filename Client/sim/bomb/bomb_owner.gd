# @orig_class: CBombOwner
# @status: done
class_name BombOwner
extends IGridBaseBombUseAbleObject

const SFX_BOMB_PLACE_DEFAULT: int = AssetEnums.ESoundId.SOUND_DRAW # 9
const SFX_BOMB_PLACE_RPG: int = 334
const SFX_BOMB_PLACE_SPRINKLER: int = 355

var owner_slot: int = 0
var bomb_deco_id: int = 1
var aux_flag_a: int = 0
var owner_flags: int = 0
var aux_flag_b: int = 0
var stage: RefCounted = null
var map_grid: TileGrid = null
var deco_man: BombDecoMan = null

var bomb_pool: Array = []
var active_cap: int = 0
var stage_limit: int = 20
var place_param: int = 0
var active_placed: int = 0
var extra_flag_24: int = 0

var cur_bombs: int = 1
var max_bombs: int = 1
var cur_power: int = 1
var max_power: int = 1
var default_fuse: int = 14
var cooldown_timer: int = -1

var owner_id: int = 0
var owner_type: int = 0
var grid_row: int = 0
var grid_col: int = 0
var special_flag: bool = false
var hit_rect: Rect2i = Rect2i()
var emitted_sounds: Array[int] = []


static func _s32(v: int) -> int:
	var x: int = v & 0xFFFFFFFF
	return x - 0x100000000 if x >= 0x80000000 else x


# @orig_method: 0x00579BFF CBombOwner::CBombOwner
func _init(p_stage: RefCounted = null) -> void:
	stage = p_stage
	owner_slot = 0
	bomb_deco_id = 1
	aux_flag_a = 0
	owner_flags = 0
	aux_flag_b = 0
	bomb_pool.clear()
	active_cap = 0
	stage_limit = 20
	if stage != null and stage.has_method("get_bomb_limit"):
		stage_limit = int(stage.call("get_bomb_limit"))
	place_param = 0
	active_placed = 0
	extra_flag_24 = 0
	cur_bombs = 1
	max_bombs = 1
	cur_power = 1
	max_power = 1
	default_fuse = 14
	cooldown_timer = -1
	owner_id = 0
	owner_type = 0
	grid_row = 0
	grid_col = 0
	special_flag = false
	hit_rect = Rect2i()
	emitted_sounds.clear()


func _create_pool_bomb() -> GOBomb:
	return GOBomb.new()


# @orig_method: 0x00577AD6 CBombOwner::AllocateBombPool
func allocate_bomb_pool(pool_size: int) -> void:
	free_bomb_pool()
	var count: int = maxi(0, pool_size)
	for _i in range(count):
		var b: GOBomb = _create_pool_bomb()
		b.set_stage(stage)
		b.set_map_grid(map_grid)
		b.bomb_owner_ref = self
		b.bind_template("Bomb/BasicBomb", -1, [])
		bomb_pool.append(b)
	active_cap = count


# @orig_method: 0x00577B50 CBombOwner::FreeBombPool
func free_bomb_pool() -> void:
	bomb_pool.clear()
	active_cap = 0


# @orig_method: 0x00577B96 CBombOwner::GetBombPool
func get_bomb_pool() -> Array:
	return bomb_pool


func get_bomb_slot(idx: int) -> Variant:
	if idx < 0 or idx >= bomb_pool.size():
		return null
	return bomb_pool[idx]


func get_grid_pos() -> Vector2i:
	return Vector2i(grid_col, grid_row)


func is_special_flag() -> bool:
	return special_flag


func get_owner_id() -> int:
	return owner_id


func get_owner_type() -> int:
	return owner_type


func get_active_bombs() -> int:
	var live_count: int = 0
	for item in bomb_pool:
		var b := item as GOBomb
		if b != null and (b.is_valid or b.is_exploding_or_pending()):
			live_count += 1
	return maxi(live_count, active_placed) if bomb_pool.is_empty() else live_count


func get_max_bombs() -> int:
	return cur_bombs


# @orig_method: 0x005785B1 CBombOwner::ResetAllBombs
func reset_bombs(bomb_type: int = 0) -> void:
	active_placed = 0
	place_param = 0
	for item in bomb_pool:
		var b := item as GOBomb
		if b != null:
			b.reset_bomb(bomb_type)


# @orig_method: 0x005787AE CBombOwner::SetBombStats
func set_bomb_stats(cur_count: int, max_count: int, p_cur_power: int, p_max_power: int) -> void:
	max_bombs = _s32(max_count)
	cur_bombs = mini(_s32(cur_count), max_bombs)
	max_power = _s32(p_max_power)
	cur_power = mini(_s32(p_cur_power), max_power)


# @orig_method: 0x00578DD5 CBombOwner::HasActiveCooldown
func has_active_cooldown() -> bool:
	return cooldown_timer >= 0


# @orig_method: 0x0057AE0A CBombOwner::HitTest
func hit_test(px: int, py: int) -> bool:
	return hit_rect.has_point(Vector2i(px, py))


func can_place_bomb(_row: int = 0, _col: int = 0) -> bool:
	if has_active_cooldown():
		return false
	return get_active_bombs() < cur_bombs


# @orig_method: 0x00578A16 CBombOwner::FindAndFillFreeBombSlot
func find_and_fill_free_bomb_slot(row: int, col: int, bomb_type: int = 0, flags_override: int = -1) -> Dictionary:
	var limit: int = mini(active_cap, bomb_pool.size()) if active_cap > 0 else bomb_pool.size()
	for i in range(limit):
		var b := bomb_pool[i] as GOBomb
		if b == null:
			continue
		if not b.is_valid and not b.is_exploding_or_pending():
			var flags: int = flags_override
			if flags < 0:
				flags = 24 if is_special_flag() else 0
				if bomb_type == 2:
					flags |= 4
				if extra_flag_24 == 1:
					flags |= 0x20
			var desc: Dictionary = {
				"owner_slot": owner_slot,
				"power": cur_power,
				"sub_power": max_power,
				"row": row,
				"col": col,
				"bomb_type": bomb_type,
				"deco_id": bomb_deco_id,
				"flags": flags,
				"fuse": default_fuse,
			}
			return {"bomb": b, "desc": desc}
	return {}


# @orig_method: 0x00579B97 CBombOwner::ActivateBomb
func activate_bomb(bomb: GOBomb, desc: Dictionary) -> void:
	if bomb == null:
		return
	bomb.spawn_init(desc, map_grid, deco_man)
	active_placed = _s32(active_placed + 1)


# @orig_method: 0x005781AA CBombOwner::PlayPlaceSfx
func play_place_sfx(bomb_type: int = 0) -> int:
	if owner_id < 0:
		return -1
	var sfx_id: int = SFX_BOMB_PLACE_DEFAULT
	if bomb_type == 9:
		sfx_id = SFX_BOMB_PLACE_RPG
	elif bomb_type == 16:
		sfx_id = SFX_BOMB_PLACE_SPRINKLER
	emitted_sounds.append(sfx_id)
	return sfx_id


# @orig_method: 0x00579DC0 CBombOwner::TryPlaceBomb
func try_place_bomb(row: int, col: int, bomb_type: int = 0, flags_override: int = -1) -> GOBomb:
	if not can_place_bomb(row, col):
		return null
	var slot: Dictionary = find_and_fill_free_bomb_slot(row, col, bomb_type, flags_override)
	if slot.is_empty():
		return null
	var bomb: GOBomb = slot["bomb"] as GOBomb
	var desc: Dictionary = slot["desc"] as Dictionary
	activate_bomb(bomb, desc)
	play_place_sfx(bomb_type)
	return bomb


func spawn_bomb(row: int, col: int, bomb_type: int = 0, flags_override: int = -1) -> Variant:
	return try_place_bomb(row, col, bomb_type, flags_override)
