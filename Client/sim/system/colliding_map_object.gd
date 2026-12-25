# @orig_class: CCollidingMapObject
# @orig_parent: ICollidingObject (off_C2FC68; holds this[2] pointer to CGOCollidingMapObject, does NOT inherit CGameObject)
# @c_ref: ca_part1.c:312898-313103, 315056-315072, 315599-315690 (code_0147.c/code_0148.c: sub_57A40E..sub_57A592, sub_57C708, sub_57D05E, sub_57D18F)
# @status: partial
class_name CollidingMapObject
extends RefCounted

const TICK_MS: int = 30 # sub_57A55B / sub_57A57D divide ms by 30

# State machine constants in sub_57A416 / sub_57A472 (this[9]):
const STATE_HIDDEN_COOLDOWN: int = -1
const STATE_APPEARING: int = 0
const STATE_ACTIVE_COLLIDING: int = 1
const STATE_DISAPPEARING: int = 2

# Exact C++ strings from Drive strings.txt / globals.txt (sub_57D05E, 0xC30000..0xC30050):
# MISSING_ASSET: assets_compact.txt has no fx/Monster2nd/* entries (manifest contains fx/MonsterSeason2/Obj_Fire01_1..3 & Tornado_Day_01/Tornado_Night_01); do NOT rename without confirmation.
const OBJ_KEY_SYMBOLS: Array[String] = [
	"Monster2nd/Obj_Fire01",           # this[1] == 0 (0xC30000 aMonster2ndObjF_0) — MISSING_ASSET
	"Monster2nd/Obj_Fire02",           # this[1] == 1 (0xC30018 aMonster2ndObjF)   — MISSING_ASSET
	"Monster2nd/Obj_Tornado_Day_01",   # this[1] == 2 (0xC30030 aMonster2ndObjT_0) — MISSING_ASSET
	"Monster2nd/Obj_Tornado_Night_01", # this[1] == 3 (0xC30050 aMonster2ndObjT)   — MISSING_ASSET
]

# Native fields (vtable 0xC30074, sub_57D05E ca_part1.c:315614-315632 & sub_57A40E..sub_57A592):
var object_kind: int = 0 # this[1] = a3 (0..3)
var sprite_ref: Variant = null # this[2] = CGOCollidingMapObject* (sub_57C860)
var destroyed_flag: int = 0 # this[3] = 0 (set to 1 in sub_57C708)
var owner_arg: int = 0 # this[4] = a2
var collision_rect: Rect2i = Rect2i() # this[5..8] = left, top, right, bottom
var state: int = STATE_HIDDEN_COOLDOWN # this[9]
var damage: int = 0 # this[10] (sub_57A533 / sub_57A54E)
var remaining_cycles: int = 0 # this[11] (sub_57A570)
var active_ticks: int = 0 # this[12] (sub_57A55B: ms / 30)
var cooldown_ticks: int = 0 # this[13] (sub_57A57D: ms / 30)
var state_timer_ticks: int = 0 # this[14]
var bound_key_symbol: String = ""

# Local grid/test compatibility helpers:
var object_id: int = -1
var tile_pos: Vector2i = Vector2i.ZERO
var blocks_movement: bool = true
var blocks_blast: bool = false


# @orig_method: 0x0057D05E CCollidingMapObject::CCollidingMapObject
# @c_ref: ca_part1.c:315599-315679 (sub_57D05E)
func _init(p_id: int = -1, p_tile: Vector2i = Vector2i.ZERO, p_kind: int = 0, p_owner_arg: int = 0) -> void:
	object_kind = p_kind
	sprite_ref = null
	destroyed_flag = 0
	owner_arg = p_owner_arg
	state = STATE_HIDDEN_COOLDOWN
	damage = 0
	remaining_cycles = 0
	active_ticks = 0
	cooldown_ticks = 0
	state_timer_ticks = 0
	bound_key_symbol = OBJ_KEY_SYMBOLS[p_kind] if p_kind >= 0 and p_kind < OBJ_KEY_SYMBOLS.size() else ""
	object_id = p_id
	tile_pos = p_tile
	collision_rect = Rect2i(p_tile, Vector2i.ONE)


# @orig_method: 0x0057A54E CCollidingMapObject::SetDamage
# @c_ref: ca_part1.c:313054-313060 (sub_57A54E)
func set_damage(p_damage: int) -> void:
	damage = p_damage


# @orig_method: 0x0057A55B CCollidingMapObject::SetActiveMs
# @c_ref: ca_part1.c:313063-313069 (sub_57A55B)
@warning_ignore("integer_division")
func set_active_ms(p_ms: int) -> void:
	active_ticks = p_ms / TICK_MS


# @orig_method: 0x0057A570 CCollidingMapObject::SetRemainingCycles
# @c_ref: ca_part1.c:313072-313078 (sub_57A570)
func set_remaining_cycles(p_cycles: int) -> void:
	remaining_cycles = p_cycles


# @orig_method: 0x0057A57D CCollidingMapObject::SetCooldownMs
# @c_ref: ca_part1.c:313081-313087 (sub_57A57D)
@warning_ignore("integer_division")
func set_cooldown_ms(p_ms: int) -> void:
	cooldown_ticks = p_ms / TICK_MS


