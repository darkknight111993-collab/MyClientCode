# @note: Godot lightweight stub; real 52-byte CTileInfo (CGOTTile+56) is decoded as Dictionary in MapObjToTileInfo.decode_tile_info_hex.
# @status: stub
class_name TileInfo
extends RefCounted

var tile_id: int = 0
var walkable: bool = true
var destructible: bool = false
var block_type: int = 0
var sprite_key: String = ""


# @c_ref: CTileInfo::CTileInfo
func _init(p_tile_id: int = 0, p_walkable: bool = true, p_destructible: bool = false) -> void:
	tile_id = p_tile_id
	walkable = p_walkable
	destructible = p_destructible
	block_type = 0
	sprite_key = ""
