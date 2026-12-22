# AUTO-GENERATED from ca_list_of_enums.json. DO NOT EDIT MANUALLY.

class_name GameplayEnums
extends RefCounted

# Kicked/sliding water balloon state machine stored at CGOBomb::this+0x49 (+73).
enum EBombSlidePhase {
	SLIDE_IDLE = 0, # Stationary on 40x40 tile grid
	SLIDE_INIT = 1, # Kick impulse started
	SLIDE_MOVING = 2, # Actively sliding across map cells
	SLIDE_DECEL = 3, # Decelerating / approaching obstacle
	SLIDE_SNAP_GRID = 4, # Snaps back to 40x40 grid alignment and stops
}

# Character animation and lifecycle state values bound to ObjectTable Character/* states.
enum EBomberState {
	BOMBER_IDLE = 0, # Standing idle on tile
	BOMBER_WALK = 1, # Walking across grid (Wave/BomberWalk)
	BOMBER_TRAPPED = 2, # Trapped in water bubble (Wave/LockedIn)
	BOMBER_DIE = 3, # Bubble popped / defeated (Wave/Die)
	BOMBER_WIN = 4, # Victory animation (Wave/Win)
	BOMBER_LOSE = 5, # Defeat animation (Wave/Lose)
	BOMBER_RIDE = 6, # Mounted on rideable CGOShip
}

# Character model codes mapped 1:1 with authentic C++ BomberAttr & ca_part1.c:483431-483502.
enum ECharacterId {
	CHAR_C00 = 0, # Character/C00_A (Dao)
	CHAR_C01 = 1, # Character/C01_A (Dizni)
	CHAR_C03 = 2, # Character/C03_A (Mos)
	CHAR_C05 = 3, # Character/C05_A (Ethi)
	CHAR_C04 = 4, # Character/C04_A (Marid)
	CHAR_C06 = 5, # Character/C06_A..C (Bazzi)
	CHAR_C02 = 6, # Character/C02_A..C (Uni)
	CHAR_C07 = 7, # Character/C07_A (Kephi)
	CHAR_C08 = 8, # Character/C08_A..C (Sue)
	CHAR_C09 = 9, # Character/C09_A..C (HooU)
	CHAR_C10 = 10, # Character/C10_A..C (Luxury Marid)
	CHAR_C11 = 11, # Character/C11_A..C (Luxury Kephi)
	CHAR_C12 = 12, # Character/C12_A..C (Super Uni)
	CHAR_C13 = 13, # Character/C13_A..C (Luxury Dao)
	CHAR_C17 = 14, # Character/C17_A..C (Super Bazzi)
	CHAR_C18 = 15, # Character/C18_A..C (Super Sue)
	CHAR_C14 = 16, # Character/C14_A (Lodumani)
	CHAR_C15 = 17, # Character/C15_A (Santa playable)
	CHAR_C16 = 18, # Character/C16_A
	CHAR_Z01 = 41, # Character/Z01 (Zombie mode character)
	CHAR_B01 = 42, # Character/B01_A (IamBoss mode character)
}

# 4-way cardinal grid direction indexing delta lookup table dword_91D7BC[2*dir].
enum EDirection {
	DIR_UP = 0, # North (row - 1)
	DIR_DOWN = 1, # South (row + 1)
	DIR_LEFT = 2, # West (col - 1)
	DIR_RIGHT = 3, # East (col + 1)
}

