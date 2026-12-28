# @orig_class: CPermissionMan
# @status: done
class_name PermissionMan
extends RefCounted

const PERM_ROOM_TICKET: int = 1 << 0
const PERM_SUPER_CHIEF: int = 1 << 1
const PERM_BAN_REFLEX: int = 1 << 2
const PERM_DOUBLE_LUCCI: int = 1 << 3
const PERM_DOUBLE_EXP: int = 1 << 4
const PERM_PREMIUM: int = 1 << 5
const PERM_ADV_MOTION_BLUR: int = 1 << 6
const PERM_NIDDLE_PLUS: int = 1 << 7
const PERM_RESURRECTION_TICKET: int = 1 << 8
const PERM_RESCUE_COIN_PLUS: int = 1 << 9
const PERM_USER_TITLE: int = 1 << 10
const PERM_AVATAR_COUPON: int = 1 << 11
const PERM_PINK_TICKET: int = 1 << 12

var permission_mask: int = 0
var role_level: int = 0


# @orig_method: 0x0065761C CPermissionMan::CPermissionMan
func _init() -> void:
	permission_mask = 0
	role_level = 0


# @orig_method: 0x006577C7 CPermissionMan::~CPermissionMan
func dispose() -> void:
	permission_mask = 0
	role_level = 0


func clear_permissions() -> void:
	permission_mask = 0


func grant_flag(flag_bit: int) -> void:
	permission_mask |= flag_bit


func revoke_flag(flag_bit: int) -> void:
	permission_mask &= ~flag_bit


func has_flag(flag_bit: int) -> bool:
	return (permission_mask & flag_bit) == flag_bit


func get_active_labels() -> Array[String]:
	var out: Array[String] = []
	if has_flag(PERM_SUPER_CHIEF):
		out.append("Siêu chủ phòng")
	if has_flag(PERM_ROOM_TICKET):
		out.append("Ưu tiên phòng")
	if has_flag(PERM_BAN_REFLEX):
		out.append("Chống đá")
	if has_flag(PERM_PREMIUM):
		out.append("VIP x2 Vàng & EXP")
	if has_flag(PERM_DOUBLE_LUCCI):
		out.append("x2 Lucci")
	if has_flag(PERM_DOUBLE_EXP):
		out.append("x2 EXP")
	if has_flag(PERM_ADV_MOTION_BLUR):
		out.append("Bóng mờ+")
	if has_flag(PERM_NIDDLE_PLUS):
		out.append("Kim x2")
	if has_flag(PERM_RESURRECTION_TICKET):
		out.append("Hồi sinh")
	if has_flag(PERM_RESCUE_COIN_PLUS):
		out.append("Xu cứu trợ")
	if has_flag(PERM_USER_TITLE):
		out.append("Đuổi ngược chủ phòng")
	if has_flag(PERM_AVATAR_COUPON):
		out.append("Thẻ thuê đồ")
	if has_flag(PERM_PINK_TICKET):
		out.append("Thẻ mua đồ tím")
	return out
