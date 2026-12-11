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
		ship_effect = GOShipEffect.new(self)
		ship_effect.set_valid(false)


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
		if not base_tpl.is_empty():
			var cur_st: int = state
			var cur_fr: int = anim_index
			bind_template(build_template_name(base_tpl, ship_id, variant), ship_id, _template_states)
			state = cur_st
			anim_index = cur_fr
	prev_bomber_state = -1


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
