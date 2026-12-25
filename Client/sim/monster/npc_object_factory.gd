# @orig_class: CSyncGameObjectFactory (sub_888B94) & CSyncGameObjectType (sub_980990)
# @c_ref: ca_part2.c:sub_888B94 (L51239-51658), sub_980990 (L262403), ca_part1.c:sub_48F258 (L116301)
# @status: done
class_name NpcObjectFactory
extends RefCounted

# Confirmed type IDs from ca_part2.c:sub_888B94 (cases 1..50):
const TYPE_INNER_SOUL: int = 1
const TYPE_OUTER_SOUL: int = 2
const TYPE_NPC_ATTACK_MON: int = 3          # CGONpcAttackMon (sub_75AD93)
const TYPE_NPC_BASIC_MON: int = 4           # CGONpcBasicMon (sub_75F186)
const TYPE_NPC_ICE_MON: int = 5             # CGONpcIceMon (sub_763BE7)
const TYPE_NPC_MON_EGG: int = 6             # CGONpcMonEgg (sub_76523B)
const TYPE_NPC_PUDADAK_MON: int = 7         # CGONpcPudadakMon (sub_765411)
const TYPE_NPC_SEAL_MON: int = 8            # CGONpcSealMon (sub_765F86)
const TYPE_SEAL_BOMB: int = 9               # CGOSealBomb (sub_769AE4)
const TYPE_RABBIT: int = 10                 # CGORabbit (sub_77BB1C)
const TYPE_NPC_SMALL_ROBOT: int = 12        # CGONpcSmallRobot (sub_7663A3)
const TYPE_NPC_ROBOT_MON: int = 13          # CGONpcRobotMon (sub_765A67)
const TYPE_NPC_BOMB_MISSILE: int = 14       # CGONpcBombMissile (sub_76056E, cases 14..15)
const TYPE_WRIGGLE_MON: int = 16            # CGOWriggleMon (sub_7A5579, cases 16..18)
const TYPE_NPC_STARFISH_MON: int = 19       # CGONpcStarFishMon (sub_767938, cases 19/28/34)
const TYPE_NPC_TURTLE_MON: int = 20         # CGONpcTurtleMon (sub_768B1F)
const TYPE_NPC_BASIC_MON_21: int = 21       # CGONpcBasicMon (sub_75F186)
const TYPE_NPC_BLUE_MON: int = 22           # CGONpcBlueMon (sub_75F7DC)
const TYPE_NPC_GOLEM_MON: int = 23          # CGONpcGolemMon (sub_763323, cases 23..24)
const TYPE_NPC_GOLEM_MON_24: int = 24       # CGONpcGolemMon (sub_763323)
const TYPE_GOLEM_STONE: int = 25            # CGOGolemStone (sub_75A9ED)
const TYPE_NPC_MINI_GOLEM_MON: int = 26     # CGONpcMiniGolemMon (sub_764835)
const TYPE_NPC_BASIC_MON_27: int = 27       # CGONpcBasicMon (sub_75F186)
const TYPE_AI_NPC_BASIC_MON: int = 29       # CGOAINpcBasicMon (sub_75A420)
const TYPE_ZZOLMAN_AI_MONSTER: int = 30     # CGOZzolmanAIMonster (sub_7BC0A4)
const TYPE_NPC_LARGE_GOURD: int = 31        # CGONpcLargeGourd (sub_764174)
const TYPE_NPC_LARGE_POOPOO: int = 32       # CGONpcLargePooPoo (sub_7642CA)
const TYPE_NPC_ZZOLMAN_MON: int = 33        # CGONpcZzolmanMon (sub_7695A7)
const TYPE_MONS2_KUO: int = 35              # CGONpcMonSeason2Kuo (sub_7D7895)
const TYPE_MONS2_MKUO: int = 36             # CGONpcMonSeason2MKuo (sub_7D7CE3)
const TYPE_MONS2_RKUO: int = 37             # CGONpcMonSeason2RKuo (sub_7D7ABC)
const TYPE_MONS2_RIGUNER: int = 38          # CGONpcMonSeason2Riguner (sub_7D7F36)
const TYPE_MONS2_SFLOWER: int = 39          # CGONpcMonSeason2SFlower (sub_7D8204)
const TYPE_MONS2_FIRE_MON: int = 40         # CGONpcMonSeason2FireMon (sub_7D9F79)
const TYPE_MONS2_SANCHO: int = 41           # Mon2ndSancho (ca_part2.c:550892)
const TYPE_MONS2_MONKEY: int = 42           # CGONpcMonSeason2Monkey (sub_7D86A1)
const TYPE_MONS2_SAND_KING: int = 43        # CGONpcMonSeason2SandKing (sub_7DA070)
const TYPE_BOUNCE_MON: int = 44             # CGONpcBounceMon (ca_part2.c:550918)
const TYPE_NPC_SHARK_MON: int = 45          # CGONpcSharkMon (sub_7DF321)
const TYPE_GOLDEN_BONUS_MON: int = 46       # CGOGoldenBonusMon (sub_48B0BB)
const TYPE_NPC_SNOW_BEAR_MON: int = 47      # CGONpcSnowBearMon (sub_44B344)
const TYPE_SNOW_BEAR_STONE: int = 48        # CGOSnowBearStone (sub_44E872)
const TYPE_NPC_SNOW_MON: int = 49           # CGONpcSnowMon (sub_44CC40, cases 49..50)
const TYPE_NPC_SNOW_MON_50: int = 50        # PebbleSnow1 (ca_part2.c:550966)

