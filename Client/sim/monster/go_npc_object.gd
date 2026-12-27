# @orig_class: CGONpcObject
# @c_ref: ca_part1.c:sub_5B9646 (L365711 ctor: this[73]=5, collisionAttr=1), sub_5B9580 (L365668 dtor), sub_5B97A8 (L365762 init from SStageClearScriptObjectInfo), sub_75D02A (L703336 collision rect), sub_75DA28 (L703869 walk state 2..5 movement)
# @status: done
class_name GONpcObject
extends GOMonster

const DEFAULT_NPC_SPEED: float = 5.0 # sub_5B9646 L365721: this[73] = 5
const BOSS_STATE_LOCK_IN: int = 32   # Game/BigMonster objecttable.json: 32 LockIn -> Monster/BM00_Locking

var npc_id: int = 0
var npc_type_id: int = 0
var monster_name: String = ""
var is_boss: bool = false
var move_dir: int = GOBomberBase.DIR_DOWN
var move_accum_px: float = 0.0
var skill_cooldown_ticks: int = 0

# Embedded CScriptObject (at +184 / this[46] in CGONpcObject)
var script_obj: ScriptObject = null
var script_info: StageClearScriptObjectInfo = null

# Embedded CNpcCollisionChecker (created in CGONpcBasicMon::sub_75F186 L705048 -> sub_953D7A)
var collision_checker: NpcCollisionChecker = null

# Fields populated from SStageClearScriptObjectInfo in CGONpcObject::sub_5B97A8 (L365762)
# Ctor defaults from sub_5B9646 L365738-365741: collision_user/bomb/flames = 1, collision_solid = 0
var chat_pos: Vector2i = Vector2i.ZERO
var collision_user: int = 1
var collision_bomb: int = 1
var collision_flames: int = 1
var collision_solid: int = 0
var collision_size: Vector2i = Vector2i.ZERO
var collision_base: Vector2i = Vector2i.ZERO
var center_base: Vector2i = Vector2i.ZERO
var lucci: int = 0
var object_class: int = -1

# Stats populated by CGONpcBasicMon::sub_75EF83 (L704979) from MonInfo_* XML
var anger_hp: int = 0
var gage_bar: bool = false
var gage_bar_pos: Vector2i = Vector2i.ZERO
var gage_bar_width: int = 0
var gage_bar_sprite: String = ""
var damage: int = 1
var damage_show: int = 0
var no_damage_delay: int = 0
var no_influence_game: bool = false
var damage_interval_ticks: int = 0
var damage_cooldown_ticks: int = 0
var die_reward_item_prob: int = 0
var die_reward_lucci: int = 0
var die_drop_item_table: int = 0
var listen_class: Array[int] = []
var last_addon_event: Vector2i = Vector2i.ZERO
# Cell history matching CGONpcBasicMon::this[321..324] updated by sub_75CF77 (ca_part1.c:L703291-703308)
var recorded_grid_cell: Vector2i = Vector2i.ZERO
var prev_grid_cell: Vector2i = Vector2i(-1, 0)

var collide_strategy: NpcCollideStrategy = null
var chase_handler: PatternHandlerMonChase = null


# @orig_method: 0x005B9646 CGONpcObject::CGONpcObject
# @c_ref: ca_part1.c:sub_5B9646 (L365711-365750): this[73] = 5, this[142..145] = 1
func _init(p_id: int = 0, p_name: String = "", p_max_hp: int = 0, p_speed: float = DEFAULT_NPC_SPEED, p_boss: bool = false) -> void:
	npc_id = p_id
	npc_type_id = 0
	monster_name = p_name
	max_hp = maxi(p_max_hp, 0)
	hp = max_hp
	move_speed = maxf(p_speed, 0.0)
	is_boss = p_boss
	ai_state = 0
	move_dir = GOBomberBase.DIR_DOWN
	move_accum_px = 0.0
	skill_cooldown_ticks = 0
	script_obj = ScriptObject.new(self)
	script_info = null
	collision_user = 1
	collision_bomb = 1
	collision_flames = 1
	collision_solid = 0
	collision_size = Vector2i.ZERO
	collision_base = Vector2i.ZERO
	center_base = Vector2i.ZERO
	anger_hp = 0
	gage_bar = false
	gage_bar_pos = Vector2i.ZERO
	gage_bar_width = 0
	gage_bar_sprite = ""
	damage = 1
	damage_show = 0
	no_damage_delay = 0
	no_influence_game = false
	damage_interval_ticks = 0
	damage_cooldown_ticks = 0
	die_reward_item_prob = 0
	die_reward_lucci = 0
	die_drop_item_table = 0
	listen_class = []
	last_addon_event = Vector2i.ZERO
	recorded_grid_cell = Vector2i.ZERO
	prev_grid_cell = Vector2i(-1, 0)
	collision_checker = NpcCollisionChecker.new(self)
	collide_strategy = NpcCollideStrategyFactory.create_for_basic_mon(self)
	collision_checker.add_strategy(collide_strategy)
	chase_handler = PatternHandlerMonChase.new(7, 8)


