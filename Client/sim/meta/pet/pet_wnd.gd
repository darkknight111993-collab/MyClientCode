# @orig_class: CPetWnd
# @status: done
class_name PetWnd
extends UIDialog

var active_pet_id: int = -1
var helper: PetHelper = null
var satiety: int = 100
var max_satiety: int = 100
var is_sealed: bool = false
var is_limitless: bool = false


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
