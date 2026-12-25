# @orig_class: CGOGinsengEffect
# @c_ref: code_0145.c sub_574558 (ctor), sub_574598 (dtor), sub_5745C3 (init), strings.txt 0xC2E340 ("Item/GinsengEffect")
# @status: done
class_name GOGinsengEffect
extends GameObject

# ObjectTable template name in ca.exe (0x00C2E340, sub_5745C3).
# Verified sprite folders on Drive (fx/Item/): GinsengEffectStart (state 0), GinsengEffectOn (state 1), GinsengEffectOff (state 2).
const TEMPLATE_NAME: String = "Item/GinsengEffect"
const STATE_SPRITE_PATHS: Array[String] = [
	"Item/GinsengEffectStart",
	"Item/GinsengEffectOn",
	"Item/GinsengEffectOff",
]
const STATE_START: int = 0
const STATE_ON: int = 1
const STATE_OFF: int = 2
const DEFAULT_START_DURATION_MS: int = 400
const DEFAULT_OFF_DURATION_MS: int = 400

var state_durations_ms: Array[int] = [DEFAULT_START_DURATION_MS, 0, DEFAULT_OFF_DURATION_MS] # this[36..38] (sub_5745C3)
var remaining_ms: int = 0               # this[39]
var total_duration_ms: int = 0          # this[40]
var owner_bomber: RefCounted = null     # this[41]
var elapsed_ms: int = 0
var active: bool = false


# @orig_method: 0x00574558 CGOGinsengEffect::CGOGinsengEffect
func _init() -> void:
	super._init()
	template_name = TEMPLATE_NAME
	remaining_ms = 0
	total_duration_ms = 0
	owner_bomber = null
	elapsed_ms = 0
	active = false
	set_valid(false)


# @orig_method: 0x005745C3 CGOGinsengEffect::Init
func init_ginseng(p_owner: RefCounted, p_duration_ms: int, p_state_durations: Array[int] = []) -> bool:
	template_name = TEMPLATE_NAME
	owner_bomber = p_owner
	total_duration_ms = maxi(0, p_duration_ms)
	remaining_ms = total_duration_ms
	elapsed_ms = 0
	if p_state_durations.size() >= 3:
		state_durations_ms = [p_state_durations[0], p_state_durations[1], p_state_durations[2]]
	else:
		state_durations_ms = [DEFAULT_START_DURATION_MS, total_duration_ms, DEFAULT_OFF_DURATION_MS]
	if total_duration_ms <= 0:
		deactivate()
		return false
	active = true
	set_state_and_reset(STATE_START)
	set_valid(true)
	return true


func activate(duration_ms: int = 5000, p_owner: RefCounted = null) -> void:
	init_ginseng(p_owner, duration_ms)


func get_active_sprite_template() -> String:
	var idx: int = clampi(state, STATE_START, STATE_OFF)
	return STATE_SPRITE_PATHS[idx]


func update(delta_ms: int) -> bool:
	if not active:
		return false
	var dt: int = maxi(0, delta_ms)
	elapsed_ms += dt
	remaining_ms -= dt
	if remaining_ms <= 0:
		deactivate()
		return false
	var start_ms: int = maxi(state_durations_ms[STATE_START], 0)
	var off_ms: int = maxi(state_durations_ms[STATE_OFF], 0)
	if elapsed_ms < start_ms:
		if state != STATE_START:
			set_state_and_reset(STATE_START)
	elif remaining_ms <= off_ms:
		if state != STATE_OFF:
			set_state_and_reset(STATE_OFF)
	else:
		if state != STATE_ON:
			set_state_and_reset(STATE_ON)
	step_anim()
	return true


# Render-state snapshot for GOBomberView Layer 7 (sub_5A700B / CGinsengBodyEffect sub_51A530)
func get_draw_state(is_mounted_ship: bool = false) -> Dictionary:
	if not active or not is_valid:
		return {"visible": false}
	return {
		"visible": true,
		"template": TEMPLATE_NAME,
		"sprite_template": get_active_sprite_template(),
		"state": clampi(state, STATE_START, STATE_OFF),
		"anim_index": anim_index,
		"offset_y": -25 if is_mounted_ship else 0, # sub_51A530: if mounted ship, v6 -= 25
	}


# @orig_method: 0x00574598 CGOGinsengEffect::~CGOGinsengEffect / deactivate
func deactivate() -> void:
	active = false
	remaining_ms = 0
	set_valid(false)