# Registers a subclass CNpcCollideStrategy on top of the collision checker stack (sub_953BFF).
func register_collide_strategy(strategy: NpcCollideStrategy) -> void:
	if strategy == null:
		return
	strategy.owner_npc = self
	collide_strategy = strategy
	if collision_checker == null:
		collision_checker = NpcCollisionChecker.new(self)
	collision_checker.add_strategy(strategy)


# @orig_method: 0x005B97A8 CGONpcObject::InitFromScriptInfo
# @c_ref: ca_part1.c:sub_5B97A8 (L365762) & sub_75EF83 (L704989 sub_5B8FF3 state=10):
# binds CScriptObject (sub_7E0C26), copies image/chatPos/collisionAttr/collisionSolid/lucci/class/
# collisionSize/collisionBase/centerBase, sets pixel pos (a3[42], a3[43]), initializes state=10 and cell history.
func init_from_script_info(game_context: Variant, info: StageClearScriptObjectInfo, current_tick: int = 0) -> void:
	if info == null:
		return
	script_info = info
	if info.object_type > 0:
		npc_type_id = info.object_type
	if not info.object_type_name.is_empty():
		monster_name = info.object_type_name
	chat_pos = info.chat_pos
	collision_user = info.collision_user
	collision_bomb = info.collision_bomb
	collision_flames = info.collision_flames
	collision_solid = info.collision_solid
	collision_size = info.collision_size
	collision_base = info.collision_base
	center_base = info.center_base
	lucci = info.lucci
	object_class = info.object_class
	set_pos(info.pixel_pos.x, info.pixel_pos.y)
	sync_last_update_pos()
	reset_cell_history()
	if not info.image.is_empty():
		bind_template(info.image, -1, [])
	# L704989: sub_5B8FF3(this, a2, 10) initializes monster to Ready/Idle (10) so state >= 2 is controllable
	set_state_and_reset(10)
	set_valid(not info.hide)
	sync_last_update_pos()
	# Dispatch CScriptObject::InitFromScriptInfo (sub_7E0C26) AFTER position & base attrs are copied
	if script_obj != null:
		script_obj.init_from_script_info(game_context, info, current_tick)


# @orig_method: 0x0075D02A CGONpcBasicMon::GetCollisionRect
# @c_ref: ca_part1.c:sub_75D02A (L703336-703354):
# left = pos_x + collisionBase.x
# top  = pos_y - collisionBase.y - collisionSize.y
# w    = collisionSize.x, h = collisionSize.y
# When collisionSize is unset (0,0) on a non-XML / sprite-bounded NPC, falls back to 1-tile bounds (pos_x, pos_y - 39, 40, 40).
func get_collision_rect() -> Rect2i:
	if collision_size.x > 0 and collision_size.y > 0:
		return Rect2i(
			pos_x + collision_base.x,
			pos_y - collision_base.y - collision_size.y,
			collision_size.x,
			collision_size.y
		)
	return Rect2i(pos_x, pos_y - 39, 40, 40)


func spawn_at_cell(col: int, row: int) -> void:
	var anchor: Vector2i = TileGrid.grid_to_pixel_anchor(col, row)
	set_pos(anchor.x, anchor.y)
	hp = max_hp
	damage_cooldown_ticks = 0
	set_valid(true)
	sync_last_update_pos()
	reset_cell_history()
	set_state_and_reset(9) # 09 Stop Down


