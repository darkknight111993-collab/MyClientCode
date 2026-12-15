# @orig_class: IWaveTable
# @status: done
class_name IWaveTable
extends RefCounted

var wave_entries: Dictionary = {}
var wave_volumes: Dictionary = {}
var _wave_id_by_norm_path: Dictionary = {}


# @orig_method: 0x006716D0 IWaveTable::IWaveTable
func _init() -> void:
	wave_entries = {}
	wave_volumes = {}
	_wave_id_by_norm_path = {}


static func _normalize_wave_key(path: String) -> String:
	var clean: String = path.replace("\\", "/").strip_edges()
	while clean.begins_with("/"):
		clean = clean.substr(1)
	return clean.to_lower()


# @orig_method: 0x0067523F IWaveTable::LookupWave
func get_wave_path(wave_id: int = AssetEnums.ESoundId.SOUND_BOMBER_WALK) -> String:
	return String(wave_entries.get(wave_id, ""))


func get_wave_volume(wave_id: int) -> float:
	var raw_vol: int = int(wave_volumes.get(wave_id, 100))
	return clampf(float(clampi(raw_vol, 0, 100)) / 100.0, 0.0, 1.0)


# @orig_method: 0x006731B8 IWaveTable::FindWaveIdByName
func find_wave_id_by_name(path: String) -> int:
	var norm: String = _normalize_wave_key(path)
	if norm.is_empty():
		return -1
	if _wave_id_by_norm_path.has(norm):
		return int(_wave_id_by_norm_path[norm])
	if norm.begins_with("fx/"):
		var stripped: String = norm.substr(3)
		if _wave_id_by_norm_path.has(stripped):
			var stripped_id: int = int(_wave_id_by_norm_path[stripped])
			_wave_id_by_norm_path[norm] = stripped_id
			return stripped_id
	for raw_id in wave_entries.keys():
		var wid: int = int(raw_id)
		var entry_norm: String = _normalize_wave_key(str(wave_entries[raw_id]))
		if entry_norm == norm or (norm.begins_with("fx/") and entry_norm == norm.substr(3)):
			_wave_id_by_norm_path[norm] = wid
			return wid
	return -1


func register_wave(wave_id: int, path: String, volume: int = 100) -> void:
	wave_entries[wave_id] = path
	wave_volumes[wave_id] = clampi(volume, 0, 100)
	var norm: String = _normalize_wave_key(path)
	if not norm.is_empty():
		_wave_id_by_norm_path[norm] = wave_id


func clear_waves() -> void:
	wave_entries.clear()
	wave_volumes.clear()
	_wave_id_by_norm_path.clear()
