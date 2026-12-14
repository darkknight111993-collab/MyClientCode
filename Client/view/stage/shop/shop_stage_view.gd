# @orig_class: CShopStageNew, CShopContext, CShopItemMan, CShopPlayItemMan, CShopPlayMap, CShopPlayWnd, CShopAction, CShopActionMapInsert, CShopActionMapRemove, CShopActionWait, CShopConnectionMan, CShopOrderMan, CShopSearchInfo, CShopTypeDlg, CPreviewAssist, CPortraitWnd, ShopItem
# @port_phase: P4_SHOP_ECONOMY
class_name ShopStageView
extends CAStageBaseView

# Authentic 800x600 Crazy Arcade Shop Stage View mirroring CShopStageNew:
#   - Left catalog pane (x=14..518, y=10..522): Category tabs + Search (470,46) + 4x2 grid + Paginator
#   - Right preview pane (x=526..788, y=10..522): Avatar try-on + item icon/details + balances + Buy/Gift/Rent/Reset
#   - Bottom CACtrlGlobalBar ("shop") at y=566..600

signal buy_item_requested(shop_item: ShopItem)
signal gift_item_requested(shop_item: ShopItem)
signal rent_item_requested(shop_item: ShopItem)
signal open_inventory_requested
signal open_special_shop_requested
signal open_pet_window_requested
signal back_to_lobby_requested
signal feature_dialog_requested(dialog_key: String)

const CMD_BACK: int = 9001
const CMD_OPEN_INVEN: int = 9002
const CMD_OPEN_SPECIAL: int = 9003
const CMD_OPEN_PET: int = 9004
const CMD_TRY_RESET: int = 9007
const CMD_BUY_SELECTED: int = 9008
const CMD_GIFT_SELECTED: int = 9009
const CMD_RENT_SELECTED: int = 9010
const CMD_SEARCH_APPLY: int = 9011
const CMD_CARD_SELECT: int = 9050

const ITEMS_PER_PAGE: int = 8

var active_category: int = -1 # -1 = All, else UserItem.CATEGORY_*
var search_keyword: String = ""
var current_page: int = 0
var filtered_items: Array[ShopItem] = []
var selected_item: ShopItem = null
var preview_cosmetic_name: String = "Mặc định"

var _top_panel: PanelContainer = null
var _left_panel: PanelContainer = null
var _right_panel: PanelContainer = null
var _grid_panel: PanelContainer = null
var _av_frame: PanelContainer = null
var _info_box: PanelContainer = null

var _cat_tabs: CACtrlTab = null
var _search_edit: CACtrlEdit = null
var _btn_search: CACtrlButton = null
var _grid_box: GridContainer = null
var _paginator: CACtrlPaginator = null
var _global_bar: CACtrlGlobalBar = null
var _lucci_icon: CACtrlImage = null
var _cash_icon: CACtrlImage = null
var _lucci_lbl: CACtrlLabel = null
var _cash_lbl: CACtrlLabel = null
var _preview_avatar: CAAvatarRenderer = null
var _preview_item_img: CACtrlImage = null
var _preview_info_lbl: CACtrlLabel = null
var _status_lbl: CACtrlLabel = null
var _btn_buy: CACtrlButton = null
var _btn_gift: CACtrlButton = null
var _btn_rent: CACtrlButton = null
var _btn_inven: CACtrlButton = null
var _btn_sp: CACtrlButton = null
var _btn_pet: CACtrlButton = null
var _btn_back: CACtrlButton = null
var _btn_reset: CACtrlButton = null

var shop_stage_sim: ShopStageNew = null
var _preview_bomber_view: GOBomberView = null
var _preview_bomb_drawer: Node2D = null
var _preview_sim_accum: float = 0.0
var _btn_act_bomb: CACtrlButton = null
var _btn_act_bubble: CACtrlButton = null
var _btn_act_shield: CACtrlButton = null
var _btn_act_spring: CACtrlButton = null


