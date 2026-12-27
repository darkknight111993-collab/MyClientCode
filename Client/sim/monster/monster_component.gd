# @orig_class: CMonsterComponent
# @c_ref: ca_part1.c:sub_7B6510 (L782562 ctor), sub_7B602B (L782281 dtor), sub_7B5B32 (L781934), sub_7B5D5B (L782109), sub_7B6090 (L782302 combo glyph), sub_7B66EA (L782679 packet dispatch)
# @status: done
class_name MonsterComponent
extends GameComponent

# Exact C++ constants from ca_part1.c:sub_7B6090 & sub_7B66EA:
const COMBO_GLYPH_OFFSET_X: int = -57
const COMBO_GLYPH_OFFSET_Y: int = -70
const SFX_COMBO_GLYPH: int = 229
const PACKET_OP_MONSTER_299: int = 299
const PACKET_OP_COMBO_GLYPH_357: int = 357

var enabled: bool = false
var current_stage: int = 1
var revival_addon: ComponentAddOnRevival = null   # AddOn ID 6 (sub_7C0C5D)
var monster_addon: ComponentAddOnMonster = null   # AddOn ID 3 (sub_7BF16D)
var skill_addon: ComponentAddOnSkill = null       # AddOn ID 4 (sub_7C83DB, slots 0..12)
var skill_slots: Array[int] = []                  # sub_7BCE47: 4 random-band skill slots
var map_script: MapScriptStageClear = null
var monsters: Array[GONpcObject] = []
var triggers: Array[NpcTrigger] = []
var npc_missiles: Array[MonSeason2NpcMissile] = []
var player_missiles: Array[MonSeason2PlayerMissile] = []
var golem_stones: Array[GOGolemStone] = []
var boss_hp_bar: MonSeasonBossHP = null
var defeated_count: int = 0
var spawned_combo_glyphs: Array[Dictionary] = []
var last_sfx_id: int = -1


# @orig_method: 0x007B6510 CMonsterComponent::CMonsterComponent
# @c_ref: ca_part1.c:sub_7B6510 (L782562): base of CStageClearComponent (14), CRPGComponent (17), CMonSeason2Component (22).
# Attaches AddOn ID 6 (CComponentAddOnRevival) and AddOn ID 3 (CComponentAddOnMonster).
func _init(p_mode_id: int = 0, p_name: String = "CMonsterComponent") -> void:
	super._init(p_mode_id, p_name)
	enabled = false
	current_stage = 1
	revival_addon = ComponentAddOnRevival.new(false, true, true, false)
	monster_addon = ComponentAddOnMonster.new()
	skill_addon = ComponentAddOnSkill.new(0, 4)
	skill_slots = []
	add_addon(revival_addon)
	add_addon(monster_addon)
	add_addon(skill_addon)
	map_script = null
	monsters = []
	triggers = []
	npc_missiles = []
	player_missiles = []
	golem_stones = []
	boss_hp_bar = null
	defeated_count = 0
	spawned_combo_glyphs = []
	last_sfx_id = -1


# @orig_method: 0x007B5B32 CMonsterComponent::InitMonsterContext
func init_stage(p_stage: int = 1) -> void:
	enabled = true
	active = true
	current_stage = maxi(p_stage, 1)
	monsters.clear()
	triggers.clear()
	npc_missiles.clear()
	player_missiles.clear()
	golem_stones.clear()
	if boss_hp_bar != null:
		boss_hp_bar.reset()
	defeated_count = 0
	spawned_combo_glyphs.clear()


# Binds a CMapScriptStageClear loaded from map XML + fx/MapScriptTemplate and syncs its spawned NPCs.
func bind_map_script_stage_clear(p_script: MapScriptStageClear) -> void:
	map_script = p_script
	if monster_addon != null:
		monster_addon.bind_map_script(p_script)
	monsters.clear()
	if p_script == null:
		return
	enabled = true
	for npc: GONpcObject in p_script.script_objects:
		if npc != null:
			spawn_monster(npc)
	# Season 1 bosses draw overhead Monster/BM00_gagebar (0x0075DD0D); MonSeasonBossHP HUD is Season 2 only.
	boss_hp_bar = null