# Playable Crazy Arcade match & minigame modes referenced in Lobby/Gametype_bt_*, Theme/*, and Stage manifests.
# Original C++ GameType IDs (ca_part1.c sub_626E4B / sub_6C0E47):
#   0=Default, 10=Survival, 11=Hedgehog, 12=Captain, 13=TimeBomb, 14=Monster, 15=Practice,
#   16=AIBattle, 17=RPG, 18/21/25=SuperFighter, 19=MonsterS2, 20=Snowball, 27=IamBoss,
#   28=HC_Normal, 29=HC_Competition, 32=CAHero
enum EGameMode {
	MODE_NORMAL = 0, # C++ GameType 0 (Default) — Classic PvP water balloon battle (Lobby/Normal_bt01)
	MODE_SURVIVAL = 1, # C++ GameType 10 (Survival) — Free-for-all survival (Lobby/Gametype_bt_Survival)
	MODE_CAPTAIN = 2, # C++ GameType 12 (Captain) — Captain / protect leader mode (Lobby/Gametype_bt_Captain, Game/CaptainFlag)
	MODE_HEDGEHOG = 3, # C++ GameType 11 (Hedgehog) — Hedgehog mode (Lobby/Gametype_bt_Hedgehog)
	MODE_TIME_BOMB = 4, # C++ GameType 13 (TimeBomb) — Time Bomb hot-potato mode (Lobby/Gametype_bt_TimeBomb)
	MODE_MONSTER = 5, # C++ GameType 14 (Monster) — PvE Monster Season 1 (Lobby/Monster_bt01, Monster/*, Theme/Monster)
	MODE_MONSTER_SEASON2 = 6, # C++ GameType 19 (MonsterS2) — PvE Monster Season 2 (Lobby/Monster2_bt01, MonsterSeason2/*, Theme/MonS2*)
	MODE_AI_BATTLE = 7, # C++ GameType 16 (AIBattle) — AI Bot Battle / Season 2 (AIBattle/*, Prepare/AIBattle_*)
	MODE_LADDER = 8, # Ranked Ladder match (Ladder/*, Lobby/CAStage_LadderRenew, Prepare/CAStageLadder_1)
	MODE_RPG = 9, # C++ GameType 17 (RPG) — Crazy Arcade RPG / Boss Raid (RPG/*, Theme/RPG*, TileRPG)
	MODE_CA_HERO = 10, # C++ GameType 32 (CAHero) — CA Hero / Dark Hero mode (CAHero/*, Theme/CAHero, Theme/DarkHero)
	MODE_IAM_BOSS = 11, # C++ GameType 27 (IamBoss) — I Am Boss asymmetric mode (IamBoss/*, Theme/IamBoss)
	MODE_CONFUSED_FIGHT = 12, # C++ GameType 18/21/25 (SuperFighter) — Confused Fight / SuperFighter (ConfusedFight/*, Theme/ConfusedFight)
	MODE_HIDDEN_CATCH = 13, # C++ GameType 28/29 (HC_Normal/HC_Competition) — Hidden Catch multiplayer (HiddenCatch/*, Prepare_HC/*)
	MODE_HIDDEN_CATCH_SINGLE = 14, # Hidden Catch solo mode (Lobby/HC_LB_SingleMode_Bt, CHiddenCatchSinglePrepareStage)
	MODE_OLYMPIC = 15, # BnB Olympic: Running / Shooting / Kart (BnbOlympic/*, Theme/Olympic*)
	MODE_ZOMBIE = 16, # Zombie infection / survival mode (Theme/Zombie, Character/Z01)
	MODE_SNOWBALL_FIGHT = 17, # C++ GameType 20 (Snowball) — Snowball Fight event mode (Theme/SnowBallFight, Map/BonusSnowBall01)
	MODE_GOLD_FLAG = 18, # Gold Flag capture event (Theme/GoldFlagEvent, Game/GoldFlag_ImageNo)
	MODE_BONUS = 19, # Bonus reward stage (Bonus/*, BonusPrepare/*, Theme/Bonus)
	MODE_PRACTICE = 20, # C++ GameType 15 (Practice) — Practice / Tutorial mode (PraticePrepare/*, Tutorial/*, TilePractice)
	MODE_SQUARE = 21, # Social Square / Plaza (Square/*, LobbySquare/*, Theme/Square)
}

