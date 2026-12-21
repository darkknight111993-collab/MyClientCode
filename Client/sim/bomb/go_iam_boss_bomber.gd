# @orig_class: CGOIamBossBomber
# @status: done
class_name GOIamBossBomber
extends GOGameBomber

const GAUGE_BAR_MAX_WIDTH: int = 86
const GAUGE_TEX_BAR: String = "IamBoss/B01_gaugebar"
const GAUGE_TEX_BONUS: String = "Game/BonusLife"
const GAUGE_TEX_BONUS_BG: String = "Game/BonusLife_Bg"
const PACKET_OP_CRUSH_BLOCK: int = 115

var cur_state: IamBossBomberState = null
var states: Array[IamBossBomberState] = []
var boss_flag_a: int = 0
var boss_flag_b: int = 0

var eff_infection: GameObject = null
var eff_seed_zombie: GameObject = null

var counter_a: int = 0
var counter_b: int = 1
var tick_count: int = 0
var skill_timer_ms: int = 0

var max_hp: int = 0
var hp: int = 0
var gauge_aux: int = 0
var show_gauge: bool = true

var skill_character_slots: Array[RefCounted] = []
var emitted_crush_packets: Array[Dictionary] = []


# @orig_method: 0x004A3E40 CGOIamBossBomber::CGOIamBossBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	states = [
		IamBossBomberState.new(self, IamBossBomberState.ROLE_HUMAN),
		IamBossBomberState.new(self, IamBossBomberState.ROLE_INFECTEE),
		IamBossBomberState.new(self, IamBossBomberState.ROLE_IAM_BOSS),
		IamBossBomberState.new(self, IamBossBomberState.ROLE_SEED_IAM_BOSS),
	]
	cur_state = states[0]
	boss_flag_a = 0
	boss_flag_b = 0
	eff_infection = GameObject.new()
	eff_infection.set_valid(false)
	eff_seed_zombie = GameObject.new()
	eff_seed_zombie.set_valid(false)
	counter_a = 0
	counter_b = 1
	tick_count = 0
	skill_timer_ms = 0
	max_hp = 0
	hp = 0
	gauge_aux = 0
	show_gauge = true


# @c_ref: ca_part1.c:133649, 134070 (sub_597432(42) -> B01_A, stop emotion & hide normal costumes)
const IAM_BOSS_CHAR_ID: int = 42
var _human_char_id_backup: int = -1


func set_role_state(role_idx: int) -> bool:
	if role_idx < 0 or role_idx >= states.size():
		return false
	cur_state = states[role_idx]
	if is_boss():
		if _human_char_id_backup < 0:
			_human_char_id_backup = char_id
		stop_emotion()
		clear_avatar_deco_slots()
		if char_decorator_set != null:
			char_decorator_set.enabled = false
		avatar_char_id = IAM_BOSS_CHAR_ID
	else:
		if char_decorator_set != null:
			char_decorator_set.enabled = true
		if _human_char_id_backup >= 0:
			avatar_char_id = _human_char_id_backup
	return true


func should_hide_costumes() -> bool:
	return is_boss()


func is_boss() -> bool:
	return cur_state != null and cur_state.is_boss_role()


# @orig_method: 0x004A27EC CGOIamBossBomber::GetMaxHp
func get_max_hp() -> int:
	return max_hp


# @orig_method: 0x004A27F3 CGOIamBossBomber::GetHp
func get_hp() -> int:
	return hp


# @orig_method: 0x004A2835 CGOIamBossBomber::GetGaugeAux
func get_gauge_aux() -> int:
	return gauge_aux


# @orig_method: 0x004A2704 CGOIamBossBomber::GetCenterOffset
func get_center_offset() -> Vector2i:
	if is_boss():
		return Vector2i(s32(pos_x + 40), s32(pos_y - 20))
	return Vector2i(pos_x, pos_y)


