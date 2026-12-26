# @orig_class: CGOCloverBomber
# @c_ref: ca_part1.c:sub_7AF04E, sub_7AEED2, sub_7AEE96, sub_7AEEBB, sub_7AEEC6, sub_7AEFF9, sub_7AF162, sub_7AF2F8, sub_7AF31F (code_0383.c)
# @status: done
class_name GOCloverBomber
extends GOGameBomber

const CLOVER_ACTION_COOLDOWN_TICKS: int = 33  # sub_7AEEBB: this[3181] = 33
const CLOVER_RESPAWN_INVULN_TICKS: int = 80   # sub_7AF162: sub_413F32(this + 3156, 80)
const SFX_CLOVER_BUFF: int = 270              # sub_7AEFF9: sub_6734D5(dword_E6083C, 270, 0, 0)

var game_mode: int = GameplayEnums.EGameMode.MODE_BONUS
var respawn_flag: int = 0               # this+3150 (protected int: 0 in ctor, 1 in sub_7AF162)
var clover_aux_3153: int = 0            # this+3153 (protected int: 0 in ctor)
var respawn_invuln_ticks: int = 0       # this+3156 (protected int: 80 in sub_7AF162, decremented in sub_7AF31F)
var clover_count: int = 0               # this+3159 (protected int: set by sub_7AF2F8)
var clover_buff_mode: int = 0           # this+3171 state (0/1/2 via sub_7AEFF9 / sub_7AE744)
var clover_cooldown_ticks: int = 0      # this[3181] (33 in sub_7AEEBB, checked == 0 in sub_7AEEC6)
var stage_ready_flag: int = 0           # this[3182] (set to 1 in sub_7AF31F)
var last_sfx_id: int = -1


# @orig_method: 0x007AF04E CGOCloverBomber::CGOCloverBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	respawn_flag = 0
	clover_aux_3153 = 0
	respawn_invuln_ticks = 0
	clover_count = 0
	clover_buff_mode = 0
	clover_cooldown_ticks = 0
	stage_ready_flag = 0
	last_sfx_id = -1


# @orig_method: 0x007AEED2 CGOCloverBomber::~CGOCloverBomber
func dispose() -> void:
	respawn_flag = 0
	clover_aux_3153 = 0
	respawn_invuln_ticks = 0
	clover_count = 0
	clover_buff_mode = 0
	clover_cooldown_ticks = 0
	stage_ready_flag = 0


# @orig_method: 0x007AEEBB CGOCloverBomber::StartCloverCooldown
func start_clover_cooldown() -> void:
	clover_cooldown_ticks = CLOVER_ACTION_COOLDOWN_TICKS


# @orig_method: 0x007AEEC6 CGOCloverBomber::IsCloverCooldownReady
func is_clover_cooldown_ready() -> bool:
	return clover_cooldown_ticks == 0


# @orig_method: 0x007AF2F8 CGOCloverBomber::SetCloverCount
func set_clover_count(count: int) -> void:
	clover_count = maxi(count, 0)


# @orig_method: 0x007AEFF9 CGOCloverBomber::SetCloverBuffMode
## Sets buff mode 0, 1, or 2 (sub_7AE744) and plays SFX 270 if local player.
func set_clover_buff_mode(mode: int, is_local_controlled: bool = false) -> void:
	if mode == 0 or mode == 1 or mode == 2:
		clover_buff_mode = mode
	if is_local_controlled:
		last_sfx_id = SFX_CLOVER_BUFF
		if external_ctx != null and external_ctx.has_method("play_sfx"):
			external_ctx.call("play_sfx", SFX_CLOVER_BUFF, 0, 0)


# @orig_method: 0x007AF162 CGOCloverBomber::RespawnAtTile
## Places bomber at (40*tile_x, 40*tile_y + 39), sets respawn_flag=1 and invuln=80 ticks.
func respawn_at_tile(tile_x: int, tile_y: int) -> void:
	set_pos(40 * tile_x, 40 * tile_y + 39)
	respawn_flag = 1
	respawn_invuln_ticks = CLOVER_RESPAWN_INVULN_TICKS


# @orig_method: 0x007AF31F CGOCloverBomber::StepAnim
func step_anim() -> int:
	var r: int = super.step_anim()
	if respawn_invuln_ticks > 0:
		respawn_invuln_ticks -= 1
	if clover_cooldown_ticks > 0:
		clover_cooldown_ticks -= 1
	if stage_ready_flag == 0:
		stage_ready_flag = 1
	return r


func get_mode_render_extras() -> Dictionary:
	return {
		"mode_kind": "clover",
		"clover_count": clover_count,
		"clover_buff_mode": clover_buff_mode,
		"clover_cooldown_ticks": clover_cooldown_ticks,
		"respawn_invuln_ticks": respawn_invuln_ticks,
	}