const CPP_GAME_TYPE_BY_MODE: Dictionary = {
	EGameMode.MODE_NORMAL: 0,
	EGameMode.MODE_SURVIVAL: 10,
	EGameMode.MODE_HEDGEHOG: 11,
	EGameMode.MODE_CAPTAIN: 12,
	EGameMode.MODE_TIME_BOMB: 13,
	EGameMode.MODE_MONSTER: 14,
	EGameMode.MODE_PRACTICE: 15,
	EGameMode.MODE_AI_BATTLE: 16,
	EGameMode.MODE_RPG: 17,
	EGameMode.MODE_CONFUSED_FIGHT: 18,
	EGameMode.MODE_MONSTER_SEASON2: 19,
	EGameMode.MODE_SNOWBALL_FIGHT: 20,
	EGameMode.MODE_IAM_BOSS: 27,
	EGameMode.MODE_HIDDEN_CATCH: 28,
	EGameMode.MODE_HIDDEN_CATCH_SINGLE: 28,
	EGameMode.MODE_CA_HERO: 32,
}


static func to_cpp_game_type(mode_id: int) -> int:
	return int(CPP_GAME_TYPE_BY_MODE.get(mode_id, 0))

# End-of-round match outcome states.
enum EGameResult {
	RESULT_WIN = 0, # Victory (Wave/Win #22)
	RESULT_LOSE = 1, # Defeat (Wave/Lose #14)
	RESULT_DRAW = 2, # Draw / timeout tie (Wave/Draw #9)
}

# Core pickup & active item effect behaviors applied to CGOBomber.
enum EItemEffectType {
	ITEM_EFFECT_BOMB_COUNT = 0, # Increases max simultaneous water balloons (+1)
	ITEM_EFFECT_WATER_LEN = 1, # Increases blast stream range (+1 / Max)
	ITEM_EFFECT_SPEED = 2, # Increases bomber movement speed (Roller)
	ITEM_EFFECT_KICK = 3, # Enables bomb kick/slide (Shoe — CGOBomb::sub_442BF1)
	ITEM_EFFECT_THROW = 4, # Enables 6-cell bomb throw (Glove — CGOBomb::sub_442FF7)
	ITEM_EFFECT_NEEDLE = 5, # Escapes trapped water bubble (Wave/Release #27)
	ITEM_EFFECT_SHIELD = 6, # Temporary invincibility shield
	ITEM_EFFECT_MINE = 7, # Places hidden landmine (Wave/MineSet #25)
	ITEM_EFFECT_BANANA = 8, # Drops slippery banana peel (Wave/Banana #31)
	ITEM_EFFECT_SPRING = 9, # Vaults over blocks (Wave/Spring #32)
	ITEM_EFFECT_DEVIL = 10, # Green Devil curse / inverted controls (Wave/GreenDevil #55)
	ITEM_EFFECT_SUPERMAN = 11, # Maxes out speed & power (Wave/SuperMan #54)
}

# Sensor suppression flag at this+0x5F (+95) checked by CSensorTrigger.
enum ESensorSuppressFlag {
	SENSOR_ACTIVE = 0, # Normal sensor/trigger evaluation enabled
	SENSOR_SUPPRESSED_1 = 1, # Suppresses trigger callback (e.g. airborne throw)
	SENSOR_SUPPRESSED_2 = 2, # Suppresses trigger callback (e.g. sliding/disabled)
}

# Player / squad team color identifiers used in CPrepareStage and CGameStage.
enum ETeamColor {
	TEAM_NONE = 0, # No team / free-for-all
	TEAM_RED = 1, # Red team
	TEAM_BLUE = 2, # Blue team
	TEAM_YELLOW = 3, # Yellow team
	TEAM_GREEN = 4, # Green team
	TEAM_PURPLE = 5, # Purple team
	TEAM_ORANGE = 6, # Orange team
	TEAM_PINK = 7, # Pink team
	TEAM_CYAN = 8, # Cyan / Sky team
}
