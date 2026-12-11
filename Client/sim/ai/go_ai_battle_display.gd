# @orig_class: CGOAIBattleDisplay
# @status: done
class_name GOAIBattleDisplay
extends GameObject

var stage_level: int = 1
var season: int = 2
var display_ticks: int = 0
var banner_text: String = ""


# @orig_method: 0x00580F4E CGOAIBattleDisplay::CGOAIBattleDisplay
func _init(p_stage_level: int = 1, p_season: int = 2) -> void:
	stage_level = clampi(p_stage_level, 1, 5)
	season = maxi(p_season, 1)
	display_ticks = 0
	banner_text = "AI BATTLE LV.%d" % stage_level
	set_valid(true)
	set_draw_z_bias(1000)


# @orig_method: 0x00580F9A CGOAIBattleDisplay::ShowStageBanner
func show_stage_banner(p_level: int, p_duration_ticks: int = 60) -> void:
	stage_level = clampi(p_level, 1, 5)
	display_ticks = maxi(p_duration_ticks, 1)
	banner_text = "AI BATTLE LV.%d (%s)" % [stage_level, AIBattleClientUtil.get_tier_label(stage_level)]
	set_valid(true)
	set_state_and_reset(1)


func tick_display() -> void:
	if display_ticks > 0:
		display_ticks -= 1
		if display_ticks == 0:
			set_valid(false)
