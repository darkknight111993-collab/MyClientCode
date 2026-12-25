# @orig_class: CGOCollidingMapObject
# @c_ref: ca_part1.c:sub_57B4A1 (L314039, ctor: CGameObject + ICollidingObject off_C2FE2C + 16B rect zero)
# @c_ref: ca_part1.c:sub_57B4DF (L314049, dtor -> CGameObject::~CGameObject sub_58D1C9)
# @c_ref: ca_part1.c:sub_57C60F (L314977, 160B pool allocator for CGOCollidingMapObject)
# @c_ref: ca_part2.c:sub_A21430 (L400689, zero 4x int32 collision rect at this+144..+156)
# @status: verified
class_name GOCollidingMapObject
extends GameObject

const OBJECT_SIZE_BYTES: int = 160
const COLLISION_RECT_OFFSET_BYTES: int = 144

# @c_ref: ca_part2.c:sub_A21430 (this+36..39 = byte offsets +144..+156, zeroed in sub_57B4A1)
var collision_rect_left: int = 0
var collision_rect_top: int = 0
var collision_rect_right: int = 0
var collision_rect_bottom: int = 0

# Preserved Godot sim compatibility fields (used by test_system_managers.gd:254-255)
var collider_tile: Vector2i = Vector2i.ZERO
var solid: bool = true
var hp: int = 1


# @orig_method: 0x0057B4A1 CGOCollidingMapObject::CGOCollidingMapObject
# @c_ref: ca_part1.c:sub_57B4A1 (L314039): calls sub_58D298 (CGameObject ctor), sets ICollidingObject vtable
#   at this+8 (off_C2FE2C), and zeroes 16B rect at this+144 via sub_A21430.
func _init(p_tile: Vector2i = Vector2i.ZERO, p_hp: int = 1) -> void:
	super._init()
	reset_collision_rect()
	collider_tile = p_tile
	solid = true
	hp = maxi(p_hp, 1)


# @c_ref: ca_part2.c:sub_A21430 (L400689)
func reset_collision_rect() -> void:
	collision_rect_left = 0
	collision_rect_top = 0
	collision_rect_right = 0
	collision_rect_bottom = 0


func set_collision_rect(p_left: int, p_top: int, p_right: int, p_bottom: int) -> void:
	collision_rect_left = GameObject.s32(p_left)
	collision_rect_top = GameObject.s32(p_top)
	collision_rect_right = GameObject.s32(p_right)
	collision_rect_bottom = GameObject.s32(p_bottom)


func get_collision_rect() -> Rect2i:
	return Rect2i(
		collision_rect_left,
		collision_rect_top,
		collision_rect_right - collision_rect_left,
		collision_rect_bottom - collision_rect_top
	)


# @c_ref: ca_part1.c:sub_57B4DF (L314049) / sub_57B505 (L314055) -> sub_58D1C9 (CGameObject::~CGameObject)
func dispose() -> void:
	reset_collision_rect()
	solid = false


# @c_ref: ca_part1.c:sub_57C60F (L314977): allocates `count` instances of 160B CGOCollidingMapObject into pool
static func allocate_pool(count: int) -> Array[GOCollidingMapObject]:
	var pool: Array[GOCollidingMapObject] = []
	if count <= 0:
		return pool
	for _i: int in range(count):
		pool.append(GOCollidingMapObject.new())
	return pool


# Preserved destructible helper (test_system_managers.gd:255)
func hit(damage: int = 1) -> bool:
	hp = maxi(hp - maxi(damage, 0), 0)
	if hp == 0:
		solid = false
		return true
	return false
