# @orig_class: CGOFlame
# @status: done
class_name GOFlame
extends GameObject

const MAX_LAYERS: int = 15
const RPG_CHAR_POWER_MAX: int = 11
const DEFAULT_CENTER_BASE_FRAMES: int = 9
const DEFAULT_ARM_FRAMES: int = 19
const DEFAULT_TIMEBOMB_FRAMES: int = 20

var grid_col: int = 0
var grid_row: int = 0
var flame_dir: int = -1
var is_end: bool = false
var is_center: bool = false
var bomb_deco_id: int = 0

# C parallel arrays (offsets +144, +204, +264, +324, +384, +504) and counters (+564, +568, +576)
var layers_state: Array[int] = []
var layers_frame: Array[int] = []
var layers_owner: Array[int] = []
var layers_team: Array[int] = []
var layers_power: Array[int] = []
var layers_dir: Array[int] = []
var layers_time64: Array[int] = []
var layer_count: int = 0
var last_dir: int = -1
var rpg_variant: int = 0


# @orig_method: 0x005ACBD7 CGOFlame::CGOFlame
func _init() -> void:
	super._init()
	layers_state.resize(MAX_LAYERS)
	layers_frame.resize(MAX_LAYERS)
	layers_owner.resize(MAX_LAYERS)
	layers_team.resize(MAX_LAYERS)
	layers_power.resize(MAX_LAYERS)
	layers_dir.resize(MAX_LAYERS)
	layers_time64.resize(MAX_LAYERS)
	reset_layers()
	do_not_repeat_flag = 1
	# @c_ref: 0x005ACBD7 CGOFlame::CGOFlame / 0x0058D298 CGameObject: draw_z_bias stays 0.
	set_draw_z_bias(0)
	bind_template("Flame/Flame", -1, [])


# @orig_method: 0x005ACC2D CGOFlame::~CGOFlame
func reset_layers() -> void:
	grid_col = 0
	grid_row = 0
	flame_dir = -1
	is_end = false
	is_center = false
	bomb_deco_id = 0
	layer_count = 0
	last_dir = -1
	rpg_variant = 0
	layers_state.fill(-1)
	layers_frame.fill(-1)
	layers_owner.fill(-1)
	layers_team.fill(-1)
	layers_power.fill(-1)
	layers_dir.fill(-1)
	layers_time64.fill(0)
	set_valid(false)


# @orig_method: 0x0058D874 CGameObject::GetStateFrameCount
func get_state_frame_count(state_idx: int) -> int:
	if state_idx >= 0 and state_idx < _template_states.size():
		var st_entry: Variant = _template_states[state_idx]
		if st_entry is Dictionary:
			var st_dict: Dictionary = st_entry as Dictionary
			var is_synth_default: bool = (_template_states.size() == 1 and str(st_dict.get("state", "")) == "Default")
			if not is_synth_default:
				var frames: Array = st_dict.get("frames", [])
				if not frames.is_empty():
					return frames.size()
	# Exact ObjectTable/objecttable.json Flame/Flame fallback:
	# states 0..14 (FireC01..10) = 9 + mini(state, 9) ticks; states 15..74 (FireL/U/R/D) = 19 ticks; state 75 (FireTimebomb) = 20 ticks.
	if state_idx >= 0 and state_idx <= 14:
		return DEFAULT_CENTER_BASE_FRAMES + mini(state_idx, 9)
	if state_idx == 75:
		return DEFAULT_TIMEBOMB_FRAMES
	return DEFAULT_ARM_FRAMES


# @orig_method: 0x005ADCDB CGOFlame::AddFlame
func add_flame(
	p_state: int,
	start_frame: int = 0,
	p_owner: int = -1,
	p_team: int = -1,
	p_power: int = 1,
	p_dir: int = -1,
	p_time64: int = 0
) -> int:
	if layer_count >= MAX_LAYERS:
		for j in range(MAX_LAYERS - 1):
			layers_state[j] = layers_state[j + 1]
			layers_frame[j] = layers_frame[j + 1]
			layers_owner[j] = layers_owner[j + 1]
			layers_team[j] = layers_team[j + 1]
			layers_power[j] = layers_power[j + 1]
			layers_dir[j] = layers_dir[j + 1]
			layers_time64[j] = layers_time64[j + 1]
		layer_count = MAX_LAYERS - 1

	var stored_state: int = 0 if p_state == -1 else p_state
	layers_state[layer_count] = stored_state
	layers_frame[layer_count] = start_frame
	layers_owner[layer_count] = p_owner
	layers_team[layer_count] = p_team
	layers_power[layer_count] = p_power
	layers_dir[layer_count] = p_dir
	layers_time64[layer_count] = p_time64
	layer_count += 1
	last_dir = p_dir
	flame_dir = p_dir
	is_center = (stored_state >= 0 and stored_state <= 14) or (p_dir == -1 and stored_state != 75)
	is_end = (stored_state >= 15 and stored_state < 75 and (stored_state % 15) == 0)
	do_not_repeat_flag = 1
	set_valid(true)
	sync_last_update_pos()
	var active: Dictionary = get_active_layer()
	if int(active["state"]) != -1:
		set_state(int(active["state"]))
		anim_index = int(active["frame"])
	else:
		set_state(stored_state)
		anim_index = -1
	return last_dir


