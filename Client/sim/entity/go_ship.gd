# @orig_class: CGOShip
# @status: done
class_name GOShip
extends GameObject

var ship_id: int = 0
var variant: int = 0
var is_double_mode: bool = false
var attr_speed: Array[int] = [0, 0]
var attr_stats: Array[int] = [0, 0, 0, 0, 0]
var _owner_ref: WeakRef = null
var owner: GameObject:
	get:
		if _owner_ref == null:
			return null
		return _owner_ref.get_ref() as GameObject
	set(v):
		_owner_ref = weakref(v) if v != null else null
var prev_bomber_state: int = -1
var ship_effect: GOShipEffect = null
var owner_mount_dir: int = 0
var owner_tier: int = 0
var base_template_name: String = ""


# @orig_method: 0x005BC4E0 CGOShip::CGOShip
func _init(p_owner: GameObject = null) -> void:
	ship_id = 0
	variant = 0
	is_double_mode = false
	attr_speed = [0, 0]
	attr_stats = [0, 0, 0, 0, 0]
	owner = p_owner
	prev_bomber_state = -1
	ship_effect = null
	owner_mount_dir = 0
	owner_tier = 0
	base_template_name = ""


# @orig_method: 0x005BC742 CGOShip::BuildTemplateName
static func build_template_name(base_name: String, p_ship_id: int, p_variant: int) -> String:
	if p_ship_id == AssetEnums.EShipId.SHIP_SHARK:
		return "%s%02d" % [base_name, p_variant]
	return base_name


# @orig_method: 0x005BC88E CGOShip::Init
func init_ship(
	p_ship_id: int,
	p_variant: int = 0,
	p_item_info: Dictionary = {},
	p_base_tpl: String = "",
	p_states: Array = []
) -> void:
	ship_id = s32(p_ship_id)
	variant = s32(p_variant)
	owner_tier = 0
	base_template_name = p_base_tpl
	is_double_mode = int(p_item_info.get("double_flag", 0)) == 2
	var raw_speed: Variant = p_item_info.get("attr_speed", [])
	if raw_speed is Array:
		var s_arr: Array = raw_speed as Array
		for i in range(2):
			attr_speed[i] = s32(int(s_arr[i])) if i < s_arr.size() else 0
	var raw_stats: Variant = p_item_info.get("attr_stats", [])
	if raw_stats is Array:
		var st_arr: Array = raw_stats as Array
		for i in range(5):
			attr_stats[i] = s32(int(st_arr[i])) if i < st_arr.size() else 0

	if not p_base_tpl.is_empty() or not p_states.is_empty():
		var tpl: String = build_template_name(p_base_tpl, ship_id, variant)
		bind_template(tpl, ship_id, p_states)
	set_state_and_reset(7)
	set_valid(true)
	prev_bomber_state = -1
	if ship_id == AssetEnums.EShipId.SHIP_SHARK:
		# @c_ref: 0x005BC14E CGOShipEffectSharkEatBomb (Effect/ShipEffect_EatBomb01)
		ship_effect = GOShipEffectSharkEatBomb.new(self)
		ship_effect.set_valid(false)
	else:
		ship_effect = null


# @c_ref: sub_597EC6 (ca_part1.c:338827-338837) — secondary speed falls back to primary attr_speed[0] when 0
func get_secondary_speed() -> int:
	if attr_speed.size() >= 2 and attr_speed[1] != 0:
		return attr_speed[1]
	return attr_speed[0] if not attr_speed.is_empty() else 0


func has_ability(ability_code: int) -> bool:
	if ability_code == 0:
		return false
	for a: int in attr_stats:
		if a == ability_code:
			return true
	return false


# @orig_method: 0x005BC639 CGOShip::IsSpecialMountAnim
func is_special_mount_anim() -> bool:
	return (
		(ship_id == AssetEnums.EShipId.SHIP_KART or ship_id == AssetEnums.EShipId.SHIP_KART_11)
		and state >= 8
		and state <= 11
	)


