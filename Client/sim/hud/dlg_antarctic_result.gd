# @orig_class: CDlgAntarcticResult
# @c_ref: ca_part1.c:sub_64F64A (L480240 ctor, 1088 B, rect 54,427,514,137, inner ctrl 3000 at 227,78,192,30), sub_75718C (L697133-697150)
# @status: done
class_name DlgAntarcticResult
extends UIDialog

# Exact C++ layout constants from ca_part1.c:sub_64F64A (L480278-480295):
const ORIG_RECT: Rect2 = Rect2(54.0, 427.0, 514.0, 137.0)
const INNER_CTRL_ID: int = 3000
const INNER_CTRL_RECT: Rect2 = Rect2(227.0, 78.0, 192.0, 30.0)
const BG_SPRITE_KEY: String = "Antarctic/Result_back"
const CLEAR_SPRITE_KEY: String = "Antarctic/Result_MissionClear"
const TIME_NUMBER_SPRITE_KEY: String = "Antarctic/Result_Time_Number"

var cleared: bool = false
var reward_lucci: int = 0
var reward_exp: int = 0
var clear_time_ms: int = 0
var player_records: Array[Dictionary] = []


# @orig_method: 0x0064F64A CDlgAntarcticResult::CDlgAntarcticResult
func _init() -> void:
	super._init()
	bounds = Rect2i(54, 427, 514, 137)
	cleared = false
	reward_lucci = 0
	reward_exp = 0
	clear_time_ms = 0
	player_records = []


func set_result(p_cleared: bool, p_lucci: int, p_clear_time_ms: int = 0, p_exp: int = 0, p_records: Array[Dictionary] = []) -> void:
	cleared = p_cleared
	reward_lucci = maxi(0, p_lucci)
	reward_exp = maxi(0, p_exp)
	clear_time_ms = maxi(0, p_clear_time_ms)
	player_records.clear()
	for rec: Dictionary in p_records:
		player_records.append(rec.duplicate())


func get_formatted_clear_time() -> String:
	var total_sec: int = int(clear_time_ms / 1000)
	var mins: int = int(total_sec / 60)
	var secs: int = total_sec % 60
	var cs: int = int((clear_time_ms % 1000) / 10)
	return "%02d:%02d.%02d" % [mins, secs, cs]


func get_summary() -> Dictionary:
	return {
		"dialog_class": "CDlgAntarcticResult",
		"cleared": cleared,
		"reward_lucci": reward_lucci,
		"reward_exp": reward_exp,
		"clear_time_ms": clear_time_ms,
		"time_text": get_formatted_clear_time(),
		"rect": ORIG_RECT,
		"inner_ctrl_id": INNER_CTRL_ID,
		"inner_ctrl_rect": INNER_CTRL_RECT,
		"records": player_records.duplicate(),
	}
