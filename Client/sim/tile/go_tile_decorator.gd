# @orig_class: CGOTileDecorator
# @status: done
class_name GOTileDecorator
extends GameObject

var deco_param_a: int = 0
var deco_param_b: int = 0
var deco_param_c: int = 0
var deco_param_d: int = 0
var deco_name: String = ""


# @orig_method: 0x005BEF8F CGOTileDecorator::CGOTileDecorator
func _init(
	p_tpl_name: String = "",
	p_c: int = 0,
	p_d: int = 0,
	p_a: int = 0,
	p_b: int = 0,
	states: Array = []
) -> void:
	deco_param_a = s32(p_a)
	deco_param_b = s32(p_b)
	deco_param_c = s32(p_c)
	deco_param_d = s32(p_d)
	deco_name = p_tpl_name
	if not p_tpl_name.is_empty():
		bind_template(p_tpl_name, -1, states)


# @orig_method: 0x0072BC53 CGOTileDecorator::CGOTileDecorator(copy)
func clone_decorator() -> GOTileDecorator:
	var copy := GOTileDecorator.new("", deco_param_c, deco_param_d, deco_param_a, deco_param_b)
	copy.deco_name = deco_name
	copy.do_not_repeat_flag = do_not_repeat_flag
	copy.is_valid = is_valid
	copy.state = state
	copy.anim_index = anim_index
	copy.anim_counter = anim_counter
	copy.pos_x = pos_x
	copy.pos_y = pos_y
	copy.last_update_x = last_update_x
	copy.last_update_y = last_update_y
	copy.template_name = template_name
	copy.template_id = template_id
	copy._template_states = _template_states
	return copy
