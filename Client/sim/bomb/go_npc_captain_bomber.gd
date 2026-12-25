# @orig_class: CGONpcCaptainBomber
# @c_ref: ca_part1.c:sub_441A61, sub_441913, sub_441857, sub_441892..sub_4418CE, sub_4418E2, sub_441B20
# @status: done
class_name GONpcCaptainBomber
extends GOGameBomber

## Verified C asset key in sub_441857 (0x00C14E64 -> Drive fx/Game/CaptainFlag/).
const CAPTAIN_FLAG_TEMPLATE: String = "Character/CaptainFlag"
const FLAG_OFFSET_X: int = 20          # sub_441857 neighborhood: a2 + 20
const FLAG_OFFSET_Y: int = -60         # sub_441857 neighborhood: v3 - 60
const RESPAWN_INVULN_TICKS: int = 80   # sub_441B20: sub_413F32(this + 3151, 80)

var game_mode: int = GameplayEnums.EGameMode.MODE_CAPTAIN
var respawned_flag: int = 0             # this[3150] (0 in ctor sub_441A61, 1 in sub_441B20)
var respawn_invuln_ticks: int = 0       # this+3151 (protected int: 0 in ctor, 80 in sub_441B20)
var captain_flag_obj: GameObject = null # this+3154 (embedded CGameObject via sub_58D298)


# @orig_method: 0x00441A61 CGONpcCaptainBomber::CGONpcCaptainBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	respawned_flag = 0
	respawn_invuln_ticks = 0
	captain_flag_obj = GameObject.new()
	captain_flag_obj.set_valid(false)


# @orig_method: 0x00441913 CGONpcCaptainBomber::~CGONpcCaptainBomber
func dispose() -> void:
	respawned_flag = 0
	respawn_invuln_ticks = 0
	if captain_flag_obj != null:
		captain_flag_obj.set_valid(false)


# @orig_method: 0x00441857 CGONpcCaptainBomber::Init
func init_npc_captain(p_skin_idx: int = -1, is_headless: bool = false) -> void:
	init_game_bomber(is_headless)
	if captain_flag_obj != null:
		captain_flag_obj.bind_template(CAPTAIN_FLAG_TEMPLATE, p_skin_idx, [])
		captain_flag_obj.set_pos(pos_x + FLAG_OFFSET_X, pos_y + FLAG_OFFSET_Y)
		captain_flag_obj.set_valid(true)


# @orig_method: 0x004418E2 CGONpcCaptainBomber::IsNpcActionInRange
## Returns true when action_state is in [20..39] ((unsigned)(action_id - 20) <= 0x13).
static func is_npc_action_in_range(action_state: int) -> bool:
	return action_state >= 20 and action_state <= 39


# @orig_method: 0x00441B20 CGONpcCaptainBomber::RespawnAtTile
## Places NPC captain at (40*tile_x, 40*tile_y + 39), sets this[3150]=1 and invuln_ticks=80.
func respawn_at_tile(tile_x: int, tile_y: int) -> void:
	set_pos(40 * tile_x, 40 * tile_y + 39)
	respawned_flag = 1
	respawn_invuln_ticks = RESPAWN_INVULN_TICKS
	if captain_flag_obj != null:
		captain_flag_obj.set_pos(pos_x + FLAG_OFFSET_X, pos_y + FLAG_OFFSET_Y)


func step_anim() -> int:
	var r: int = super.step_anim()
	if respawn_invuln_ticks > 0:
		respawn_invuln_ticks -= 1
	if captain_flag_obj != null and captain_flag_obj.is_valid:
		captain_flag_obj.set_pos(pos_x + FLAG_OFFSET_X, pos_y + FLAG_OFFSET_Y)
		captain_flag_obj.step_anim()
	return r


func get_mode_render_extras() -> Dictionary:
	return {
		"mode_kind": "npc_captain",
		"respawned_flag": respawned_flag,
		"respawn_invuln_ticks": respawn_invuln_ticks,
		"captain_flag_template": CAPTAIN_FLAG_TEMPLATE,
	}
