# @orig_class: CConfusedFightComponent
# @status: done
class_name ConfusedFightComponent
extends GameComponent

var enabled: bool = false
var points_by_slot: Dictionary = {}
var strategy: ConfusedFightGameStrategy = null
var manager: ConfusedFightManager = null
var win_lose_glyph: GOConfusedFightWinLoseGlyph = null
var point_popups: Array[GOConfusedFight10PointUp] = []


# @orig_method: 0x007DDE31 CConfusedFightComponent::CConfusedFightComponent
func _init(p_target_points: int = 50) -> void:
	enabled = false
	points_by_slot = {}
	strategy = ConfusedFightGameStrategy.new(p_target_points)
	manager = ConfusedFightManager.new()
	win_lose_glyph = GOConfusedFightWinLoseGlyph.new()
	point_popups = []


# @orig_method: 0x007DDE83 CConfusedFightComponent::AddPoints
func add_points(slot: int, amount: int = 10, x: int = 0, y: int = 0, nickname: String = "") -> int:
	enabled = true
	var pts: int = maxi(int(points_by_slot.get(slot, 0)) + amount, 0)
	points_by_slot[slot] = pts
	var label: String = nickname if not nickname.is_empty() else ("P%d" % (slot + 1))
	manager.record_ranking(slot, label, pts)
	var pop: GOConfusedFight10PointUp = GOConfusedFight10PointUp.new()
	pop.popup_at(x, y, amount, 24)
	point_popups.append(pop)
	return pts


func evaluate_outcome(remaining_ms: int) -> int:
	var local_pts: int = int(points_by_slot.get(0, 0))
	var best_enemy: int = 0
	for k in points_by_slot.keys():
		if int(k) != 0:
			best_enemy = maxi(best_enemy, int(points_by_slot[k]))
	var res: int = strategy.evaluate_score_outcome(local_pts, best_enemy, remaining_ms)
	if res >= 0:
		win_lose_glyph.show_result_glyph(res, 60)
	return res


func step_effects() -> void:
	var kept: Array[GOConfusedFight10PointUp] = []
	for p: GOConfusedFight10PointUp in point_popups:
		if p.step_popup():
			kept.append(p)
	point_popups = kept
	win_lose_glyph.step_glyph()
