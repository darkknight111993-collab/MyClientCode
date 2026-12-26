# @orig_class: CGORPGDamageEffectBomber
# @c_ref: sub_9BF65D (ctor -> TCGONumericGlyphEffect::sub_9BE92E)
# @status: done
class_name GORPGDamageEffectBomber
extends TCGONumericGlyphEffect

const DEFAULT_DURATION_MS: int = 800

var damage_value: int = 0
var is_critical: bool = false
var glyph_digits: Array[int] = []
var elapsed_ms: int = 0
var duration_ms: int = DEFAULT_DURATION_MS
var offset_y: float = 0.0
var rise_speed_px_per_sec: float = 40.0
var is_finished: bool = false


# @orig_method: 0x009BF65D CGORPGDamageEffectBomber::CGORPGDamageEffectBomber
func _init(p_damage: int = 0, p_critical: bool = false) -> void:
	super._init(p_damage)
	set_damage(p_damage, p_critical)


func set_damage(p_damage: int, p_critical: bool = false) -> void:
	damage_value = maxi(p_damage, 0)
	is_critical = p_critical
	glyph_digits.clear()
	var n: int = damage_value
	if n == 0:
		glyph_digits.append(0)
	else:
		while n > 0:
			glyph_digits.push_front(n % 10)
			n = int(n / 10)
	elapsed_ms = 0
	offset_y = 0.0
	is_finished = false


func update(delta_ms: int) -> void:
	if is_finished or delta_ms <= 0:
		return
	elapsed_ms += delta_ms
	offset_y -= rise_speed_px_per_sec * (float(delta_ms) / 1000.0)
	if elapsed_ms >= duration_ms:
		is_finished = true
