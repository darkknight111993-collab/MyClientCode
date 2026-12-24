# @orig_class: CPlayMap
# @c_ref: game_screen_matrix.md (game_unknown_01, 03, 06, 09: LoadMap 0x7354FD, sub_72BD92 @ 0x736B1D, PlayMapBGM 0x70EEF3, sub_5CA183 -> 0x94E3C4)
# @status: done
class_name PlayMap
extends StageMap

const MAX_GRID_DIM: int = 101
const GRID_LAYER_COUNT: int = 13
const VIEWPORT_WIDTH: int = 600
const VIEWPORT_HEIGHT: int = 520
const CAMERA_SCROLL_MARGIN_PX: int = 200

# Resolved addresses from game_screen_matrix.md (game_unknown_01, 03, 06, 09)
const LOAD_MAP_ADDR: int = 0x007354FD            # CPlayMap::LoadMap (vtable+28)
const MAP_SCRIPT_CALL_SITE_ADDR: int = 0x00736B1D # calls sub_72BD92 inside LoadMap
const VTABLE_620_PLAY_MAP_BGM_ADDR: int = 0x0070EEF3 # CGameStage::PlayMapBGM
const VTABLE_588_ADDR: int = 0x00718AC8
const STATIC_IMPASSABLE_CALL_A: int = 0x00735EBD # sub_7298E9 (writes 0x94E3C4)
const STATIC_IMPASSABLE_CALL_B: int = 0x00736677
const STATIC_IMPASSABLE_GRID_ADDR: int = 0x0094E3C4

# Resolved 13 101x101 logical grid layer indices (0x8F4944..0xA5B364)
const LAYER_GROUND: int = 0
const LAYER_STATIC_OBJECT: int = 1
const LAYER_DYNAMIC_OBJECT: int = 2
const LAYER_BOMB: int = 3
const LAYER_FLAME: int = 4
const LAYER_ITEM: int = 5
const LAYER_SPECIAL_TILE: int = 6
const LAYER_IMPASSABLE_STATIC: int = 7   # 0x0094E3C4 populated via sub_7298E9 gated by sub_5CA183
const LAYER_DECOR_BACK: int = 8
const LAYER_DECOR_FRONT: int = 9
const LAYER_TRIGGER_ZONE: int = 10
const LAYER_EVENT_MARK: int = 11
const LAYER_SCRIPT_TAG: int = 12

# 13 logical 101x101 tile/entity grid layers (sparse keyed by y*101+x for memory efficiency)
var grids: Array[Dictionary] = []
var starting_points: Array[Vector2i] = []
var camera_pos: Vector2i = Vector2i.ZERO
# CPlayMap+1219 (this+4876): vector of CMapScript* created by sub_72BD92
var map_scripts: Array[MapScript] = []


# @c_ref: CPlayMap::CPlayMap
func _init(p_cols: int = 15, p_rows: int = 13) -> void:
	super._init(p_cols, p_rows)
	grids = []
	for _i in range(GRID_LAYER_COUNT):
		grids.append({})
	starting_points = []
	camera_pos = Vector2i.ZERO
	map_scripts = []


# @orig_method: 0x0072BD92 CPlayMap::LoadMapScripts
# @c_ref: ca_part1.c:sub_72BD92 (L660699-660832): scans XML tags <time>, <StageClearScript>,
# <RabbitCatchScript>, <TutorialScript> (case 3: no factory), <SquareScript>, <LobbySquareScript>,
# <WriggleScript>, <GeneralScript>, <RPGScript> and appends created CMapScript* to map_scripts.
func load_map_scripts_from_xml(
	xml_text: String,
	game_context: Variant = null,
	mon_level: int = 0,
	difficulty: int = 0,
	assets_root: String = "",
	current_tick: int = 0
) -> Array[MapScript]:
	map_scripts.clear()
	var roots: Array[Dictionary] = StageClearScriptParser.parse_xml_nodes(xml_text)
	var candidate_nodes: Array[Dictionary] = []
	for root: Dictionary in roots:
		var tag_low: String = str(root.get("tag", "")).to_lower()
		if tag_low == "mapscript":
			for child: Dictionary in root.get("children", []):
				candidate_nodes.append(child)
		else:
			candidate_nodes.append(root)

	var recognized: PackedStringArray = PackedStringArray([
		"time", "stageclearscript", "rabbitcatchscript", "tutorialscript",
		"squarescript", "lobbysquarescript", "wrigglescript", "generalscript", "rpgscript",
	])
	for node: Dictionary in candidate_nodes:
		var tag_low: String = str(node.get("tag", "")).to_lower()
		if not recognized.has(tag_low):
			continue
		var script: MapScript = MapScript.create_from_xml_tag(tag_low)
		if script == null:
			continue
		map_scripts.append(script)
		if script is MapScriptStageClear:
			(script as MapScriptStageClear).load_from_xml(
				xml_text, game_context, mon_level, difficulty, assets_root, current_tick
			)
	return map_scripts


