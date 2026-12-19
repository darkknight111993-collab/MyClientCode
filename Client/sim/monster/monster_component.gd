# @orig_class: CMonsterComponent
# @status: done
class_name MonsterComponent
extends RefCounted

var enabled: bool = false
var current_stage: int = 1
var monsters: Array[GONpcObject] = []
var triggers: Array[NpcTrigger] = []
var npc_missiles: Array[MonSeason2NpcMissile] = []
var player_missiles: Array[MonSeason2PlayerMissile] = []
var golem_stones: Array[GOGolemStone] = []
var boss_hp_bar: MonSeasonBossHP = null
var defeated_count: int = 0


# @orig_method: 0x007B602B CMonsterComponent::CMonsterComponent
func _init() -> void:
	enabled = false
	current_stage = 1
	monsters = []
	triggers = []
	npc_missiles = []
	player_missiles = []
	golem_stones = []
	boss_hp_bar = MonSeasonBossHP.new()
	defeated_count = 0


# @orig_method: 0x007B6510 CMonsterComponent::InitStage
func init_stage(p_stage: int = 1) -> void:
	enabled = true
	current_stage = maxi(p_stage, 1)
	monsters.clear()
	triggers.clear()
	npc_missiles.clear()
	player_missiles.clear()
	golem_stones.clear()
	boss_hp_bar.reset()
	defeated_count = 0


func spawn_monster(mon: GONpcObject) -> void:
	if mon == null:
		return
	monsters.append(mon)
	if mon.is_boss:
		boss_hp_bar.bind_boss(mon)


func get_alive_monster_count() -> int:
	var count: int = 0
	for m: GONpcObject in monsters:
		if m != null and m.is_valid and m.hp > 0:
			count += 1
	return count


func apply_blast_at_cell(col: int, row: int, damage: int = 1) -> int:
	var kills: int = 0
	for m: GONpcObject in monsters:
		if m == null or not m.is_valid or m.hp <= 0:
			continue
		if m.get_grid_cell() == Vector2i(col, row):
			if m.take_damage(damage):
				defeated_count += 1
				kills += 1
	boss_hp_bar.sync_from_boss()
	return kills


func step_all(grid: TileGrid, bombers: Array[GOBomber], bomb_cells: Dictionary = {}, passable_tiles: Dictionary = {}) -> Array[Dictionary]:
	var contacts: Array[Dictionary] = []
	if not enabled:
		return contacts

	for trig: NpcTrigger in triggers:
		for b: GOBomber in bombers:
			if trig.check_proximity(b):
				contacts.append({"kind": "trigger", "trigger_id": trig.trigger_id, "wave_id": trig.spawn_wave_id})

	for m: GONpcObject in monsters:
		if m == null or not m.is_valid or m.hp <= 0:
			continue
		m.step_monster(grid, bombers, bomb_cells, passable_tiles)
		var mcell: Vector2i = m.get_grid_cell()
		for b: GOBomber in bombers:
			if b == null or b.is_dead:
				continue
			if b.get_grid_cell() == mcell:
				var act: int = m.collide_strategy.resolve_bomber_contact(b)
				if act != NpcCollideStrategy.ACT_NONE:
					contacts.append({"kind": "contact", "action": act, "slot": b.player_slot, "monster": m})

	var next_npc_m: Array[MonSeason2NpcMissile] = []
	for nm: MonSeason2NpcMissile in npc_missiles:
		if nm.step_missile(grid):
			for b: GOBomber in bombers:
				if b != null and not b.is_dead and b.get_grid_cell() == nm.get_cell():
					contacts.append({"kind": "npc_missile_hit", "slot": b.player_slot, "damage": nm.damage})
					nm.set_valid(false)
					break
			if nm.is_valid:
				next_npc_m.append(nm)
	npc_missiles = next_npc_m

	var next_pl_m: Array[MonSeason2PlayerMissile] = []
	for pm: MonSeason2PlayerMissile in player_missiles:
		if pm.step_missile(grid):
			for m: GONpcObject in monsters:
				if m != null and m.is_valid and m.hp > 0 and m.get_grid_cell() == pm.get_cell():
					if m.take_damage(pm.damage):
						defeated_count += 1
					pm.set_valid(false)
					break
			if pm.is_valid:
				next_pl_m.append(pm)
	player_missiles = next_pl_m

	var next_stones: Array[GOGolemStone] = []
	for st: GOGolemStone in golem_stones:
		if st.step_stone():
			if st.just_landed:
				contacts.append({"kind": "stone_impact", "col": st.grid_col, "row": st.grid_row})
			next_stones.append(st)
	golem_stones = next_stones

	boss_hp_bar.sync_from_boss()
	return contacts
