# @orig_class: BomberFactory
# @c_ref: sub_576FCD (ca_part1.c:309686-309835), sub_576D99 (ca_part1.c:309549-309684), sub_576D62 (ca_part1.c:309543)
# @status: done
class_name BomberFactory
extends RefCounted

# Exact 27 C++ factory cases in sub_576FCD(int type, int world_ctx)
const CASE_SHOP: int = 0
const CASE_GAME: int = 1
const CASE_CAPTAIN: int = 2
const CASE_HEDGEHOG: int = 3
const CASE_SURVIVAL: int = 4
const CASE_SQUARE: int = 5
const CASE_SQUARE_NPC_GUIDE: int = 6
const CASE_LOBBY_SQUARE_QUEST_NPC: int = 7
const CASE_TIMEBOMB: int = 8
const CASE_STAGE_CLEAR: int = 9
const CASE_TUTORIAL: int = 10
const CASE_AI_BATTLE: int = 11
const CASE_ZOMBIE: int = 12
const CASE_CLOVER: int = 13
const CASE_RPG: int = 14
const CASE_SUPER_FIGHTER: int = 15
const CASE_ZZOLMAN: int = 16
const CASE_SNOW_BALL: int = 17
const CASE_MON_SEASON2: int = 18
const CASE_FIGHTER_OF_LEGEND: int = 19
const CASE_OLYMPIC_SHOOTING: int = 20
const CASE_IAM_BOSS: int = 21
const CASE_HIDDEN_CATCH: int = 22
const CASE_NPC_CAPTAIN: int = 23
const CASE_CA_HERO_GAME: int = 24
const CASE_LOBBY_SQUARE: int = 25
const CASE_SNOW_BEAR: int = 26

const TOTAL_FACTORY_CASES: int = 27
# Resolved (shop_myinfo_character_emote_matrix.md UNK_03): sub_40176C() is compile-time `return 0;` in VN binary.
# Therefore `!sub_40176C()` is ALWAYS true in VN, enabling all 27 factory cases (incl. 15, 16, 17, 26).
const SUB_40176C_VN_VALUE: int = 0
const ALL_GATED_CASES_ENABLED_VN: bool = true

# Painter's Order 10 steps from CGOBomber::Draw (sub_5A700B, ca_part1.c:349870-350080)
const PAINTERS_ORDER_10_LAYERS: Array[String] = [
	"1_shadow",             # fx/Shadow/Shadow & fx/ExtensionShadow/GourdBottleEffect (strip_edges)
	"2_ship_back",          # CGOShip @ +2104 (fx/Ship/*)
	"3_field_item_back",    # CGOFieldItem @ +9896 when byte_E2E8E8[9*item+f] == 1
	"4_avatar_or_emotion",  # CGOAvatar 13 slots OR CGOEmotionActor @ +2420 (replaces body when active & !ship)
	"5_ship_front",         # CGOShip front pass (sub_4C6FD5 + sub_59923A)
	"6_bubble_couple",      # CGOBubble / IceBubble / IconCouple
	"7_shield_effects_deco",# Shield, SetItem, Ginseng, KartSand, Flags, MotionBlur, CharDeco 9 slots
	"8_field_item_front",   # CGOFieldItem when !byte_E2E8E8[9*item+f]
	"9_overhead_ui",        # CGOGameId, CGOChatBalloon, CGOElecDisplay, SelfIndicator, Grade/LadderDeco
	"10_bombs",             # CBombOwner + CBombDecoMan
]


# @c_ref: sub_9750F5 (ca_part2.c:252304)
static func _is_ai_override_allowed(cpp_game_type: int) -> bool:
	return cpp_game_type != 15 and cpp_game_type != 17


# @c_ref: sub_9752A8 (ca_part2.c:252356)
static func _is_super_fighter_game_type(cpp_game_type: int) -> bool:
	return cpp_game_type == 18 or cpp_game_type == 21 or (cpp_game_type > 24 and cpp_game_type <= 26)


# @c_ref: sub_988AA8 (ca_part2.c:269052)
static func _is_bonus_theme(map_theme_id: int) -> bool:
	return map_theme_id >= 89 and map_theme_id <= 98


