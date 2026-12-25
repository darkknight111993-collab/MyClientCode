# @orig_class: CSnowBallFightComponent
# @c_ref: ca_part1.c:807090-807105 (code_0398.c: sub_7D1217 dtor), 807448-807511 (sub_7D1994 / sub_7D1A7E ctors)
# @status: partial
class_name SnowBallFightComponent
extends GameComponent

var flag_310: int = 1 # this[310] = 1 in sub_7D1994 (a2 in sub_7D1A7E)
var flag_311: int = 1 # this[311] = 1 in sub_7D1994 (a3 in sub_7D1A7E)
var c_field_359: int = 0 # this[359] = 0 in sub_7D1994
var c_slot_buf_60: Array[int] = [] # memset(this + 60, 0, 0x40u) -> 16 dwords
var c_slot_buf_372: Array[int] = [] # memset(this + 372, 0, 0x30u) -> 12 dwords

# TODO_VERIFY: local SnowBallFight scoring & FX helpers (distinct from 1440B native C state).
var enabled: bool = false
var target_score: int = 10
var red_score: int = 0
var blue_score: int = 0
var display: GOSnowballFightDisplay = null
var snow_effects: Array[GOSnowBallCollisionEffect] = []


# @orig_method: 0x007D1994 CSnowBallFightComponent::CSnowBallFightComponent
# @c_ref: ca_part1.c:807448-807479 (sub_7D1994 -> sub_73D1FF(20))
func _init(p_target_score: int = 10, p_flag_310: int = 1, p_flag_311: int = 1) -> void:
	super._init(20, "CSnowBallFightComponent")
	flag_310 = p_flag_310
	flag_311 = p_flag_311
	c_field_359 = 0
	c_slot_buf_60 = []
	c_slot_buf_60.resize(16)
	c_slot_buf_60.fill(0)
	c_slot_buf_372 = []
	c_slot_buf_372.resize(12)
	c_slot_buf_372.fill(0)
	enabled = false
	target_score = maxi(p_target_score, 1)
	red_score = 0
	blue_score = 0
	display = GOSnowballFightDisplay.new()
	snow_effects = []


# @orig_method: 0x007D1217 CSnowBallFightComponent::~CSnowBallFightComponent
# @c_ref: ca_part1.c:807090-807105 (sub_7D1217 -> sub_A76032, sub_7D2434, sub_7D2310, sub_73D26E)
func dispose() -> void:
	snow_effects.clear()
	display = null


# TODO_VERIFY: local hit/scoring helper (NOT dtor 0x007D1217).
func record_hit(team_color: int, hit_x: int = 0, hit_y: int = 0, points: int = 1) -> int:
	if team_color == GameplayEnums.ETeamColor.TEAM_RED:
		red_score += maxi(points, 1)
	else:
		blue_score += maxi(points, 1)
	if display != null:
		display.update_scores(red_score, blue_score)
	var fx: GOSnowBallCollisionEffect = GOSnowBallCollisionEffect.new()
	fx.burst_at(hit_x, hit_y, 12)
	snow_effects.append(fx)
	if red_score >= target_score:
		return GameplayEnums.EGameResult.RESULT_WIN
	if blue_score >= target_score:
		return GameplayEnums.EGameResult.RESULT_LOSE
	return -1


# @orig_method: 0x007D0D09 CSnowBallFightComponent::CanHandleBomberDeath
func can_handle_bomber_death(_bomber: Variant = null) -> bool:
	return true


# @orig_method: 0x007D0A3D CSnowBallFightComponent::InitComponent
# @c_ref: ca_part1.c:sub_7D0A3D: runs init when flag_310 == 1
func init_component(_context: Variant = null) -> void:
	if flag_310 == 1:
		enabled = true


func step(delta_ms: int) -> void:
	step_effects()
	super.step(delta_ms)


func step_effects() -> void:
	var kept: Array[GOSnowBallCollisionEffect] = []
	for fx: GOSnowBallCollisionEffect in snow_effects:
		if fx.step_effect():
			kept.append(fx)
	snow_effects = kept

