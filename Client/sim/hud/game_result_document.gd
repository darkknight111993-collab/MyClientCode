# @orig_class: CGameResultDocument
# @c_ref: sub_6F987B @ 0x006F987B, sub_6F9820 @ 0x006F9820, sub_6F7DC1 @ 0x006F7DC1, sub_6F703D @ 0x006F703D, sub_6F7532 @ 0x006F7532, sub_6F6CE4 @ 0x006F6CE4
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

# @c_ref: sub_6F7DC1 @ 0x006F7DC1, sub_6F703D @ 0x006F703D, sub_6F7532 @ 0x006F7532, sub_6F6CE4 @ 0x006F6CE4
const EXP_PERMILLE_MAX: int = 999
const EXP_WRAP_BASE: int = 1000
const EXP_BAR_MAX_WIDTH: int = 60
const EXP_BAR_HEIGHT: int = 17
const EXP_BAR_SLICE_FRAMES: Array[int] = [0x4E, 0x4F, 0x50, 0x51]
const BONUS_RATE_SCALE: float = 0.01  # dbl_C547B0 (0x00C547B0)

# Slot types parsed in sub_6F7DC1 @ 0x006F7DC1
const SLOT_TYPE_EMPTY: int = 0
const SLOT_TYPE_PLAYER: int = 1
const SLOT_TYPE_AI: int = 2
const SLOT_TYPE_OTHER: int = 3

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


# @c_ref: sub_6F987B @ 0x006F987B — stores player result rows and winning team
func populate_result(rows: Array[Dictionary], p_winning_team: int) -> void:
	player_rows = []
	for row in rows:
		player_rows.append(normalize_player_slot_result(row))
	winning_team = p_winning_team


# @c_ref: sub_6F7DC1 @ 0x006F7DC1 — clamps permille EXP values to [0, 999]
static func clamp_exp_permille(value: int) -> int:
	if value < 0:
		return 0
	if value > EXP_PERMILLE_MAX:
		return EXP_PERMILLE_MAX
	return value


# @c_ref: sub_6F7DC1 @ 0x006F7DC1 — normalizes one player slot entry (stride 348B)
static func normalize_player_slot_result(raw: Dictionary) -> Dictionary:
	var slot_type: int = int(raw.get("slot_type", SLOT_TYPE_EMPTY))
	var out: Dictionary = raw.duplicate(true)
	out["slot_type"] = slot_type
	if slot_type == SLOT_TYPE_PLAYER:
		var prev_exp: int = clamp_exp_permille(int(raw.get("prev_exp", 0)))
		var new_exp: int = clamp_exp_permille(int(raw.get("new_exp", 0)))
		out["prev_exp"] = prev_exp
		out["new_exp"] = new_exp
		out["sub_exp"] = clamp_exp_permille(int(raw.get("sub_exp", 0)))
		out["level"] = int(raw.get("level", 0))
		out["bonus_exp"] = int(raw.get("bonus_exp", 0))
		out["lucci_reward"] = int(raw.get("lucci_reward", 0))
		out["leveled_up"] = is_level_up_row(prev_exp, new_exp)
	elif slot_type != SLOT_TYPE_AI and slot_type != SLOT_TYPE_OTHER:
		out["slot_type"] = SLOT_TYPE_EMPTY
	return out


# @c_ref: sub_6F703D @ 0x006F703D — prev_exp > new_exp indicates wrap across 1000 (level-up)
static func is_level_up_row(prev_exp: int, new_exp: int) -> bool:
	return prev_exp > new_exp


# @c_ref: sub_6F703D @ 0x006F703D — advances EXP permille animation with half-speed badge 3 and 1000 wrap
static func compute_exp_anim_value(prev_exp: int, new_exp: int, anim_step: int, has_badge_3: bool) -> int:
	# Matches x86 signed division by 2 (cdq; sub eax, edx; sar eax, 1) -> trunc toward zero.
	var step: int = int(anim_step / 2) if has_badge_3 else anim_step
	var cur: int = prev_exp + step
	if prev_exp > new_exp:
		if cur < EXP_WRAP_BASE:
			return cur
		cur -= EXP_WRAP_BASE
	if new_exp < cur:
		return new_exp
	return cur


# @c_ref: sub_6F7532 @ 0x006F7532 — bar fill width = (60 * exp_permille) / 999 (trunc toward zero)
static func compute_exp_bar_width(exp_permille: int) -> int:
	return int((EXP_BAR_MAX_WIDTH * exp_permille) / EXP_PERMILLE_MAX)