# @c_ref: sub_988CCC (ca_part2.c)
static func _is_mon_season2_theme(map_theme_id: int) -> bool:
	return map_theme_id == 113 or map_theme_id == 115


# @c_ref: sub_576D62 (ca_part1.c:309543 — CHiddenCatchGameStage::vtable+632)
static func resolve_hidden_catch_bomber_type() -> int:
	return CASE_HIDDEN_CATCH


# @c_ref: sub_576D99 (ca_part1.c:309549-309684 — CGameStage::sub_701316 -> sub_576D99)
static func resolve_bomber_type_c(
	cpp_game_type: int,
	map_theme_id: int = -1,
	map_sub_type: int = 0,
	is_ai_flag: bool = false,
	ai_sub_mode: int = 0,
	allow_gated: bool = true
) -> int:
	if is_ai_flag and _is_ai_override_allowed(cpp_game_type):
		return CASE_FIGHTER_OF_LEGEND if ai_sub_mode == 26 else CASE_AI_BATTLE

	if allow_gated and map_theme_id == 95:
		return CASE_STAGE_CLEAR
	if allow_gated:
		if cpp_game_type == 20:
			if map_theme_id != 96 and _is_bonus_theme(map_theme_id):
				return CASE_GAME
		elif map_theme_id == 96:
			return CASE_SNOW_BALL
	if allow_gated and _is_super_fighter_game_type(cpp_game_type) and _is_bonus_theme(map_theme_id):
		return CASE_GAME
	if allow_gated and _is_mon_season2_theme(map_theme_id):
		return CASE_MON_SEASON2
	if allow_gated:
		if map_theme_id == 132 or map_theme_id == 136:
			return CASE_OLYMPIC_SHOOTING
		if map_theme_id == 131 or map_theme_id == 134:
			return CASE_STAGE_CLEAR

	var v6: int = CASE_GAME
	match cpp_game_type:
		10:
			v6 = CASE_SURVIVAL
		11:
			v6 = CASE_HEDGEHOG
		12:
			v6 = CASE_CAPTAIN
		13:
			v6 = CASE_TIMEBOMB
		14:
			v6 = CASE_STAGE_CLEAR
		15:
			v6 = CASE_TUTORIAL
		16:
			v6 = CASE_AI_BATTLE
		17:
			v6 = CASE_RPG
		18, 21, 25, 26:
			if allow_gated:
				v6 = CASE_SUPER_FIGHTER
		19:
			v6 = CASE_ZZOLMAN
		20:
			v6 = CASE_SNOW_BALL
		27:
			if _is_bonus_theme(map_theme_id):
				return CASE_GAME
			v6 = CASE_IAM_BOSS
		30:
			return CASE_NPC_CAPTAIN
		32:
			v6 = CASE_CA_HERO_GAME
		33:
			v6 = CASE_GAME if _is_bonus_theme(map_theme_id) else CASE_SNOW_BEAR
		_:
			pass

	# LABEL_50: sub_736F0C(map_id) map_sub_type override
	if map_sub_type > 0:
		if map_sub_type <= 2 or map_sub_type == 4 or map_sub_type == 5 or map_sub_type == 7:
			v6 = CASE_SURVIVAL
		elif map_sub_type == 6:
			v6 = CASE_ZOMBIE
		elif map_sub_type == 8:
			v6 = CASE_CLOVER
	return v6