func spawn_monster(mon: GONpcObject) -> void:
	if mon == null:
		return
	if not monsters.has(mon):
		monsters.append(mon)
	if map_script != null:
		map_script.register_script_object(mon)
	if mon.is_boss and boss_hp_bar != null:
		boss_hp_bar.bind_boss(mon)


# @orig_method: 0x007B6090 CMonsterComponent::SpawnComboGlyph
# @c_ref: ca_part1.c:sub_7B6090 (L782302): spawns CGOComboGlyphEffect at (bomber.x - 57 + ox, bomber.y - 70 + oy) + SFX 229
func spawn_combo_glyph(bomber_x: int, bomber_y: int, offset_x: int = 0, offset_y: int = 0) -> Dictionary:
	last_sfx_id = SFX_COMBO_GLYPH
	var glyph_event: Dictionary = {
		"x": bomber_x + COMBO_GLYPH_OFFSET_X + offset_x,
		"y": bomber_y + COMBO_GLYPH_OFFSET_Y + offset_y,
		"sfx_id": SFX_COMBO_GLYPH,
	}
	spawned_combo_glyphs.append(glyph_event)
	return glyph_event


# @orig_method: 0x007B66EA CMonsterComponent::HandlePacket
# @c_ref: ca_part1.c:sub_7B66EA (L782679): packet 299 -> sub_7B6306, packet 357 -> sub_7B6090, fallback -> sub_7C6E46 (541-543)
func handle_monster_packet(opcode: int, payload: Dictionary = {}) -> bool:
	if opcode == PACKET_OP_COMBO_GLYPH_357:
		spawn_combo_glyph(
			int(payload.get("bomber_x", 0)),
			int(payload.get("bomber_y", 0)),
			int(payload.get("offset_x", 0)),
			int(payload.get("offset_y", 0))
		)
		return true
	if opcode == PACKET_OP_MONSTER_299:
		if monster_addon != null:
			monster_addon.dispatch_to_npcs(
				int(payload.get("param_a", 0)),
				int(payload.get("param_b", 0))
			)
		return true
	if monster_addon != null and monster_addon.handle_addon_packet(opcode, payload):
		return true
	if skill_addon != null and skill_addon.handle_skill_packet(opcode, payload):
		return true
	return false


# @orig_method: 0x007569A4 / 0x007DB8A1 (RPG/RPG_ArrowMyTeam, RPG/RPG_ArrowSM01, RPG/RPG_ArrowBM01)
# @c_ref: ca_part1.c:696613-696726 / 816645-816820 / code_0346.c / code_0402.c
# Exact C++ rules:
# - Active only when match_result < 0 (sub_6E200E < 0) and clear_flag == 1 (this[20] == 1).
# - Draws RPG/RPG_ArrowMyTeam for alive teammates.
# - Counts alive monsters: normal_count = total_alive - boss_count (type 2).
# - Only when normal_count < 3:
#   - If normal_count > 0: RPG/RPG_ArrowSM01 over each alive non-boss monster.
#   - Else if normal_count == 0 and boss_count <= 1: RPG/RPG_ArrowBM01 over alive boss monster.
func compute_tracking_arrows(
	bombers: Array[GOBomber],
	local_slot: int = 0,
	match_result: int = -1,
	clear_flag: int = 1
) -> Array[Dictionary]:
	var arrows: Array[Dictionary] = []
	if not enabled or match_result >= 0 or clear_flag != 1:
		return arrows
	for b: GOBomber in bombers:
		if b != null and b.is_valid and not b.is_dead and b.player_slot != local_slot:
			arrows.append({
				"kind": "teammate",
				"sprite": "RPG/RPG_ArrowMyTeam",
				"x": b.pos_x,
				"y": b.pos_y,
				"slot": b.player_slot,
			})
	var normal_mons: Array[GONpcObject] = []
	var boss_mons: Array[GONpcObject] = []
	for m: GONpcObject in monsters:
		if m == null or not m.is_valid or m.hp <= 0:
			continue
		if m.is_boss:
			boss_mons.append(m)
		else:
			normal_mons.append(m)
	var normal_count: int = normal_mons.size()
	var boss_count: int = boss_mons.size()
	if normal_count < 3:
		if normal_count > 0:
			for nm: GONpcObject in normal_mons:
				arrows.append({
					"kind": "small_mon",
					"sprite": "RPG/RPG_ArrowSM01",
					"x": nm.pos_x,
					"y": nm.pos_y,
					"boss": false,
				})
		elif boss_count <= 1:
			for bm: GONpcObject in boss_mons:
				arrows.append({
					"kind": "boss_mon",
					"sprite": "RPG/RPG_ArrowBM01",
					"x": bm.pos_x,
					"y": bm.pos_y,
					"boss": true,
				})
	return arrows


