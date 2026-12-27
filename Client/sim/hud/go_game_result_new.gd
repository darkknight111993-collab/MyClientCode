# @orig_class: CGOGameResultNew
# @c_ref: sub_5B29DE @ 0x005B29DE, sub_5B370C @ 0x005B370C, sub_5B33FB @ 0x005B33FB, sub_6F5FC6 @ 0x006F5FC6, sub_6F605F @ 0x006F605F
# @status: partial
class_name GOGameResultNew
extends RefCounted

const ORIG_VTABLE_ADDR: int = 0x00C35D94
const ORIG_RTTI_TD_ADDR: int = 0x00E23D8C
const GameResultDocument := preload("res://sim/hud/game_result_document.gd")

# @c_ref: sub_5B370C @ 0x005B370C — 7 display columns and animation tick thresholds
const COL_STATUS: int = 1
const COL_RANK: int = 2
const COL_NAME: int = 3
const COL_SCORE: int = 4
const COL_EXP: int = 5
const COL_LUCCI: int = 6
const COL_BADGES: int = 7

const ALTERNATE_PERIOD_TICKS: int = 66
const ALTERNATE_HALF_TICKS: int = 33
const BADGES_VISIBLE_TICK: int = 66

# @c_ref: sub_5B33FB @ 0x005B33FB — exact self-panel coordinates for [1P, 2P-P1, 2P-P2]
const SELF_PANEL_LAYOUT: Array[Dictionary] = [
	{"tag": Vector2i(163, 252), "exp": Vector2i(232, 258), "lucci": Vector2i(402, 258), "sub1": Vector2i(168, 279), "sub2": Vector2i(335, 281)},
	{"tag": Vector2i(107, 252), "exp": Vector2i(117, 270), "lucci": Vector2i(203, 270), "sub1": Vector2i(112, 291), "sub2": Vector2i(198, 293)},
	{"tag": Vector2i(381, 252), "exp": Vector2i(391, 270), "lucci": Vector2i(477, 270), "sub1": Vector2i(386, 291), "sub2": Vector2i(472, 293)},
]

# @c_ref: sub_5B2B14 @ 0x005B2B14 — exact base column X offsets and row Y layout (stride 25px)
const BASE_COL_IDS: Array[int] = [1, 2, 3, 4, 5, 6, 7]
const BASE_COL_XS: Array[int] = [14, 21, 112, 0, 338, 409, 470]
const BASE_ROW_START_Y: int = 47
const BASE_ROW_STRIDE_Y: int = 25
const BASE_ROW_LIMIT: int = 12