func _init() -> void:
	super._init("ShopStage")
	shop_stage_sim = ShopStageNew.new()
	_build_ui()
	command_received.connect(_on_command)


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib, p_win_man: CAWindowManagerView = null) -> void:
	bind_stage_services(p_ctx, p_img_lib, p_win_man)
	load_stage_background(CAUISkinRegistry.get_stage_backgrounds("shop"))
	_sync_panel_transparency()
	if img_lib != null:
		CAUISkinRegistry.bind_button(_btn_inven, img_lib, "shop_inven", "Kho đồ", Vector2(62.0, 26.0), "green")
		CAUISkinRegistry.bind_button(_btn_sp, img_lib, "shop_special", "Chợ ĐB", Vector2(62.0, 26.0), "blue")
		CAUISkinRegistry.bind_button(_btn_pet, img_lib, "shop_pet", "Thú cưng", Vector2(64.0, 26.0), "blue")
		CAUISkinRegistry.bind_button(_btn_back, img_lib, "shop_back", "Thoát", Vector2(56.0, 26.0), "red")
		CAUISkinRegistry.bind_button(_btn_buy, img_lib, "shop_buy", "MUA VẬT PHẨM", Vector2(236.0, 32.0), "gold")
		CAUISkinRegistry.bind_button(_btn_gift, img_lib, "shop_gift", "Tặng quà", Vector2(115.0, 28.0), "blue")
		CAUISkinRegistry.bind_button(_btn_rent, img_lib, "shop_rent", "Thuê nhanh", Vector2(115.0, 28.0), "green")
		CAUISkinRegistry.bind_button(_btn_reset, img_lib, "shop_reset", "Đặt lại mặc thử", Vector2(236.0, 26.0), "blue")
		CAUISkinRegistry.bind_button(_btn_search, img_lib, "shop_search", "Tìm", Vector2(54.0, 26.0), "blue")
		if _lucci_icon != null:
			_lucci_icon.keep_aspect = true
			_lucci_icon.bind_sprite(img_lib, ["Shop/S_BtLucci", "Shop/S_MoneyCount"], Vector2.ZERO, false, Vector2(18.0, 18.0), false)
		if _cash_icon != null:
			_cash_icon.keep_aspect = true
			_cash_icon.bind_sprite(img_lib, ["Shop/S_BtCash", "Shop/S_BtRechaCash"], Vector2.ZERO, false, Vector2(18.0, 18.0), false)
		if _paginator != null:
			_paginator.bind_compact_sprites(img_lib)
	if _global_bar != null:
		_global_bar.bind_assets(img_lib)
		_global_bar.configure_for_stage("shop")
	if ctx != null:
		ctx.ensure_manifest_and_events_loaded()
		ctx.ensure_shop_catalog_loaded()
		ctx.hydrate_manifest_catalog()
		var base_ld: Dictionary = ctx.get_active_cosmetic_loadout()
		if _preview_avatar != null:
			_preview_avatar.bind_context(img_lib, null, ctx.selected_character_id, base_ld)
		_bind_shop_preview_bomber(ctx.selected_character_id, base_ld)
	refresh_balances()
	rebuild_catalog_view()


func _bind_shop_preview_bomber(char_id: int, loadout: Dictionary) -> void:
	if shop_stage_sim == null or shop_stage_sim.play_wnd == null:
		return
	var pw: ShopPlayWnd = shop_stage_sim.play_wnd
	pw.start_preview()
	var pb: GOShopBomber = pw.preview_bomber
	if pb == null:
		return
	pb.char_id = char_id
	pb.set_valid(true)
	pb.set_pos(0, 0)
	pb.apply_cosmetic_loadout(loadout)
	var db: CatalogDB = img_lib.catalog if img_lib != null else null
	if db != null:
		db.bind_game_object(pb, CharacterCatalog.get_template_name(char_id))
	pb.set_state_and_reset(GOBomber.STATE_STOP_BASE + GOBomberBase.DIR_DOWN)
	if _preview_bomber_view != null:
		_preview_bomber_view.bind_bomber(pb, db)
		_preview_bomber_view.sync_from_sim(0)


func _process(delta: float) -> void:
	if not visible or shop_stage_sim == null or shop_stage_sim.play_wnd == null:
		return
	_preview_sim_accum += delta * 1000.0
	var stepped: bool = false
	while _preview_sim_accum >= 30.0:
		_preview_sim_accum -= 30.0
		shop_stage_sim.play_wnd.update(30)
		stepped = true
	if stepped and _preview_bomber_view != null:
		_preview_bomber_view.sync_from_sim(int(_preview_sim_accum))
		if _preview_bomb_drawer != null:
			_preview_bomb_drawer.queue_redraw()


func _draw_shop_preview_bombs() -> void:
	if _preview_bomb_drawer == null or shop_stage_sim == null or shop_stage_sim.play_wnd == null:
		return
	var pb: GOShopBomber = shop_stage_sim.play_wnd.preview_bomber
	if pb == null or pb.placed_bombs.is_empty():
		return
	var db: CatalogDB = img_lib.catalog if img_lib != null else null
	var bomb_tpl: String = "Bomb/BasicBomb"
	if pb.bomb_deco_id > 0:
		bomb_tpl = BombDecoMan.format_bomb_deco_path(pb.bomb_deco_id)
	for bi: Dictionary in pb.placed_bombs:
		var tpos: Vector2i = bi.get("tile", Vector2i.ZERO) as Vector2i
		var draw_p := Vector2(float(tpos.x) * 32.0, float(tpos.y) * 16.0)
		var drew: bool = false
		if db != null:
			var f_idx: int = int(pb.anim_tick / 6) % maxi(1, db.get_sprite_frame_count(bomb_tpl))
			var vis: Dictionary = db.get_sprite_frame_direct(bomb_tpl, f_idx)
			var tex: Texture2D = vis.get("texture", null) as Texture2D
			if tex != null:
				_preview_bomb_drawer.draw_texture(tex, draw_p - tex.get_size() * 0.5, Color.WHITE)
				drew = true
		if not drew:
			_preview_bomb_drawer.draw_circle(draw_p, 11.0, Color(0.18, 0.62, 0.98, 0.94))
			_preview_bomb_drawer.draw_arc(draw_p, 11.5, 0.0, TAU, 18, Color(0.90, 0.98, 1.0), 1.6)


