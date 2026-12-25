# @orig_class: CGameResultDocument
# @c_ref: ca_part1.c:sub_6F987B (0x006F987B ctor, L617490-617630), sub_6F9820 (0x006F9820 dtor, L617481-617487)
# @status: partial
class_name GameResultDocument
extends RefCounted

const ORIG_VTABLE_ADDR: int = 0x00C54B6C
const ORIG_RTTI_TD_ADDR: int = 0x00E3E70C
const ORIG_SIZE_BYTES: int = 58040

# @c_ref: ca_part1.c:sub_6F987B (0x006F987B) — fixed pools & defaults in ctor
const SUB_ENTRY_COUNT: int = 16       # 16 x 348B at this+15196 (sub_6F5DC6)
const SUB_ENTRY_STRIDE: int = 348
const POOL_21012_COUNT: int = 2       # 2 x 8B at this+21012 (sub_522E7D / sub_4681D2)
const POOL_21012_STRIDE: int = 8
const ROW_BLOCK_COUNT: int = 16       # 16 x 312B (0x138) zeroed blocks
const DEFAULT_FIELD_5230: int = 3

# Resolved assets from sub_6F987B (Drive strings.txt 0xC1BFC4..0xC54CC4) & assets_compact.txt:
const CWND_REWARD_DLG_TITLE: String = "GameResultRewardDlg" # aGameresultrewa
const RESULT_ASSETS: Array[String] = [
	"Game/PatResultDlg",            # strings.txt 0xC54CC4 -> assets_compact.txt: fx/Game/PatResultDlg/ [FIMST] (also _1p, _2p)
	"Game/ResultImg",               # strings.txt 0xC1BFC4 -> assets_compact.txt: fx/Game/ResultImg/ [FIMST]
	"Game/ZombieImg",               # strings.txt 0xC37514 -> assets_compact.txt: fx/Game/ZombieImg/ [FIMST]
	"Game/ResultImg2",              # strings.txt 0xC54C84 -> assets_compact.txt: fx/Game/ResultImg2/ [FIMST]
	"Game/WriggleResultBack",       # strings.txt 0xC54C6C -> assets_compact.txt: fx/Game/WriggleResultBack/ [FIMST]
	"Game/WriggleResultVS",         # strings.txt 0xC54C54 -> assets_compact.txt: fx/Game/WriggleResultVS/ [FIMST]
	"Game/WriggleResultChar",       # strings.txt 0xC54C3C -> assets_compact.txt: fx/Game/WriggleResultChar/ [FIMST]
	"Game/WriggleResultScoreRed",   # strings.txt 0xC54C20 -> assets_compact.txt: fx/Game/WriggleResultScoreRed/ [FIMST]
	"Game/WriggleResultScoreGreen", # strings.txt 0xC54C00 -> assets_compact.txt: fx/Game/WriggleResultScoreGreen/ [FIMST]
	"Game/ResultInfoBar",           # strings.txt 0xC294C8 -> assets_compact.txt: fx/Game/ResultInfoBar/ [FIMST]
]
# MISSING_ASSET in assets_compact.txt (present in sub_6F987B strings.txt 0xC54B70..0xC54BE8):
const MISSING_LADDER_RESULT_ASSETS: Array[String] = [
	"Game/LadderResultBg01",
	"Game/LadderResultBg02",
	"Game/LadderResultBg03",
	"Game/LadderResultWPBg",
	"Game/LadderResultWP",
	"Game/LadderResultWPPresent",
]

var player_rows: Array[Dictionary] = []
var winning_team: int = -1

# @c_ref: ca_part1.c:sub_6F987B (0x006F987B) — raw ctor scalar initializations
var c_field_3: int = 0
var c_field_4: int = 0
var c_field_3767: int = 0
var c_field_3770: int = -1
var c_field_3788: int = 0
var c_field_5191: int = -1
var c_field_5192: int = 0
var c_field_5211: int = -1
var c_field_5228: int = 0
var c_field_5229: int = -1
var c_field_5230: int = DEFAULT_FIELD_5230
var c_field_5245: int = 0
var c_field_5246: int = 0


# @orig_method: 0x006F987B CGameResultDocument::CGameResultDocument
# @c_ref: ca_part1.c:sub_6F987B (L617490-617630)
func _init(p_arg_a2: int = 0, p_arg_a3: int = 0) -> void:
	player_rows = []
	winning_team = -1
	c_field_3 = p_arg_a2
	c_field_4 = p_arg_a3
	c_field_3767 = 0
	c_field_3770 = -1
	c_field_3788 = 0
	c_field_5191 = -1
	c_field_5192 = 0
	c_field_5211 = -1
	c_field_5228 = 0
	c_field_5229 = -1
	c_field_5230 = DEFAULT_FIELD_5230
	c_field_5245 = 0
	c_field_5246 = 0


# @orig_method: 0x006F9820 CGameResultDocument::~CGameResultDocument
# @c_ref: ca_part1.c:sub_6F9820 (L617481-617487)
func dispose() -> void:
	player_rows.clear()
	winning_team = -1


# TODO_VERIFY: sim helper; 58040B document population/serialization not yet mapped to C
func populate_result(rows: Array[Dictionary], p_winning_team: int) -> void:
	player_rows = rows.duplicate(true)
	winning_team = p_winning_team
