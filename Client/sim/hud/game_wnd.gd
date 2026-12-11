# @orig_class: CGameWnd
# @status: done
class_name GameWnd
extends RefCounted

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


# @orig_method: 0x007E6366 CGameWnd::CGameWnd
func _init() -> void:
	visible = true
	slots = []
	minimap_wnd = GameMiniMapWnd.new()
	active_item_display = GODisplayItem.new()
	start_glyph = GOStartGlyph.new()
	hurry_up_glyph = GOHurryUpGlyph.new()
	lose_glyph = GOLoseGlyph.new()
	draw_glyph = GODrawGlyph.new()
	perfect_glyph = GOPerfectGlyph.new()
	combo_glyph = GOComboGlyphEffect.new()
	kill_glyph = GOKillGlyphEffect.new()
	remaining_seconds = 180
	notice_banner = ""


# @orig_method: 0x007E63BA CGameWnd::InitForMatch
func init_for_match(player_count: int, grid_cols: int, grid_rows: int, time_limit_ms: int = 180000) -> void:
	slots.clear()
	for i in range(maxi(player_count, 0)):
		slots.append(GameSlot.new(i))
	minimap_wnd.configure(grid_cols, grid_rows)
	remaining_seconds = int(maxi(time_limit_ms, 0) / 1000)
	start_glyph.play_start(45)
	hurry_up_glyph.set_valid(false)
	lose_glyph.set_valid(false)
	draw_glyph.set_valid(false)
	perfect_glyph.set_valid(false)
	notice_banner = "START!"


func step_hud(bombers: Array[GOBomber], bomber_stats: Array[Dictionary], bombs: Array[GOBomb], items: Array[Dictionary], rem_ms: int) -> void:
	remaining_seconds = int(maxi(rem_ms, 0) / 1000)
	for i in range(mini(slots.size(), bombers.size())):
		var st: Dictionary = bomber_stats[i] if i < bomber_stats.size() else {}
		slots[i].update_from_state(bombers[i], st)
	if not bomber_stats.is_empty():
		var needles: int = int(bomber_stats[0].get("needles", 0))
		active_item_display.set_slot_item(AssetEnums.EItemCode.ITEM_NIDDLE if needles > 0 else -1, needles)
	minimap_wnd.refresh_markers(bombers, bombs, items)
	start_glyph.step_glyph()
	hurry_up_glyph.step_glyph()
	lose_glyph.step_glyph()
	draw_glyph.step_glyph()
	perfect_glyph.step_glyph()
	combo_glyph.step_effect()
	kill_glyph.step_effect()


func on_hurry_up() -> void:
	hurry_up_glyph.play_hurry_up(60)
	notice_banner = "HURRY UP!"


func on_kill(killer_slot: int, combo_count: int = 1) -> void:
	kill_glyph.trigger_kill(killer_slot, 45)
	if combo_count >= 2:
		combo_glyph.trigger_combo(combo_count, 50)
	if killer_slot >= 0 and killer_slot < slots.size():
		slots[killer_slot].auto_emotion.trigger_emotion(GameSlotAutoEmotion.EMO_HAPPY, 40)


func on_match_result(result_code: int, flawless: bool = false) -> void:
	match result_code:
		GameplayEnums.EGameResult.RESULT_WIN:
			notice_banner = "PERFECT!" if flawless else "WIN!"
			if flawless:
				perfect_glyph.play_perfect(75)
			if not slots.is_empty():
				slots[0].fanfare.play_fanfare(1, 75)
		GameplayEnums.EGameResult.RESULT_LOSE:
			notice_banner = "LOSE"
			lose_glyph.play_lose(75)
		GameplayEnums.EGameResult.RESULT_DRAW:
			notice_banner = "DRAW"
			draw_glyph.play_draw(75)
