# @orig_class: CGOShipEffectSharkEatBomb
# @status: done
class_name GOShipEffectSharkEatBomb
extends GOShipEffect

const TEMPLATE_NAME: String = "Effect/ShipEffect_EatBomb01"
const ANCHOR_OFFSET_X: int = 20
const ANCHOR_OFFSET_Y: int = 35


# @orig_method: 0x005BC14E CGOShipEffectSharkEatBomb::CGOShipEffectSharkEatBomb
func _init(p_owner_ship: GameObject = null) -> void:
	super._init(p_owner_ship)


# @orig_method: 0x005BC1F2 CGOShipEffectSharkEatBomb::GetShipDir
static func get_ship_dir(ship_state: int) -> int:
	var mod_val: int = ship_state % 4
	if mod_val < 0:
		mod_val += 4
	return mod_val


# @orig_method: 0x005BC1B1 CGOShipEffectSharkEatBomb::SyncShipPos
func sync_ship_pos(elapsed_ms: int = 0) -> void:
	var ship: GameObject = owner_ship
	if ship == null:
		return
	var interp: Vector2i = ship.get_interpolated_pos(elapsed_ms)
	set_pos(s32(interp.x + ANCHOR_OFFSET_X), s32(interp.y + ANCHOR_OFFSET_Y))


# @orig_method: 0x005BC2C8 CGOShipEffectSharkEatBomb::SyncShipDir
func sync_ship_dir() -> void:
	var ship: GameObject = owner_ship
	if ship == null:
		return
	set_state(get_ship_dir(ship.get_state()))


# @orig_method: 0x005BC3BD CGOShipEffectSharkEatBomb::Trigger
func trigger(states: Array = [], elapsed_ms: int = 0) -> bool:
	var ship: GameObject = owner_ship
	if ship == null:
		set_valid(false)
		return false
	bind_template(TEMPLATE_NAME, -1, states)
	set_valid(true)
	sync_ship_pos(elapsed_ms)
	sync_ship_dir()
	return true


# @orig_method: 0x005BC2F0 CGOShipEffectSharkEatBomb::StepAnim
func step_anim() -> int:
	var ship: GameObject = owner_ship
	if ship == null:
		set_valid(false)
		return 0
	sync_ship_pos(0)
	sync_ship_dir()
	var r: int = super.step_anim()
	if r == 2:
		set_valid(false)
	return r