# @orig_method: 0x004A344D CGOIamBossBomber::GetFlameHitbox
func get_flame_hitbox() -> Rect2i:
	if is_boss():
		var c: Vector2i = get_center_offset()
		return Rect2i(c.x - 60, c.y - 43, 118, 78)
	return super.get_flame_hitbox()


# @orig_method: 0x004A376F CGOIamBossBomber::GetFlameOverlapPercent
func get_flame_overlap_percent() -> int:
	if is_boss():
		return 8
	return super.get_flame_overlap_percent()


# @orig_method: 0x004A2886 CGOIamBossBomber::GetUIPos
func get_ui_pos() -> Vector2i:
	if is_boss() and show_gauge:
		return Vector2i(s32(pos_x + 40), s32(pos_y - 34))
	return Vector2i(pos_x, pos_y)


func compute_hp_gauge_width() -> int:
	if max_hp <= 0 or hp <= 0:
		return 0
	if hp >= max_hp:
		return GAUGE_BAR_MAX_WIDTH
	var pct: float = (float(hp) * 100.0) / float(max_hp)
	var w: int = int(round((pct * float(GAUGE_BAR_MAX_WIDTH)) / 100.0))
	return maxi(1, w)


# @orig_method: 0x004A2F3C CGOIamBossBomber::ClampToBossArena
func clamp_to_boss_arena(map_cols: int = 15, map_rows: int = 13) -> void:
	var max_x: int = TILE_SIZE * map_cols - TILE_SIZE
	var max_y: int = TILE_SIZE * map_rows
	var nx: int = pos_x
	var ny: int = pos_y
	if nx + TILE_SIZE >= TILE_SIZE * map_cols:
		nx = maxi(0, max_x - TILE_SIZE)
	if ny <= TILE_SIZE:
		ny = TILE_SIZE
	elif ny >= max_y:
		ny = max_y - 1
	set_pos(nx, ny)


# @orig_method: 0x004A6075 CGOIamBossBomber::CrushBlocksInFootprint
func crush_blocks_in_footprint(block_id: int, tile_x: int, tile_y: int) -> void:
	emitted_crush_packets.append({
		"opcode": PACKET_OP_CRUSH_BLOCK,
		"block_id": block_id,
		"tile_x": tile_x,
		"tile_y": tile_y,
		"param_a": 1,
		"param_b": 0,
	})


# @orig_method: 0x004A6249 CGOIamBossBomber::StepAnim
func step_anim() -> int:
	tick_count = s32(tick_count + 1)
	if cur_state != null:
		cur_state.update()
	if eff_infection != null and eff_infection.is_valid:
		eff_infection.step_anim()
	if eff_seed_zombie != null and eff_seed_zombie.is_valid:
		eff_seed_zombie.step_anim()
	if skill_timer_ms > 0:
		skill_timer_ms = maxi(0, skill_timer_ms - GameObject.TICK_MS)
	if is_boss():
		var cols: int = map_grid.get_cols() if map_grid != null else 15
		var rows: int = map_grid.get_rows() if map_grid != null else 13
		clamp_to_boss_arena(cols, rows)
	return super.step_anim()


func get_mode_render_extras() -> Dictionary:
	var gw: int = compute_hp_gauge_width() if (is_boss() and show_gauge) else 0
	return {
		"mode_kind": "iam_boss",
		"is_boss": is_boss(),
		"boss_hp": hp,
		"boss_max_hp": max_hp,
		"show_gauge": is_boss() and show_gauge and gw > 0,
		"gauge_width": gw,
		"gauge_texture": GAUGE_TEX_BAR,
	}


# @orig_method: 0x004A30F8 CGOIamBossBomber::Render
func get_render_state(elapsed_ms: int = 0) -> Dictionary:
	var rs: Dictionary = super.get_render_state(elapsed_ms)
	rs["ui_pos"] = get_ui_pos()
	rs["center_offset"] = get_center_offset()
	return rs
