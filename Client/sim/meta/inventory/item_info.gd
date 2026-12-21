# @orig_class: CItemInfo
# @c_ref: sub_896BF7, sub_8B2FA4, ca_part1.c:848719-848814
# @status: done
class_name ItemInfo
extends RefCounted

# Confirmed CItemInfo::item_state (+164) behaviors; official enum names are Unknown.
const STATE_NORMAL: int = 0
const STATE_ACTIVE_UNKNOWN: int = 1 # Unknown enum name
const STATE_LOCKED_MARKET: int = 2  # Blocks equip (err 8 in sub_897B3D) & shows market lock icon
const STATE_REPLACE_ON_BUY: int = 3 # Deleted via sub_898D9B when repurchased
const STATE_IMMUTABLE: int = 4      # Exempt from overwrite/deletion/period merge
const UNKNOWN_ITEM_STATE_ENUM_NAMES: String = "unknown_item_state_enum_1_3_4"

const PERMANENT_YEAR_THRESHOLD: int = 2100 # SYSTEMTIME.wYear >= 0x834 (sub_8B2FA4)
const PERMANENT_SENTINEL_DAYS: int = 100000

var item_id: int = 0
var item_type: int = 0        # +5 / item category (3=Emotion, 12=CharDeco, 16=Upgrade, 19=AvatarDeco, ...)
var item_char_id: int = -1    # +60 (-1/-2 = universal, 0..17 = specific char)
var item_slot_or_cat: int = 0 # +72 (slot 0..12 for AvatarDeco, 0..8 for CharDeco, 0..7 'A'..'H' for Emotion)
var item_num: int = 0         # +84 (item_num or emotion_num 000..999)
var upgrade_target_char: int = -1 # entry+52 for item_type == 16
var unlock_flag: int = 0      # entry+76 (must be 3 for Sue/HooU unlock in sub_896C46)
var item_count: int = 1       # +100
var item_state: int = STATE_NORMAL # +164
var remain_duration_hours: int = 0 # +176 (24 * days)
var expire_year: int = 2100   # +188 SYSTEMTIME.wYear
var slot_index: int = 255     # 255 = unequipped


func _init(
	p_item_id: int = 0,
	p_item_type: int = 0,
	p_char_id: int = -1,
	p_slot_or_cat: int = 0,
	p_item_num: int = 0
) -> void:
	item_id = p_item_id
	item_type = p_item_type
	item_char_id = p_char_id
	item_slot_or_cat = p_slot_or_cat
	item_num = p_item_num


# @c_ref: sub_8B2FA4
func is_permanent() -> bool:
	return expire_year >= PERMANENT_YEAR_THRESHOLD


# @c_ref: sub_8B4D48
func is_usable() -> bool:
	if item_state == STATE_LOCKED_MARKET:
		return false
	if item_count <= 0:
		return false
	return true


# @c_ref: sub_8B3070
func extend_duration_days(days: int) -> void:
	if item_state == STATE_IMMUTABLE:
		return
	if days <= 0:
		remain_duration_hours += 24 * PERMANENT_SENTINEL_DAYS
		expire_year = PERMANENT_YEAR_THRESHOLD
	else:
		remain_duration_hours += 24 * days
