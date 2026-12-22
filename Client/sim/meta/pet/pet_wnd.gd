# @orig_class: CPetWnd
# @c_ref: myinfo_dialog_matrix.md §2.3 (sub_95D94F, sub_95D623, sub_95E257)
# @status: done
class_name PetWnd
extends UIDialog

const BTN_ID_UPGRADE: int = 90000
const BTN_ID_FEED: int = 90001
const BTN_ID_UNSEAL: int = 90002
const BTN_ID_LIMITLESS_UNSEAL: int = 90003
const SPRITE_STAGE: String = "MyInfo/MP_Stage_Pet"
const SPRITE_LOCK: String = "MyInfo/MP_Pet_Lock"
const SPRITE_HEART: String = "MyInfo/MP_Pet_Heart"
const SPRITE_BT_UPGRADE: String = "MyInfo/MP_Pet_Bt_Upgrade"
const SPRITE_BT_FEED: String = "MyInfo/MP_Pet_feed"
const SPRITE_BT_FEED_SHORT: String = "MyInfo/MP_Pet_Feed_Short"
const SPRITE_BT_UNSEAL: String = "MyInfo/MP_Pet_Unseal"
const SPRITE_BT_LOCK_CLEAR: String = "MyInfo/MP_Pet_Lockclear"
const SPRITE_BT_LIMITLESS_UNSEAL: String = "MyInfo/MP_Pet_LimitlessUnseal"

var active_pet_id: int = -1
var helper: PetHelper = null
var satiety: int = 100
var max_satiety: int = 100
var is_sealed: bool = false
var is_limitless: bool = false


# @c_ref: sub_95E257 (sub_40176C() == 0 in VN -> short feed button alongside limitless unseal at x=87)
static func get_feed_button_sprite(is_alt_branch: bool = false) -> String:
	return SPRITE_BT_FEED if is_alt_branch else SPRITE_BT_FEED_SHORT


# @c_ref: sub_95E257 (sub_40176C() == 0 in VN -> MP_Pet_Unseal; else MP_Pet_Lockclear)
static func get_unseal_button_sprite(is_alt_branch: bool = false) -> String:
	return SPRITE_BT_LOCK_CLEAR if is_alt_branch else SPRITE_BT_UNSEAL


# @orig_method: 0x0095D76C CPetWnd::CPetWnd
func _init() -> void:
	super._init()
	active_pet_id = -1
	helper = PetHelper.new(1)
	satiety = 100
	max_satiety = 100
	is_sealed = false
	is_limitless = false


# @orig_method: 0x01557B6C CPetWnd::FeedPet
func feed_pet(nutrition: int = 25, exp_gain: int = 20) -> bool:
	if active_pet_id < 0 or is_sealed:
		return false
	satiety = mini(satiety + maxi(nutrition, 0), max_satiety)
	return helper.add_exp(exp_gain)


func unseal_pet() -> bool:
	if active_pet_id < 0 or not is_sealed:
		return false
	is_sealed = false
	return true


func set_limitless() -> bool:
	if active_pet_id < 0 or is_limitless:
		return false
	is_sealed = false
	is_limitless = true
	return true
