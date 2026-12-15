# @orig_class: CGOTile
# @status: done
class_name GOTile
extends GameObject

const TILE_PIXEL_SIZE: int = 40
const TILE_ANCHOR_Y_OFFSET: int = 39

var context_ref: Variant = null
var tile_param_a: int = 0
var tile_param_b: int = 0
var _template_tile_type: int = -1


static func u8(v: int) -> int:
	return v & 0xFF


static func s8(v: int) -> int:
	var x: int = v & 0xFF
	return x - 0x100 if x >= 0x80 else x


static func s16(v: int) -> int:
	var x: int = v & 0xFFFF
	return x - 0x10000 if x >= 0x8000 else x


static func u16(v: int) -> int:
	return v & 0xFFFF


static func u32(v: int) -> int:
	return v & 0xFFFFFFFF


# @orig_method: 0x005BEC86 CGOTile::CGOTile
func _init() -> void:
	context_ref = null
	tile_param_a = 0
	tile_param_b = 0
	_template_tile_type = -1


# @orig_method: 0x005BED20 CGOTile::InitFromMap
func init_tile(
	ctx: Variant,
	tpl_name: String,
	row: int,
	col: int,
	param_b: int = 0,
	param_a: int = 0,
	states: Array = [],
	p_tile_type: int = -1
) -> void:
	context_ref = ctx
	bind_template(tpl_name, -1, states)
	_template_tile_type = s32(p_tile_type)
	set_pos(TILE_PIXEL_SIZE * s8(col), TILE_PIXEL_SIZE * s8(row) + TILE_ANCHOR_Y_OFFSET)
	tile_param_a = s32(param_a)
	tile_param_b = s32(param_b)
	set_valid(true)
	sync_last_update_pos()


# @orig_method: 0x005BEDDF CGOTile::GetTemplateTileType
func get_template_tile_type() -> int:
	return _template_tile_type
