# @orig_class: CGOItemEffect
# @status: done
class_name GOItemEffect
extends GameObject

var effect_kind: int = 0
var icon_path: String = ""
var has_icon_sprite: bool = false
var owner: GameObject = null
var rise_step: int = 10
var rise_offset_y: int = 0
var rise_phase: int = 0
var draw_scale: float = 1.0
var use_rect_draw: bool = false


static func _f32(v: float) -> float:
	var arr := PackedFloat32Array([v])
	return arr[0]


# @orig_method: 0x0058BA7C CGOItemEffect::CGOItemEffect
func _init(p_owner: GameObject = null, p_icon_path: String = "", p_effect_kind: int = 0) -> void:
	owner = p_owner
	icon_path = p_icon_path
	effect_kind = s32(p_effect_kind)
	has_icon_sprite = false
	rise_step = 10
	rise_offset_y = 0
	rise_phase = 0
	draw_scale = 1.0
	use_rect_draw = false


# @orig_method: 0x005898BB CGOItemEffect::Init
func init_item_effect(
	p_owner: GameObject = null,
	p_icon_path: String = "",
	p_effect_kind: int = -1,
	states: Array = []
) -> bool:
	if p_owner != null:
		owner = p_owner
	if owner == null:
		set_valid(false)
		return false
	if not p_icon_path.is_empty():
		icon_path = p_icon_path
	if p_effect_kind >= 0:
		effect_kind = s32(p_effect_kind)

	draw_scale = 1.0
	use_rect_draw = false
	var tpl_name: String = ""
	var target_state: int = 0
	match effect_kind:
		0:
			tpl_name = "Item/BattleRewardEffect"
		1, 4, 7, 9:
			tpl_name = "Item/AIBattleE_RewardEffect"
		2:
			tpl_name = "Item/LiquidMedicine"
			target_state = 1
		3:
			tpl_name = "Item/MonsterEventReward_Effect"
		5:
			tpl_name = "Item/BonusBigE_RewardEffect"
		6:
			tpl_name = "Item/BattleRewardEffect"
			draw_scale = _f32(2.0 / 3.0)
			use_rect_draw = true
		8:
			tpl_name = "Item/DarkHeroRewardEffect"
		_:
			set_valid(false)
			return false

	bind_template(tpl_name, -1, states)
	set_state(target_state)
	has_icon_sprite = not icon_path.is_empty()
	if owner != null:
		set_pos(owner.pos_x, owner.pos_y - 10)
	rise_step = 10
	rise_offset_y = 0
	rise_phase = 0
	anim_index = 0
	anim_counter = 0
	set_valid(true)
	sync_last_update_pos()
	return true


# @orig_method: 0x00580EA3 CGOItemEffect::StepAnim
func step_anim() -> int:
	if owner == null:
		set_valid(false)
		return 0
	if rise_phase == 0:
		rise_offset_y = s32(rise_offset_y + rise_step)
		rise_step = s32(rise_step - 1)
		if rise_step <= 0:
			rise_phase = 1
	elif rise_phase == 1:
		rise_offset_y = s32(rise_offset_y - rise_step)
		rise_step = s32(rise_step + 1)
		if rise_offset_y < -20:
			rise_offset_y = -20
	set_pos(owner.pos_x, owner.pos_y)
	var res: int = super.step_anim()
	if res == 2:
		set_valid(false)
	return res


# @orig_method: 0x00587F87 CGOItemEffect::Draw
func get_icon_draw_pos() -> Vector2i:
	return Vector2i(pos_x, s32(pos_y - rise_offset_y - 20))


func should_draw_icon() -> bool:
	if rise_phase == 1:
		var scaled: int = s32(10 * rise_step)
		if (scaled & 0xFFFFFFFF) > 0xFF and scaled != 0:
			return false
	return true
