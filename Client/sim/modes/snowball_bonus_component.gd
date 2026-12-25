# @orig_class: CSnowBallBonusComponent
# @c_ref: ca_part1.c:806322-806329 (code_0397.c: sub_7D0449 dtor), 806404-806445 (sub_7D05AA ctor -> sub_7D1A7E(0, 1) + sub_7BF16D)
# @status: partial
class_name SnowBallBonusComponent
extends GameComponent

# NOTE: In C++, CSnowBallBonusComponent inherits CSnowBallFightComponent (sub_7D1A7E(0, 1)).
# Kept extending GameComponent in GDScript so `display` can keep its distinct GOSnowballBonusDisplay type
# and MatchController's `is SnowBallFightComponent` check stays unambiguous.
var flag_310: int = 0 # sub_7D1A7E(0, 1)
var flag_311: int = 1 # sub_7D1A7E(0, 1)
var monster_addon: ComponentAddOnMonster = null # sub_7BF16D attached via sub_73CF68 in sub_7D05AA

# TODO_VERIFY: local SnowBallBonus simulation helpers (distinct from 1484B native C state).
var enabled: bool = false
var display: GOSnowballBonusDisplay = null
var big_snow_fx: GOSnowBallBigSnowEffect = null
var fast_cast_fx: GOSnowBallFastCastEffect = null
var lucci_earned: int = 0


# @orig_method: 0x007D05AA CSnowBallBonusComponent::CSnowBallBonusComponent
# @c_ref: ca_part1.c:806404-806445 (sub_7D05AA -> sub_7D1A7E(0, 1), sub_7BF16D, sub_73CF68)
func _init() -> void:
	super._init(20, "CSnowBallBonusComponent")
	flag_310 = 0
	flag_311 = 1
	monster_addon = ComponentAddOnMonster.new()
	add_addon(monster_addon)
	enabled = false
	display = GOSnowballBonusDisplay.new()
	big_snow_fx = GOSnowBallBigSnowEffect.new()
	fast_cast_fx = GOSnowBallFastCastEffect.new()
	lucci_earned = 0


# @orig_method: 0x007D0449 CSnowBallBonusComponent::~CSnowBallBonusComponent
# @c_ref: ca_part1.c:806322-806329 (sub_7D0449 -> sub_7BE847 + sub_7D1217)
func dispose() -> void:
	addons.clear()
	monster_addon = null
	big_snow_fx = null
	fast_cast_fx = null


# @orig_method: 0x007D0D09 CSnowBallFightComponent::CanHandleBomberDeath (inherited)
func can_handle_bomber_death(_bomber: Variant = null) -> bool:
	return true


# @orig_method: 0x007D0A3D CSnowBallBonusComponent::InitComponent (vtable+16)
# @c_ref: ca_part1.c:sub_7D0A3D: only runs sub_7D28AF(-1) when flag_310 == 1 (0 in CSnowBallBonusComponent)
func init_component(_context: Variant = null) -> void:
	if flag_310 == 1:
		enabled = true


func on_packet(opcode: int, payload: Variant = null) -> bool:
	if monster_addon != null and payload is Dictionary:
		if monster_addon.handle_addon_packet(opcode, payload as Dictionary):
			return true
	return super.on_packet(opcode, payload)


# TODO_VERIFY: local bonus collection helper (NOT ctor 0x007D05AA).
func collect_target(x: int, y: int, lucci: int = 50, is_big: bool = false) -> void:
	enabled = true
	lucci_earned += maxi(lucci, 0)
	if display != null:
		display.add_bonus(lucci)
	if is_big and big_snow_fx != null:
		big_snow_fx.play_at(x, y, 20)
	elif fast_cast_fx != null:
		fast_cast_fx.trigger_cast(x, y, 15)

