# @orig_class: CGOBomberBase
# @status: done
class_name GOBomberBase
extends GameObject

const AVATAR_SLOT_COUNT: int = 13
const TILE_SIZE: int = 40
const TILE_BOTTOM_OFFSET: int = 39

# Bomber movement direction convention (0x00592D0A & 0x0059D894 dword_C7B88C/90).
const DIR_LEFT: int = 0
const DIR_UP: int = 1
const DIR_RIGHT: int = 2
const DIR_DOWN: int = 3

static var _f32_buf: PackedFloat32Array = PackedFloat32Array([0.0])

var avatar_slot_state: int = -1
var avatar_mode_state: int = -1
var avatar_layer_ids: Array[int] = []
var avatar_layer_flags: Array[int] = []
var avatar_layer_paths: Array[String] = []
var avatar_layer_anims: Array[String] = []
var avatar_prefix: String = ""
var avatar_variant: String = ""
var overlay_layers: Array[GameObject] = []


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


static func f32(v: float) -> float:
	_f32_buf[0] = v
	return _f32_buf[0]


static func from_gameplay_dir(edir: int) -> int:
	match edir:
		GameplayEnums.EDirection.DIR_LEFT:
			return DIR_LEFT
		GameplayEnums.EDirection.DIR_UP:
			return DIR_UP
		GameplayEnums.EDirection.DIR_RIGHT:
			return DIR_RIGHT
		GameplayEnums.EDirection.DIR_DOWN:
			return DIR_DOWN
		_:
			return -1


# @orig_method: 0x00592A2B CGOBomberBase::CGOBomberBase
func _init() -> void:
	reset_layers()
	overlay_layers.clear()
	for _i in range(3):
		overlay_layers.append(GameObject.new())


# @orig_method: 0x0058EBA9 CGOAvatar::ResetLayers
func reset_layers() -> void:
	avatar_slot_state = -1
	avatar_mode_state = -1
	avatar_layer_ids.resize(AVATAR_SLOT_COUNT)
	avatar_layer_ids.fill(0)
	avatar_layer_flags.resize(AVATAR_SLOT_COUNT)
	avatar_layer_flags.fill(0)
	avatar_layer_paths.resize(AVATAR_SLOT_COUNT)
	avatar_layer_paths.fill("")
	avatar_layer_anims.resize(AVATAR_SLOT_COUNT)
	avatar_layer_anims.fill("")
	avatar_prefix = ""
	avatar_variant = ""


# @orig_method: 0x00592D0A CGOBomberBase::IsAlignedToMoveAxis
func is_aligned_to_move_axis(dir: int) -> bool:
	if dir == DIR_UP or dir == DIR_DOWN:
		return ((pos_y - TILE_BOTTOM_OFFSET) % TILE_SIZE) == 0
	if dir == DIR_LEFT or dir == DIR_RIGHT:
		return (pos_x % TILE_SIZE) == 0
	return false


func _step_base_game_object_anim() -> int:
	return super.step_anim()