# @orig_method: 0x0044AFC4 CGONpcObject::GetCenterPos / 0x005B8F7D / 0x005B8FB4
# @c_ref: ca_part1.c:sub_5B8F7D (L365270-365283), sub_5B8FB4 (L365286-365297), sub_44AFC4 (L60755-60768)
# If center_base is specified (non-zero), returns (pos_x + center_base.x, pos_y - center_base.y).
# Otherwise returns default 40x40 feet-box center (pos_x + 20, pos_y - 20).
func get_center_pos() -> Vector2i:
	if center_base != Vector2i.ZERO:
		return Vector2i(pos_x + center_base.x, pos_y - center_base.y)
	return Vector2i(pos_x + 20, pos_y - 20)


# @orig_method: 0x0044AF7C CGONpcObject::GetGridCell
# @c_ref: ca_part1.c:sub_44AF7C (L60740-60752) & sub_5B90E6 cases 0/1/2 (L365375-365385)
# Divides center pixel (GetCenterX, GetCenterY) by 40 rather than raw bottom-left anchor (pos_x, pos_y).
func get_grid_cell() -> Vector2i:
	var c: Vector2i = get_center_pos()
	return Vector2i(int(floor(float(c.x) / 40.0)), int(floor(float(c.y) / 40.0)))


# @orig_method: 0x0075CF77 CGONpcBasicMon::UpdateCellHistory
# @c_ref: ca_part1.c:sub_75CF77 (L703291-703308): shifts prev_grid_cell = recorded_grid_cell ONLY when cell changes.
func reset_cell_history() -> void:
	recorded_grid_cell = get_grid_cell()
	prev_grid_cell = Vector2i(-1, 0)


func update_cell_history() -> void:
	var cur: Vector2i = get_grid_cell()
	if cur != recorded_grid_cell:
		prev_grid_cell = recorded_grid_cell
		recorded_grid_cell = cur


# @orig_method: 0x0075C707 CGONpcBasicMon::IsScriptControllable (vtable+76, query 18)
# @c_ref: ca_part1.c:sub_75C707 (L702711-702714): returns state >= 2 (not Appear=0 and not Die=1).
func is_script_controllable() -> bool:
	return state >= 2


# @orig_method: 0x0075C5B6 CGONpcBasicMon::GetFacingDir (vtable+160)
# @c_ref: ca_part1.c:sub_75C5B6 (L702606-702618): state 2..5 -> state-2, state 6..9 -> state-6, else move_dir (default 3).
func get_facing_dir() -> int:
	if state >= 2 and state <= 5:
		return state - 2
	if state >= 6 and state <= 9:
		return state - 6
	return clampi(move_dir, 0, 3)


# @c_ref: ca_part1.c:sub_75DA28 (L703883): walk states are 2=Left, 3=Up, 4=Right, 5=Down (dir = state - 2)
func get_walk_direction() -> int:
	if state >= 2 and state <= 5:
		return state - 2
	return -1


func set_walk_direction(dir: int) -> void:
	if dir < 0 or dir > 3:
		var stop_st: int = 6 + get_facing_dir()
		if state != stop_st:
			set_state_and_reset(stop_st)
		return
	move_dir = dir
	var walk_st: int = 2 + dir
	if state != walk_st:
		set_state_and_reset(walk_st)


# @c_ref: CComponentAddOnMonster::sub_7BF26E -> vtable+212(param_a, param_b)
func on_monster_addon_event(param_a: int, param_b: int) -> void:
	last_addon_event = Vector2i(param_a, param_b)


# Applies damage respecting damage_interval_ticks parsed from XML damageInterval / 30 (sub_75EF83 L705004).
# Triggers selfDamaged (15) / bossDamaged (8) / bossAnger (9) / selfDie (4) on CScriptObject when bound.
func take_damage(amount: int = 1) -> bool:
	if not is_valid or hp <= 0:
		return false
	if damage_cooldown_ticks > 0:
		return false
	var dmg: int = maxi(amount, 1)
	var prev_hp: int = hp
	hp = maxi(hp - dmg, 0)
	if damage_interval_ticks > 0:
		damage_cooldown_ticks = damage_interval_ticks
	if script_obj != null:
		script_obj.dispatch_trigger(15) # selfDamaged
		if is_boss:
			script_obj.dispatch_trigger(8) # bossDamaged
			# Strict '<' matching CMonSeasonBossHP::sub_7DD5FD (L818455); fire once when crossing below anger_hp
			if anger_hp > 0 and hp > 0 and prev_hp >= anger_hp and hp < anger_hp:
				script_obj.dispatch_trigger(9) # bossAnger
	if hp <= 0:
		if is_boss:
			if state != BOSS_STATE_LOCK_IN and state != 1:
				if script_obj != null:
					script_obj.dispatch_trigger(1) # selfLocked
				set_state_and_reset(BOSS_STATE_LOCK_IN)
			return false
		if script_obj != null:
			script_obj.dispatch_trigger(4) # selfDie
		set_state_and_reset(1) # 01 Die / Out
		if not is_boss:
			set_valid(false)
		return true
	if self is GONpcBasicMon:
		(self as GONpcBasicMon).hit_flash_ticks = GONpcBasicMon.HIT_FLASH_TICKS
	if self is GONpcAttackMon:
		set_state_and_reset(27 + clampi(get_facing_dir(), 0, 3)) # 27..30 Damage Left/Up/Right/Down (BM00_hit_*)
	return false


