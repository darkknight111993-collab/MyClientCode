# @orig_class: CGOHiddenCatchBomber
# @status: done
class_name GOHiddenCatchBomber
extends GOGameBomber

const ITEM_HC_HINT: String = "Item/ItemHCHint"
const PACKET_OP_HC_HINT: int = 222
const POINT_EFFECT_OFFSET_X: int = -19
const POINT_EFFECT_OFFSET_Y: int = -38

var aux_state: int = 0
var point_effect: GOHiddenCatchBombPointEffect = null
var emitted_hc_packets: Array[int] = []


# @orig_method: 0x0048A3B3 CGOHiddenCatchBomber::CGOHiddenCatchBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	aux_state = 0
	point_effect = null


# @orig_method: 0x0048A8A4 CGOHiddenCatchBomber::OnAcquireItem
func on_acquire_item(item_name: String, is_local_active: bool = true, states: Array = []) -> void:
	if item_name == ITEM_HC_HINT:
		emitted_hc_packets.append(PACKET_OP_HC_HINT)
	if is_local_active:
		point_effect = GOHiddenCatchBombPointEffect.new(self, true)
		point_effect.init_bomber_effect(self, GOHiddenCatchBombPointEffect.EFFECT_PATH, states)
		point_effect.set_pos(s32(pos_x + POINT_EFFECT_OFFSET_X), s32(pos_y + POINT_EFFECT_OFFSET_Y))
		point_effect.set_valid(true)


# @orig_method: 0x0048A4E0 CGOHiddenCatchBomber::StepAnim
func step_anim() -> int:
	if point_effect != null and point_effect.is_valid:
		point_effect.step_anim()
		point_effect.set_pos(s32(pos_x + POINT_EFFECT_OFFSET_X), s32(pos_y + POINT_EFFECT_OFFSET_Y))
	return super.step_anim()


func get_mode_render_extras() -> Dictionary:
	var has_pt: bool = point_effect != null and point_effect.is_valid
	return {
		"mode_kind": "hidden_catch",
		"point_effect_visible": has_pt,
		"point_effect_template": GOHiddenCatchBombPointEffect.MANIFEST_EFFECT_PATH if has_pt else "",
		"point_effect_pos": point_effect.get_pos() if point_effect != null else Vector2i.ZERO,
	}


# @orig_method: 0x0048A532 CGOHiddenCatchBomber::Render
func get_render_state(elapsed_ms: int = 0) -> Dictionary:
	return super.get_render_state(elapsed_ms)
