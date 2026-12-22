# @orig_class: CMonSeason2Component
# @status: done
class_name MonSeason2Component
extends GameComponent

var season: int = 2
var wave_index: int = 1
var max_waves: int = 3
var monster_comp: MonsterComponent = null
var boss_in_banner: GOMonS2BossIn = null
var ready_banner: GOMonS2ReadyImage = null
var final_ready_banner: GOMonS2FinalReadyImage = null
var hp_ui: MonSeason2HpUI = null


# @orig_method: 0x007DB11E CMonSeason2Component::CMonSeason2Component
func _init() -> void:
	season = 2
	wave_index = 1
	max_waves = 3
	monster_comp = MonsterComponent.new()
	boss_in_banner = GOMonS2BossIn.new()
	ready_banner = GOMonS2ReadyImage.new()
	final_ready_banner = GOMonS2FinalReadyImage.new()
	hp_ui = MonSeason2HpUI.new()


# @orig_method: 0x007DB1EA CMonSeason2Component::StartWave
func start_wave(p_wave: int) -> void:
	wave_index = clampi(p_wave, 1, max_waves)
	monster_comp.init_stage(wave_index)
	if wave_index == max_waves:
		final_ready_banner.play_final_ready(50)
		boss_in_banner.play_boss_in(60)
	else:
		ready_banner.play_ready(wave_index, 45)


func is_boss_wave() -> bool:
	return wave_index >= max_waves


func step_banners() -> void:
	boss_in_banner.step_banner()
	ready_banner.step_banner()
	final_ready_banner.step_banner()
