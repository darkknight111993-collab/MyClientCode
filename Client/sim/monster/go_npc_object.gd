# @orig_class: CGONpcObject
# @c_ref: ca_part1.c:sub_5B9646 (L365711 ctor: this[73]=5, collisionAttr=1), sub_5B9580 (L365668 dtor), sub_5B97A8 (L365762 init from SStageClearScriptObjectInfo), sub_75D02A (L703336 collision rect), sub_75DA28 (L703869 walk state 2..5 movement)
# @status: done
class_name GONpcObject
extends GOMonster

const DEFAULT_NPC_SPEED: float = 5.0 # sub_5B9646 L365721: this[73] = 5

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
# @c_ref: ca_part1.c:sub_5B97A8 (L365762): binds CScriptObject (sub_7E0C26), copies image/chatPos/
# collisionAttr/collisionSolid/lucci/class/collisionSize/collisionBase/centerBase, sets pixel pos
# (a3[42], a3[43]), and calls bind_template(image, -1).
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
	if not info.image.is_empty():
		bind_template(info.image, -1, [])
	set_valid(not info.hide)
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
	set_state_and_reset(9) # 09 Stop Down


func get_grid_cell() -> Vector2i:
	return TileGrid.pixel_to_grid(pos_x, pos_y)


# @c_ref: ca_part1.c:sub_75DA28 (L703883): walk states are 2=Left, 3=Up, 4=Right, 5=Down (dir = state - 2)
func get_walk_direction() -> int:
	if state >= 2 and state <= 5:
		return state - 2
	return -1


func set_walk_direction(dir: int) -> void:
	if dir < 0 or dir > 3:
		var stop_st: int = 6 + clampi(move_dir, 0, 3)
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
	hp = maxi(hp - dmg, 0)
	if damage_interval_ticks > 0:
		damage_cooldown_ticks = damage_interval_ticks
	if script_obj != null:
		script_obj.dispatch_trigger(15) # selfDamaged
		if is_boss:
			script_obj.dispatch_trigger(8) # bossDamaged
			# Strict '<' matching CMonSeasonBossHP::sub_7DD5FD (L818455)
			if anger_hp > 0 and hp > 0 and hp < anger_hp:
				script_obj.dispatch_trigger(9) # bossAnger
	if hp <= 0:
		if script_obj != null:
			script_obj.dispatch_trigger(4) # selfDie
		set_valid(false)
		set_state_and_reset(1) # 01 Die / Out
		return true
	return false


# @c_ref: ca_part2.c:sub_95199B / sub_951E9F / sub_951F8C & ca_part1.c:sub_75DA28 (L703883-703886)
# Moves NPC along dir (0=L, 1=U, 2=R, 3=D) by pixel_step, clamping smoothly at blocked tile edges and aligning perpendicular axis to corridor center.
func _move_along_dir_px(
	dir: int,
	pixel_step: int,
	grid: TileGrid,
	bomb_cells: Dictionary,
	passable_tiles: Dictionary
) -> int:
	if pixel_step <= 0 or dir < 0 or dir > 3 or grid == null:
		return 0
	var cur: Vector2i = get_grid_cell()
	var anchor: Vector2i = TileGrid.grid_to_pixel_anchor(cur.x, cur.y)
	var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[dir]
	var nxt := Vector2i(cur.x + delta.x, cur.y + delta.y)
	var can_enter_next: bool = NpcCollideStrategy.can_npc_move_between_cells(
		self, grid, cur.x, cur.y, nxt.x, nxt.y, dir, bomb_cells.has(nxt), passable_tiles
	)
	if can_enter_next and self is GONpcBasicMon:
		var bm: GONpcBasicMon = self as GONpcBasicMon
		if bm.movable_force and bm.movable_area != Vector4i.ZERO:
			if bm.movable_absolute_pos:
				can_enter_next = (
					nxt.x >= bm.movable_area.x and nxt.y >= bm.movable_area.y
					and nxt.x <= bm.movable_area.z and nxt.y <= bm.movable_area.w
				)
			else:
				var origin: Vector2i = TileGrid.pixel_to_grid(bm.spawn_origin_px.x, bm.spawn_origin_px.y)
				can_enter_next = (
					nxt.x >= origin.x + bm.movable_area.x and nxt.y >= origin.y + bm.movable_area.y
					and nxt.x <= origin.x + bm.movable_area.z and nxt.y <= origin.y + bm.movable_area.w
				)

	var new_x: int = pos_x
	var new_y: int = pos_y
	if delta.x != 0:
		# Horizontal walk: smoothly align Y toward tile row anchor (sub_951E9F corner slide)
		var dy_to_center: int = anchor.y - pos_y
		if dy_to_center != 0:
			var align_y: int = clampi(dy_to_center, -pixel_step, pixel_step)
			new_y += align_y
		var target_x: int = pos_x + delta.x * pixel_step
		if not can_enter_next:
			if delta.x < 0:
				target_x = maxi(target_x, anchor.x)
			else:
				target_x = mini(target_x, anchor.x)
		new_x = target_x
	else:
		# Vertical walk: smoothly align X toward tile col anchor (sub_951F8C corner slide)
		var dx_to_center: int = anchor.x - pos_x
		if dx_to_center != 0:
			var align_x: int = clampi(dx_to_center, -pixel_step, pixel_step)
			new_x += align_x
		var target_y: int = pos_y + delta.y * pixel_step
		if not can_enter_next:
			if delta.y < 0:
				target_y = maxi(target_y, anchor.y)
			else:
				target_y = mini(target_y, anchor.y)
		new_y = target_y

	# Clamp to map bounds
	var max_x: int = maxi(0, (grid.cols - 1) * 40)
	var max_y: int = maxi(39, (grid.rows - 1) * 40 + 39)
	new_x = clampi(new_x, 0, max_x)
	new_y = clampi(new_y, 39, max_y)
	var moved: int = absi(new_x - pos_x) + absi(new_y - pos_y)
	if moved > 0:
		set_pos(new_x, new_y)
	return moved


# @orig_method: 0x0075E5E5 CGONpcBasicMon::Update / 0x0075DA28 StepStateMovement
# @c_ref: ca_part1.c:sub_75E5E5 (L704497-704557), sub_75DA28 (L703869-703893); ca_part2.c:sub_954148 (L226807)
func step_monster(
	grid: TileGrid,
	bombers: Array[GOBomber],
	bomb_cells: Dictionary = {},
	passable_tiles: Dictionary = {}
) -> Array[Dictionary]:
	var collision_events: Array[Dictionary] = []
	if not is_valid or (max_hp > 0 and hp <= 0):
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

	# 3. L703869 (sub_75DA28): handle Appear (0), Die (1), and Walk (2..5)
	if state == 0:
		if anim_res == 2 or anim_res <= 0:
			set_state_and_reset(10)
		return collision_events
	if state == 1:
		if anim_res == 2 or anim_res == 3:
			set_valid(false)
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
		return collision_events

	# Standalone non-scripted monster fallback (unit tests / manual spawn without script.xml)
	if move_speed <= 0.0 or grid == null:
		return collision_events
	var cur: Vector2i = get_grid_cell()
	var dir: int = chase_handler.choose_direction(cur, bombers, grid, collide_strategy, passable_tiles)
	if dir < 0:
		set_walk_direction(-1)
		return collision_events
	set_walk_direction(dir)
	move_accum_px += move_speed
	var step_px: int = int(move_accum_px)
	if step_px > 0:
		move_accum_px -= float(step_px)
		_move_along_dir_px(dir, step_px, grid, bomb_cells, passable_tiles)
	return collision_events
