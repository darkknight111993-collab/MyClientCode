# @orig_class: ShopItem
# @status: done
class_name ShopItem
extends RefCounted

const CURRENCY_LUCCI: int = 0
const CURRENCY_CASH: int = 1

var shop_id: int = 0
var item_id: int = 0
var item_name: String = ""
var category: int = UserItem.CATEGORY_CONSUME
var equip_slot: int = UserItem.SLOT_NONE
var price: int = 0
var currency_type: int = CURRENCY_LUCCI
var duration_days: int = -1
var stack_count: int = 1
var is_new: bool = false
var is_hot: bool = false
var sale_percent: int = 0

var master_id: String = ""
var item_code: String = ""
var tab_key: String = ""
var sub_tab_key: String = ""
var slot_type: String = ""
var badge: String = ""
var sprite_path: String = ""
var icon_png_path: String = ""
var is_char_restricted: bool = false
var required_char_code: String = ""
var compatible_chars: Array[String] = []
var compat_rule: String = ""
var attach_position: String = ""


# @orig_method: 0x00415081 ShopItem::ShopItem
func _init(
	p_shop_id: int = 0,
	p_item_id: int = 0,
	p_name: String = "",
	p_price: int = 100,
	p_category: int = UserItem.CATEGORY_CONSUME,
	p_currency: int = CURRENCY_LUCCI,
	p_slot: int = UserItem.SLOT_NONE,
	p_days: int = -1,
	p_stack: int = 1
) -> void:
	shop_id = p_shop_id
	item_id = p_item_id
	item_name = p_name
	price = maxi(p_price, 0)
	category = p_category
	currency_type = p_currency
	equip_slot = p_slot
	duration_days = p_days
	stack_count = maxi(p_stack, 1)
	is_new = false
	is_hot = false
	sale_percent = 0


func get_final_price() -> int:
	if sale_percent <= 0:
		return price
	var pct: int = clampi(sale_percent, 0, 90)
	return maxi(int(price * (100 - pct) / 100), 1)


func get_currency_label() -> String:
	return "Cash" if currency_type == CURRENCY_CASH else "Lucci"


func get_required_body_group() -> String:
	if item_code.begins_with("AvatarDeco/"):
		var rest: String = item_code.substr(11)
		var sep_idx: int = rest.find("_")
		if sep_idx > 0:
			return rest.substr(0, sep_idx)
	match required_char_code:
		"C02":
			return CosmeticRegistry.GROUP_A02
		"C06":
			return CosmeticRegistry.GROUP_A06
		"C10":
			return CosmeticRegistry.GROUP_A10
		_:
			return ""


func is_compatible_with_char(char_id: int, strict_body_group: bool = false) -> bool:
	if char_id < 0:
		return true
	var char_code: String = CharacterCatalog.get_char_code(char_id)
	var avatar_cid: int = GOAvatar.parse_avatar_deco_char_id(item_code)
	if avatar_cid < 0:
		avatar_cid = GOAvatar.parse_avatar_deco_char_id(sprite_path)
	if avatar_cid >= 0:
		return GOAvatar.is_avatar_group_compatible(avatar_cid, char_id)
	if not compatible_chars.is_empty():
		if not compatible_chars.has(char_code):
			return false
	elif is_char_restricted and not required_char_code.is_empty() and required_char_code != char_code:
		return false
	if strict_body_group:
		var req_group: String = get_required_body_group()
		if req_group == CosmeticRegistry.GROUP_A02 or req_group == CosmeticRegistry.GROUP_A06 or req_group == CosmeticRegistry.GROUP_A10:
			return CosmeticRegistry.get_char_body_group(char_id) == req_group
	return true


func get_compat_label() -> String:
	if compat_rule.begins_with("character_unlock_target") and not required_char_code.is_empty():
		return "Chỉ %s" % required_char_code
	var body_grp: String = get_required_body_group()
	if not body_grp.is_empty():
		return "Nhóm %s" % body_grp
	if not compatible_chars.is_empty():
		return "%d NV" % compatible_chars.size()
	return "Mọi NV"