# @orig_method: 0x005BC676 CGOShip::IsMountAnim
func is_mount_anim() -> bool:
	return (
		(
			ship_id == AssetEnums.EShipId.SHIP_TANK
			or ship_id == AssetEnums.EShipId.SHIP_MON_S2_TANK
			or ship_id == AssetEnums.EShipId.SHIP_MON_S2_UPGRADE_TANK
			or ship_id == AssetEnums.EShipId.SHIP_SHARK
		)
		and state >= 8
		and state <= 11
	)


# @orig_method: 0x005BC717 CGOShip::IsSharkEatAnim
func is_shark_eat_anim() -> bool:
	return ship_id == AssetEnums.EShipId.SHIP_SHARK and state >= 12 and state <= 15


# @orig_method: 0x005BC7C9 CGOShip::OnActionEnd
func on_action_end(p_owner_tier: int = -1, base_tpl: String = "") -> void:
	var tier: int = p_owner_tier if p_owner_tier >= 0 else owner_tier
	if ship_id == AssetEnums.EShipId.SHIP_SHARK:
		variant = 0 if tier == 0 else (2 if tier >= 3 else 1)
		var eff_base: String = base_tpl if not base_tpl.is_empty() else base_template_name
		if not eff_base.is_empty():
			var cur_st: int = state
			var cur_fr: int = anim_index
			bind_template(build_template_name(eff_base, ship_id, variant), ship_id, _template_states)
			state = cur_st
			anim_index = cur_fr
	prev_bomber_state = -1


# @c_ref: 0x005BC7C9 CGOShip::OnActionEnd — update Shark tier (0->Shark00, 1..2->Shark01, >=3->Shark02)
func set_shark_eaten_tier(eaten: int, immediate_rebind: bool = true) -> void:
	owner_tier = clampi(eaten, 0, 3)
	if ship_id == AssetEnums.EShipId.SHIP_SHARK:
		variant = 0 if owner_tier == 0 else (2 if owner_tier >= 3 else 1)
		if immediate_rebind and not base_template_name.is_empty():
			var cur_st: int = state
			var cur_fr: int = anim_index
			bind_template(build_template_name(base_template_name, ship_id, variant), ship_id, _template_states)
			state = cur_st
			anim_index = cur_fr


# @c_ref: 0x005BC3BD CGOShipEffectSharkEatBomb::Trigger
func trigger_shark_eat_effect(states: Array = []) -> bool:
	if ship_id != AssetEnums.EShipId.SHIP_SHARK:
		return false
	if ship_effect == null or not (ship_effect is GOShipEffectSharkEatBomb):
		ship_effect = GOShipEffectSharkEatBomb.new(self)
	return (ship_effect as GOShipEffectSharkEatBomb).trigger(states, 0)


func _get_owner_mount_dir() -> int:
	if owner != null and owner.has_method("get_mount_dir"):
		return int(owner.call("get_mount_dir"))
	return owner_mount_dir


# @orig_method: 0x005BCA63 CGOShip::StepAnim
func step_anim() -> int:
	if owner == null:
		return super.step_anim()
	if ship_effect != null and ship_effect.is_valid:
		ship_effect.step_anim()
	var base_dir: int = _get_owner_mount_dir()
	if is_special_mount_anim() or is_mount_anim():
		var res: int = super.step_anim()
		set_state(base_dir + 8)
		if res != 2:
			return res
		on_action_end()
	elif is_shark_eat_anim():
		var res: int = super.step_anim()
		set_state(base_dir + 12)
		if res != 2:
			return res
		on_action_end()

	var b_state: int = owner.get_state()
	var b_frame: int = owner.anim_index
	var b_counter: int = owner.anim_counter
	if b_state >= 39 and b_state <= 42:
		set_state_and_reset((b_frame + b_state - 35) % 4)
		anim_index = 0
		anim_counter = b_counter
	elif b_state >= 8 and b_state <= 11:
		if prev_bomber_state == b_state:
			super.step_anim()
		else:
			prev_bomber_state = b_state
			set_state_and_reset(base_dir + 4)
	elif b_state >= 4 and b_state <= 7:
		set_state_and_reset(base_dir)
		anim_index = b_frame
		anim_counter = b_counter
	else:
		set_state_and_reset(7)
	return 0


# @orig_method: 0x005BC330 CGOShip::Draw
func get_ship_draw_z() -> int:
	return get_y_sort_key()
