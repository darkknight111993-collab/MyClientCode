# @orig_class: IWaveTable
# @status: done
class_name IWaveTable
extends RefCounted

var wave_entries: Dictionary = {}


# @orig_method: 0x006716D0 IWaveTable::IWaveTable
func _init() -> void:
	wave_entries = {}


# @orig_method: 0x0067523F IWaveTable::LookupWave
func get_wave_path(wave_id: int = AssetEnums.ESoundId.SOUND_BOMBER_WALK) -> String:
	return String(wave_entries.get(wave_id, ""))


func register_wave(wave_id: int, path: String) -> void:
	wave_entries[wave_id] = path
