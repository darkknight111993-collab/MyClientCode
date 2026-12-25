# @orig_class: CGameWnd
# @c_ref: ca_part1.c:825789-825794 (sub_7E6366 dtor), 825833-825844 (sub_7E63BA ctor)
# @status: partial
class_name GameWnd
extends RefCounted

# Native CGameWnd base fields (sub_7E63BA):
var c_field_180: int = 0 # this[180]
var c_field_184: int = 0 # this[184]
var c_field_185: int = 0 # this[185]
var c_field_186: int = 0 # this[186]
var c_field_187: int = 0 # this[187]

# Local-server / HUD runtime helpers (TODO_VERIFY: not initialized in CGameWnd::sub_7E63BA).
var visible: bool = true
var slots: Array[GameSlot] = []
var minimap_wnd: GameMiniMapWnd = null
var active_item_display: GODisplayItem = null
var start_glyph: GOStartGlyph = null
var hurry_up_glyph: GOHurryUpGlyph = null
var lose_glyph: GOLoseGlyph = null
var draw_glyph: GODrawGlyph = null
var perfect_glyph: GOPerfectGlyph = null
var combo_glyph: GOComboGlyphEffect = null
var kill_glyph: GOKillGlyphEffect = null
var remaining_seconds: int = 180
var notice_banner: String = ""


# @orig_method: 0x007E63BA CGameWnd::CGameWnd
# @c_ref: ca_part1.c:825833-825844 (sub_7E63BA)
func _init(p_attach_helpers: bool = true) -> void:
	c_field_180 = 0
	c_field_184 = 0
	c_field_185 = 0
	c_field_186 = 0
	c_field_187 = 0
	visible = true
	slots = []
	remaining_seconds = 180
	notice_banner = ""
	if p_attach_helpers:
		minimap_wnd = GameMiniMapWnd.new()
		active_item_display = GODisplayItem.new()
		start_glyph = GOStartGlyph.new()
		hurry_up_glyph = GOHurryUpGlyph.new()
		lose_glyph = GOLoseGlyph.new()
		draw_glyph = GODrawGlyph.new()
		perfect_glyph = GOPerfectGlyph.new()
		combo_glyph = GOComboGlyphEffect.new()
		kill_glyph = GOKillGlyphEffect.new()


# @orig_method: 0x007E6366 CGameWnd::~CGameWnd
# @c_ref: ca_part1.c:825789-825794 (sub_7E6366)
func dispose() -> void:
	slots.clear()
	minimap_wnd = null
	active_item_display = null


# TODO_VERIFY: local HUD initialization helper (not CGameWnd ctor 0x007E63BA).
func init_for_match(player_count: int, grid_cols: int, grid_rows: int, time_limit_ms: int = 180000) -> void:
	slots.clear()
	for i in range(maxi(player_count, 0)):
		slots.append(GameSlot.new(i))
	if minimap_wnd != null:
		minimap_wnd.configure(grid_cols, grid_rows)
	remaining_seconds = int(maxi(time_limit_ms, 0) / 1000)
	if start_glyph != null:
		start_glyph.play_start(45)
	if hurry_up_glyph != null:
		hurry_up_glyph.set_valid(false)
	if lose_glyph != null:
		lose_glyph.set_valid(false)
	if draw_glyph != null:
		draw_glyph.set_valid(false)
	if perfect_glyph != null:
		perfect_glyph.set_valid(false)
	notice_banner = ""


func step_hud(bombers: Array[GOBomber], bomber_stats: Array[Dictionary], bombs: Array[GOBomb], items: Array[Dictionary], rem_ms: int) -> void:
	remaining_seconds = int(maxi(rem_ms, 0) / 1000)
	for i in range(mini(slots.size(), bombers.size())):
		var st: Dictionary = bomber_stats[i] if i < bomber_stats.size() else {}
		slots[i].update_from_state(bombers[i], st)
	if not bomber_stats.is_empty() and active_item_display != null:
		var needles: int = int(bomber_stats[0].get("needles", 0))
		active_item_display.set_slot_item(AssetEnums.EItemCode.ITEM_NIDDLE if needles > 0 else -1, needles)
	if minimap_wnd != null:
		minimap_wnd.refresh_markers(bombers, bombs, items)
	if start_glyph != null:
		start_glyph.step_glyph()
	if hurry_up_glyph != null:
		hurry_up_glyph.step_glyph()
	if lose_glyph != null:
		lose_glyph.step_glyph()
	if draw_glyph != null:
		draw_glyph.step_glyph()
	if perfect_glyph != null:
		perfect_glyph.step_glyph()
	if combo_glyph != null:
		combo_glyph.step_effect()
	if kill_glyph != null:
		kill_glyph.step_effect()


func on_hurry_up() -> void:
	if hurry_up_glyph != null:
		hurry_up_glyph.play_hurry_up(60)
	notice_banner = "HURRY UP!"


func on_kill(killer_slot: int, combo_count: int = 1) -> void:
	if kill_glyph != null:
		kill_glyph.trigger_kill(killer_slot, 45)
	if combo_count >= 2 and combo_glyph != null:
		combo_glyph.trigger_combo(combo_count, 50)
	if killer_slot >= 0 and killer_slot < slots.size():
		slots[killer_slot].auto_emotion.trigger_emotion(GameSlotAutoEmotion.EMO_HAPPY, 40)


func on_match_result(result_code: int, flawless: bool = false) -> void:
	match result_code:
		GameplayEnums.EGameResult.RESULT_WIN:
			notice_banner = "PERFECT!" if flawless else "WIN!"
			if flawless and perfect_glyph != null:
				perfect_glyph.play_perfect(75)
			if not slots.is_empty():
				slots[0].fanfare.play_fanfare(1, 75)
		GameplayEnums.EGameResult.RESULT_LOSE:
			notice_banner = "LOSE"
			if lose_glyph != null:
				lose_glyph.play_lose(75)
		GameplayEnums.EGameResult.RESULT_DRAW:
			notice_banner = "DRAW"
			if draw_glyph != null:
				draw_glyph.play_draw(75)
