# @orig_class: CGOFanfareActor
# @c_ref: game_slot_matrix.md, shop_emote_matrix.md (CGOFanfareActor, emote/Fanfare/*, emote/Wave/Fanfare*, skip Fanfare014)
# @status: done
class_name GOFanfareActor
extends GameObject

# Verified unsupported/empty audio on disk per _report.json & game_slot_matrix.md
const UNSUPPORTED_FANFARE_AUDIO_IDS: Array[int] = [14]
const MAX_FANFARE_ID: int = 998 # sub_5AC9B8: (unsigned)(id + 1) <= 0x3E7

var fanfare_id: int = -1
var sprite_path: String = ""
var sound_path: String = ""
var active: bool = false
var loop_flag: bool = false # this+0x9C (a4)
var remaining_ticks: int = 0


# @c_ref: CGOFanfareActor::CGOFanfareActor
func _init() -> void:
	super._init()
	fanfare_id = -1
	sprite_path = ""
	sound_path = ""
	active = false
	loop_flag = false
	remaining_ticks = 0


# @c_ref: CGOFanfareActor::FormatSpritePath
static func format_sprite_path(p_id: int) -> String:
	return "emote/Fanfare/Fanfare%03d" % maxi(0, p_id)


# @c_ref: CGOFanfareActor::FormatSoundPath (skips empty/unsupported Fanfare014)
static func format_sound_path(p_id: int) -> String:
	if p_id < 0 or UNSUPPORTED_FANFARE_AUDIO_IDS.has(p_id):
		return ""
	return "emote/Wave/Fanfare%03d" % p_id


# @orig_method: 0x005AC679 FormatObjectTablePath
static func format_object_table_path(p_id: int) -> String:
	return "ObjectTable/Fanfare%03d" % maxi(0, p_id)


# @orig_method: 0x005AC55F CGOFanfareActor::IsPlaying
func is_playing() -> bool:
	return active and not sprite_path.is_empty()


# @orig_method: 0x005AC9B8 CGOFanfareActor::Play
func play(p_fanfare_id: int, duration_ticks: int = 60, p_loop: bool = false, p_play_sound: bool = true) -> bool:
	if p_fanfare_id < -1 or p_fanfare_id > MAX_FANFARE_ID:
		return false
	loop_flag = p_loop
	if p_fanfare_id == -1:
		stop()
		return true
	fanfare_id = p_fanfare_id
	sprite_path = format_sprite_path(p_fanfare_id)
	sound_path = format_sound_path(p_fanfare_id) if p_play_sound else ""
	active = true
	remaining_ticks = maxi(1, duration_ticks)
	set_valid(true)
	return true


# @orig_method: 0x005AC7BA CGOFanfareActor::Step
func step_tick() -> bool:
	if not active:
		return false
	if loop_flag:
		return true
	remaining_ticks -= 1
	if remaining_ticks <= 0:
		stop()
		return false
	return true


func stop() -> void:
	active = false
	loop_flag = false
	remaining_ticks = 0
	sound_path = ""
	set_valid(false)
