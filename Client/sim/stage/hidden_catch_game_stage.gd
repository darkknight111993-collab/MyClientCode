# @orig_class: CHiddenCatchGameStage
# @c_ref: ca_part1.c:sub_47C726 (0x0047C726 ctor, L100379-100460), sub_47C93A (0x0047C93A dtor, L100487-100510)
# @status: partial
class_name HiddenCatchGameStage
extends GameStage

# @c_ref: ca_part1.c:sub_47C726 (0x0047C726) — ctor constants (loading overlay & 9040B subobject)
const LOADING_TIMER_MS: int = 5000
const SUBOBJECT_SIZE_BYTES: int = 9040 # sub_43F160
const LOADING_DLG_POS_X: int = 215
const LOADING_DLG_POS_Y: int = 233
# Verified via Drive strings.txt (0xC1A37C, 0xC19FD0) & assets_compact.txt (fx/HiddenCatch/HC_loading/ [FIMST]):
const LOADING_SPRITE_KEY: String = "HiddenCatch/HC_loading"
const LOADING_DLG_TITLE: String = "Ladder Loading Dialog"
const LOADING_KEY_SYMBOLS: Array[String] = [
	LOADING_SPRITE_KEY,
	LOADING_DLG_TITLE,
]

var hidden_target_count: int = 0
var found_target_count: int = 0
var hint_remaining: int = 3 # TODO_VERIFY: sim default not present in ctor sub_47C726
var team_scores: Dictionary = {}
var loading_complete: bool = false

# @c_ref: ca_part1.c:sub_47C726 (0x0047C726) — raw ctor scalar initializations
var c_field_5680: int = 0
var c_field_5681: int = 0
var c_field_5682: int = 0
var c_field_5683: int = 0
var c_field_5684: int = 0
var c_field_5685: int = 0
var c_field_5686: int = 0
var c_field_5687: int = 0
var c_field_5688: int = 0
var c_byte_22760: int = 0


# @orig_method: 0x0047C726 CHiddenCatchGameStage::CHiddenCatchGameStage
# @c_ref: ca_part1.c:sub_47C726 (L100379-100460)
func _init(clock_source: Callable = Callable()) -> void:
	super._init(clock_source)
	stage_id = StageEnums.EStageId.STAGE_HIDDEN_CATCH_GAME
	game_mode = GameplayEnums.EGameMode.MODE_HIDDEN_CATCH
	hidden_target_count = 0
	found_target_count = 0
	hint_remaining = 3
	team_scores = {}
	loading_complete = false
	c_field_5680 = 0
	c_field_5681 = 0
	c_field_5682 = 0
	c_field_5683 = 0
	c_field_5684 = 0
	c_field_5685 = 0
	c_field_5686 = 0
	c_field_5687 = 0
	c_field_5688 = 0
	c_byte_22760 = 0


# @orig_method: 0x00576D62 CHiddenCatchGameStage::ResolveBomberType (vtable+632)
# @c_ref: ca_part1.c:309543 (sub_576D62)
func resolve_bomber_type(
	_map_theme_id: int = -1,
	_map_sub_type: int = 0,
	_is_ai_flag: bool = false,
	_ai_sub_mode: int = 0
) -> int:
	return BomberFactory.resolve_hidden_catch_bomber_type()


# @orig_method: 0x0047C93A CHiddenCatchGameStage::~CHiddenCatchGameStage
# @c_ref: ca_part1.c:sub_47C93A (L100487-100510)
func on_leave() -> void:
	team_scores.clear()
	loading_complete = false
	c_field_5681 = 0
	c_field_5683 = 0
	c_field_5685 = 0
	c_field_5686 = 0
	super.on_leave()


# TODO_VERIFY: unanchored synthetic helper; round setup not yet mapped to C
func configure_round(p_targets: int, p_hints: int = 3) -> void:
	hidden_target_count = maxi(p_targets, 0)
	found_target_count = 0
	hint_remaining = maxi(p_hints, 0)


# TODO_VERIFY: unanchored synthetic helper; find/score logic not yet mapped to C
func record_find(player_id: int, points: int = 100) -> bool:
	if found_target_count >= hidden_target_count:
		return false
	found_target_count += 1
	team_scores[player_id] = int(team_scores.get(player_id, 0)) + points
	if found_target_count >= hidden_target_count:
		finish_match(GameplayEnums.EGameResult.RESULT_WIN)
	return true