func get_alive_monster_count() -> int:
	var count: int = 0
	for m: GONpcObject in monsters:
		if m != null and m.is_valid and m.hp > 0:
			count += 1
	return count


var last_damaged_monsters: Array[GONpcObject] = []
var last_killed_monsters: Array[GONpcObject] = []

func apply_blast_at_cell(col: int, row: int, damage: int = 1, skip_boss: bool = false) -> int:
	last_damaged_monsters.clear()
	last_killed_monsters.clear()
	var kills: int = 0
	var blast_rect := Rect2i(col * 40, row * 40, 40, 40)
	for m: GONpcObject in monsters:
		if m == null or not m.is_valid or m.hp <= 0 or (skip_boss and m.is_boss):
			continue
		if m.get_collision_rect().intersects(blast_rect) or m.get_grid_cell() == Vector2i(col, row):
			var prev_hp: int = m.hp
			var died: bool = m.take_damage(damage)
			if m.hp < prev_hp:
				last_damaged_monsters.append(m)
			if died:
				last_killed_monsters.append(m)
				defeated_count += 1
				kills += 1
	if boss_hp_bar != null:
		boss_hp_bar.sync_from_boss()
	return kills


# @orig_method: 0x007B5D5B CMonsterComponent::Step
func step_all(grid: TileGrid, bombers: Array[GOBomber], bomb_cells: Dictionary = {}, passable_tiles: Dictionary = {}, current_tick: int = 0) -> Array[Dictionary]:
	var contacts: Array[Dictionary] = []
	if not enabled:
		return contacts

	super.step(GameObject.TICK_MS)
	if map_script != null:
		map_script.step_stage_clear(current_tick, grid, bombers, bomb_cells, passable_tiles)

	for trig: NpcTrigger in triggers:
		for b: GOBomber in bombers:
			if trig.check_proximity(b):
				contacts.append({"kind": "trigger", "trigger_id": trig.trigger_id, "wave_id": trig.spawn_wave_id})

	for m: GONpcObject in monsters:
		if m == null or not m.is_valid or (m.max_hp > 0 and m.hp <= 0 and m.state != 1 and m.state != GONpcObject.BOSS_STATE_LOCK_IN):
			continue
		var prev_st: int = m.state
		var mon_events: Array[Dictionary] = m.step_monster(grid, bombers, bomb_cells, passable_tiles)
		if prev_st == GONpcObject.BOSS_STATE_LOCK_IN and m.state == 1:
			defeated_count += 1
			contacts.append({"kind": "boss_bubble_popped", "monster": m})
		for ev: Dictionary in mon_events:
			contacts.append(ev)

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

	if boss_hp_bar != null:
		boss_hp_bar.step_boss_hp()
	return contacts
