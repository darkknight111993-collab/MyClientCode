# @orig_class: CGOMovingLucciEffect, CGOCoinEffect, CGOCoinEffect5
# @orig_source: ca_part1.c (sub_57F047, sub_57F0D1, sub_57F121, sub_57F46F, sub_57F53A, sub_57F5AE, sub_57F658, sub_57F723, sub_57F78C, sub_589E96, sub_58A09F, sub_58A1E4, sub_58A7A6)
# @status: done
class_name GOMovingLucciEffect
extends GameObject

const COIN_TIER_BRONZE: int = 0
const COIN_TIER_SILVER: int = 1
const COIN_TIER_GOLD: int = 2

const SINGLE_COIN_DURATION_TICKS: int = 25 # sub_57F121: ++this[37] > 24
const POCKET3_STAGGER_TICKS: int = 5       # sub_57F5AE: v8 += 5 while v8 < 15 (0, 5, 10)
const POCKET7_STAGGER_TICKS: int = 3       # sub_57F78C: v9 += 3 for 7 coins (0..18)
const COIN_SPRITE_TPL: String = "Item/Lucci"
const NUMBER_SPRITE_TPL: String = "Game/CoinEffImg"

var start_x: int = 0
var start_y: int = 0
var target_x: int = 0
var target_y: int = 0
var lucci_amount: int = 0
var elapsed_ticks: int = 0
var duration_ticks: int = SINGLE_COIN_DURATION_TICKS
var coin_tier: int = COIN_TIER_GOLD   # Item/Lucci state: 0=bronze, 1=silver, 2=gold
var coin_count: int = 1               # 1=CGOCoinEffect, 3=pocket, 7=CGOCoinEffect5
var stagger_ticks: int = 0            # 0 (single), 5 (3-coin), 3 (7-coin)
var fan_horizontal: bool = false      # true for CGOCoinEffect5 (sub_57F78C)


# @orig_method: 0x00581AFC CGOMovingLucciEffect::CGOMovingLucciEffect
func _init() -> void:
	start_x = 0
	start_y = 0
	target_x = 0
	target_y = 0
	lucci_amount = 0
	elapsed_ticks = 0
	duration_ticks = SINGLE_COIN_DURATION_TICKS
	coin_tier = COIN_TIER_GOLD
	coin_count = 1
	stagger_ticks = 0
	fan_horizontal = false
	set_valid(false)


# @orig_method: 0x0057F0D1 CGOCoinEffect::Init / 0x0057F53A / 0x0057F723
func launch(
	sx: int,
	sy: int,
	tx: int,
	ty: int,
	amount: int,
	ticks: int = SINGLE_COIN_DURATION_TICKS,
	p_coin_tier: int = COIN_TIER_GOLD,
	p_coin_count: int = 1
) -> void:
	start_x = s32(sx)
	start_y = s32(sy)
	target_x = s32(tx)
	target_y = s32(ty)
	lucci_amount = s32(amount)
	elapsed_ticks = 0
	coin_tier = clampi(p_coin_tier, COIN_TIER_BRONZE, COIN_TIER_GOLD)
	coin_count = maxi(p_coin_count, 1)
	if coin_count >= 7:
		coin_count = 7
		coin_tier = COIN_TIER_GOLD # sub_57F723 always sets Item/Lucci state 2
		stagger_ticks = POCKET7_STAGGER_TICKS
		fan_horizontal = true
		duration_ticks = maxi(ticks, (coin_count - 1) * stagger_ticks + SINGLE_COIN_DURATION_TICKS)
	elif coin_count >= 3:
		coin_count = 3
		stagger_ticks = POCKET3_STAGGER_TICKS
		fan_horizontal = false
		duration_ticks = maxi(ticks, (coin_count - 1) * stagger_ticks + SINGLE_COIN_DURATION_TICKS)
	else:
		coin_count = 1
		stagger_ticks = 0
		fan_horizontal = false
		duration_ticks = maxi(ticks, 1)
	set_pos(start_x, start_y)
	sync_last_update_pos()
	set_valid(true)


# Exact C parabola from sub_57F121 / sub_57F5AE / sub_57F78C:
# y = start_y + 2 * (4 - age / 2)^2 - 67 (integer division matching C signed int)
static func compute_coin_y(origin_y: int, age_ticks: int) -> int:
	var half_age: int = int(age_ticks / 2)
	var d: int = 4 - half_age
	return origin_y + 2 * d * d - 67


# Exact C horizontal fan for CGOCoinEffect5 (sub_57F78C L317787-317791):
# odd idx -> start_x - age * (idx % 5), even idx -> start_x + age * (idx % 5)
static func compute_coin_x(origin_x: int, age_ticks: int, coin_idx: int, is_fan: bool) -> int:
	if not is_fan:
		return origin_x
	var step: int = age_ticks * (coin_idx % 5)
	if (coin_idx % 2) != 0:
		return origin_x - step
	return origin_x + step


# Returns active sub-coin draw specs [{x, y, state, age, coin_idx}] for the current tick.
func get_active_coins() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not is_valid:
		return out
	for idx in range(coin_count):
		var start_t: int = idx * stagger_ticks
		if elapsed_ticks < start_t:
			continue
		var age: int = elapsed_ticks - start_t
		if age >= SINGLE_COIN_DURATION_TICKS:
			continue
		out.append({
			"coin_idx": idx,
			"x": compute_coin_x(start_x, age, idx, fan_horizontal),
			"y": compute_coin_y(start_y, age),
			"state": coin_tier,
			"age": age,
		})
	return out


# Exact C Game/CoinEffImg draw coordinates (sub_589E96 L326479-326493, sub_58A09F L326593-326626, sub_58A1E4 L326703-326736)
func get_number_draw_spec() -> Dictionary:
	if not is_valid or lucci_amount == 0:
		return {}
	var text_str: String = str(lucci_amount)
	var str_len: int = text_str.length()
	var field_x: int = start_x + 7 * str_len - 62
	var draw_y: int = start_y - 50 - elapsed_ticks
	var is_negative: bool = lucci_amount < 0
	var digits_str: String = str(absi(lucci_amount))
	return {
		"amount": lucci_amount,
		"is_negative": is_negative,
		"digits_str": digits_str,
		"minus_x": field_x + 14 * (6 - str_len),
		"digits_start_x": field_x + 14 * (6 - digits_str.length()),
		"y": draw_y,
		"stride": 14,
	}


# @orig_method: 0x0057F121 / 0x0057F5AE / 0x0057F78C
func step_effect() -> bool:
	if not is_valid:
		return false
	elapsed_ticks += 1
	set_pos(
		compute_coin_x(start_x, elapsed_ticks, 0, false),
		compute_coin_y(start_y, mini(elapsed_ticks, SINGLE_COIN_DURATION_TICKS - 1))
	)
	if elapsed_ticks >= duration_ticks:
		set_valid(false)
		return false
	return true
