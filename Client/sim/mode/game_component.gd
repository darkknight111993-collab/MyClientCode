# @orig_class: CComponent
# @c_ref: sub_73D4B0 (game_screen_matrix.md §7.1, game_unknown_15: exact 24 C++ case IDs incl. 16/32 AIBattle, 26 FighterOfLegend, 33 SnowBear)
# @status: done
class_name GameComponent
extends RefCounted

const TOTAL_FACTORY_CASES: int = 24
const RESOLVED_CPP_CASE_IDS: Array[int] = [
	0, 1, 2, 4, 5, 6, 7, 8, 10, 11, 12, 13, 14, 15,
	16, 17, 18, 19, 20, 21, 22, 23, 26, 27, 30, 32, 33,
]
# Server-side mode rule validation remains Unknown (no server binary)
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


# @c_ref: sub_73D4B0 (ca_part1.c:674538-674829, game_screen_matrix.md §7.1 exact 24 C++ cases)
static func create_for_case(case_id: int, is_snowball_bonus: bool = false) -> RefCounted:
	match case_id:
		0:
			return DefaultComponent.new()
		1:
			return KartComponent.new()
		2:
			return BulaComponent.new()
		4:
			return RabbitCatchComponent.new()
		5:
			return WriggleComponent.new()
		6:
			return ZombieComponent.new()
		7:
			return GoldFlagComponent.new()
		8:
			return CloverComponent.new()
		10:
			return SurvivalComponent.new()
		11:
			return HedgehogComponent.new()
		12:
			return CaptainComponent.new()
		13:
			return TimebombComponent.new()
		14:
			return StageClearComponent.new()
		15:
			return TutorialComponent.new()
		16, 32:
			return AIBattleComponent.new()
		17:
			return RPGComponent.new()
		18:
			return SuperFighterComponent.new()
		19:
			return ZzolmanComponent.new()
		20:
			return SnowBallBonusComponent.new() if is_snowball_bonus else SnowBallFightComponent.new()
		21:
			return SuperFighterComponent2.new()
		22:
			return MonSeason2Component.new()
		23:
			return ConfusedFightComponent.new()
		26:
			return FighterOfLegendComponent.new()
		27:
			return IamBossComponent.new()
		30:
			return NpcCaptainComponent.new()
		33:
			return SnowBearComponent.new()
		_:
			return null
