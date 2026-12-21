# @orig_class: CAirPlaneEvent
# @c_ref: game_screen_matrix.md (CAirPlaneEvent -> CGOItemBird, pkt 196 <1000->*1000 ms, Santa 2000ms max 10 waves, BigSantaEventTooltip)
# @status: done
class_name AirPlaneEvent
extends RefCounted

# Server-side item drop probability tables remain Unknown (no server binary)
const UNKNOWN_SERVER_DROP_RATES: String = "game_unknown_08_UNKNOWN_SERVER_AIRPLANE_RATES"

const MAX_AIRPLANE_COUNT: int = 3
const PACKET_OP_AIRPLANE_EVENT: int = 196
const SANTA_COOLDOWN_MS: int = GOItemBird.SANTA_COOLDOWN_MS # 2000 ms
const MAX_SANTA_WAVES: int = GOItemBird.MAX_SANTA_WAVES     # 10 waves
const EVENT_MONTH_MODULO: int = 12                          # sub_654153(3) % 12 == 0
const TOOLTIP_SPRITE: String = GOItemBird.TOOLTIP_BIG_SANTA # "Etc/BigSantaEventTooltip"
const TOOLTIP_RECT: Rect2i = GOItemBird.TOOLTIP_RECT        # Rect2i(123, 42, 195, 50)

var active_airplanes: Array[GOItemBird] = []
var santa_mode: bool = false
var santa_wave_count: int = 0
var santa_cooldown_ms: int = 0


# @c_ref: CAirPlaneEvent::CAirPlaneEvent
func _init() -> void:
	active_airplanes = []
	santa_mode = false
	santa_wave_count = 0
	santa_cooldown_ms = 0


# @c_ref: CAirPlaneEvent pkt 196 (values < 1000 are seconds -> multiply by 1000 ms; fixes Hex-Rays `-24 * v7` artifact)
static func normalize_pkt_196_duration_ms(raw_value: int) -> int:
	if raw_value < 0:
		return 0
	return raw_value * 1000 if raw_value < 1000 else raw_value


# @c_ref: sub_654153(3) % 12 == 0 (December / BigSanta event gate)
static func is_santa_season_month(month_val: int) -> bool:
	return month_val >= 0 and (month_val % EVENT_MONTH_MODULO) == 0


func spawn_airplanes(count: int, p_santa: bool = false) -> int:
	santa_mode = p_santa
	if p_santa:
		if santa_wave_count >= MAX_SANTA_WAVES:
			return 0
		santa_wave_count += 1
		santa_cooldown_ms = SANTA_COOLDOWN_MS
	var clamped: int = clampi(count, 0, MAX_AIRPLANE_COUNT)
	for i in range(clamped):
		var plane: GOItemBird = GOItemBird.new(0, 120 + i * 80, 1, p_santa)
		active_airplanes.append(plane)
	return clamped