# [TỰ ĐỊNH NGHĨA — server-driven BM00_Locking pop transition]
func pop_boss_bubble() -> bool:
	if not is_boss or state != BOSS_STATE_LOCK_IN:
		return false
	if script_obj != null:
		script_obj.dispatch_trigger(4) # selfDie
	set_state_and_reset(1) # 01 Die / Out (BM00_Die)
	return true


# @orig_method: 0x0075C441 CGONpcBasicMon::CanMoveInMovableArea
# @c_ref: ca_part1.c:sub_75C441 (L702507-702538)
func _can_move_within_forced_area(dir: int) -> bool:
	if not (self is GONpcBasicMon):
		return true
	var bm: GONpcBasicMon = self as GONpcBasicMon
	if not bm.movable_force:
		return true
	var b: Vector4i = bm.movable_area_bounds
	match dir:
		0:
			return pos_x >= 40 * b.x
		1:
			return pos_y >= 40 * b.y + 39
		2:
			return pos_x <= 40 * b.z - 1
		3:
			return pos_y <= 40 * b.w + 39
		_:
			return true


# @orig_method: 0x009517D3 CMovable::IsAlignedOnAxis
# @c_ref: ca_part2.c:sub_9517D3 (L224247-224261)
func _is_aligned_on_move_axis(dir: int) -> bool:
	if dir == 0 or dir == 2:
		return (pos_x % 40) == 0
	return ((pos_y - 39) % 40) == 0


