# @orig_class: CGONpcObject
# @c_ref: ca_part1.c:sub_5B9646 (L365711 ctor), sub_5B9580 (L365668 dtor), sub_5B97A8 (L365762 init from SStageClearScriptObjectInfo)
# @status: done
class_name GONpcObject
extends GOMonster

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

# Fields populated from SStageClearScriptObjectInfo in CGONpcObject::sub_5B97A8 (L365762)
var chat_pos: Vector2i = Vector2i.ZERO
var collision_user: int = 0
var collision_bomb: int = 0
var collision_flames: int = 0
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
# @c_ref: ca_part1.c:sub_5B9646 (L365711); dtor is sub_5B9580 (L365668).
# Defaults remain neutral (0) until initialized from SStageClearScriptObjectInfo (MonInfo_* XML) or explicit test args.
func _init(p_id: int = 0, p_name: String = "", p_max_hp: int = 0, p_speed: float = 0.0, p_boss: bool = false) -> void:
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
	collide_strategy = BasicMonCollider.new()
	chase_handler = PatternHandlerMonChase.new(7, 8)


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
	if script_obj != null:
		script_obj.init_from_script_info(game_context, info, current_tick)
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


# @c_ref: 0x0095E8C8 (ca_part2.c:234669..234671)
func step_monster(grid: TileGrid, bombers: Array[GOBomber], bomb_cells: Dictionary = {}, passable_tiles: Dictionary = {}) -> void:
	if not is_valid or hp <= 0:
		return
	if damage_cooldown_ticks > 0:
		damage_cooldown_ticks -= 1
	if skill_cooldown_ticks > 0:
		skill_cooldown_ticks -= 1
	step_anim()
	if move_speed <= 0.0 or grid == null:
		return
	var cur: Vector2i = get_grid_cell()
	var dir: int = chase_handler.choose_direction(cur, bombers, grid, collide_strategy, passable_tiles)
	if dir < 0:
		var idle_st: int = 6 + clampi(move_dir, 0, 3)
		if state != idle_st:
			set_state_and_reset(idle_st)
		return
	move_dir = dir
	var walk_st: int = 2 + clampi(dir, 0, 3)
	if state != walk_st:
		set_state_and_reset(walk_st)
	var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[dir]
	var nxt := Vector2i(cur.x + delta.x, cur.y + delta.y)
	if collide_strategy.can_move_between_cells(grid, cur.x, cur.y, nxt.x, nxt.y, dir, bomb_cells.has(nxt), passable_tiles):
		move_accum_px += move_speed
		var step_px: int = int(move_accum_px)
		if step_px > 0:
			move_accum_px -= float(step_px)
			set_pos(pos_x + delta.x * step_px, pos_y + delta.y * step_px)
