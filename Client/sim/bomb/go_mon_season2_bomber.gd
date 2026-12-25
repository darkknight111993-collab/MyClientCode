# @orig_class: CGOMonSeason2Bomber
# @c_ref: ca_part1.c:sub_7D5847, sub_7D55DA, sub_7D531D, sub_7D5A1B
# @status: done
class_name GOMonSeason2Bomber
extends GOMonGameBomber

## CGOMonSeason2Bomber inherits CGOMonGameBomber (sub_7B5887) + CSkillCharacter (this+3154).
## Ctor sub_7D5847 initializes this[3155]=char_handle, this[3156]=body_handle,
## protected int this+3157 = 2 (sub_4419FE(this + 3157, 2)), and skill effect vectors
## at this+3189 and this+3193.

const DEFAULT_SEASON2_STAT_3157: int = 2  # sub_7D5847: sub_4419FE(this + 3157, 2)

var season2_stat_3157: int = DEFAULT_SEASON2_STAT_3157  # this+3157 (protected int = 2)
var season2_flag_3160: int = 0                          # this[3160] = 0 in sub_7D5847
var skill_entries_a: Array = []                         # this+3189 (12-byte vector)
var skill_entries_b: Array = []                         # this+3193 (12-byte vector)


# @orig_method: 0x007D5847 CGOMonSeason2Bomber::CGOMonSeason2Bomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	game_mode = GameplayEnums.EGameMode.MODE_MONSTER_SEASON2
	season2_stat_3157 = DEFAULT_SEASON2_STAT_3157
	season2_flag_3160 = 0
	skill_entries_a = []
	skill_entries_b = []


# @orig_method: 0x007D55DA CGOMonSeason2Bomber::~CGOMonSeason2Bomber
func dispose() -> void:
	skill_entries_a.clear()
	skill_entries_b.clear()
	season2_flag_3160 = 0
	super.dispose()