func _trigger_shop_preview_action(act_key: String) -> void:
	if shop_stage_sim == null or shop_stage_sim.play_wnd == null or shop_stage_sim.play_wnd.preview_bomber == null:
		return
	var pb: GOShopBomber = shop_stage_sim.play_wnd.preview_bomber
	match act_key:
		"bomb":
			pb.enqueue_action(ShopActionBomberUseNormalItem.new(pb, shop_stage_sim.context, AssetEnums.EItemCode.ITEM_BOMB))
			pb.enqueue_action(ShopActionSetBomb.new(pb, Vector2i(-1, 0), 2))
			if _status_lbl != null:
				_status_lbl.text = "Thử nghiệm: Đặt bóng nước."
		"bubble":
			if pb.is_trapped_in_bubble:
				pb.enqueue_action(ShopActionBomberRelease.new(pb))
				if _status_lbl != null:
					_status_lbl.text = "Thử nghiệm: Dùng Kim giải thoát!"
			else:
				pb.enqueue_action(ShopActionBomberLocked.new(pb))
				if _status_lbl != null:
					_status_lbl.text = "Thử nghiệm: Bị nhốt trong bóng nước."
		"shield":
			pb.enqueue_action(ShopActionBomberUseSpecialItem.new(pb, shop_stage_sim.context, AssetEnums.EItemCode.ITEM_SHIELD))
			pb.enqueue_action(ShopActionBomberUseShield.new(pb))
			if _status_lbl != null:
				_status_lbl.text = "Thử nghiệm: Kích hoạt Khiên bảo vệ."
		"spring":
			pb.enqueue_action(ShopActionBomberUseSpring.new(pb, Vector2i(1, 0), GameplayEnums.EDirection.DIR_DOWN))
			pb.enqueue_action(ShopActionBomberUseScanner.new(pb))
			if _status_lbl != null:
				_status_lbl.text = "Thử nghiệm: Nhảy Lò Xo & Quét Radar."


func _sync_panel_transparency() -> void:
	if has_bg_sprite:
		if _top_panel != null:
			var sb_top := StyleBoxEmpty.new()
			sb_top.content_margin_left = 8.0
			sb_top.content_margin_right = 8.0
			sb_top.content_margin_top = 4.0
			sb_top.content_margin_bottom = 4.0
			_top_panel.add_theme_stylebox_override("panel", sb_top)
		for outer_p: PanelContainer in [_left_panel, _right_panel]:
			if outer_p != null:
				var sb_out := StyleBoxEmpty.new()
				sb_out.content_margin_left = 8.0
				sb_out.content_margin_right = 8.0
				sb_out.content_margin_top = 6.0
				sb_out.content_margin_bottom = 6.0
				outer_p.add_theme_stylebox_override("panel", sb_out)
		for inner_p: PanelContainer in [_grid_panel, _av_frame, _info_box]:
			if inner_p != null:
				inner_p.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.92, 0.97, 1.0, 0.34), Color(0.32, 0.68, 0.98, 0.55), 8, 1, 6, 6, 0))
	else:
		for outer_p2: PanelContainer in [_top_panel, _left_panel, _right_panel]:
			if outer_p2 != null:
				CAOrigUI.style_dialog_panel(outer_p2)
		for inner_p2: PanelContainer in [_grid_panel, _av_frame, _info_box]:
			if inner_p2 != null:
				CAOrigUI.style_inner_panel(inner_p2)


func refresh_balances() -> void:
	var lucci: int = 5000
	var cash: int = 0
	if ctx != null and ctx.item_inventory != null:
		lucci = ctx.item_inventory.lucci_balance
		cash = ctx.item_inventory.cash_balance
	if _lucci_lbl != null:
		_lucci_lbl.text = "%d L" % lucci
	if _cash_lbl != null:
		_cash_lbl.text = "%d C" % cash


func rebuild_catalog_view() -> void:
	filtered_items.clear()
	var kw: String = search_keyword.strip_edges().to_lower()
	if ctx != null:
		for si: ShopItem in ctx.shop_catalog:
			if active_category >= 0 and si.category != active_category:
				continue
			if not kw.is_empty():
				var nm: String = si.item_name.to_lower()
				var code: String = si.item_code.to_lower()
				if not nm.contains(kw) and not code.contains(kw):
					continue
			filtered_items.append(si)

	if _paginator != null:
		current_page = _paginator.set_pagination(current_page, filtered_items.size(), ITEMS_PER_PAGE, "món")
	else:
		var total_pages: int = maxi(1, int(ceil(float(filtered_items.size()) / float(ITEMS_PER_PAGE))))
		current_page = clampi(current_page, 0, total_pages - 1)
	_render_grid_page()