func spawn_flame(
	col: int,
	row: int,
	dir: int,
	p_is_end: bool,
	p_is_center: bool,
	p_power: int = 1,
	start_frame: int = 0,
	p_owner: int = -1,
	p_team: int = -1,
	p_time64: int = 0
) -> void:
	grid_col = col
	grid_row = row
	flame_dir = dir
	is_end = p_is_end
	is_center = p_is_center
	var anchor: Vector2i = TileGrid.grid_to_pixel_anchor(col, row)
	set_pos(anchor.x, anchor.y)
	sync_last_update_pos()
	var eff_power: int = maxi(p_power, 1)
	var flame_state: int
	if is_center:
		flame_state = clampi(eff_power - 1, 0, 14)
	else:
		var base_state: int = 15 * (1 + clampi(dir, 0, 3))
		flame_state = base_state if is_end else (base_state + clampi(eff_power - 1, 1, 14))
	add_flame(flame_state, start_frame, p_owner, p_team, eff_power, dir, p_time64)


# @orig_method: 0x005ACC58 CGOFlame::GetActiveLayer
# @orig_method: 0x005ACCCD CGOFlame::GetActiveLayerWithPower
# @orig_method: 0x005ACD4E CGOFlame::GetActiveLayerFull
func get_active_layer() -> Dictionary:
	var idx: int = layer_count - 1
	while idx >= 0:
		if layers_frame[idx] >= 0:
			var st: int = layers_state[idx]
			return {
				"layer_idx": idx,
				"state": st,
				"frame": layers_frame[idx],
				"max_frame": get_state_frame_count(st) - 1,
				"owner": layers_owner[idx],
				"team": layers_team[idx],
				"power": layers_power[idx],
				"dir": layers_dir[idx],
				"time64": layers_time64[idx],
			}
		idx -= 1
	return {
		"layer_idx": -1,
		"state": -1,
		"frame": -1,
		"max_frame": -1,
		"owner": -1,
		"team": -1,
		"power": -1,
		"dir": -1,
		"time64": 0,
	}


func has_active_visible_layer() -> bool:
	return int(get_active_layer()["state"]) != -1


# @orig_method: 0x005AD155 CGOFlame::GetLastDir
func get_last_dir() -> int:
	return last_dir


# @orig_method: 0x005AD15C CGOFlame::GetActiveOwner
func get_active_owner() -> int:
	var idx: int = layer_count - 1
	while idx >= 0:
		if layers_frame[idx] >= 0:
			return layers_owner[idx]
		idx -= 1
	return -1


# @orig_method: 0x005ACDEF CGOFlame::GetActivePower
func get_active_power() -> int:
	var idx: int = layer_count - 1
	while idx >= 0:
		if layers_frame[idx] >= 0:
			return layers_power[idx]
		idx -= 1
	return -1


# @orig_method: 0x005ACE1F CGOFlame::GetActiveTime64
func get_active_time64() -> int:
	var idx: int = layer_count - 1
	while idx >= 0:
		if layers_frame[idx] >= 0:
			return layers_time64[idx]
		idx -= 1
	return -1


# @orig_method: 0x005ACE4F CGOFlame::StepAnim
func step_anim() -> int:
	if layer_count <= 0:
		set_valid(false)
		return 0
	var i: int = 0
	while i < layer_count:
		layers_frame[i] = layers_frame[i] + 1
		if layers_frame[i] >= get_state_frame_count(layers_state[i]):
			for j in range(i, layer_count - 1):
				layers_state[j] = layers_state[j + 1]
				layers_frame[j] = layers_frame[j + 1]
				layers_owner[j] = layers_owner[j + 1]
				layers_team[j] = layers_team[j + 1]
				layers_power[j] = layers_power[j + 1]
				layers_dir[j] = layers_dir[j + 1]
				layers_time64[j] = layers_time64[j + 1]
			layers_state[layer_count - 1] = -1
			layers_frame[layer_count - 1] = -1
			layers_owner[layer_count - 1] = -1
			layers_team[layer_count - 1] = -1
			layers_power[layer_count - 1] = -1
			layers_dir[layer_count - 1] = -1
			layers_time64[layer_count - 1] = 0
			layer_count -= 1
			continue
		i += 1

	var active: Dictionary = get_active_layer()
	if int(active["state"]) != -1:
		set_state(int(active["state"]))
		anim_index = int(active["frame"])
	is_valid = (layer_count > 0)
	return 4 if is_valid else 3


func step_flame() -> bool:
	if not is_valid and layer_count <= 0:
		return false
	step_anim()
	return is_valid


# @orig_method: 0x005AD00C CGOFlame::Render
func prepare_render(is_rpg_mode: bool = false, tile_allows_flame: bool = true) -> bool:
	if not is_valid or layer_count <= 0:
		return false
	var active: Dictionary = get_active_layer()
	var act_state: int = int(active["state"])
	var act_frame: int = int(active["frame"])
	if act_state == -1 or act_frame == -1:
		return false
	if is_rpg_mode:
		var team_or_power: int = int(active["team"])
		var target_variant: int = 0
		if team_or_power >= 0:
			target_variant = 2 if team_or_power > RPG_CHAR_POWER_MAX else 1
		if target_variant != rpg_variant:
			if target_variant == 0:
				bind_template("Flame/Flame", -1, [])
			elif target_variant == 1:
				# @c_ref: ca_part1.c:354965 (sub_5AD00C) / strings.txt 0xC35624 -> Drive fx/ObjectTable "Flame/FlameRPGChar"
				bind_template("Flame/FlameRPGChar", -1, [])
			else:
				# @c_ref: ca_part1.c:354969 (sub_5AD00C) / strings.txt 0xC35638 -> Drive fx/ObjectTable "Flame/FlameRPGMon"
				bind_template("Flame/FlameRPGMon", -1, [])
			rpg_variant = target_variant
	if not tile_allows_flame:
		return false
	set_state(act_state)
	anim_index = act_frame
	return true

