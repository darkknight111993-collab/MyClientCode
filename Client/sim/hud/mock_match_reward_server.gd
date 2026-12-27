# [SERVER-MOCK] Tự định nghĩa (server-authoritative logic is NOT present in ca_unpacked.exe).
# Produces CGameResultDocument-compatible player rows with prev_exp/new_exp/level/lucci_reward.
class_name MockMatchRewardServer
extends RefCounted

const GameResultDocument := preload("res://sim/hud/game_result_document.gd")

# [XÁC NHẬN] account_schema.json / CUserDynamicInfo::sub_9B7437: max lucci cap = 3,000,000 * multiplier
const BASE_LUCCI_CAP: int = 3000000

# [SERVER-MOCK] Tự định nghĩa: EXP curve and match reward tuning
const BASE_WIN_EXP: int = 60
const BASE_LOSE_EXP: int = 25
const EXP_PER_KILL: int = 15
const BASE_WIN_LUCCI: int = 200
const BASE_LOSE_LUCCI: int = 80
const LUCCI_PER_KILL: int = 50


# [SERVER-MOCK] Tự định nghĩa: EXP required to advance from `level` to `level + 1`
static func exp_required_for_level(level: int) -> int:
	var lv: int = maxi(level, 1)
	return 100 + (lv - 1) * 50


# Converts raw EXP in current level into client permille [0, 999] (sub_6F7DC1 @ 0x006F7DC1).
static func raw_exp_to_permille(raw_exp: int, level: int) -> int:
	var req: int = exp_required_for_level(level)
	if req <= 0:
		return 0
	return GameResultDocument.clamp_exp_permille(int((maxi(raw_exp, 0) * 1000) / req))


# [SERVER-MOCK] Settles one player's match result, mutates `account`, and returns a slot dict for GameResultDocument.
static func settle_player_match(account: Dictionary, stats: Dictionary) -> Dictionary:
	var old_level: int = maxi(int(account.get("level", 1)), 1)
	var old_raw_exp: int = maxi(int(account.get("exp", 0)), 0)
	var old_lucci: int = maxi(int(account.get("lucci", 0)), 0)
	var mult: int = maxi(int(account.get("lucci_limit_multiplier", 1)), 1)
	var lucci_cap: int = BASE_LUCCI_CAP * mult

	var is_win: bool = bool(stats.get("is_win", false))
	var kills: int = maxi(int(stats.get("kills", 0)), 0)
	var deaths: int = maxi(int(stats.get("deaths", 0)), 0)
	var bonus_exp_pct: int = maxi(int(stats.get("bonus_exp_pct", 0)), 0)

	var base_exp: int = (BASE_WIN_EXP if is_win else BASE_LOSE_EXP) + kills * EXP_PER_KILL
	var bonus_exp_raw: int = int((base_exp * bonus_exp_pct) / 100)
	var exp_gain: int = base_exp + bonus_exp_raw

	var base_lucci: int = (BASE_WIN_LUCCI if is_win else BASE_LOSE_LUCCI) + kills * LUCCI_PER_KILL
	var lucci_reward: int = base_lucci

	var prev_permille: int = raw_exp_to_permille(old_raw_exp, old_level)
	var cur_level: int = old_level
	var cur_raw_exp: int = old_raw_exp + exp_gain
	while cur_raw_exp >= exp_required_for_level(cur_level):
		cur_raw_exp -= exp_required_for_level(cur_level)
		cur_level += 1
	var new_permille: int = raw_exp_to_permille(cur_raw_exp, cur_level)
	var new_lucci: int = clampi(old_lucci + lucci_reward, 0, lucci_cap)

	account["level"] = cur_level
	account["exp"] = cur_raw_exp
	account["lucci"] = new_lucci

	return {
		"slot_type": GameResultDocument.SLOT_TYPE_PLAYER,
		"name": String(account.get("user_id", account.get("name", "Player"))),
		"is_self": bool(stats.get("is_self", false)),
		"team_or_rank": int(stats.get("team_or_rank", 0 if is_win else 1)),
		"rank": int(stats.get("rank", 1 if is_win else 2)),
		"score_total": kills + deaths,
		"score_bonus": 0,
		"kills": kills,
		"deaths": deaths,
		"prev_exp": prev_permille,
		"new_exp": new_permille,
		"sub_exp": 0,
		"level": cur_level,
		"old_level": old_level,
		"exp_gain": exp_gain,
		"new_raw_exp": cur_raw_exp,
		"bonus_exp": raw_exp_to_permille(bonus_exp_raw, old_level),
		"lucci_reward": lucci_reward,
		"leveled_up": cur_level > old_level,
		"badge_mask": int(stats.get("badge_mask", 1 if is_win else 0)),
	}


# [SERVER-MOCK] Builds a populated GameResultDocument for all players in a match.
static func build_match_result_doc(accounts: Array[Dictionary], stats_list: Array[Dictionary], winning_team: int = 0) -> RefCounted:
	var rows: Array[Dictionary] = []
	var count: int = mini(accounts.size(), stats_list.size())
	for i in range(count):
		rows.append(settle_player_match(accounts[i], stats_list[i]))
	var doc := GameResultDocument.new(1, 0)
	doc.populate_result(rows, winning_team)
	return doc
