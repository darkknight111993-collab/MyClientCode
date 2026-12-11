# @orig_class: CDynamicImgInfo, CDynamicImgUnit, CTexture, CWDAImg, Animation
# @port_phase: P1_GFX
class_name CAImageResource
extends RefCounted

# Native 2D image/sprite resource container mirroring CWDAImg / CDynamicImgUnit / CTexture.
# Holds 1..N frames with original Crazy Arcade hotspot offsets (draw_pos = pos + frame_offset,
# where frame_offset = -raw_offset matching CRenderD3D9::DrawSprite ca_part2.c:443418-443487).

var resource_path: String = ""
var resolved_disk_path: String = ""
var is_static_bitmap: bool = false
var frames: Array[Dictionary] = []


func is_valid() -> bool:
	return not frames.is_empty() and get_frame_texture(0) != null


func get_frame_count() -> int:
	return frames.size()


func append_frame(tex: Texture2D, offset: Vector2 = Vector2.ZERO, delay_ms: int = 100) -> void:
	if tex == null:
		return
	frames.append({
		"texture": tex,
		"offset": offset,
		"delay_ms": maxi(16, delay_ms),
		"size": tex.get_size(),
	})


func get_frame_texture(index: int = 0) -> Texture2D:
	if frames.is_empty():
		return null
	var i: int = clampi(index, 0, frames.size() - 1)
	return frames[i].get("texture", null) as Texture2D


func get_frame_offset(index: int = 0) -> Vector2:
	if frames.is_empty():
		return Vector2.ZERO
	var i: int = clampi(index, 0, frames.size() - 1)
	return frames[i].get("offset", Vector2.ZERO) as Vector2


func get_frame_size(index: int = 0) -> Vector2:
	var tex: Texture2D = get_frame_texture(index)
	return tex.get_size() if tex != null else Vector2.ZERO


func get_frame_delay_sec(index: int = 0) -> float:
	if frames.is_empty():
		return 0.1
	var i: int = clampi(index, 0, frames.size() - 1)
	return float(int(frames[i].get("delay_ms", 100))) / 1000.0
