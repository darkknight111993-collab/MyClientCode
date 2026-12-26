# @orig_class: CComponent
# @c_ref: ca_part1.c:sub_73D1FF (0x0073D1FF ctor, L674392-674406), sub_73C60A (+16, L673583-673605), sub_73C764 (+20, L673683-673716), sub_73C65E (+60, L673608-673630), sub_73B7A8 (+100, L672728-672731), sub_73D4B0 (factory 27 cases, L674538-674829), sub_73D3C2 (HiddenCatch factory cases 28/29/31, L674493-674527)
# @status: verified
class_name GameComponent
extends RefCounted

# @c_ref: ca_part1.c:sub_73D4B0 (27 case IDs: 0..33) & sub_73D3C2 (3 HiddenCatch case IDs: 28, 29, 31)
const TOTAL_FACTORY_CASES: int = 27
const RESOLVED_CPP_CASE_IDS: Array[int] = [
	0, 1, 2, 4, 5, 6, 7, 8, 10, 11, 12, 13, 14, 15,
	16, 17, 18, 19, 20, 21, 22, 23, 26, 27, 30, 32, 33,
]
const HIDDEN_CATCH_CASE_IDS: Array[int] = [28, 29, 31]
# Server-side mode rule validation remains Unknown (no server binary)
const UNKNOWN_SERVER_EVENT_RULES: String = "UNKNOWN_SERVER_MODE_RULES"

var mode_id: int = 0 # this[4] = a2 in sub_73D1FF
var component_name: String = "CComponent"
var addons: Array[IComponentAddOn] = [] # this+20 (list iterated by sub_73C60A/sub_73C764/sub_73C65E)
var subobjects_36: Array = [] # this+36 (8B-stride array stepped in sub_73C764 via vtable+12)
var c_byte_32: int = 0 # *((_BYTE*)this + 32) = 0 in sub_73D1FF
var c_field_13: int = 0 # this[13] = 0 in sub_73D1FF
var active: bool = false


# @orig_method: 0x0073D1FF CComponent::CComponent
# @c_ref: ca_part1.c:sub_73D1FF (L674392-674406)
func _init(p_mode_id: int = 0, p_name: String = "CComponent") -> void:
	mode_id = p_mode_id
	component_name = p_name
	addons = []
	subobjects_36 = []
	c_byte_32 = 0
	c_field_13 = 0
	active = false


func add_addon(addon: IComponentAddOn) -> void:
	if addon != null and not addons.has(addon):
		addons.append(addon)


func on_start() -> void:
	active = true
	on_enter_addons()


# @orig_method: 0x0073C60A CComponent::InitAddOns (vtable+16)
# @c_ref: ca_part1.c:sub_73C60A (L673583-673605) — invokes addon vtable+12
func on_init_addons() -> void:
	for a: IComponentAddOn in addons:
		if a != null and a.has_method("on_init"):
			a.call("on_init")


# @orig_method: 0x0073C764 CComponent::Step (vtable+20)
# @c_ref: ca_part1.c:sub_73C764 (L673683-673716) — ticks addons (+20 -> +8) then subobjects (+36 -> +12)
func step(delta_ms: int) -> void:
	for a: IComponentAddOn in addons:
		if a != null:
			a.step_addon(delta_ms)
	for sub_obj in subobjects_36:
		if sub_obj != null and sub_obj.has_method("step"):
			sub_obj.call("step", delta_ms)


# @orig_method: 0x0073C65E CComponent::EnterAddOns (vtable+60)
# @c_ref: ca_part1.c:sub_73C65E (L673608-673630) — invokes addon vtable+80
func on_enter_addons() -> void:
	for a: IComponentAddOn in addons:
		if a != null and a.has_method("on_enter"):
			a.call("on_enter")


# @orig_method: 0x0073B7A8 CComponent::CanHandleBomberDeath (vtable+100)
# @c_ref: ca_part1.c:sub_73B7A8 (L672728-672731) — returns 0 in base; queried by CGameStage::sub_709969
func can_handle_bomber_death(_bomber_arg: Variant = null) -> int:
	return 0


# @orig_method: 0x0073C6B2 CComponent::OnPacket (vtable+64)
# @c_ref: ida:sub_73C6B2 (0x0073C6B2) — iterates addons (+20) and invokes addon vtable+20 (OnPacket)
func on_packet(opcode: int, payload: Variant = null) -> bool:
	var handled: bool = false
	for a: IComponentAddOn in addons:
		if a == null:
			continue
		if a.has_method("handle_addon_packet") and payload is Dictionary:
			if bool(a.call("handle_addon_packet", opcode, payload)):
				handled = true
		elif a.has_method("on_packet"):
			if bool(a.call("on_packet", opcode, payload)):
				handled = true
	return handled


func on_end() -> void:
	active = false


# @orig_method: 0x0073D3C2 CreateHiddenCatchComponent
# @c_ref: ca_part1.c:sub_73D3C2 (L674493-674527) — cases 28 (Normal), 29 (Competition), 31 (Single)
static func create_hidden_catch_for_case(case_id: int) -> RefCounted:
	match case_id:
		28:
			return HiddenCatchNormalComponent.new()
		29:
			return HiddenCatchCompetitionComponent.new()
		31:
			return HiddenCatchSingleComponent.new()
		_:
			return null


# @orig_method: 0x0073D4B0 CreateComponent
# @c_ref: ca_part1.c:sub_73D4B0 (L674538-674829, 27 C++ cases; delegates 28/29/31 to sub_73D3C2)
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
		28, 29, 31:
			return create_hidden_catch_for_case(case_id)
		30:
			return NpcCaptainComponent.new()
		33:
			return SnowBearComponent.new()
		_:
			return null
