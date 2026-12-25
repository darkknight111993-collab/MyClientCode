# @orig_class: CGOFighterOfLegendBomber
# @c_ref: ca_part1.c:sub_488DAC, sub_488EDF (extends CGOAIBattleBomber sub_78727A)
# @status: done
class_name GOFighterOfLegendBomber
extends GOAIBattleBomber

## Verified from sub_488EDF:
## - calls CGOAIBattleBomber::Init (sub_786688)
## - when not headless (!sub_40176C()), copies 7-dword legend stat block from sub_8E7B1D(dword_E60884)
##   and writes this+2580 = 1, this+2583 = v11[1], this+2586 = v11[2], this+2589 = v11[3]
## - caches initial state in this[3170] = GetState() (vtable+88)

var legend_stats_enabled: bool = false  # this+2580 (protected int = 1 in sub_488EDF)
var legend_stat_a: int = 0              # this+2583 = v11[1]
var legend_stat_b: int = 0              # this+2586 = v11[2]
var legend_stat_c: int = 0              # this+2589 = v11[3]
var cached_initial_state: int = 0       # this[3170] = GetState()


# @orig_method: 0x00488DAC CGOFighterOfLegendBomber::~CGOFighterOfLegendBomber (ctor extends sub_78727A)
func _init(p_controller_state: int = 0, p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_controller_state, p_stage, p_ctx)
	legend_stats_enabled = false
	legend_stat_a = 0
	legend_stat_b = 0
	legend_stat_c = 0
	cached_initial_state = 0


# @orig_method: 0x00488DAC CGOFighterOfLegendBomber::~CGOFighterOfLegendBomber
func dispose() -> void:
	legend_stats_enabled = false
	super.dispose()


# @orig_method: 0x00488EDF CGOFighterOfLegendBomber::Init
func init_fighter_of_legend(stat_a: int, stat_b: int, stat_c: int, is_headless: bool = false) -> int:
	if not is_headless:
		legend_stats_enabled = true
		legend_stat_a = stat_a
		legend_stat_b = stat_b
		legend_stat_c = stat_c
	cached_initial_state = state
	return cached_initial_state


func get_mode_render_extras() -> Dictionary:
	return {
		"mode_kind": "fighter_of_legend",
		"legend_stats_enabled": legend_stats_enabled,
		"legend_stat_a": legend_stat_a,
		"legend_stat_b": legend_stat_b,
		"legend_stat_c": legend_stat_c,
	}