# Bridges Godot GameplayEnums.EGameMode into authentic C++ sub_576D99 / sub_576D62 / sub_6EBC30.
static func resolve_bomber_type_for_godot_mode(
	e_game_mode: int,
	map_theme_id: int = -1,
	map_sub_type: int = 0,
	is_ai_flag: bool = false,
	ai_sub_mode: int = 0,
	allow_gated: bool = true
) -> int:
	match e_game_mode:
		GameplayEnums.EGameMode.MODE_HIDDEN_CATCH, GameplayEnums.EGameMode.MODE_HIDDEN_CATCH_SINGLE:
			return resolve_hidden_catch_bomber_type()
		GameplayEnums.EGameMode.MODE_SQUARE:
			return CASE_SQUARE
		GameplayEnums.EGameMode.MODE_MONSTER_SEASON2:
			var eff_theme: int = map_theme_id if map_theme_id >= 0 else 113
			return resolve_bomber_type_c(14, eff_theme, map_sub_type, is_ai_flag, ai_sub_mode, allow_gated)
		GameplayEnums.EGameMode.MODE_OLYMPIC:
			var eff_theme_oly: int = map_theme_id if map_theme_id >= 0 else 132
			return resolve_bomber_type_c(0, eff_theme_oly, map_sub_type, is_ai_flag, ai_sub_mode, allow_gated)
		GameplayEnums.EGameMode.MODE_ZOMBIE:
			var eff_sub_z: int = map_sub_type if map_sub_type > 0 else 6
			return resolve_bomber_type_c(0, map_theme_id, eff_sub_z, is_ai_flag, ai_sub_mode, allow_gated)
		GameplayEnums.EGameMode.MODE_BONUS:
			var eff_sub_b: int = map_sub_type if map_sub_type > 0 else 8
			return resolve_bomber_type_c(0, map_theme_id, eff_sub_b, is_ai_flag, ai_sub_mode, allow_gated)
		_:
			return resolve_bomber_type_c(
				GameplayEnums.to_cpp_game_type(e_game_mode),
				map_theme_id,
				map_sub_type,
				is_ai_flag,
				ai_sub_mode,
				allow_gated
			)


# @c_ref: sub_576FCD (exact 27-case bomber factory)
static func create_bomber_by_type(factory_type: int, p_stage: GameStage = null, allow_gated: bool = true) -> GOBomber:
	match factory_type:
		CASE_SHOP:
			return GOShopBomber.new()
		CASE_GAME:
			return GOGameBomber.new(p_stage)
		CASE_CAPTAIN:
			return GOCaptainBomber.new(p_stage)
		CASE_HEDGEHOG:
			return GOHedgehogBomber.new(p_stage)
		CASE_SURVIVAL:
			return GOSurvivalBomber.new(p_stage)
		CASE_SQUARE:
			return GOSquareBomber.new(p_stage)
		CASE_SQUARE_NPC_GUIDE:
			return GOSquareNPCGuideBomber.new()
		CASE_LOBBY_SQUARE_QUEST_NPC:
			return GOLobbySquareQuestNpc.new()
		CASE_TIMEBOMB:
			return GOTimebombBomber.new(p_stage)
		CASE_STAGE_CLEAR:
			return GOStageClearBomber.new(p_stage)
		CASE_TUTORIAL:
			return GOTutorialBomber.new(p_stage)
		CASE_AI_BATTLE:
			return GOAIBattleBomber.new(0, p_stage)
		CASE_ZOMBIE:
			return GOZombieBomber.new(p_stage)
		CASE_CLOVER:
			return GOCloverBomber.new(p_stage)
		CASE_RPG:
			return GORPGBomber.new(p_stage)
		CASE_SUPER_FIGHTER:
			return GOSuperFighterBomber.new(p_stage) if allow_gated else null
		CASE_ZZOLMAN:
			return GOZzolmanBomber.new(p_stage) if allow_gated else null
		CASE_SNOW_BALL:
			return GOSnowBallBomber.new(p_stage) if allow_gated else null
		CASE_MON_SEASON2:
			return GOMonSeason2Bomber.new(p_stage)
		CASE_FIGHTER_OF_LEGEND:
			return GOFighterOfLegendBomber.new(0, p_stage)
		CASE_OLYMPIC_SHOOTING:
			return GOOlympicShootingBomber.new(p_stage)
		CASE_IAM_BOSS:
			return GOIamBossBomber.new(p_stage)
		CASE_HIDDEN_CATCH:
			return GOHiddenCatchBomber.new(p_stage)
		CASE_NPC_CAPTAIN:
			return GONpcCaptainBomber.new(p_stage)
		CASE_CA_HERO_GAME:
			return GOCAHeroGameBomber.new(0, p_stage)
		CASE_LOBBY_SQUARE:
			return GOLobbySquareBomber.new()
		CASE_SNOW_BEAR:
			return GOSnowBearBomber.new(p_stage) if allow_gated else null
		_:
			return null


# @c_ref: bomber_tree_matrix.md (ObjectTable trailing space anomaly on GourdBottleEffect)
static func sanitize_extension_shadow_path(raw_path: String) -> String:
	return raw_path.strip_edges()
