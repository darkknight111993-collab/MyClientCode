# @orig_class: CStageMap
# @c_ref: ca_part1.c:552828-552927 (code_0274.c: sub_6AB915 ctor, sub_6AB95C dtor, sub_6AB996 load, sub_6ABA21 set_version_and_load, sub_6ABA33 save)
# @status: partial
class_name StageMap
extends RefCounted

const CACHE_FILE_NAME: String = "fxstagemap.ssd" # aFxstagemapSsd in sub_6AB996 / sub_6ABA33

# TSingleton<CStageMap> pointer mirror (dword_E60938)
static var instance: StageMap = null

var c_entries: Array = [] # this + 1 (sub_98D844 / sub_98D6AF container, TODO_VERIFY element layout)
var loaded_flag: int = 0 # this[9] (set to 1 in sub_6ABA33)
var version_stamp: int = 0 # this[10] (checked against sub_A62570 in sub_6AB996)

# TODO_VERIFY: sub_6AB8AB / sub_6AB874 exact binary serialization & reset body for fxstagemap.ssd.
var deserialize_cb: Callable = Callable()
var reset_cb: Callable = Callable()


# @orig_method: 0x006AB915 CStageMap::CStageMap
# @c_ref: ca_part1.c:552828-552837 (sub_6AB915)
func _init() -> void:
	instance = self
	c_entries = []
	loaded_flag = 0
	version_stamp = 0


# @orig_method: 0x006AB95C CStageMap::~CStageMap
# @c_ref: ca_part1.c:552840-552849 (sub_6AB95C)
func dispose() -> void:
	c_entries.clear()
	if instance == self:
		instance = null


# @orig_method: 0x006AB996 CStageMap::LoadCache
# @c_ref: ca_part1.c:552852-552872 (sub_6AB996)
func load_cache(file_version: int = -1, stream: Variant = null) -> bool:
	var version_ok: bool = (file_version == version_stamp) if file_version >= 0 else false
	if version_ok and deserialize_cb.is_valid() and bool(deserialize_cb.call(self, stream)):
		loaded_flag = 1
		return true
	if reset_cb.is_valid():
		reset_cb.call(self)
	return false


# @orig_method: 0x006ABA21 CStageMap::SetVersionAndLoad
# @c_ref: ca_part1.c:552884-552888 (sub_6ABA21)
func set_version_and_load(p_version: int, file_version: int = -1, stream: Variant = null) -> bool:
	version_stamp = p_version
	return load_cache(file_version, stream)


# @orig_method: 0x006ABA33 CStageMap::SaveCache
# @c_ref: ca_part1.c:552891-552927 (sub_6ABA33)
# TODO_VERIFY: sub_A62C20 file write & CAppException error handling.
func save_cache(file_version: int, stream: Variant = null) -> bool:
	if deserialize_cb.is_valid() and bool(deserialize_cb.call(self, stream)):
		version_stamp = file_version
		loaded_flag = 1
		return true
	return false