func _render_grid_page() -> void:
	if _grid_box == null:
		return
	for ch: Node in _grid_box.get_children():
		ch.queue_free()

	var start_idx: int = current_page * ITEMS_PER_PAGE
	var end_idx: int = mini(filtered_items.size(), start_idx + ITEMS_PER_PAGE)
	for i in range(start_idx, end_idx):
		var si: ShopItem = filtered_items[i]
		_grid_box.add_child(_make_item_card(si))

	if end_idx == start_idx:
		var empty_lbl := CACtrlLabel.new(0, "Không có vật phẩm nào phù hợp bộ lọc.")
		empty_lbl.apply_body_style(12, CAOrigUI.COL_TEXT_NAVY, true)
		_grid_box.add_child(empty_lbl)


func _make_item_card(si: ShopItem) -> Control:
	var is_sel: bool = selected_item != null and selected_item.shop_id == si.shop_id
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(114.0, 146.0)
	card.add_theme_stylebox_override(
		"panel",
		CAOrigUI.make_box(
			Color(1.0, 0.96, 0.80, 0.96) if is_sel else Color(0.92, 0.96, 1.0, 0.90),
			Color(1.0, 0.72, 0.10) if is_sel else Color(0.36, 0.66, 0.96),
			8, 2, 5, 5, 1
		)
	)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 2)
	card.add_child(vb)

	var badge_str: String = ""
	var badge_sprite: String = ""
	if si.sale_percent > 0:
		badge_str = "-%d%%" % si.sale_percent
		badge_sprite = "Shop/S_Icon_Discount50_1"
	elif si.is_hot:
		badge_str = "HOT"
		badge_sprite = "Shop/S_IcoHot"
	elif si.is_new:
		badge_str = "NEW"
		badge_sprite = "Shop/S_IcoNew"
	elif not si.badge.is_empty():
		badge_str = si.badge
		badge_sprite = "Shop/S_Icon_Event"

	var top_hb := HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 3)
	vb.add_child(top_hb)

	if img_lib != null and not badge_sprite.is_empty():
		var b_img := CACtrlImage.new(0, Vector2.ZERO, Vector2(24.0, 14.0))
		b_img.keep_aspect = true
		b_img.bind_sprite(img_lib, [badge_sprite], Vector2.ZERO, false, Vector2(24.0, 14.0), false)
		top_hb.add_child(b_img)

	var top_lbl := CACtrlLabel.new(0, badge_str if not badge_str.is_empty() else si.get_currency_label())
	top_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	top_lbl.apply_body_style(9, Color(0.86, 0.22, 0.14) if not badge_str.is_empty() else Color(0.18, 0.42, 0.74))
	top_hb.add_child(top_lbl)

	var slot := CACtrlSlotLayout.new(si.shop_id, Vector2(44.0, 44.0))
	slot.icon_renderer = icon_renderer
	slot.set_slot_item(si.item_id, maxi(1, si.stack_count), si.icon_png_path)
	slot.selected = is_sel
	slot.slot_clicked.connect(func(_s: int, _id: int) -> void: _select_shop_item(si))
	var slot_center := CenterContainer.new()
	slot_center.add_child(slot)
	vb.add_child(slot_center)

	var name_lbl := CACtrlLabel.new(0, si.item_name)
	name_lbl.clip_text = true
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.apply_body_style(11, CAOrigUI.COL_TEXT_NAVY)
	vb.add_child(name_lbl)

	var price_lbl := CACtrlLabel.new(0, "%d %s" % [si.get_final_price(), si.get_currency_label()])
	price_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	price_lbl.apply_body_style(10, Color(0.10, 0.48, 0.18) if si.currency_type == ShopItem.CURRENCY_LUCCI else Color(0.68, 0.22, 0.74))
	vb.add_child(price_lbl)

	var btn_try := CACtrlButton.new(CMD_CARD_SELECT, Vector2.ZERO)
	btn_try.click_sound_wave = "Bt_c_Pop"
	btn_try.bind_sprite(null, [], Vector2.ZERO, "Thử / Chọn", Vector2(100.0, 22.0), "gold" if is_sel else "blue", false)
	btn_try.pressed.connect(func() -> void: _select_shop_item(si))
	vb.add_child(btn_try)

	return card