# @orig_method: 0x0095199B CMovable::MoveSingle
# @c_ref: ca_part2.c:sub_95199B (L224360-224685)
# Sweeps the 40x40 feet rect [pos_x, pos_y - 39, 40, 40] along dir by step_len, clips to map bounds,
# checks BOTH leading corners on tile boundary crossing (exit mask + target obstacle + enter mask),
# clamps flush to the old tile edge if blocked, and advances pos by moved pixels.
func _move_single_px(
	dir: int,
	step_len: int,
	grid: TileGrid,
	bomb_cells: Dictionary,
	passable_tiles: Dictionary
) -> int:
	if step_len <= 0 or dir < 0 or dir > 3 or grid == null:
		return 0
	var left: int = pos_x
	var top: int = pos_y - 39
	var s_left: int = left
	var s_top: int = top
	var s_w: int = 40
	var s_h: int = 40
	match dir:
		0:
			s_left -= step_len
			s_w += step_len
		1:
			s_top -= step_len
			s_h += step_len
		2:
			s_w += step_len
		3:
			s_h += step_len

	# L224484: sub_A21800 clip swept rect to map bounds [0, 0, 40*cols, 40*rows]
	var max_w: int = 40 * grid.cols
	var max_h: int = 40 * grid.rows
	var s_right_excl: int = mini(s_left + s_w, max_w)
	var s_bottom_excl: int = mini(s_top + s_h, max_h)
	s_left = maxi(s_left, 0)
	s_top = maxi(s_top, 0)
	s_w = s_right_excl - s_left
	s_h = s_bottom_excl - s_top
	if s_w < 40 or s_h < 40:
		return 0

	# L224485-224497: old tile edges (v77..v80) vs swept tile edges (v73..v76)
	var old_l: int = int(floor(float(left) / 40.0))
	var old_t: int = int(floor(float(top) / 40.0))
	var old_r: int = int(floor(float(left + 39) / 40.0))
	var old_b: int = int(floor(float(pos_y) / 40.0))

	var new_l: int = int(floor(float(s_left) / 40.0))
	var new_t: int = int(floor(float(s_top) / 40.0))
	var new_r: int = int(floor(float(s_left + s_w - 1) / 40.0))
	var new_b: int = int(floor(float(s_top + s_h - 1) / 40.0))

	var old_edge: int = old_l
	var new_edge: int = new_l
	match dir:
		1:
			old_edge = old_t
			new_edge = new_t
		2:
			old_edge = old_r
			new_edge = new_r
		3:
			old_edge = old_b
			new_edge = new_b

	# L224544: only test tile collisions when the swept leading edge crosses into a new tile
	if new_edge != old_edge:
		var blocked: bool = false
		if dir == 0 or dir == 2:
			# L224568-224595: source GOTilePassable exit mask (sub_5C1027) on (old_edge, old_t) & (old_edge, old_b)
			if not passable_tiles.is_empty():
				var src_pt0: GOTilePassable = passable_tiles.get(Vector2i(old_edge, old_t), null) as GOTilePassable
				var src_pt1: GOTilePassable = passable_tiles.get(Vector2i(old_edge, old_b), null) as GOTilePassable
				if (src_pt0 != null and not src_pt0.can_walk_exit_dir(dir)) or (src_pt1 != null and not src_pt1.can_walk_exit_dir(dir)):
					blocked = true
			if not blocked:
				# L224598-224616: target cells (new_edge, new_t) & (new_edge, new_b)
				var c0 := Vector2i(new_edge, new_t)
				var c1 := Vector2i(new_edge, new_b)
				var ok0: bool = NpcCollideStrategy.can_npc_enter_cell(self, grid, c0.x, c0.y, bomb_cells.has(c0))
				var ok1: bool = NpcCollideStrategy.can_npc_enter_cell(self, grid, c1.x, c1.y, bomb_cells.has(c1))
				if ok0 and not passable_tiles.is_empty():
					var dst_pt0: GOTilePassable = passable_tiles.get(c0, null) as GOTilePassable
					if dst_pt0 != null and not dst_pt0.can_walk_enter_dir(dir):
						ok0 = false
				if ok1 and not passable_tiles.is_empty():
					var dst_pt1: GOTilePassable = passable_tiles.get(c1, null) as GOTilePassable
					if dst_pt1 != null and not dst_pt1.can_walk_enter_dir(dir):
						ok1 = false
				blocked = (not ok0) or (not ok1)
		else:
			# Vertical (dir 1=U, 3=D): L224550-224564 source exit mask on (old_l, old_edge) & (old_r, old_edge)
			if not passable_tiles.is_empty():
				var src_pt0: GOTilePassable = passable_tiles.get(Vector2i(old_l, old_edge), null) as GOTilePassable
				var src_pt1: GOTilePassable = passable_tiles.get(Vector2i(old_r, old_edge), null) as GOTilePassable
				if (src_pt0 != null and not src_pt0.can_walk_exit_dir(dir)) or (src_pt1 != null and not src_pt1.can_walk_exit_dir(dir)):
					blocked = true
			if not blocked:
				# L224638-224616: target cells (new_l, new_edge) & (new_r, new_edge)
				var c0 := Vector2i(new_l, new_edge)
				var c1 := Vector2i(new_r, new_edge)
				var ok0: bool = NpcCollideStrategy.can_npc_enter_cell(self, grid, c0.x, c0.y, bomb_cells.has(c0))
				var ok1: bool = NpcCollideStrategy.can_npc_enter_cell(self, grid, c1.x, c1.y, bomb_cells.has(c1))
				if ok0 and not passable_tiles.is_empty():
					var dst_pt0: GOTilePassable = passable_tiles.get(c0, null) as GOTilePassable
					if dst_pt0 != null and not dst_pt0.can_walk_enter_dir(dir):
						ok0 = false
				if ok1 and not passable_tiles.is_empty():
					var dst_pt1: GOTilePassable = passable_tiles.get(c1, null) as GOTilePassable
					if dst_pt1 != null and not dst_pt1.can_walk_enter_dir(dir):
						ok1 = false
				blocked = (not ok0) or (not ok1)

		if blocked:
			# L224574-224587 / L224618-224632: clamp leading edge flush to old tile boundary
			match dir:
				0:
					var clamp_l: int = 40 * old_l
					s_w = (s_left + s_w) - clamp_l
					s_left = clamp_l
				1:
					var clamp_t: int = 40 * old_t
					s_h = (s_top + s_h) - clamp_t
					s_top = clamp_t
				2:
					s_w = (40 * old_r + 39) - s_left + 1
				3:
					s_h = (40 * old_b + 39) - s_top + 1

	# L224646-224656: moved = s_w + s_h - 80
	var moved: int = s_w + s_h - 80
	if moved > 0:
		var dd: Vector2i = GOBomb.BOMB_DIR_DELTAS[dir]
		set_pos(pos_x + moved * dd.x, pos_y + moved * dd.y)
		return moved
	return 0


