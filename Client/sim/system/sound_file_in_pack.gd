# @orig_class: CSoundFileInPack
# @status: done
class_name SoundFileInPack
extends SoundFile

var pack_name: String = ""
var entry_offset: int = 0


# @orig_method: 0x00A3B9F0 CSoundFileInPack::CSoundFileInPack
func _init(p_pack_name: String = "", p_entry_path: String = "", p_offset: int = 0) -> void:
	super._init(p_entry_path)
	pack_name = p_pack_name
	entry_offset = maxi(p_offset, 0)


# @orig_method: 0x00A3BAC0 CSoundFileInPack::~CSoundFileInPack
func close() -> void:
	entry_offset = 0
	super.close()