# @c_ref: CStageClearComponent::sub_756F14 / CMonSeason2Component::sub_7DB4ED RTTI-cast CMapScript -> CMapScriptStageClear
func get_stage_clear_script() -> MapScriptStageClear:
	for s: MapScript in map_scripts:
		if s is MapScriptStageClear:
			return s as MapScriptStageClear
	return null


# @c_ref: sub_5CA183 (game_unknown_09: gate for sub_7298E9 writing static impassable flag 0x94E3C4)
static func evaluate_impassable_gate_sub_5ca183(tile_kind: int, field_3: int = 0, field_7: int = 0) -> int:
	if tile_kind == 1:
		return field_3
	if tile_kind == 3:
		return field_7
	if tile_kind > 4:
		return 1
	return 0


# @c_ref: CGameStage::vtable+620 sub_70EEF3 PlayMapBGM (game_unknown_06)
static func format_map_bgm_path(theme_name: String, track_num: int = 1) -> String:
	var clean: String = theme_name.strip_edges()
	var lower: String = clean.to_lower()
	if lower == "xmas":
		return "Mp3/Carol%02d" % clampi(track_num, 0, 99)
	if lower == "event":
		return "Mp3/EventBgm"
	return "Mp3/%s" % clean


# @c_ref: CPlayMap::SetGridCell (13 grids of 101x101)
func set_grid_cell(layer_idx: int, tx: int, ty: int, value: Variant) -> bool:
	if layer_idx < 0 or layer_idx >= GRID_LAYER_COUNT:
		return false
	if tx < 0 or tx >= MAX_GRID_DIM or ty < 0 or ty >= MAX_GRID_DIM:
		return false
	grids[layer_idx][ty * MAX_GRID_DIM + tx] = value
	return true


func get_grid_cell(layer_idx: int, tx: int, ty: int, default_val: Variant = null) -> Variant:
	if layer_idx < 0 or layer_idx >= GRID_LAYER_COUNT:
		return default_val
	if tx < 0 or tx >= MAX_GRID_DIM or ty < 0 or ty >= MAX_GRID_DIM:
		return default_val
	return grids[layer_idx].get(ty * MAX_GRID_DIM + tx, default_val)


# @c_ref: CPlayMap::LoadStartingPoints (XML StartingPoint parser)
func set_starting_points(points: Array[Vector2i]) -> void:
	starting_points = points.duplicate()


# @c_ref: CPlayMap::UpdateCamera (large map camera scroll margin 200px + 2P clamp)
func update_camera_for_players(p1_pos: Vector2i, p2_pos: Vector2i = Vector2i(-1, -1)) -> Vector2i:
	var max_cam_x: int = maxi(0, get_pixel_width() - VIEWPORT_WIDTH)
	var max_cam_y: int = maxi(0, get_pixel_height() - VIEWPORT_HEIGHT)
	var focus: Vector2i = p1_pos
	if p2_pos.x >= 0 and p2_pos.y >= 0:
		focus = Vector2i((p1_pos.x + p2_pos.x) / 2, (p1_pos.y + p2_pos.y) / 2)
	var cam_x: int = camera_pos.x
	var cam_y: int = camera_pos.y
	if focus.x < cam_x + CAMERA_SCROLL_MARGIN_PX:
		cam_x = focus.x - CAMERA_SCROLL_MARGIN_PX
	elif focus.x > cam_x + VIEWPORT_WIDTH - CAMERA_SCROLL_MARGIN_PX:
		cam_x = focus.x - (VIEWPORT_WIDTH - CAMERA_SCROLL_MARGIN_PX)
	if focus.y < cam_y + CAMERA_SCROLL_MARGIN_PX:
		cam_y = focus.y - CAMERA_SCROLL_MARGIN_PX
	elif focus.y > cam_y + VIEWPORT_HEIGHT - CAMERA_SCROLL_MARGIN_PX:
		cam_y = focus.y - (VIEWPORT_HEIGHT - CAMERA_SCROLL_MARGIN_PX)
	camera_pos = Vector2i(clampi(cam_x, 0, max_cam_x), clampi(cam_y, 0, max_cam_y))
	return camera_pos


# @c_ref: CPlayMap::ComputeOccludedAlpha (Y-sorted tall tile translucency alpha/2)
static func compute_occluded_alpha(base_alpha: int, is_occluding_player: bool) -> int:
	return int(base_alpha / 2) if is_occluding_player else base_alpha