func _select_shop_item(si: ShopItem) -> void:
	selected_item = si
	preview_cosmetic_name = si.item_name
	if _preview_item_img != null and img_lib != null:
		_preview_item_img.keep_aspect = true
		var icon_cands: Array = []
		if not si.icon_png_path.is_empty():
			icon_cands.append(si.icon_png_path)
		icon_cands.append("Shop/S_ItemBack")
		_preview_item_img.bind_sprite(img_lib, icon_cands, Vector2.ZERO, false, Vector2(44.0, 44.0), false)
	if _preview_info_lbl != null:
		var dur: String = "Vĩnh viễn" if si.duration_days < 0 else ("%d ngày" % si.duration_days)
		_preview_info_lbl.text = "%s\nGiá: %d %s (%s)\nSố lượng: x%d | %s" % [
			si.item_name,
			si.get_final_price(),
			si.get_currency_label(),
			dur,
			maxi(1, si.stack_count),
			si.get_compat_label(),
		]
	if ctx != null:
		var preview_ld: Dictionary = CosmeticRegistry.apply_preview_item_to_loadout(
			ctx.get_active_cosmetic_loadout(),
			si.item_id,
			ctx.selected_character_id
		)
		if _preview_avatar != null:
			_preview_avatar.bind_context(img_lib, null, ctx.selected_character_id, preview_ld)
		if shop_stage_sim != null and shop_stage_sim.play_wnd != null and shop_stage_sim.play_wnd.preview_bomber != null:
			var pb: GOShopBomber = shop_stage_sim.play_wnd.preview_bomber
			pb.apply_cosmetic_loadout(preview_ld)
			var code_low: String = si.item_code.to_lower()
			if si.equip_slot == CosmeticRegistry.SLOT_BOMB:
				pb.enqueue_action(ShopActionSetBomb.new(pb, Vector2i(-1, 0), 2))
			elif si.equip_slot == CosmeticRegistry.SLOT_MOTION_BLUR:
				pb.preview_state = GameplayEnums.EBomberState.BOMBER_WALK
			elif "shield" in code_low:
				pb.enqueue_action(ShopActionBomberUseShield.new(pb))
			elif "needle" in code_low:
				pb.enqueue_action(ShopActionBomberLocked.new(pb))
				pb.enqueue_action(ShopActionBomberRelease.new(pb))
			elif "spring" in code_low:
				pb.enqueue_action(ShopActionBomberUseSpring.new(pb, Vector2i(1, 0), GameplayEnums.EDirection.DIR_DOWN))
			elif "scanner" in code_low:
				pb.enqueue_action(ShopActionBomberUseScanner.new(pb))
	if ctx != null and si.equip_slot == CosmeticRegistry.SLOT_FLAG:
		ctx.emit_flag_fanfare(CosmeticRegistry.get_spec(si.item_id), ctx.selected_character_id, true)
	if _status_lbl != null:
		_status_lbl.text = "Đang xem thử: %s" % si.item_name
	_render_grid_page()


