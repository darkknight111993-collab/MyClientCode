# AUTO-GENERATED from ca_list_of_enums.json. DO NOT EDIT MANUALLY.

class_name MapEnums
extends RefCounted

# Movability flag at TileInfo+0x0C (u8@12) distinguishing fixed vs pushable boxes.
enum EBoxMovability {
	BOX_FIXED = 0, # Immovable destructible box (CGOTileBoxFixed)
	BOX_MOVABLE = 1, # Pushable sliding box (CGOTileBoxMovable)
}

# Map theme & tileset families indexed in manifests/fx_manifest.json (Theme/* and Tile00..Tile33).
enum EMapTheme {
	THEME_RANDOM = 0, # Theme/Random
	THEME_VILLAGE = 1, # Theme/Village
	THEME_FOREST = 2, # Theme/Forest
	THEME_PATRIT = 3, # Theme/Patrit (Pirate)
	THEME_FACTORY = 4, # Theme/Factory
	THEME_CAMP = 5, # Theme/Camp
	THEME_MINE = 6, # Theme/Mine
	THEME_CEMETERY = 7, # Theme/Cemetery
	THEME_TOMB = 8, # Theme/Tomb
	THEME_ICE = 9, # Theme/Ice
	THEME_DESERT = 10, # Theme/Desert
	THEME_OCEAN = 11, # Theme/Ocean
	THEME_AQUA = 12, # Theme/Aqua
	THEME_BULA = 13, # Theme/Bula
	THEME_PHARAOH = 14, # Theme/Pharaoh
	THEME_ANTARCTIC = 15, # Theme/Antarctic
	THEME_COOKIE = 16, # Theme/Cookie
	THEME_SWEET_CANDY = 17, # Theme/SweetCandy
	THEME_PANG_LAND = 18, # Theme/PangLand
	THEME_XMAS = 19, # Theme/Xmas
	THEME_SUPER_FIGHTER = 20, # Theme/SuperFighter / Tile27_SuperFighter2
	THEME_MONSTER = 21, # Theme/Monster (MonBear, MonGolem, MonPen, MonRobot, MonSeal, MonTurtle)
	THEME_MONSTER_S2 = 22, # Theme/MonS2Fire, Theme/MonS2Sand (Tile31_MonS2Desert)
	THEME_RPG = 23, # Theme/RPG (RPG_CampSeal, RPG_DesertOcto, RPG_ForestGolem, TileRPG)
	THEME_CA_HERO = 24, # Theme/CAHero / Theme/DarkHero
	THEME_OLYMPIC = 25, # Theme/Olympic (OlympicKart, OlympicRunning, OlympicShooting)
	THEME_ZOMBIE = 26, # Theme/Zombie
	THEME_SQUARE = 27, # Theme/Square (TileSquare, TileLobbySquare)
}

# Discriminant at TileInfo+0x00 selecting the concrete CGOTile subclass.
enum ETileType {
	TILE_GROUND = 0, # Walkable floor / ground tile (CGOTileGround)
	TILE_STATIC = 1, # Indestructible solid obstacle (CGOTileStatic)
	TILE_BOX = 2, # Destructible fixed or pushable block (CGOTileBox)
	TILE_PASSABLE = 3, # Bush/roof overlay that fades when player enters (CGOTilePassable)
	TILE_DECORATOR = 4, # Non-colliding map decoration (CGOTileDecorator)
}
