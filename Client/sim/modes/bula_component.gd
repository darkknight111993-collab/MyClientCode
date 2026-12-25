# @orig_class: CBulaComponent
# @c_ref: ca_part1.c:679800-679832 (code_0339.c: sub_742F22 ctor, sub_742FB6 dtor)
# @status: partial
class_name BulaComponent
extends GameComponent

const TIMER_INTERVAL_MS_DEFAULT: int = 4000 # sub_6D7113(v3, 4000) in sub_742F22
const TIMER_INTERVAL_MS_ALT: int = 6000     # sub_6D7113(v3, 6000) when sub_8DADA3() != 0

var timer_interval_ms: int = TIMER_INTERVAL_MS_DEFAULT
var c_field_47299: int = 0 # this[47299] = 0 in sub_742F22

# TODO_VERIFY: local Bula HP simulation helpers (distinct from 189200B native C state).
var enabled: bool = false
var context: BulaContext = null
var bula: GOBula = null
var display: GOBulaDisplay = null


# @orig_method: 0x00742F22 CBulaComponent::CBulaComponent
# @c_ref: ca_part1.c:679800-679820 (sub_742F22 -> sub_73D1FF(2))
func _init(p_alt_timer: bool = false) -> void:
	super._init(2, "CBulaComponent")
	c_field_47299 = 0
	timer_interval_ms = TIMER_INTERVAL_MS_ALT if p_alt_timer else TIMER_INTERVAL_MS_DEFAULT
	enabled = false
	context = BulaContext.new(8)
	bula = GOBula.new(70)
	display = GOBulaDisplay.new()


# @orig_method: 0x00742FB6 CBulaComponent::~CBulaComponent
# @c_ref: ca_part1.c:679823-679832 (sub_742FB6 -> sub_71E4CB, sub_6D710C, sub_745008, sub_73D26E)
func dispose() -> void:
	context = null
	bula = null
	display = null


# @orig_method: 0x0074317F CBulaComponent::CanHandleBomberDeath
# @c_ref: ca_part1.c:sub_74317F: returns 1 (revival timer mode suppresses normal elimination)
func can_handle_bomber_death(_bomber: Variant = null) -> bool:
	return true


# @orig_method: 0x00743362 CBulaComponent::WorldToPaintCell
# @c_ref: ca_part1.c:sub_743362: col = 3 * (x / 40) + (x % 40) / 13 + 1, row = (y - 34) / 20 + 1
static func world_to_paint_cell_c(pos_x: int, pos_y: int) -> Vector2i:
	@warning_ignore("integer_division")
	var col: int = 3 * int(pos_x / 40) + int((pos_x % 40) / 13) + 1
	@warning_ignore("integer_division")
	var row: int = int((pos_y - 34) / 20) + 1
	return Vector2i(col, row)


# @orig_method: 0x0074348E CBulaComponent::CheckTerritoryMajority
# @c_ref: ca_part1.c:sub_74348E: returns painted_count >= 2 * width * height / 3
static func has_territory_majority_c(painted_count: int, board_w: int, board_h: int) -> bool:
	@warning_ignore("integer_division")
	var threshold: int = int((2 * board_w * board_h) / 3)
	return painted_count >= threshold


var respawn_timers_ms: Dictionary = {} # slot -> remaining_ms (sub_743185 -> sub_6D721B)


# @orig_method: 0x00743185 CBulaComponent::StartRespawnTimer
# @c_ref: ca_part1.c:sub_743185 -> sub_6D721B(this + 47158, slot, ...)
func start_respawn_timer_c(slot: int, custom_ms: int = -1) -> void:
	respawn_timers_ms[slot] = timer_interval_ms if custom_ms < 0 else custom_ms


func step(delta_ms: int) -> void:
	var expired: Array[int] = []
	for s: int in respawn_timers_ms.keys():
		var rem: int = int(respawn_timers_ms[s]) - maxi(delta_ms, 0)
		if rem <= 0:
			expired.append(s)
		else:
			respawn_timers_ms[s] = rem
	for s: int in expired:
		respawn_timers_ms.erase(s)
	super.step(delta_ms)


# TODO_VERIFY: local mode setup / damage helper (NOT dtor 0x00742FB6).
func init_mode(spawn_col: int = 7, spawn_row: int = 6, max_hp: int = 8) -> void:
	enabled = true
	context = BulaContext.new(max_hp)
	bula = GOBula.new(70)
	bula.max_hp = maxi(max_hp, 1)
	bula.spawn_at_cell(spawn_col, spawn_row)
	if display != null:
		display.update_bula_hp(context.bula_hp, context.bula_max_hp)


func hit_bula(amount: int = 1) -> bool:
	if not enabled or context == null or bula == null:
		return false
	var rem: int = context.apply_damage(amount)
	bula.hp = rem
	if display != null:
		display.update_bula_hp(rem, context.bula_max_hp)
	if rem <= 0:
		bula.set_valid(false)
		return true
	return false