func _build_ui() -> void:
	# Top Header Bar matching CShopStageNew top strip (x=12..518, y=8..54)
	_top_panel = PanelContainer.new()
	_top_panel.position = Vector2(12.0, 8.0)
	_top_panel.size = Vector2(506.0, 44.0)
	CAOrigUI.style_dialog_panel(_top_panel)
	add_child(_top_panel)

	var thb := HBoxContainer.new()
	thb.add_theme_constant_override("separation", 6)
	_top_panel.add_child(thb)

	var title := CACtrlLabel.new(0, "CỬA HÀNG BOOM ONLINE")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.apply_outline_style(14, Color(1.0, 0.94, 0.36), Color(0.02, 0.16, 0.42), 2)
	thb.add_child(title)

	var s_lbl := CACtrlLabel.new(0, "Tìm:")
	s_lbl.apply_outline_style(11, Color(0.92, 0.98, 1.0), Color(0.02, 0.16, 0.42), 2)
	thb.add_child(s_lbl)

	_search_edit = CACtrlEdit.new(9021, 32, false)
	_search_edit.placeholder_text = "Tên / mã vật phẩm..."
	_search_edit.custom_minimum_size = Vector2(168.0, 26.0)
	_search_edit.apply_orig_style(false, 11)
	_search_edit.text_changed.connect(func(t: String) -> void:
		search_keyword = t
		current_page = 0
		rebuild_catalog_view()
	)
	thb.add_child(_search_edit)

	_btn_search = CACtrlButton.new(CMD_SEARCH_APPLY, Vector2.ZERO)
	_btn_search.click_sound_wave = "Bt_c_Pop"
	_btn_search.bind_sprite(null, [], Vector2.ZERO, "Tìm", Vector2(54.0, 26.0), "blue", false)
	_btn_search.command_triggered.connect(_on_command)
	thb.add_child(_btn_search)

	# Left Catalog Grid Area (CShopStageNew x=12..518, y=56..522)
	_left_panel = PanelContainer.new()
	_left_panel.position = Vector2(12.0, 56.0)
	_left_panel.size = Vector2(506.0, 466.0)
	CAOrigUI.style_dialog_panel(_left_panel)
	add_child(_left_panel)

	var lvb_cat := VBoxContainer.new()
	lvb_cat.add_theme_constant_override("separation", 6)
	_left_panel.add_child(lvb_cat)

	_cat_tabs = CACtrlTab.new(9020, Vector2.ZERO, Vector2(490.0, 28.0))
	_cat_tabs.default_tab_size = Vector2(78.0, 26.0)
	_cat_tabs.add_tab("Tất cả")
	_cat_tabs.add_tab("Tiêu hao")
	_cat_tabs.add_tab("Trang phục")
	_cat_tabs.add_tab("Thú cưng")
	_cat_tabs.add_tab("Trang bị")
	_cat_tabs.add_tab("Trang trí")
	_cat_tabs.tab_selected.connect(_on_cat_tab_selected)
	lvb_cat.add_child(_cat_tabs)

	_grid_panel = PanelContainer.new()
	_grid_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(_grid_panel)
	lvb_cat.add_child(_grid_panel)

	_grid_box = GridContainer.new()
	_grid_box.columns = 4
	_grid_box.add_theme_constant_override("h_separation", 6)
	_grid_box.add_theme_constant_override("v_separation", 6)
	_grid_panel.add_child(_grid_box)

	_paginator = CACtrlPaginator.new(9025, CACtrlPaginator.EPaginatorMode.MODE_COMPACT, Vector2.ZERO, Vector2(0.0, 28.0))
	_paginator.set_compact_style(Vector2(86.0, 26.0), 12, "blue", Color(1.0, 0.96, 0.80), false)
	_paginator.page_changed.connect(func(page_idx: int) -> void:
		current_page = page_idx
		_render_grid_page()
	)
	lvb_cat.add_child(_paginator)

	_status_lbl = CACtrlLabel.new(0, "Sẵn sàng mua sắm.")
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_lbl.apply_outline_style(11, Color(0.92, 0.98, 1.0), Color(0.03, 0.14, 0.36), 2, HORIZONTAL_ALIGNMENT_CENTER)
	lvb_cat.add_child(_status_lbl)

	# Right Avatar Preview & Checkout Pane (CPreviewAssist / CPortraitWnd x=526..788, y=8..522)
	_right_panel = PanelContainer.new()
	_right_panel.position = Vector2(526.0, 8.0)
	_right_panel.size = Vector2(262.0, 514.0)
	CAOrigUI.style_dialog_panel(_right_panel)
	add_child(_right_panel)

	var rvb := VBoxContainer.new()
	rvb.add_theme_constant_override("separation", 6)
	_right_panel.add_child(rvb)

	var nav_row := HBoxContainer.new()
	nav_row.add_theme_constant_override("separation", 4)
	rvb.add_child(nav_row)

	_btn_inven = CACtrlButton.new(CMD_OPEN_INVEN, Vector2.ZERO)
	_btn_inven.click_sound_wave = "Bt_c_Pop"
	_btn_inven.bind_sprite(null, [], Vector2.ZERO, "Kho đồ", Vector2(62.0, 26.0), "green", false)
	_btn_inven.command_triggered.connect(_on_command)
	nav_row.add_child(_btn_inven)

	_btn_sp = CACtrlButton.new(CMD_OPEN_SPECIAL, Vector2.ZERO)
	_btn_sp.click_sound_wave = "Bt_c_Pop"
	_btn_sp.bind_sprite(null, [], Vector2.ZERO, "Chợ ĐB", Vector2(60.0, 26.0), "blue", false)
	_btn_sp.command_triggered.connect(_on_command)
	nav_row.add_child(_btn_sp)

	_btn_pet = CACtrlButton.new(CMD_OPEN_PET, Vector2.ZERO)
	_btn_pet.click_sound_wave = "Bt_c_Pop"
	_btn_pet.bind_sprite(null, [], Vector2.ZERO, "Thú cưng", Vector2(64.0, 26.0), "blue", false)
	_btn_pet.command_triggered.connect(_on_command)
	nav_row.add_child(_btn_pet)

	_btn_back = CACtrlButton.new(CMD_BACK, Vector2.ZERO)
	_btn_back.click_sound_wave = "Bt_c_Out"
	_btn_back.bind_sprite(null, [], Vector2.ZERO, "Thoát", Vector2(54.0, 26.0), "red", false)
	_btn_back.command_triggered.connect(_on_command)
	nav_row.add_child(_btn_back)

	var prev_title := CACtrlLabel.new(0, "XEM THỬ NHÂN VẬT")
	prev_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prev_title.apply_outline_style(12, Color(1.0, 0.94, 0.56), Color(0.03, 0.14, 0.36), 2, HORIZONTAL_ALIGNMENT_CENTER)
	rvb.add_child(prev_title)

	_av_frame = PanelContainer.new()
	_av_frame.custom_minimum_size = Vector2(240.0, 152.0)
	CAOrigUI.style_inner_panel(_av_frame)
	rvb.add_child(_av_frame)

	var av_hbox := HBoxContainer.new()
	av_hbox.add_theme_constant_override("separation", 6)
	_av_frame.add_child(av_hbox)

	_preview_avatar = CAAvatarRenderer.new(CAAvatarRenderer.EContextMode.MODE_MY_INFO, Vector2(118.0, 142.0))
	av_hbox.add_child(_preview_avatar)

	var stage_box := Control.new()
	stage_box.custom_minimum_size = Vector2(104.0, 142.0)
	stage_box.clip_contents = true
	av_hbox.add_child(stage_box)

	_preview_bomb_drawer = Node2D.new()
	_preview_bomb_drawer.position = Vector2(52.0, 98.0)
	_preview_bomb_drawer.draw.connect(_draw_shop_preview_bombs)
	stage_box.add_child(_preview_bomb_drawer)

	_preview_bomber_view = GOBomberView.new()
	_preview_bomber_view.position = Vector2(32.0, 114.0)
	stage_box.add_child(_preview_bomber_view)

	var act_row := HBoxContainer.new()
	act_row.add_theme_constant_override("separation", 4)
	rvb.add_child(act_row)

	_btn_act_bomb = CACtrlButton.new(0, Vector2.ZERO)
	_btn_act_bomb.bind_sprite(null, [], Vector2.ZERO, "Đặt bóng", Vector2(58.0, 22.0), "blue", false)
	_btn_act_bomb.pressed.connect(func() -> void: _trigger_shop_preview_action("bomb"))
	act_row.add_child(_btn_act_bomb)

	_btn_act_bubble = CACtrlButton.new(0, Vector2.ZERO)
	_btn_act_bubble.bind_sprite(null, [], Vector2.ZERO, "Nhốt/Kim", Vector2(58.0, 22.0), "blue", false)
	_btn_act_bubble.pressed.connect(func() -> void: _trigger_shop_preview_action("bubble"))
	act_row.add_child(_btn_act_bubble)

	_btn_act_shield = CACtrlButton.new(0, Vector2.ZERO)
	_btn_act_shield.bind_sprite(null, [], Vector2.ZERO, "Khiên", Vector2(54.0, 22.0), "green", false)
	_btn_act_shield.pressed.connect(func() -> void: _trigger_shop_preview_action("shield"))
	act_row.add_child(_btn_act_shield)

	_btn_act_spring = CACtrlButton.new(0, Vector2.ZERO)
	_btn_act_spring.bind_sprite(null, [], Vector2.ZERO, "Nhảy/Quét", Vector2(62.0, 22.0), "gold", false)
	_btn_act_spring.pressed.connect(func() -> void: _trigger_shop_preview_action("spring"))
	act_row.add_child(_btn_act_spring)

	var bal_row := HBoxContainer.new()
	bal_row.add_theme_constant_override("separation", 6)
	rvb.add_child(bal_row)

	_lucci_icon = CACtrlImage.new(0, Vector2.ZERO, Vector2(18.0, 18.0))
	bal_row.add_child(_lucci_icon)
	_lucci_lbl = CACtrlLabel.new(0, "5000 L")
	_lucci_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lucci_lbl.apply_outline_style(12, Color(1.0, 0.92, 0.36), Color(0.03, 0.14, 0.36), 2)
	bal_row.add_child(_lucci_lbl)

	_cash_icon = CACtrlImage.new(0, Vector2.ZERO, Vector2(18.0, 18.0))
	bal_row.add_child(_cash_icon)
	_cash_lbl = CACtrlLabel.new(0, "0 C")
	_cash_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cash_lbl.apply_outline_style(12, Color(0.74, 0.96, 1.0), Color(0.03, 0.14, 0.36), 2, HORIZONTAL_ALIGNMENT_RIGHT)
	bal_row.add_child(_cash_lbl)

	_info_box = PanelContainer.new()
	_info_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(_info_box)
	rvb.add_child(_info_box)

	var info_hb := HBoxContainer.new()
	info_hb.add_theme_constant_override("separation", 6)
	_info_box.add_child(info_hb)

	_preview_item_img = CACtrlImage.new(0, Vector2.ZERO, Vector2(44.0, 44.0))
	_preview_item_img.fallback_fill = Color(0.84, 0.93, 1.0, 0.45)
	_preview_item_img.fallback_border = Color(0.32, 0.64, 0.94, 0.70)
	info_hb.add_child(_preview_item_img)

	_preview_info_lbl = CACtrlLabel.new(0, "Chọn vật phẩm bên trái để xem chi tiết, mặc thử hoặc mua.")
	_preview_info_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_preview_info_lbl.apply_body_style(11, CAOrigUI.COL_TEXT_NAVY, true)
	info_hb.add_child(_preview_info_lbl)

	_btn_buy = CACtrlButton.new(CMD_BUY_SELECTED, Vector2.ZERO)
	_btn_buy.click_sound_wave = "Bt_c_Buy"
	_btn_buy.bind_sprite(null, [], Vector2.ZERO, "MUA VẬT PHẨM", Vector2(236.0, 32.0), "gold", false)
	_btn_buy.command_triggered.connect(_on_command)
	rvb.add_child(_btn_buy)

	var sub_row := HBoxContainer.new()
	sub_row.add_theme_constant_override("separation", 6)
	rvb.add_child(sub_row)

	_btn_gift = CACtrlButton.new(CMD_GIFT_SELECTED, Vector2.ZERO)
	_btn_gift.click_sound_wave = "Bt_c_Buy"
	_btn_gift.bind_sprite(null, [], Vector2.ZERO, "Tặng quà", Vector2(115.0, 28.0), "blue", false)
	_btn_gift.command_triggered.connect(_on_command)
	sub_row.add_child(_btn_gift)

	_btn_rent = CACtrlButton.new(CMD_RENT_SELECTED, Vector2.ZERO)
	_btn_rent.click_sound_wave = "Bt_c_Buy"
	_btn_rent.bind_sprite(null, [], Vector2.ZERO, "Thuê nhanh", Vector2(115.0, 28.0), "green", false)
	_btn_rent.command_triggered.connect(_on_command)
	sub_row.add_child(_btn_rent)

	_btn_reset = CACtrlButton.new(CMD_TRY_RESET, Vector2.ZERO)
	_btn_reset.click_sound_wave = "Bt_c_Cancle"
	_btn_reset.bind_sprite(null, [], Vector2.ZERO, "Đặt lại mặc thử", Vector2(236.0, 26.0), "blue", false)
	_btn_reset.command_triggered.connect(_on_command)
	rvb.add_child(_btn_reset)

	# Bottom Global Navigation Bar (reusable CACtrlGlobalBar)
	_global_bar = CACtrlGlobalBar.new("shop")
	_global_bar.action_triggered.connect(_on_global_bar_action)
	add_child(_global_bar)


