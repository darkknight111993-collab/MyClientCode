# @orig_class: CDlgAntarcticDailyRecord
# @c_ref: ca_part1.c:sub_64E7DE (L479529 ctor, 280 B, rect 628,273,173,176), sub_64E903 (L479587 dtor), sub_75718C (L697152-697170)
# @status: done
class_name DlgAntarcticDailyRecord
extends UIDialog

# Exact C++ dialog rect from ca_part1.c:sub_64E7DE (L479564-479567):
const ORIG_RECT: Rect2 = Rect2(628.0, 273.0, 173.0, 176.0)
const BG_SPRITE_KEY: String = "Antarctic/Result_1stList_back"

var rank_entries: Array[Dictionary] = []   # [{rank, player_name, clear_time_ms, is_self}]
var best_time_ms: int = 0
var daily_play_count: int = 0
var updated_today: bool = false


# @orig_method: 0x0064E7DE CDlgAntarcticDailyRecord::CDlgAntarcticDailyRecord
func _init() -> void:
	super._init()
	bounds = Rect2i(628, 273, 173, 176)
	rank_entries = []
	best_time_ms = 0
	daily_play_count = 0
	updated_today = false


func set_daily_records(entries: Array[Dictionary], p_best_time_ms: int = 0, p_play_count: int = 0) -> void:
	rank_entries.clear()
	for e: Dictionary in entries:
		rank_entries.append(e.duplicate())
	best_time_ms = maxi(0, p_best_time_ms)
	daily_play_count = maxi(0, p_play_count)
	updated_today = true


func record_local_clear(player_name: String, clear_time_ms: int) -> void:
	daily_play_count += 1
	var eff_ms: int = maxi(0, clear_time_ms)
	if best_time_ms <= 0 or (eff_ms > 0 and eff_ms < best_time_ms):
		best_time_ms = eff_ms
	rank_entries.append({
		"rank": rank_entries.size() + 1,
		"player_name": player_name,
		"clear_time_ms": eff_ms,
		"is_self": true,
	})
	rank_entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("clear_time_ms", 0)) < int(b.get("clear_time_ms", 0))
	)
	for i: int in range(rank_entries.size()):
		rank_entries[i]["rank"] = i + 1
	updated_today = true


func get_summary() -> Dictionary:
	return {
		"dialog_class": "CDlgAntarcticDailyRecord",
		"rect": ORIG_RECT,
		"bg_sprite": BG_SPRITE_KEY,
		"best_time_ms": best_time_ms,
		"daily_play_count": daily_play_count,
		"entries": rank_entries.duplicate(),
	}
