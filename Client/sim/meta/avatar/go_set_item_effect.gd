# @orig_class: CGOSetItemEffect
# @c_ref: code_0567.c sub_96C59D, sub_96C5DD, sub_96C5E4, sub_96C643, sub_96C6E5, sub_96C76E
# @status: done
class_name GOSetItemEffect
extends GameObject

# Verified Drive ObjectTable entries (strings 0xC838DC / 0xC838F0, ObjectTable id 444 & 445)
const TEMPLATE_SET_ITEM_EFFECT: String = "Game/SetItemEffect"
const TEMPLATE_SET_ITEM_EFFECT_GOLDEN_GIRL: String = "Game/SetItemEffect_GoldenGirl"

var owner: GameObject = null               # this+144 (CGameObject*)
var is_golden_girl: bool = false           # this+148 (char/bool)

# Compatibility fields for existing avatar/pet tests
var set_id: int = -1
var aura_tick: int = 0
var active: bool = false


# @orig_method: 0x0096C59D CGOSetItemEffect::CGOSetItemEffect
func _init(p_set_id: int = -1, p_owner: GameObject = null) -> void:
	super._init()
	owner = p_owner
	is_golden_girl = false
	set_id = p_set_id
	aura_tick = 0
	active = p_set_id >= 0 or p_owner != null
	set_valid(active)


# @orig_method: 0x0096C5E4 CGOSetItemEffect::~CGOSetItemEffect
func dispose() -> void:
	owner = null
	is_golden_girl = false
	active = false
	set_valid(false)


# @orig_method: 0x0096C5DD CGOSetItemEffect::IsGoldenGirl
func get_is_golden_girl() -> bool:
	return is_golden_girl


# @orig_method: 0x0096C76E CGOSetItemEffect::ResolveTemplate
func resolve_template_for_kind(p_kind: int) -> String:
	if p_kind == 1:
		is_golden_girl = false
		return TEMPLATE_SET_ITEM_EFFECT
	if p_kind == 2:
		is_golden_girl = true
		return TEMPLATE_SET_ITEM_EFFECT_GOLDEN_GIRL
	return ""


# @orig_method: 0x0096C643 CGOSetItemEffect::Draw
func get_owner_draw_pos(p_cam_offset: Vector2i = Vector2i.ZERO) -> Vector2i:
	if owner == null:
		return Vector2i.ZERO
	return Vector2i(owner.pos_x + p_cam_offset.x, owner.pos_y + p_cam_offset.y)


# @orig_method: 0x0096C6E5 CGOSetItemEffect::DrawAtFrame
func can_draw_on_owner() -> bool:
	return owner != null


# Compatibility helpers for existing tests (test_inventory_avatar_pet.gd)
func activate_set(p_set_id: int, x: int, y: int) -> void:
	set_id = p_set_id
	active = p_set_id >= 0
	set_pos(x, y)
	set_valid(active)


func step_aura(x: int, y: int) -> void:
	if not active:
		return
	aura_tick += 1
	set_pos(x, y)
