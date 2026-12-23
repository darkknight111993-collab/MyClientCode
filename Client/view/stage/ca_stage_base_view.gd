# @orig_class: CStage, CSessionStage, CSlotStage, CChatStage, CChattingStage, CCreditStage, CSquareStage, CExchangeStage, CUserMarketStage, CMagicBookMarketStage
# @port_phase: P3_CORE_STAGES
class_name CAStageBaseView
extends CAWndView

# Reusable 800x600 Crazy Arcade Stage view foundation mirroring:
#   - CStage (CAStage static bitmap background + painter's-order canvas + control registry)
#   - CSessionStage / CSlotStage / CChatStage / CChattingStage / CSquareStage
#   - CCreditStage / CExchangeStage / CUserMarketStage / CMagicBookMarketStage

signal stage_transition_requested(target_stage_id: int)
signal stage_toast_requested(message: String)

var stage_key: String = ""
var ctx: AppContext = null
var img_lib: CAImageLib = null
var wda_agent: CAWDAAgent = null
var font_renderer: CAFontRenderer = null
var icon_renderer: CAIconRenderer = null
var window_man_view: CAWindowManagerView = null

var canvas: CACanvasView = null
var glyph_banner: CAGlyphBannerView = null
var tooltip: CACtrlTooltip = null
var admin_msg_view: CAAdminMsgViewORG = null # CStage::this[72] (sub_6A92FB -> sub_A81143)
var has_stage_bg: bool = false
var has_bg_sprite: bool = false
var _bg_res: CAImageResource = null


func _init(p_stage_key: String = "Stage") -> void:
	super._init(0, Vector2.ZERO, Vector2(800.0, 600.0))
	stage_key = p_stage_key
	canvas = CACanvasView.new()
	add_child(canvas)

	glyph_banner = CAGlyphBannerView.new()
	add_child(glyph_banner)

	tooltip = CACtrlTooltip.new()
	add_child(tooltip)

	admin_msg_view = CAAdminMsgViewORG.new()
	admin_msg_view.visible = false
	add_child(admin_msg_view)


func bind_stage_services(
	p_ctx: AppContext,
	p_img_lib: CAImageLib,
	p_win_man: CAWindowManagerView = null,
	p_wda: CAWDAAgent = null
) -> void:
	ctx = p_ctx
	img_lib = p_img_lib
	window_man_view = p_win_man
	wda_agent = p_wda if p_wda != null else CAWDAAgent.new(img_lib)
	font_renderer = CAFontRenderer.new(null)
	icon_renderer = CAIconRenderer.new(img_lib, null)
	if glyph_banner != null:
		glyph_banner.img_lib = img_lib


func load_stage_background(candidates: Array) -> bool:
	has_stage_bg = false
	has_bg_sprite = false
	_bg_res = null
	if img_lib != null:
		_bg_res = img_lib.load_static_bitmap_candidates(candidates)
	has_stage_bg = _bg_res != null and _bg_res.is_valid()
	has_bg_sprite = has_stage_bg
	if canvas != null:
		canvas.set_background(_bg_res if has_stage_bg else null, true)
	return has_stage_bg


func on_stage_enter() -> void:
	visible = true


func on_stage_exit() -> void:
	visible = false
	if tooltip != null:
		tooltip.hide_tooltip()
	if glyph_banner != null:
		glyph_banner.stop()
	if wda_agent != null and not stage_key.is_empty():
		wda_agent.release_stage_group(stage_key)
