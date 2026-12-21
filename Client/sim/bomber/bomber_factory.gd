# @orig_class: BomberFactory
# @c_ref: sub_576FCD (ca_part1.c:309686-309835, bomber_tree_matrix.md 27 cases 0..26)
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
			return GOSquareBomber.new()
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
			return GOAIBattleBomber.new(p_stage)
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
			return GOFighterOfLegendBomber.new(p_stage)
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
