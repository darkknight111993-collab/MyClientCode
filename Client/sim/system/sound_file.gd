# @orig_class: CSoundFile
# @status: done
class_name SoundFile
extends RefCounted

var file_path: String = ""
var is_open: bool = false
var sample_rate: int = 22050
var channels: int = 2
var byte_length: int = 0
var read_offset: int = 0


# @orig_method: 0x00A3B860 CSoundFile::CSoundFile
func _init(p_path: String = "") -> void:
	file_path = p_path
	is_open = false
	read_offset = 0


# @orig_method: 0x00A3B510 CSoundFile::~CSoundFile
func close() -> void:
	is_open = false
	read_offset = 0


func open(p_path: String, p_byte_length: int = 0) -> bool:
	if p_path.is_empty():
		return false
	file_path = p_path
	byte_length = maxi(p_byte_length, 0)
	read_offset = 0
	is_open = true
	return true


func seek(offset: int) -> void:
	read_offset = clampi(offset, 0, byte_length)
