# @orig_class: CGameMiniMapWnd
# @c_ref: ca_part1.c:823723-823743 (code_0405.c: sub_7E36D6 ctor, sub_7E3736 dtor); ca_part2.c:317587-317597 (code_0601.c: CRPGStageMap sub_9C34EC)
# @status: partial
class_name GameMiniMapWnd
extends GameWnd

const RPG_ZONE_COUNT: int = 9 # 3x3 zones initialized in CRPGStageMap::sub_9C34EC (sub_9DC18E(..., 60, 9, ...))

var c_field_188: int = 0 # this[188]
var rpg_stage_zones: Array[Dictionary] = [] # this+189 embedded CRPGStageMap (9 zones)
var c_field_331_335: Array[int] = [0, 0, 0, 0, 0] # this[331..335]

# TODO_VERIFY: local PvP minimap marker helper (distinct from RPG 3x3 zone minimap in CGameMiniMapWnd).
var minimap_ui: MiniMapUI = null
var markers: Array[Dictionary] = []


# @orig_method: 0x007E36D6 CGameMiniMapWnd::CGameMiniMapWnd
# @c_ref: ca_part1.c:823723-823735 (sub_7E36D6)
func _init() -> void:
	super._init(false)
	c_field_188 = 0
	c_field_331_335 = [0, 0, 0, 0, 0]
	rpg_stage_zones = []
	rpg_stage_zones.resize(RPG_ZONE_COUNT)
	for i: int in range(RPG_ZONE_COUNT):
		rpg_stage_zones[i] = {}
	visible = true
	minimap_ui = MiniMapUI.new()
	markers = []


# @orig_method: 0x007E3736 CGameMiniMapWnd::~CGameMiniMapWnd
# @c_ref: ca_part1.c:823738-823743 (sub_7E3736 -> sub_9C344A + sub_7E6366)
func dispose() -> void:
	rpg_stage_zones.clear()
	markers.clear()
	super.dispose()


# TODO_VERIFY: local PvP minimap configuration helper (NOT dtor 0x007E3736).
func configure(cols: int, rows: int, panel_w: int = 150, panel_h: int = 130) -> void:
	minimap_ui.setup(cols, rows, panel_w, panel_h)
	markers.clear()


func refresh_markers(bombers: Array[GOBomber], bombs: Array[GOBomb], items: Array[Dictionary]) -> void:
	markers.clear()
	for b: GOBomber in bombers:
		if b == null or b.is_dead:
			continue
		var c: Vector2i = b.get_grid_cell()
		markers.append({
			"kind": "bomber",
			"slot": b.player_slot,
			"team": b.team_color,
			"trapped": b.is_trapped,
			"pos": minimap_ui.cell_to_minimap(c),
		})
	for bomb: GOBomb in bombs:
		if bomb == null or not bomb.is_valid:
			continue
		markers.append({
			"kind": "bomb",
			"pos": minimap_ui.cell_to_minimap(Vector2i(bomb.grid_col, bomb.grid_row)),
		})
	for it: Dictionary in items:
		markers.append({
			"kind": "item",
			"item_code": int(it.get("item_code", -1)),
			"pos": minimap_ui.cell_to_minimap(Vector2i(int(it.get("col", 0)), int(it.get("row", 0)))),
		})
