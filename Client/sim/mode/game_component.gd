# @orig_class: CComponent
# @c_ref: sub_73D4B0 (game_screen_matrix.md: base CComponent + 24-case mode component factory)
# @status: done
class_name GameComponent
extends RefCounted

const TOTAL_FACTORY_CASES: int = 24
const UNKNOWN_SERVER_EVENT_RULES: String = "UNKNOWN_SERVER_MODE_RULES"

var mode_id: int = 0
var component_name: String = "CComponent"
var addons: Array[IComponentAddOn] = []
var active: bool = false


# @c_ref: CComponent::CComponent
func _init(p_mode_id: int = 0, p_name: String = "CComponent") -> void:
	mode_id = p_mode_id
	component_name = p_name
	addons = []
	active = false


func add_addon(addon: IComponentAddOn) -> void:
	if addon != null and not addons.has(addon):
		addons.append(addon)


func on_start() -> void:
	active = true


func step(delta_ms: int) -> void:
	for a: IComponentAddOn in addons:
		if a != null:
			a.step_addon(delta_ms)


func on_end() -> void:
	active = false


# @c_ref: sub_73D4B0 (24-case mode component factory)
static func create_for_case(case_id: int) -> RefCounted:
	match case_id:
		0:
			return DefaultComponent.new()
		1:
			return TimebombComponent.new()
		2:
			return SuperFighterComponent.new()
		3:
			return SuperFighterComponent2.new()
		4:
			return FighterOfLegendComponent.new()
		5:
			return SnowBearComponent.new()
		6:
			return ZzolmanComponent.new()
		7:
			return BonusComponent.new()
		8:
			return RPGComponent.new()
		9:
			return StageClearComponent.new()
		10:
			return TutorialComponent.new()
		11:
			return TakeCareOfEventComponent.new()
		12:
			return HiddenCatchCompetitionComponent.new()
		13:
			return HiddenCatchNormalComponent.new()
		14:
			return HiddenCatchSingleComponent.new()
		15:
			return MonSeason2Component.new()
		_:
			if case_id >= 0 and case_id < TOTAL_FACTORY_CASES:
				return DefaultComponent.new(case_id)
			return null