# @orig_method: 0x00951E9F CMovable::CornerSlideVertical (called when blocked moving horizontally)
# @c_ref: ca_part2.c:sub_951E9F (L224688-224748) & ca_part1.c:sub_75C4B8 (L702541-702561)
func _corner_slide_vertical(
	next_col: int,
	rem_px: int,
	grid: TileGrid,
	bomb_cells: Dictionary,
	passable_tiles: Dictionary
) -> int:
	var walk_dir: int = get_walk_direction()
	if walk_dir != -1 and (walk_dir % 2) != 0:
		return 0 # sub_75C4B8: only allow vertical corner-slide when walking horizontally (or idle)
	var v7: int = pos_y - 39
	var r0: int = int(floor(float(v7) / 40.0))
	var r1: int = int(floor(float(pos_y) / 40.0))
	var b0: bool = not NpcCollideStrategy.can_npc_enter_cell(self, grid, next_col, r0, bomb_cells.has(Vector2i(next_col, r0)))
	var b1: bool = not NpcCollideStrategy.can_npc_enter_cell(self, grid, next_col, r1, bomb_cells.has(Vector2i(next_col, r1)))
	if b0:
		if b1:
			return 0
	else:
		if (not b1) and r0 == r1:
			return 0
		if v7 + 30 < 40 * r1 + 14:
			var slide_up: int = mini(posmod(v7, 40), rem_px)
			return _move_single_px(1, slide_up, grid, bomb_cells, passable_tiles)
		if b1:
			return 0
	if v7 + 30 < 40 * r0 + 26:
		return 0
	var slide_down: int = mini(40 * r1 - v7, rem_px)
	return _move_single_px(3, slide_down, grid, bomb_cells, passable_tiles)


# @orig_method: 0x00951F8C CMovable::CornerSlideHorizontal (called when blocked moving vertically)
# @c_ref: ca_part2.c:sub_951F8C (L224751-224811) & ca_part1.c:sub_75C51B (L702564-702584)
func _corner_slide_horizontal(
	next_row: int,
	rem_px: int,
	grid: TileGrid,
	bomb_cells: Dictionary,
	passable_tiles: Dictionary
) -> int:
	var walk_dir: int = get_walk_direction()
	if walk_dir != -1 and (walk_dir % 2) == 0:
		return 0 # sub_75C51B: only allow horizontal corner-slide when walking vertically (or idle)
	var v7: int = pos_x
	var c0: int = int(floor(float(v7) / 40.0))
	var c1: int = int(floor(float(v7 + 40) / 40.0))
	var b0: bool = not NpcCollideStrategy.can_npc_enter_cell(self, grid, c0, next_row, bomb_cells.has(Vector2i(c0, next_row)))
	var b1: bool = not NpcCollideStrategy.can_npc_enter_cell(self, grid, c1, next_row, bomb_cells.has(Vector2i(c1, next_row)))
	if b0:
		if b1:
			return 0
	else:
		if (not b1) and c0 == c1:
			return 0
		if v7 + 20 < 40 * c1 + 14:
			var slide_left: int = mini(posmod(v7, 40), rem_px)
			return _move_single_px(0, slide_left, grid, bomb_cells, passable_tiles)
		if b1:
			return 0
	if v7 + 20 < 40 * c0 + 26:
		return 0
	var slide_right: int = mini(40 * c1 - v7, rem_px)
	return _move_single_px(2, slide_right, grid, bomb_cells, passable_tiles)


