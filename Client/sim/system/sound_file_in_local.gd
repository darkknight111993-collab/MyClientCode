# @orig_class: CSoundFileInLocal
# @status: done
class_name SoundFileInLocal
extends SoundFile

var local_root_dir: String = ""


# @orig_method: 0x00A3B8D0 CSoundFileInLocal::CSoundFileInLocal
func _init(p_path: String = "", p_root_dir: String = "") -> void:
	super._init(p_path)
	local_root_dir = p_root_dir


# @orig_method: 0x00A3B9A0 CSoundFileInLocal::~CSoundFileInLocal
func close() -> void:
	super.close()


func get_resolved_path() -> String:
	if local_root_dir.is_empty():
		return file_path
	return "%s/%s" % [local_root_dir, file_path]
