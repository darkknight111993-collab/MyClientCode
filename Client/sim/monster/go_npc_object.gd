# @orig_class: CGONpcObject
# @status: done
class_name GONpcObject
extends GOMonster

var npc_id: int = 0
var monster_name: String = "Monster"
var is_boss: bool = false
var move_dir: int = GOBomberBase.DIR_DOWN
var move_accum_px: float = 0.0
var invuln_ticks: int = 0
var skill_cooldown_ticks: int = 0
var collide_strategy: NpcCollideStrategy = null
var chase_handler: PatternHandlerMonChase = null
var addon: ComponentAddOnMonster = null


# @orig_method: 0x005B9580 CGONpcObject::CGONpcObject
func _init(p_id: int = 0, p_name: String = "Monster", p_max_hp: int = 1, p_speed: float = 2.0, p_boss: bool = false) -> void:
	npc_id = p_id
	monster_name = p_name
	max_hp = maxi(p_max_hp, 1)
	hp = max_hp
	move_speed = maxf(p_speed, 0.0)
	is_boss = p_boss
	ai_state = 0
	move_dir = GOBomberBase.DIR_DOWN
	move_accum_px = 0.0
	invuln_ticks = 0
	skill_cooldown_ticks = 0
	collide_strategy = BasicMonCollider.new()
	chase_handler = PatternHandlerMonChase.new(7, 8)
	addon = ComponentAddOnMonster.new(p_id, 0.35)


# @orig_method: 0x005B9646 CGONpcObject::SpawnAtCell
func spawn_at_cell(col: int, row: int) -> void:
	var anchor: Vector2i = TileGrid.grid_to_pixel_anchor(col, row)
	set_pos(anchor.x, anchor.y)
	hp = max_hp
	invuln_ticks = 0
	set_valid(true)
	sync_last_update_pos()
	set_state_and_reset(9) # 09 Stop Down


func get_grid_cell() -> Vector2i:
	return TileGrid.pixel_to_grid(pos_x, pos_y)


func take_damage(amount: int = 1) -> bool:
	if not is_valid or hp <= 0 or invuln_ticks > 0:
		return false
	if addon != null and addon.absorb_hit():
		invuln_ticks = 10
		return false
	hp = maxi(hp - maxi(amount, 1), 0)
	invuln_ticks = 12
	if addon != null:
		addon.evaluate_enrage(self)
	if hp <= 0:
		set_valid(false)
		set_state_and_reset(1) # 01 Die / Out
		return true
	return false


# @c_ref: 0x0095E8C8 (ca_part2.c:234669..234671)
func step_monster(grid: TileGrid, bombers: Array[GOBomber], bomb_cells: Dictionary = {}, passable_tiles: Dictionary = {}) -> void:
	if not is_valid or hp <= 0:
		return
	if invuln_ticks > 0:
		invuln_ticks -= 1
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
