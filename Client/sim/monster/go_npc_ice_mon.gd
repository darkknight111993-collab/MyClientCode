# @orig_class: CGONpcIceMon
# @status: done
class_name GONpcIceMon
extends GONpcObject

var freeze_duration_ticks: int = 90


# @orig_method: 0x00763A2F CGONpcIceMon::CGONpcIceMon
func _init(p_id: int = 5) -> void:
	super._init(p_id, "IceMon", 2, 2.0, false)
	freeze_duration_ticks = 90
	collide_strategy = IceMonCollider.new()
	bind_template("Monster/IceMon", -1, [])


# @orig_method: 0x00763BE7 CGONpcIceMon::FreezeBomber
func freeze_bomber(bomber: GOBomber) -> GOIceBubble:
	if bomber == null or bomber.is_dead:
		return null
	var ib: GOIceBubble = GOIceBubble.new(bomber.player_slot, freeze_duration_ticks)
	ib.attach_to_bomber(bomber, freeze_duration_ticks)
	return ib
