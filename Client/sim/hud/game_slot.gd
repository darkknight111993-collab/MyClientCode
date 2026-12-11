# @orig_class: CGameSlot
# @status: done
class_name GameSlot
extends RefCounted

var slot_index: int = -1
var display_name: String = ""
var team_color: int = GameplayEnums.ETeamColor.TEAM_NONE
var char_id: int = 0
var is_alive: bool = true
var is_trapped: bool = false
var max_bombs: int = 1
var bomb_power: int = 1
var speed: int = 4
var needles: int = 0
var auto_emotion: GameSlotAutoEmotion = null
var fanfare: GameSlotFanfare = null


# @orig_method: 0x006500F4 CGameSlot::CGameSlot
func _init(p_slot: int = -1) -> void:
	slot_index = p_slot
	display_name = "P%d" % (p_slot + 1) if p_slot >= 0 else ""
	team_color = GameplayEnums.ETeamColor.TEAM_NONE
	char_id = 0
	is_alive = true
	is_trapped = false
	max_bombs = 1
	bomb_power = 1
	speed = 4
	needles = 0
	auto_emotion = GameSlotAutoEmotion.new()
	fanfare = GameSlotFanfare.new()


# @orig_method: 0x0065023B CGameSlot::UpdateFromState
func update_from_state(bomber: GOBomber, stats: Dictionary) -> void:
	if bomber == null:
		return
	var was_trapped: bool = is_trapped
	var was_alive: bool = is_alive
	team_color = bomber.team_color
	char_id = bomber.char_id
	is_alive = not bomber.is_dead
	is_trapped = bomber.is_trapped
	speed = bomber.base_speed
	max_bombs = int(stats.get("max_bombs", max_bombs))
	bomb_power = int(stats.get("bomb_power", bomb_power))
	needles = int(stats.get("needles", needles))

	if is_trapped and not was_trapped:
		auto_emotion.trigger_emotion(GameSlotAutoEmotion.EMO_PANIC, 45)
	elif not is_alive and was_alive:
		auto_emotion.trigger_emotion(GameSlotAutoEmotion.EMO_CRY, 60)
	auto_emotion.step_tick()
	fanfare.step_tick()
