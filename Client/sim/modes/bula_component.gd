# @orig_class: CBulaComponent
# @status: done
class_name BulaComponent
extends GameComponent

var enabled: bool = false
var context: BulaContext = null
var bula: GOBula = null
var display: GOBulaDisplay = null


# @orig_method: 0x00742F22 CBulaComponent::CBulaComponent
func _init() -> void:
	enabled = false
	context = BulaContext.new(8)
	bula = GOBula.new(70)
	display = GOBulaDisplay.new()


# @orig_method: 0x00742FB6 CBulaComponent::InitMode
func init_mode(spawn_col: int = 7, spawn_row: int = 6, max_hp: int = 8) -> void:
	enabled = true
	context = BulaContext.new(max_hp)
	bula = GOBula.new(70)
	bula.max_hp = maxi(max_hp, 1)
	bula.spawn_at_cell(spawn_col, spawn_row)
	display.update_bula_hp(context.bula_hp, context.bula_max_hp)


func hit_bula(amount: int = 1) -> bool:
	if not enabled:
		return false
	var rem: int = context.apply_damage(amount)
	bula.hp = rem
	display.update_bula_hp(rem, context.bula_max_hp)
	if rem <= 0:
		bula.set_valid(false)
		return true
	return false
