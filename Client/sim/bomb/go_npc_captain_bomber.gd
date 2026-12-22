# @orig_class: CGONpcCaptainBomber
# @status: done
class_name GONpcCaptainBomber
extends GOGameBomber

var game_mode: int = GameplayEnums.EGameMode.MODE_CAPTAIN

var npc_captain_state: int = 0
var npc_captain_hp: int = 3
var crown_timer_ms: int = -1
var crown_visible: bool = true


# @orig_method: 0x00441A61 CGONpcCaptainBomber::CGONpcCaptainBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	npc_captain_state = 0
	npc_captain_hp = 3
	crown_timer_ms = -1
	crown_visible = true


# @orig_method: 0x00441913 CGONpcCaptainBomber::~CGONpcCaptainBomber
func dispose() -> void:
	npc_captain_state = 0
	crown_visible = false
	crown_timer_ms = -1


func set_npc_captain_state(new_state: int) -> void:
	npc_captain_state = new_state


func apply_npc_captain_damage(amount: int) -> bool:
	if amount <= 0:
		return false
	npc_captain_hp = maxi(npc_captain_hp - amount, 0)
	return npc_captain_hp == 0
