# @orig_class: CGOZzolmanBomber
# @status: done
class_name GOZzolmanBomber
extends GOGameBomber

var zzolman_skill_ids: Array[int] = []
var zzolman_skill_cooldowns: Dictionary = {}
var zzolman_wave_index: int = 0


# @orig_method: 0x007BC38B CGOZzolmanBomber::CGOZzolmanBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	zzolman_skill_ids = []
	zzolman_skill_cooldowns = {}
	zzolman_wave_index = 0


# @orig_method: 0x007BC1C6 CGOZzolmanBomber::~CGOZzolmanBomber
func dispose() -> void:
	zzolman_skill_ids.clear()
	zzolman_skill_cooldowns.clear()


func trigger_zzolman_skill(skill_id: int, cooldown_ms: int) -> bool:
	if int(zzolman_skill_cooldowns.get(skill_id, 0)) > 0:
		return false
	if not zzolman_skill_ids.has(skill_id):
		zzolman_skill_ids.append(skill_id)
	zzolman_skill_cooldowns[skill_id] = maxi(cooldown_ms, 0)
	return true
