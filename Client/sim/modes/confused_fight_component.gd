# @orig_class: CConfusedFightComponent
# @c_ref: ca_part1.c:818835-818853 (code_0402.c: sub_7DDE31 ctor, sub_7DDE83 dtor)
# @status: partial
class_name ConfusedFightComponent
extends GameComponent

const TIMER_INIT_MS: int = 30000 # sub_71E586(this + 15, 30000) in sub_7DDE31

var c_field_14: int = 0 # this[14] = 0 in sub_7DDE31
var timer_ms: int = TIMER_INIT_MS # sub_71E45F / sub_71E586(this + 15, 30000)

# TODO_VERIFY: local ConfusedFight scoring/outcome helpers (server-authoritative in ca.exe).
var enabled: bool = false
var target_points: int = 50 # Local-server rule (not on CConfusedFightGameStrategy)
var points_by_slot: Dictionary = {}
var strategy: ConfusedFightGameStrategy = null
var manager: ConfusedFightManager = null
var win_lose_glyph: GOConfusedFightWinLoseGlyph = null
var point_popups: Array[GOConfusedFight10PointUp] = []


# @orig_method: 0x007DDE31 CConfusedFightComponent::CConfusedFightComponent
# @c_ref: ca_part1.c:818835-818844 (sub_7DDE31 -> sub_73D1FF(23), sub_71E586(30000))
func _init(p_target_points: int = 50) -> void:
	super._init(23, "CConfusedFightComponent")
	c_field_14 = 0
	timer_ms = TIMER_INIT_MS
	enabled = false
	target_points = maxi(p_target_points, 10)
	points_by_slot = {}
	strategy = ConfusedFightGameStrategy.new()
	manager = ConfusedFightManager.new()
	win_lose_glyph = GOConfusedFightWinLoseGlyph.new()
	point_popups = []


# @orig_method: 0x007DDE83 CConfusedFightComponent::~CConfusedFightComponent
# @c_ref: ca_part1.c:818847-818853 (sub_7DDE83 -> sub_71E4CB + sub_73D26E)
func dispose() -> void:
	point_popups.clear()
	points_by_slot.clear()
	strategy = null
	manager = null
	win_lose_glyph = null


# TODO_VERIFY: local scoring helper (NOT dtor 0x007DDE83).
func add_points(slot: int, amount: int = 10, x: int = 0, y: int = 0, nickname: String = "") -> int:
	enabled = true
	var pts: int = maxi(int(points_by_slot.get(slot, 0)) + amount, 0)
	points_by_slot[slot] = pts
	var label: String = nickname if not nickname.is_empty() else ("P%d" % (slot + 1))
	if manager != null:
		manager.record_ranking(slot, label, pts)
	var pop: GOConfusedFight10PointUp = GOConfusedFight10PointUp.new()
	pop.popup_at(x, y, amount, 24)
	point_popups.append(pop)
	return pts


# TODO_VERIFY: exact ConfusedFight win/lose decision is server-authoritative in ca.exe (no server binary).
func evaluate_outcome(remaining_ms: int) -> int:
	var local_pts: int = int(points_by_slot.get(0, 0))
	var best_enemy: int = 0
	for k in points_by_slot.keys():
		if int(k) != 0:
			best_enemy = maxi(best_enemy, int(points_by_slot[k]))
	var res: int = -1
	if local_pts >= target_points:
		res = GameplayEnums.EGameResult.RESULT_WIN
	elif best_enemy >= target_points:
		res = GameplayEnums.EGameResult.RESULT_LOSE
	elif remaining_ms <= 0:
		if local_pts > best_enemy:
			res = GameplayEnums.EGameResult.RESULT_WIN
		elif local_pts < best_enemy:
			res = GameplayEnums.EGameResult.RESULT_LOSE
		else:
			res = GameplayEnums.EGameResult.RESULT_DRAW
	if res >= 0 and win_lose_glyph != null:
		win_lose_glyph.show_result_glyph(res, 60)
	return res


# @c_ref: ca_part1.c:sub_7DE323 (vtable+20): ticks 30000ms timer (this+15); when c_field_14==0 and timer elapsed -> sound 79 (sub_673773), sets c_field_14=1, returns 4
const SOUND_HURRY_UP: int = 79
const STEP_RETURN_CODE: int = 4

var emitted_sounds: Array[int] = []


# @orig_method: 0x007DE323 CConfusedFightComponent::Step (vtable+20)
func step_c(delta_ms: int) -> int:
	super.step(delta_ms)
	if timer_ms > 0:
		timer_ms = maxi(0, timer_ms - maxi(delta_ms, 0))
	if c_field_14 == 0 and timer_ms <= 0:
		emitted_sounds.append(SOUND_HURRY_UP)
		c_field_14 = 1
	return STEP_RETURN_CODE


func step(delta_ms: int) -> void:
	step_c(delta_ms)


func step_effects() -> void:
	var kept: Array[GOConfusedFight10PointUp] = []
	for p: GOConfusedFight10PointUp in point_popups:
		if p.step_popup():
			kept.append(p)
	point_popups = kept
	if win_lose_glyph != null:
		win_lose_glyph.step_glyph()

