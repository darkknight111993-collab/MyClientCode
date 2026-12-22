# @orig_class: CNpcCaptainComponent
# @status: done
class_name NpcCaptainComponent
extends GameComponent

var enabled: bool = false
var captain_npc_id: int = 0
var captain_hp: int = 10
var captain_max_hp: int = 10


# @orig_method: 0x00441F7F CNpcCaptainComponent::CNpcCaptainComponent
func _init() -> void:
	enabled = false
	captain_npc_id = 0
	captain_hp = 10
	captain_max_hp = 10


# @orig_method: 0x00441FD7 CNpcCaptainComponent::InitNpcCaptain
func init_npc_captain(p_npc_id: int, p_hp: int = 10) -> void:
	enabled = true
	captain_npc_id = p_npc_id
	captain_max_hp = maxi(p_hp, 1)
	captain_hp = captain_max_hp


func damage_captain(amount: int = 1) -> bool:
	captain_hp = maxi(captain_hp - maxi(amount, 1), 0)
	return captain_hp <= 0
