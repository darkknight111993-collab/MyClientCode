# @orig_class: CWinningResultDlg
# @c_ref: ca_part1.c:229760-229767 (code_0109.c: sub_51767B dtor), 229926-229995 (sub_517B92 ctor)
# @status: partial
class_name WinningResultDlg
extends UIDialog

# Asset verification against assets_compact.txt:
const DLG_TITLE: String = "CWinningResultDlg" # aCwinningresult (ca_part1.c:229980)
const BG_ASSET_KEY: String = "Lobby/Winning_Img_ResultDlg" # fx/Lobby/Winning_Img_ResultDlg/ [FIMST]
const END_NOTICE_KEY: String = "Winning_WinningEndNotice" # string table key (ca_part1.c:229998)
const OK_BUTTON_KEY: String = "Etc/BtOk" # fx/Etc/BtOk/ [FIMST]
const OK_BUTTON_RECT: Rect2i = Rect2i(137, 175, 150, 50) # v25[16..19] in sub_517B92

var c_field_52: int = 0 # this[52] = a2
var c_field_53: int = 0 # this[53] = a3
var c_field_54: int = 0 # this[54] = a4
var c_field_55: int = 0 # this[55] = a5

# TODO_VERIFY: local streak display helpers (semantic names of this[52..55] require caller audit).
var streak_count: int = 0
var bonus_exp: int = 0


# @orig_method: 0x00517B92 CWinningResultDlg::CWinningResultDlg
# @c_ref: ca_part1.c:229926-229995 (sub_517B92)
func _init(p_a2: int = 0, p_a3: int = 0, p_a4: int = 0, p_a5: int = 0) -> void:
	super._init()
	c_field_52 = p_a2
	c_field_53 = p_a3
	c_field_54 = p_a4
	c_field_55 = p_a5
	streak_count = 0
	bonus_exp = 0


# @orig_method: 0x0051767B CWinningResultDlg::~CWinningResultDlg
# @c_ref: ca_part1.c:229760-229767 (sub_51767B)
func dispose() -> void:
	close()


# TODO_VERIFY: local helper.
func set_streak(p_streak: int, p_bonus_exp: int) -> void:
	streak_count = maxi(0, p_streak)
	bonus_exp = maxi(0, p_bonus_exp)