func _on_cat_tab_selected(tab_idx: int) -> void:
	match tab_idx:
		0:
			active_category = -1
		1:
			active_category = UserItem.CATEGORY_CONSUME
		2:
			active_category = UserItem.CATEGORY_AVATAR
		3:
			active_category = UserItem.CATEGORY_PET
		4:
			active_category = UserItem.CATEGORY_EQUIP
		_:
			active_category = UserItem.CATEGORY_DECO
	current_page = 0
	rebuild_catalog_view()


func _on_global_bar_action(action_key: String) -> void:
	match action_key:
		"option":
			feature_dialog_requested.emit("option")
		"back", "exit":
			back_to_lobby_requested.emit()
		"market":
			open_special_shop_requested.emit()
		"quest":
			feature_dialog_requested.emit("quest")
		"profile":
			feature_dialog_requested.emit("profile")
		"guild":
			feature_dialog_requested.emit("guild")
		"myitem":
			open_inventory_requested.emit()
		"guide":
			feature_dialog_requested.emit("guide")
		"messenger":
			feature_dialog_requested.emit("social")


func _on_command(cid: int) -> void:
	match cid:
		CMD_BACK:
			back_to_lobby_requested.emit()
		CMD_OPEN_INVEN:
			open_inventory_requested.emit()
		CMD_OPEN_SPECIAL:
			open_special_shop_requested.emit()
		CMD_OPEN_PET:
			open_pet_window_requested.emit()
		CMD_SEARCH_APPLY:
			if _search_edit != null:
				search_keyword = _search_edit.text
			current_page = 0
			rebuild_catalog_view()
		CMD_TRY_RESET:
			selected_item = null
			preview_cosmetic_name = "Mặc định"
			if _preview_item_img != null:
				_preview_item_img.bind_image(null)
			if ctx != null:
				var base_ld: Dictionary = ctx.get_active_cosmetic_loadout()
				if _preview_avatar != null:
					_preview_avatar.bind_context(img_lib, null, ctx.selected_character_id, base_ld)
				if shop_stage_sim != null and shop_stage_sim.play_wnd != null and shop_stage_sim.play_wnd.preview_bomber != null:
					shop_stage_sim.play_wnd.preview_bomber.reset_preview()
					shop_stage_sim.play_wnd.preview_bomber.apply_cosmetic_loadout(base_ld)
			if _preview_info_lbl != null:
				_preview_info_lbl.text = "Đã đặt lại trang phục mặc định."
			_render_grid_page()
		CMD_BUY_SELECTED:
			if selected_item != null:
				buy_item_requested.emit(selected_item)
			elif _status_lbl != null:
				_status_lbl.text = "Vui lòng chọn một vật phẩm trước khi mua."
		CMD_GIFT_SELECTED:
			if selected_item != null:
				gift_item_requested.emit(selected_item)
			elif _status_lbl != null:
				_status_lbl.text = "Vui lòng chọn vật phẩm cần tặng."
		CMD_RENT_SELECTED:
			if selected_item != null:
				rent_item_requested.emit(selected_item)
			elif _status_lbl != null:
				_status_lbl.text = "Vui lòng chọn vật phẩm cần thuê."
