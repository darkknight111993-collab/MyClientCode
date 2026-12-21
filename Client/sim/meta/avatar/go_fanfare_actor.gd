# @orig_class: CGOFanfareActor
# @c_ref: game_slot_matrix.md, shop_emote_matrix.md (CGOFanfareActor, emote/Fanfare/*, emote/Wave/Fanfare*, skip Fanfare014)
# @status: done
class_name GOFanfareActor
extends GameObject

# Verified unsupported/empty audio on disk per _report.json & game_slot_matrix.md
const UNSUPPORTED_FANFARE_AUDIO_IDS: Array[int] = [14]

var fanfare_id: int = -1
var sprite_path: String = ""
var sound_path: String = ""
var active: bool = false
var remaining_ticks: int = 0


# @c_ref: CGOFanfareActor::CGOFanfareActor
func _init() -> void:
	super._init()
	fanfare_id = -1
	sprite_path = ""
	sound_path = ""
	active = false
	remaining_ticks = 0


# @c_ref: CGOFanfareActor::FormatSpritePath
static func format_sprite_path(p_id: int) -> String:
	return "emote/Fanfare/Fanfare%03d" % maxi(0, p_id)


# @c_ref: CGOFanfareActor::FormatSoundPath (skips empty/unsupported Fanfare014)
static func format_sound_path(p_id: int) -> String:
	if p_id < 0 or UNSUPPORTED_FANFARE_AUDIO_IDS.has(p_id):
		return ""
	return "emote/Wave/Fanfare%03d" % p_id


# @c_ref: CGOFanfareActor::Play
func play(p_fanfare_id: int, duration_ticks: int = 60) -> bool:
	if p_fanfare_id < 0:
		stop()
		return false
	fanfare_id = p_fanfare_id
	sprite_path = format_sprite_path(p_fanfare_id)
	sound_path = format_sound_path(p_fanfare_id)
	active = true
	remaining_ticks = maxi(1, duration_ticks)
	set_valid(true)
	return true


func step_tick() -> bool:
	if not active:
		return false
	remaining_ticks -= 1
	if remaining_ticks <= 0:
		stop()
		return false
	return true


func stop() -> void:
	active = false
	remaining_ticks = 0
	sound_path = ""
	set_valid(false)
