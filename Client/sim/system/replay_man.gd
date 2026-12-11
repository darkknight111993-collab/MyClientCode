# @orig_class: CReplayMan
# @status: done
class_name ReplayMan
extends RefCounted

var recording: bool = false
var playing: bool = false
var frames: Array[Dictionary] = []
var playback_index: int = 0


# @orig_method: 0x00950E9B CReplayMan::CReplayMan
func _init() -> void:
	recording = false
	playing = false
	frames = []
	playback_index = 0


# @orig_method: 0x009513AA CReplayMan::~CReplayMan
func dispose() -> void:
	stop()
	frames.clear()


func start_recording() -> void:
	frames.clear()
	recording = true
	playing = false


func record_frame(tick: int, inputs: Dictionary) -> void:
	if recording:
		frames.append({"tick": tick, "inputs": inputs.duplicate(true)})


func start_playback() -> bool:
	if frames.is_empty():
		return false
	recording = false
	playing = true
	playback_index = 0
	return true


func next_frame() -> Dictionary:
	if not playing or playback_index >= frames.size():
		playing = false
		return {}
	var frame: Dictionary = frames[playback_index]
	playback_index += 1
	return frame


func stop() -> void:
	recording = false
	playing = false
