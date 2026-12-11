# @orig_class: CGOBodyEffectImpl
# @status: done
class_name GOBodyEffectImpl
extends GOBodyEffect

var buff_name: String = ""
var layer_offset_y: int = 0


# @orig_method: 0x0051A8C3 CGOBodyEffectImpl::CGOBodyEffectImpl
func _init(p_buff_name: String = "", p_kind: int = 1) -> void:
	super._init(p_kind)
	buff_name = p_buff_name
	layer_offset_y = 0
	if not p_buff_name.is_empty():
		bind_template("Effect/Body_%s" % p_buff_name, -1, [])


# @orig_method: 0x0051A9E1 CGOBodyEffectImpl::SyncFollow
func sync_follow(bomber: GOBomber) -> bool:
	if bomber == null or bomber.is_dead:
		set_valid(false)
		return false
	set_pos(bomber.pos_x, bomber.pos_y + layer_offset_y)
	return step_body_effect(null)