func set_rect_ltrb(left: int, top: int, right: int, bottom: int) -> void:
	collision_rect = Rect2i(left, top, maxi(0, right - left), maxi(0, bottom - top))


# @orig_method: 0x0057A40E CCollidingMapObject::GetSpriteRef (vtable+4)
# @c_ref: ca_part1.c:312898-312902 (sub_57A40E)
func get_sprite_ref() -> Variant:
	return sprite_ref


# @orig_method: 0x0057A416 CCollidingMapObject::SetState
# @c_ref: ca_part1.c:312905-312945 (sub_57A416)
func set_state(new_state: int) -> void:
	state = new_state
	if sprite_ref is Object and (sprite_ref as Object).has_method("set_anim_state"):
		(sprite_ref as Object).call("set_anim_state", new_state)


# @orig_method: 0x0057A472 CCollidingMapObject::Step (vtable+8)
# @c_ref: ca_part1.c:312948-312994 (sub_57A472 -> sub_57A416)
func step_tick(anim_state_cb: Callable = Callable()) -> void:
	if is_expired():
		return
	var anim_state: int = -1
	if anim_state_cb.is_valid():
		anim_state = int(anim_state_cb.call(self))
	elif sprite_ref is Object and (sprite_ref as Object).has_method("get_anim_state"):
		anim_state = int((sprite_ref as Object).call("get_anim_state"))

	match state:
		STATE_HIDDEN_COOLDOWN:
			state_timer_ticks -= 1
			if state_timer_ticks < 0:
				set_state(STATE_APPEARING)
		STATE_APPEARING:
			if anim_state == 2:
				set_state(STATE_ACTIVE_COLLIDING)
				state_timer_ticks = active_ticks
		STATE_ACTIVE_COLLIDING:
			state_timer_ticks -= 1
			if state_timer_ticks < 0:
				set_state(STATE_DISAPPEARING)
		STATE_DISAPPEARING:
			if anim_state == 2:
				remaining_cycles -= 1
				if remaining_cycles > 0:
					set_state(STATE_HIDDEN_COOLDOWN)
					state_timer_ticks = cooldown_ticks
				else:
					expire()


# @orig_method: 0x0057C708 CCollidingMapObject::Expire (vtable+12)
# @c_ref: ca_part1.c:315056-315072 (sub_57C708)
func expire() -> void:
	destroyed_flag = 1
	sprite_ref = null
	blocks_movement = false
	blocks_blast = false


# @orig_method: 0x0057D18F CCollidingMapObject::~CCollidingMapObject (vtable+0)
# @c_ref: ca_part1.c:315682-315690 (sub_57D18F -> sub_57C708)
func dispose() -> void:
	expire()


# @orig_method: 0x0057A4E5 CCollidingMapObject::IsExpired (vtable+16)
# @c_ref: ca_part1.c:312997-313001 (sub_57A4E5)
func is_expired() -> bool:
	return destroyed_flag != 0


# @orig_method: 0x0057A514 CCollidingMapObject::VtableSlot20 (vtable+20)
# @c_ref: ca_part1.c:313022-313026 (sub_57A514)
func check_hit_v20() -> int:
	return 0


# @orig_method: 0x0057A4E9 CCollidingMapObject::CheckRectHit (vtable+24)
# @c_ref: ca_part1.c:313004-313019 (sub_57A4E9)
func check_rect_hit(query_rect: Rect2i) -> bool:
	if state != STATE_ACTIVE_COLLIDING:
		return false
	return collision_rect.intersects(query_rect)


# @orig_method: 0x0057A537 CCollidingMapObject::GetRect (vtable+28)
# @c_ref: ca_part1.c:313044-313051 (sub_57A537)
func get_rect() -> Rect2i:
	return collision_rect


# @orig_method: 0x0057A519 CCollidingMapObject::GetSubType (vtable+32)
# @c_ref: ca_part1.c:313029-313033 (sub_57A519)
func get_sub_type() -> int:
	return -1


# @orig_method: 0x0057A51D CCollidingMapObject::GetUid (vtable+36)
# @c_ref: ca_part1.c:313036-313041 (sub_57A51D -> sub_980DE6(17, -1, 0, owner_arg))
# TODO_VERIFY: exact bit-packing of sub_980DE6(17, -1, 0, owner_arg).
func get_uid() -> Dictionary:
	return {"type": 17, "sub_type": -1, "slot": 0, "owner_arg": owner_arg}


# @orig_method: 0x0057A533 CCollidingMapObject::GetDamage (vtable+40)
# @c_ref: ca_part1.c:313039-313042 (sub_57A533)
func get_damage() -> int:
	return damage


# @orig_method: 0x0057A592 CCollidingMapObject::GetHitKind (vtable+44)
# @c_ref: ca_part1.c:313090-313103 (sub_57A592)
func get_hit_kind() -> int:
	if object_kind == 2 or object_kind == 3:
		return 2
	return 1


func occupies_tile(tile: Vector2i) -> bool:
	return collision_rect.has_point(tile)