# @c_ref: sub_6F7532 @ 0x006F7532 — splits EXP bar fill into up to 4 sprite slices (offsets 0, 30, 45, 55)
static func compute_exp_bar_slices(exp_permille: int) -> Array[Dictionary]:
	var w: int = compute_exp_bar_width(exp_permille)
	var slices: Array[Dictionary] = []
	if w < 31:
		slices.append({"offset_x": 0, "width": w, "height": EXP_BAR_HEIGHT, "frame": EXP_BAR_SLICE_FRAMES[0]})
		return slices
	slices.append({"offset_x": 0, "width": 30, "height": EXP_BAR_HEIGHT, "frame": EXP_BAR_SLICE_FRAMES[0]})
	if w <= 45:
		slices.append({"offset_x": 30, "width": w - 30, "height": EXP_BAR_HEIGHT, "frame": EXP_BAR_SLICE_FRAMES[1]})
		return slices
	slices.append({"offset_x": 30, "width": 15, "height": EXP_BAR_HEIGHT, "frame": EXP_BAR_SLICE_FRAMES[1]})
	if w <= 55:
		slices.append({"offset_x": 45, "width": w - 45, "height": EXP_BAR_HEIGHT, "frame": EXP_BAR_SLICE_FRAMES[2]})
		return slices
	slices.append({"offset_x": 45, "width": 10, "height": EXP_BAR_HEIGHT, "frame": EXP_BAR_SLICE_FRAMES[2]})
	slices.append({"offset_x": 55, "width": w - 55, "height": EXP_BAR_HEIGHT, "frame": EXP_BAR_SLICE_FRAMES[3]})
	return slices


# @c_ref: sub_6F7532 @ 0x006F7532 — formats 1000 as "100%", otherwise "<val/10>.<val%10>%"
static func format_exp_percent(exp_permille: int) -> String:
	if exp_permille == EXP_WRAP_BASE:
		return "100%"
	return "%d.%d%%" % [int(exp_permille / 10), exp_permille % 10]


# @c_ref: sub_6F6CE4 @ 0x006F6CE4 — bonus = ftol(float32(double(raw_rate) * 0.01) * base_value), optional * pct / 100
static func compute_bonus_value(raw_bonus_rate: int, base_value: int, multiplier_pct: int = 100, use_legacy_bypass: bool = false) -> int:
	if raw_bonus_rate <= 0 or base_value <= 0:
		return 0
	var f32 := PackedFloat32Array([float(raw_bonus_rate) * BONUS_RATE_SCALE])
	var bonus: int = int(f32[0] * float(base_value))
	if not use_legacy_bypass:
		bonus = int((multiplier_pct * bonus) / 100)
	return bonus if bonus > 0 else 0


# @c_ref: sub_6F77B5 @ 0x006F77B5 — computes per-player badge IDs (flags 1..30, 32/33, 41) from a slot dict
static func compute_slot_badges(slot: Dictionary, slot_idx: int, mvp_slot: int = -1, champ_mode_enabled: bool = false) -> Array[int]:
	var badges: Array[int] = []
	if int(slot.get("slot_type", SLOT_TYPE_EMPTY)) != SLOT_TYPE_PLAYER:
		return badges
	var mask: int = int(slot.get("badge_mask", 0))
	var bit_idx: int = 0
	while mask != 0 and bit_idx < 30:
		bit_idx += 1
		if (mask & 1) != 0:
			badges.append(bit_idx)
		mask = mask >> 1
	var delta_flag: int = int(slot.get("delta_flag", 0))
	if delta_flag > 0:
		badges.append(32)
	elif delta_flag < 0:
		badges.append(33)
	if champ_mode_enabled:
		var champ_flag: int = int(slot.get("champ_flag", 0))
		if champ_flag == 1:
			badges.append(34)
		elif champ_flag == -1:
			badges.append(35)
	if mvp_slot == slot_idx:
		badges.append(41)
	return badges


# @c_ref: sub_6F77B5 @ 0x006F77B5 (0x6F799B..0x6F7A52) — resolves overall banner status (field_5230) and 2P winner index (field_5229)
static func resolve_local_outcome(is_spectator: bool, local_player_count: int, s0_status: int, s1_status: int = 0) -> Dictionary:
	if is_spectator:
		return {"result_status": 0, "winner_local_idx": -1}
	if local_player_count == 1:
		return {"result_status": s0_status, "winner_local_idx": -1}
	if local_player_count == 2:
		var s0_primary: bool = (s0_status == 0 or s0_status == 1)
		var s1_primary: bool = (s1_status == 0 or s1_status == 1)
		if not s0_primary and not s1_primary:
			return {"result_status": s0_status, "winner_local_idx": -1}
		if s0_primary:
			return {"result_status": s0_status, "winner_local_idx": (0 if not s1_primary else -1)}
		return {"result_status": s1_status, "winner_local_idx": 1}
	return {"result_status": -1, "winner_local_idx": -1}
