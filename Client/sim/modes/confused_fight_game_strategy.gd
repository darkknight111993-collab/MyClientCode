# @orig_class: CConfusedFightGameStrategy
# @c_ref: ca_part1.c:825957-826295 (code_0406.c: sub_7E664D, sub_7E6668, sub_7E6752 dtor, sub_7E6807 ctor, sub_7E68DF, sub_7E6B9C, sub_7E6BCF, sub_7E6C02)
# @status: verified
class_name ConfusedFightGameStrategy
extends NormalGameStrategy

# Asset paths verified in Drive strings.txt & assets_compact.txt:
const SCROLL_MSG_KEY: String = "ConfusedFight_ScrollMsg" # strings.txt 0xC6B920 (sub_7E6807, localized text key)
const STAGE_ITEM_KEY: String = "ConfusedFight/GameStageItem" # strings.txt 0xC6B938 (sub_7E68DF) -> assets_compact.txt: fx/ConfusedFight/GameStageItem/ [FIMST]
const TIMER_BG_KEY: String = "ConfusedFight/TimerBG" # strings.txt 0xC6B954 (sub_7E68DF) -> assets_compact.txt: fx/ConfusedFight/TimerBG/ [FIMST]
const TIMER_NUMBER_KEY: String = "ConfusedFight/TimerNumber" # strings.txt 0xC6B96C (sub_7E68DF) -> assets_compact.txt: fx/ConfusedFight/TimerNumber/ [FIMST]
const STAGE_BACK_KEY: String = "ConfusedFight/GameStageBack" # strings.txt 0xC6B988 (sub_7E6B9C) -> assets_compact.txt: fx/ConfusedFight/GameStageBack/image.jpg
const SELF_INDICATOR_KEY: String = "ConfusedFight/SelfIndicator" # strings.txt 0xC6B9A4 (sub_7E6BCF) -> assets_compact.txt: fx/ConfusedFight/SelfIndicator/ [FIMST]
const EXIT_ALERT_KEY: String = "ConfusedFight_ExitAlert" # strings.txt 0xC6B9C0 (sub_7E6C02, localized text key)

const EXIT_BUTTON_ID: int = 4002 # sub_7E664D
const SCROLL_INTERVAL_MS: int = 28 # 0x1C in sub_7E6668 (> 0x1C)
const SCROLL_CHAR_WIDTH_PX: int = 6 # 6 * this[593] in sub_7E6668
const SCROLL_RECT_DEFAULT: Rect2i = Rect2i(645, 10, 112, 12) # this[598..601] in sub_7E6807

var scroll_msg: String = "" # this+589 (initialized from localized SCROLL_MSG_KEY in sub_7E6807)
var field_2356: int = 0 # byte_2356 = 0 in sub_7E6807
var last_scroll_ms: int = 0 # this[596]
var scroll_offset_x: int = 112 # this[597] = this[600]
var scroll_rect: Rect2i = SCROLL_RECT_DEFAULT # this[598..601]

var exit_confirm_cb: Callable = Callable() # vtable +44 in sub_7E664D
var fallback_button_cb: Callable = Callable() # sub_7E8E16 in sub_7E664D


# @orig_method: 0x007E6807 CConfusedFightGameStrategy::CConfusedFightGameStrategy
# @c_ref: ca_part1.c:826082-826125 (sub_7E6807); factory sub_7E6E90 allocates 2408B
func _init(p_local_player_count: int = 1) -> void:
	super._init(0, p_local_player_count)
	field_2356 = 0
	scroll_msg = SCROLL_MSG_KEY
	last_scroll_ms = 0
	scroll_rect = SCROLL_RECT_DEFAULT
	scroll_offset_x = scroll_rect.size.x
	init_confused_fight_layout()


# @orig_method: 0x007E6752 CConfusedFightGameStrategy::~CConfusedFightGameStrategy
# @c_ref: ca_part1.c:826017-826022 (sub_7E6752)
func dispose() -> void:
	scroll_msg = ""
	super.dispose()


# @orig_method: 0x007E68DF CConfusedFightGameStrategy::InitLayout
# @c_ref: ca_part1.c:826128-826244 (sub_7E68DF)
func init_confused_fight_layout() -> void:
	timer_bg_key = TIMER_BG_KEY # this+509
	timer_number_key = TIMER_NUMBER_KEY # this+502
	item_box_key = "" # this+523
	stage_item_key = STAGE_ITEM_KEY # this+530
	timer_bg_pos = Vector2i(264, 0) # this[516], this[517]
	timer_min_pos = Vector2i(281, 23) # this[518], this[519]
	timer_sec_pos = Vector2i(327, 23) # this[520], this[521]
	timer_digit_step = 18 # this[522]
	item_box_size = Vector2i(40, 40) # this[557], this[558]
	portrait_coords = []
	for i: int in range(MAX_PORTRAIT_SLOTS):
		portrait_coords.append(Vector2i(661, 41 + i * 43)) # this[559..582]


# @orig_method: 0x007E6B9C CConfusedFightGameStrategy::GetStageBackKey
# @c_ref: ca_part1.c:826247-826251 (sub_7E6B9C)
func get_stage_back_key() -> String:
	return STAGE_BACK_KEY


# @orig_method: 0x007E6BCF CConfusedFightGameStrategy::GetSelfIndicatorKey
# @c_ref: ca_part1.c:826254-826258 (sub_7E6BCF)
func get_self_indicator_key() -> String:
	return SELF_INDICATOR_KEY


# @orig_method: 0x007E6C02 CConfusedFightGameStrategy::GetExitAlertKey
# @c_ref: ca_part1.c:826261-826295 (sub_7E6C02)
func get_exit_alert_key() -> String:
	return EXIT_ALERT_KEY


# @orig_method: 0x007E664D CConfusedFightGameStrategy::OnButtonClick
# @c_ref: ca_part1.c:825957-825963 (sub_7E664D)
func on_button_click(button_id: int) -> bool:
	if button_id == EXIT_BUTTON_ID:
		if exit_confirm_cb.is_valid():
			exit_confirm_cb.call()
			return true
		return false
	if fallback_button_cb.is_valid():
		return bool(fallback_button_cb.call(button_id))
	return false


# @orig_method: 0x007E6668 CConfusedFightGameStrategy::StepScrollMarquee
# @c_ref: ca_part1.c:825966-825997 (sub_7E6668)
func step_scroll_marquee(now_ms: int) -> int:
	if not scroll_msg.is_empty():
		if (now_ms - last_scroll_ms) > SCROLL_INTERVAL_MS:
			scroll_offset_x -= 1
			last_scroll_ms = now_ms
		if (scroll_offset_x + SCROLL_CHAR_WIDTH_PX * scroll_msg.length()) == 0:
			scroll_offset_x = scroll_rect.size.x
	return scroll_offset_x