# @orig_method: 0x0075CD28 CGONpcBasicMon::Move
# @c_ref: ca_part1.c:sub_75CD28 (L703173-703215), sub_75C441 (L702507), ca_part2.c:sub_95199B/sub_9517D3/sub_951E9F/sub_951F8C
func _move_along_dir_px(
	dir: int,
	pixel_step: int,
	grid: TileGrid,
	bomb_cells: Dictionary,
	passable_tiles: Dictionary
) -> int:
	if pixel_step <= 0 or dir < 0 or dir > 3 or grid == null:
		return 0
	if not _can_move_within_forced_area(dir):
		return 0
	var rem: int = pixel_step
	var dd: Vector2i = GOBomb.BOMB_DIR_DELTAS[dir]
	var guard: int = 0
	while rem > 0 and guard < 8:
		guard += 1
		var moved: int = _move_single_px(dir, rem, grid, bomb_cells, passable_tiles)
		rem -= moved
		if rem <= 0:
			break
		if not _is_aligned_on_move_axis(dir):
			break
		var next_row: int = int(floor(float(pos_y) / 40.0)) + dd.y
		var next_col: int = int(floor(float(pos_x) / 40.0)) + dd.x
		if not grid.is_in_bounds(next_col, next_row):
			break
		var slid: int = 0
		if dir == 1 or dir == 3:
			slid = _corner_slide_horizontal(next_row, rem, grid, bomb_cells, passable_tiles)
		else:
			slid = _corner_slide_vertical(next_col, rem, grid, bomb_cells, passable_tiles)
		rem -= slid
		if slid <= 0 or rem <= 0:
			break
	return pixel_step - rem


# @orig_method: 0x0075E5E5 CGONpcBasicMon::Update / 0x0075DA28 StepStateMovement
# @c_ref: ca_part1.c:sub_75E5E5 (L704497-704557), sub_75DA28 (L703869-703893), sub_75CF77 (L703291); ca_part2.c:sub_954148 (L226807)
func step_monster(
	grid: TileGrid,
	bombers: Array[GOBomber],
	bomb_cells: Dictionary = {},
	passable_tiles: Dictionary = {}
) -> Array[Dictionary]:
	var collision_events: Array[Dictionary] = []
	if not is_valid:
		return collision_events
	if max_hp > 0 and hp <= 0:
		if state == BOSS_STATE_LOCK_IN:
			step_anim()
		elif state == 1:
			var die_res: int = step_anim()
			if die_res == 2 or die_res == 3:
				set_valid(false)
		return collision_events
	if damage_cooldown_ticks > 0:
		damage_cooldown_ticks -= 1
	if skill_cooldown_ticks > 0:
		skill_cooldown_ticks -= 1

	# 1. L704511: CNpcCollisionChecker::Update (sub_954148)
	if collision_checker != null:
		collision_events = collision_checker.update(bombers)

	# 2. L704521: step sprite animation (sub_58DF45)
	var anim_res: int = step_anim()

	# 3. L703869 (sub_75DA28): handle Appear (0), Die (1), Damage (27..30), and Walk (2..5)
	if state == 0:
		if anim_res == 2 or anim_res <= 0:
			set_state_and_reset(10)
		update_cell_history()
		return collision_events
	if state == 1:
		if anim_res == 2 or anim_res == 3:
			set_valid(false)
		return collision_events
	if state >= 27 and state <= 30:
		if anim_res == 2 or anim_res == 3:
			set_state_and_reset(6 + clampi(get_facing_dir(), 0, 3))
		update_cell_history()
		return collision_events

	# Script-driven movement: CScriptObject actions set walk state (2..5) via CMapActionPattern/Move
	var has_script_program: bool = (script_obj != null and not script_obj.action_lists.is_empty())
	if has_script_program:
		if state >= 2 and state <= 5 and move_speed > 0.0 and grid != null:
			move_accum_px += move_speed
			var step_px: int = int(move_accum_px)
			if step_px > 0:
				move_accum_px -= float(step_px)
				_move_along_dir_px(state - 2, step_px, grid, bomb_cells, passable_tiles)
		# L704550: sub_75CF77 updates prev_grid_cell only when grid cell changes
		update_cell_history()
		return collision_events

	# Standalone non-scripted monster fallback (unit tests / manual spawn without script.xml)
	if move_speed <= 0.0 or grid == null:
		update_cell_history()
		return collision_events
	var cur: Vector2i = get_grid_cell()
	var dir: int = chase_handler.choose_direction(cur, bombers, grid, collide_strategy, passable_tiles)
	if dir < 0:
		set_walk_direction(-1)
		update_cell_history()
		return collision_events
	set_walk_direction(dir)
	move_accum_px += move_speed
	var step_px: int = int(move_accum_px)
	if step_px > 0:
		move_accum_px -= float(step_px)
		_move_along_dir_px(dir, step_px, grid, bomb_cells, passable_tiles)
	update_cell_history()
	return collision_events
