# @orig_class: CGOFighterOfLegendBomber
# @status: done
class_name GOFighterOfLegendBomber
extends GOAIBattleBomber

var legend_stage_level: int = 0
var legend_combo_count: int = 0


# @orig_method: 0x00488D21 CGOFighterOfLegendBomber::CGOFighterOfLegendBomber
func _init(p_controller_state: int = 0, p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_controller_state, p_stage, p_ctx)
	legend_stage_level = 0
	legend_combo_count = 0


# @orig_method: 0x00488DAC CGOFighterOfLegendBomber::~CGOFighterOfLegendBomber
func dispose() -> void:
	legend_stage_level = 0
	legend_combo_count = 0
	super.dispose()


func record_legend_ko() -> void:
	legend_combo_count += 1


func reset_legend_combo() -> void:
	legend_combo_count = 0
