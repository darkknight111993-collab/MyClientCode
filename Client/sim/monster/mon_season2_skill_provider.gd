# @orig_class: CMonSeason2SkillProvider
# @c_ref: ca_part1.c:sub_57017F (L303821-303841 ctor -> ISkillComponentInfoProvider), sub_7DB601 (L816523-816536, a3 = 4), sub_7DAACE (sp_counted_impl_p)
# @status: partial
class_name MonSeason2SkillProvider
extends ISkillComponentInfoProvider

const DEFAULT_SLOT_COUNT: int = 4 # sub_7DB601 L816527: v16 = 4
const RANDOM_BANDS: int = 20      # sub_57017F L303838: sub_654153(0) % 20

var game_stage: Variant = null    # this[5] = a2
var skill_slots: Array[int] = []  # this[1..3] vector of a3 ints


# @orig_method: 0x0057017F CMonSeason2SkillProvider::CMonSeason2SkillProvider
func _init(p_game_stage: Variant = null, p_slot_count: int = DEFAULT_SLOT_COUNT, p_rng_seed: int = -1) -> void:
	# WeakRef avoids a strong cycle when MonSeason2Component passes self as owner.
	game_stage = weakref(p_game_stage) if p_game_stage is Object else p_game_stage
	skill_slots.clear()
	var count: int = maxi(p_slot_count, 0)
	var rng := RandomNumberGenerator.new()
	if p_rng_seed >= 0:
		rng.seed = p_rng_seed
	else:
		rng.randomize()
	for i: int in range(count):
		skill_slots.append(i + count * (rng.randi() % RANDOM_BANDS))


func get_skill_slots() -> Array[int]:
	return skill_slots
