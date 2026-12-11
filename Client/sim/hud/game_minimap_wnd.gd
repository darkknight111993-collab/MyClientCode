# @orig_class: CGameMiniMapWnd
# @status: done
class_name GameMiniMapWnd
extends RefCounted

var visible: bool = true
var minimap_ui: MiniMapUI = null
var markers: Array[Dictionary] = []


# @orig_method: 0x007E36D6 CGameMiniMapWnd::CGameMiniMapWnd
func _init() -> void:
	visible = true
	minimap_ui = MiniMapUI.new()
	markers = []


# @orig_method: 0x007E3736 CGameMiniMapWnd::Configure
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