# Exact 50 CSyncGameObjectType XML string names from ca_part2.c:550658-550970 (dword_E5593C)
# resolved by CSyncGameObjectType::sub_980990, plus normalized class-name aliases.
const TYPE_NAME_TO_ID: Dictionary = {
	# Exact C++ table (ca_part2.c:550658-550970):
	"innersoul": TYPE_INNER_SOUL,
	"outersoul": TYPE_OUTER_SOUL,
	"bossmon1": TYPE_NPC_ATTACK_MON,
	"basicmon": TYPE_NPC_BASIC_MON,
	"icemon": TYPE_NPC_ICE_MON,
	"eggmon": TYPE_NPC_MON_EGG,
	"pudadakmon": TYPE_NPC_PUDADAK_MON,
	"bossmon2": TYPE_NPC_SEAL_MON,
	"smallrobot": TYPE_NPC_SMALL_ROBOT,
	"bossrobot": TYPE_NPC_ROBOT_MON,
	"bossrobotsmall": TYPE_NPC_ROBOT_MON,
	"bossrobotsmall2": TYPE_NPC_ROBOT_MON,
	"bombmissile": TYPE_NPC_BOMB_MISSILE,
	"bombmissile2": 15,
	"wrigglemon": TYPE_WRIGGLE_MON,
	"haggardmon": 17,
	"goldwrigglemon": 18,
	"starfishmon": TYPE_NPC_STARFISH_MON,
	"bossturtle": TYPE_NPC_TURTLE_MON,
	"dynamicscript": TYPE_NPC_BASIC_MON_21,
	"bluemon": TYPE_NPC_BLUE_MON,
	"bossgolem": TYPE_NPC_GOLEM_MON,
	"bossgolem2": TYPE_NPC_GOLEM_MON_24,
	"minigolem": TYPE_NPC_MINI_GOLEM_MON,
	"smallgolem": TYPE_NPC_BASIC_MON_27,
	"pebblegolem": 28,
	"aibasicmon": TYPE_AI_NPC_BASIC_MON,
	"aizzolman": TYPE_ZZOLMAN_AI_MONSTER,
	"largegourd": TYPE_NPC_LARGE_GOURD,
	"largepoopoo": TYPE_NPC_LARGE_POOPOO,
	"zzolman": TYPE_NPC_ZZOLMAN_MON,
	"lodumanimon": 34,
	"mon2ndkuo": TYPE_MONS2_KUO,
	"mon2ndmkuo": TYPE_MONS2_MKUO,
	"mon2ndrkuo": TYPE_MONS2_RKUO,
	"mon2ndriguner": TYPE_MONS2_RIGUNER,
	"mon2ndsflower": TYPE_MONS2_SFLOWER,
	"mon2ndfiremon": TYPE_MONS2_FIRE_MON,
	"mon2ndsancho": TYPE_MONS2_SANCHO,
	"mon2ndmonkey": TYPE_MONS2_MONKEY,
	"mon2ndsandking": TYPE_MONS2_SAND_KING,
	"bouncemon": TYPE_BOUNCE_MON,
	"sharkmon": TYPE_NPC_SHARK_MON,
	"goldenbonusmon": TYPE_GOLDEN_BONUS_MON,
	"snowbear": TYPE_NPC_SNOW_BEAR_MON,
	"pebblesnow": TYPE_NPC_SNOW_MON,
	"pebblesnow1": TYPE_NPC_SNOW_MON_50,
	# Class-name aliases for test fixtures:
	"npcattackmon": TYPE_NPC_ATTACK_MON,
	"attackmon": TYPE_NPC_ATTACK_MON,
	"npcbasicmon": TYPE_NPC_BASIC_MON,
	"npcicemon": TYPE_NPC_ICE_MON,
	"npcmonegg": TYPE_NPC_MON_EGG,
	"monegg": TYPE_NPC_MON_EGG,
	"npcrobotmon": TYPE_NPC_ROBOT_MON,
	"robotmon": TYPE_NPC_ROBOT_MON,
	"npcturtlemon": TYPE_NPC_TURTLE_MON,
	"turtlemon": TYPE_NPC_TURTLE_MON,
	"npcbluemon": TYPE_NPC_BLUE_MON,
	"npcgolemmon": TYPE_NPC_GOLEM_MON,
	"golemmon": TYPE_NPC_GOLEM_MON,
	"golem": TYPE_NPC_GOLEM_MON,
	"npcminigolemmon": TYPE_NPC_MINI_GOLEM_MON,
	"minigolemmon": TYPE_NPC_MINI_GOLEM_MON,
	"ainpcbasicmon": TYPE_AI_NPC_BASIC_MON,
	"zzolmanaimonster": TYPE_ZZOLMAN_AI_MONSTER,
	"npcmonseason2kuo": TYPE_MONS2_KUO,
	"npcmonseason2mkuo": TYPE_MONS2_MKUO,
	"npcmonseason2rkuo": TYPE_MONS2_RKUO,
	"npcmonseason2riguner": TYPE_MONS2_RIGUNER,
	"npcmonseason2sflower": TYPE_MONS2_SFLOWER,
	"npcmonseason2firemon": TYPE_MONS2_FIRE_MON,
	"npcmonseason2monkey": TYPE_MONS2_MONKEY,
	"npcmonseason2sandking": TYPE_MONS2_SAND_KING,
	"sandking": TYPE_MONS2_SAND_KING,
	"npcbouncemon": TYPE_BOUNCE_MON,
	"npcsharkmon": TYPE_NPC_SHARK_MON,
}


