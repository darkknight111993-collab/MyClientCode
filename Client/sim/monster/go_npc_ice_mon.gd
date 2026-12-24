# @orig_class: CGONpcIceMon
# @c_ref: ca_part1.c:sub_763A2F (ctor -> CGONpcBasicMon), sub_73F0D5/sub_73FB58/sub_73FBAC (CIceMonCollider)
# @status: done
class_name GONpcIceMon
extends GONpcBasicMon

var freeze_duration_ticks: int = 90


# @orig_method: 0x00763A2F CGONpcIceMon::CGONpcIceMon
func _init(p_id: int = 5) -> void:
	super._init(p_id)
	monster_name = "IceMon"
	max_hp = 2
	hp = 2
	move_speed = 2.0
	freeze_duration_ticks = 90
	register_collide_strategy(NpcCollideStrategyFactory.create_for_ice_mon(self))
	bind_template("Monster/IceMon", -1, [])


# @orig_method: 0x00763BE7 CGONpcIceMon::FreezeBomber
func freeze_bomber(bomber: GOBomber) -> GOIceBubble:
	if bomber == null or bomber.is_dead:
		return null
	var ib: GOIceBubble = GOIceBubble.new(bomber.player_slot, freeze_duration_ticks)
	ib.attach_to_bomber(bomber, freeze_duration_ticks)
	return ib