# @c_ref: sub_5B2B14, sub_7815F5, sub_77C4D0, sub_7552FA, sub_7B25DE, sub_7DA80E, sub_4480E1, sub_7D0AFA, sub_7BC81C, sub_48A2FB, sub_7B9638, sub_7AAFD7, sub_4AA7D8, sub_7DDF79
const MODE_PROFILES: Dictionary = {
	"normal": {"c_ref": "sub_5B2B14 @ 0x005B2B14", "show_bonus_alt": true, "sort_field": "", "row_limit": 12, "show_top_banner": true, "header_frame": 8},
	"captain": {"c_ref": "CGOGameResultNewCaptain (vt 0xC582CC)", "show_bonus_alt": true, "sort_field": "", "row_limit": 12, "show_top_banner": true, "header_frame": 0},
	"survival": {"c_ref": "CGOGameResultNewSurvival (vt 0xC593F4)", "show_bonus_alt": true, "sort_field": "", "row_limit": 12, "show_top_banner": true, "header_frame": 0},
	"clover": {"c_ref": "CGOGameResultClover (vt 0xC63104)", "show_bonus_alt": true, "sort_field": "", "row_limit": 12, "show_top_banner": true, "header_frame": 0},
	"gold_flag": {"c_ref": "CGOGameResultGoldFlag (vt 0xC62E2C)", "show_bonus_alt": true, "sort_field": "", "row_limit": 12, "show_top_banner": true, "header_frame": 0},
	"wriggle": {"c_ref": "CGOGameResultWriggle (vt 0xC61BCC)", "show_bonus_alt": true, "sort_field": "", "row_limit": 12, "show_top_banner": true, "header_frame": 0},
	"ai_battle": {"c_ref": "sub_7815F5 @ 0x007815F5", "show_bonus_alt": false, "sort_field": "", "row_limit": 12, "show_top_banner": true, "header_frame": 0},
	"rabbit_catch": {"c_ref": "sub_77C4D0 @ 0x0077C4D0", "show_bonus_alt": false, "sort_field": "", "row_limit": 12, "show_top_banner": true, "header_frame": 0},
	"stage_clear": {"c_ref": "sub_7552FA @ 0x007552FA", "show_bonus_alt": true, "sort_field": "", "row_limit": 12, "show_top_banner": true, "header_frame": 8},
	"rpg": {"c_ref": "sub_7B25DE @ 0x007B25DE", "show_bonus_alt": false, "sort_field": "", "row_limit": 12, "show_top_banner": true, "header_frame": 0},
	"mon_season2": {"c_ref": "sub_7DA80E @ 0x007DA80E", "show_bonus_alt": false, "sort_field": "", "row_limit": 12, "show_top_banner": true, "header_frame": 0},
	"snow_bear": {"c_ref": "sub_4480E1 @ 0x004480E1", "show_bonus_alt": false, "sort_field": "", "row_limit": 12, "show_top_banner": true, "header_frame": 0},
	"snowball_fight": {"c_ref": "sub_7D0AFA @ 0x007D0AFA", "show_bonus_alt": false, "sort_field": "", "row_limit": 12, "show_top_banner": true, "header_frame": 0},
	"zzolman": {"c_ref": "sub_7BC81C @ 0x007BC81C", "show_bonus_alt": false, "sort_field": "", "row_limit": 12, "show_top_banner": true, "header_frame": 0},
	"zombie": {"c_ref": "sub_7AAFD7 @ 0x007AAFD7", "show_bonus_alt": true, "sort_field": "zombie_score", "row_limit": 8, "show_top_banner": true, "header_frame": 0},
	"iam_boss": {"c_ref": "sub_4AA7D8 @ 0x004AA7D8", "show_bonus_alt": true, "sort_field": "boss_score", "row_limit": 8, "show_top_banner": true, "header_frame": 0},
	"super_fighter": {"c_ref": "sub_7B9638 @ 0x007B9638", "show_bonus_alt": true, "sort_field": "fighter_score", "row_limit": 12, "show_top_banner": true, "header_frame": 8},
	"fighter_of_legend": {"c_ref": "sub_48A2FB @ 0x0048A2FB", "show_bonus_alt": true, "sort_field": "fighter_score", "row_limit": 12, "show_top_banner": true, "header_frame": 8},
	"confused_fight": {"c_ref": "sub_7DDF79 @ 0x007DDF79", "show_bonus_alt": true, "sort_field": "", "row_limit": 12, "show_top_banner": false, "header_frame": 0},
}

# @c_ref: sub_5B29DE @ 0x005B29DE — default field initializations
var doc: RefCounted = null
var c_field_38: int = 1
var c_field_41: int = 3
var c_field_42: int = 0
var c_field_43: int = 106
var elapsed_ticks: int = 0


# @c_ref: sub_6F5FC6 @ 0x006F5FC6 — linear lookup of column X offset from col_ids -> col_xs
static func lookup_column_x(col_ids: Array[int], col_xs: Array[int], col_id: int) -> int:
	var count: int = mini(col_ids.size(), col_xs.size())
	for i in range(count):
		if col_ids[i] == col_id:
			return col_xs[i]
	return 0