# @orig_method: 0x0048F258 ResolveSyncGameObjectType
# @c_ref: ca_part1.c:sub_48F258 (L116301) -> ca_part2.c:sub_980990 (L262403), static table L550658-550970
static func resolve_type_id(type_str: String) -> int:
	var trimmed: String = type_str.strip_edges()
	if trimmed.is_empty():
		return 0
	if trimmed.is_valid_int():
		return int(trimmed)
	var key: String = trimmed.to_lower()
	if TYPE_NAME_TO_ID.has(key):
		return int(TYPE_NAME_TO_ID[key])
	return 0


# @orig_method: 0x00888B94 CreateSyncGameObject
# @c_ref: ca_part2.c:sub_888B94 (L51239-51658)
static func create_npc_object(type_id: int, entity_id: int = 0) -> GONpcObject:
	var npc: GONpcObject = null
	match type_id:
		TYPE_NPC_ATTACK_MON:
			npc = GONpcAttackMon.new(entity_id)
		TYPE_NPC_BASIC_MON, TYPE_NPC_BASIC_MON_21, TYPE_NPC_BASIC_MON_27:
			npc = GONpcBasicMon.new(entity_id)
		TYPE_NPC_ICE_MON:
			npc = GONpcIceMon.new(entity_id)
		TYPE_NPC_MON_EGG:
			npc = GONpcMonEgg.new(entity_id)
		TYPE_NPC_ROBOT_MON:
			npc = GONpcRobotMon.new(entity_id)
		TYPE_NPC_TURTLE_MON:
			npc = GONpcTurtleMon.new(entity_id)
		TYPE_NPC_BLUE_MON:
			npc = GONpcBlueMon.new(entity_id)
		TYPE_NPC_GOLEM_MON, TYPE_NPC_GOLEM_MON_24:
			npc = GONpcGolemMon.new(entity_id)
		TYPE_NPC_MINI_GOLEM_MON:
			npc = GONpcMiniGolemMon.new(entity_id)
		TYPE_AI_NPC_BASIC_MON:
			npc = GOAINpcBasicMon.new(entity_id)
		TYPE_ZZOLMAN_AI_MONSTER:
			npc = GOZzolmanAIMonster.new()
			npc.npc_id = entity_id
		TYPE_NPC_PUDADAK_MON:
			npc = GONpcPudadakMon.new(entity_id)
		TYPE_NPC_SEAL_MON:
			npc = GONpcSealMon.new(entity_id)
		TYPE_NPC_SMALL_ROBOT:
			npc = GONpcSmallRobot.new(entity_id)
		TYPE_WRIGGLE_MON, 17, 18:
			npc = GOWriggleMon.new(entity_id)
		TYPE_NPC_STARFISH_MON, 28, 34:
			npc = GONpcStarFishMon.new(entity_id)
		TYPE_NPC_LARGE_GOURD:
			npc = GONpcLargeGourd.new(entity_id)
		TYPE_NPC_LARGE_POOPOO:
			npc = GONpcLargePooPoo.new(entity_id)
		TYPE_NPC_ZZOLMAN_MON:
			npc = GONpcZzolmanMon.new(entity_id)
		TYPE_NPC_SNOW_BEAR_MON:
			npc = GONpcSnowBearMon.new(entity_id)
		TYPE_NPC_SNOW_MON, TYPE_NPC_SNOW_MON_50:
			npc = GONpcSnowMon.new(entity_id)
		TYPE_MONS2_KUO:
			npc = GONpcMonSeason2Kuo.new(entity_id)
		TYPE_MONS2_MKUO:
			npc = GONpcMonSeason2MKuo.new(entity_id)
		TYPE_MONS2_RKUO:
			npc = GONpcMonSeason2RKuo.new(entity_id)
		TYPE_MONS2_RIGUNER:
			npc = GONpcMonSeason2Riguner.new(entity_id)
		TYPE_MONS2_SFLOWER:
			npc = GONpcMonSeason2SFlower.new(entity_id)
		TYPE_MONS2_SANCHO:
			npc = GONpcMonSeason2Sancho.new(entity_id)
		TYPE_MONS2_MONKEY:
			npc = GONpcMonSeason2Monkey.new(entity_id)
		TYPE_MONS2_FIRE_MON:
			npc = GONpcMonSeason2FireMon.new(entity_id)
		TYPE_MONS2_SAND_KING:
			npc = GONpcMonSeason2SandKing.new(entity_id)
		TYPE_BOUNCE_MON:
			npc = GONpcBounceMon.new(entity_id)
		TYPE_NPC_SHARK_MON:
			npc = GONpcSharkMon.new(entity_id)
		TYPE_GOLDEN_BONUS_MON:
			npc = GOGoldenBonusMon.new()
			npc.npc_id = entity_id
		_:
			if type_id > 0:
				npc = GONpcBasicMon.new(entity_id)
	if npc != null:
		npc.npc_type_id = type_id
	return npc