# @c_ref: sub_6F605F @ 0x006F605F — row Y lookup
static func lookup_row_y(row_ys: Array[int], row_idx: int) -> int:
	if row_idx < 0 or row_idx >= row_ys.size():
		return 0
	return row_ys[row_idx]


# @c_ref: sub_5B370C @ 0x005B370C — toggles bonus view every 33 ticks (tick % 66 >= 33)
static func is_bonus_phase(tick: int) -> bool:
	return (tick % ALTERNATE_PERIOD_TICKS) >= ALTERNATE_HALF_TICKS


# @c_ref: sub_5B370C @ 0x005B370C — column 7 (badges) appears at tick >= 66
static func are_badges_visible(tick: int) -> bool:
	return tick >= BADGES_VISIBLE_TICK


# @c_ref: sub_5B33FB @ 0x005B33FB — returns pixel positions for 1P/2P self summary panel
static func get_self_panel_layout(local_player_count: int, local_idx: int) -> Dictionary:
	var idx: int = clampi(local_player_count + local_idx - 1, 0, SELF_PANEL_LAYOUT.size() - 1)
	return SELF_PANEL_LAYOUT[idx]


# @c_ref: sub_5B370C @ 0x005B370C — builds a pure-data cell descriptor for row rendering
static func build_exp_cell(player_row: Dictionary, tick: int, has_badge_3: bool) -> Dictionary:
	var prev_exp: int = int(player_row.get("prev_exp", 0))
	var new_exp: int = int(player_row.get("new_exp", 0))
	var bonus_exp: int = int(player_row.get("bonus_exp", 0))
	var is_self: bool = bool(player_row.get("is_self", false))
	if is_self and is_bonus_phase(tick):
		return {"mode": "bonus", "value": bonus_exp, "text": "+%d" % bonus_exp}
	var display_exp: int = new_exp
	if is_self or has_badge_3:
		display_exp = GameResultDocument.compute_exp_anim_value(prev_exp, new_exp, tick, has_badge_3)
	return {
		"mode": "gauge",
		"value": display_exp,
		"bar_width": GameResultDocument.compute_exp_bar_width(display_exp),
		"slices": GameResultDocument.compute_exp_bar_slices(display_exp),
		"text": GameResultDocument.format_exp_percent(display_exp),
	}


# @c_ref: sub_5B370C @ 0x005B370C — formats score column ("<base> + <bonus>" during bonus phase for self)
static func format_score_cell(score_total: int, score_bonus: int, is_self: bool, tick: int) -> String:
	if is_self and is_bonus_phase(tick):
		return "%d + %d" % [score_total - score_bonus, score_bonus]
	return "%d" % score_total


# @c_ref: sub_5B2B14, sub_7AAFD7, sub_4AA7D8, sub_48A2FB, sub_7B9638, sub_7DDF79 — returns verified mode config
static func get_mode_profile(mode_key: String) -> Dictionary:
	if MODE_PROFILES.has(mode_key):
		return MODE_PROFILES[mode_key] as Dictionary
	return MODE_PROFILES["normal"] as Dictionary


# @c_ref: sub_7AAFD7 @ 0x007AAFD7, sub_4AA7D8 @ 0x004AA7D8, sub_48A2FB @ 0x0048A2FB, sub_7B9638 @ 0x007B9638
static func order_rows_for_mode(rows: Array, mode_key: String) -> Array[Dictionary]:
	var prof: Dictionary = get_mode_profile(mode_key)
	var limit: int = int(prof.get("row_limit", BASE_ROW_LIMIT))
	var sort_field: String = String(prof.get("sort_field", ""))
	var out: Array[Dictionary] = []
	for i in range(mini(rows.size(), limit)):
		if rows[i] is Dictionary:
			out.append(rows[i] as Dictionary)
	if not sort_field.is_empty():
		out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return int(a.get(sort_field, 0)) > int(b.get(sort_field, 0))
		)
	return out
