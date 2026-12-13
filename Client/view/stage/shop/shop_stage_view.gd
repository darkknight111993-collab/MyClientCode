# @orig_class: CShopStageNew, CShopContext, CShopItemMan, CShopPlayItemMan, CShopPlayMap, CShopPlayWnd, CShopAction, CShopActionMapInsert, CShopActionMapRemove, CShopActionWait, CShopConnectionMan, CShopOrderMan, CShopSearchInfo, CShopTypeDlg, CPreviewAssist, CPortraitWnd, ShopItem
# @port_phase: P4_SHOP_ECONOMY
class_name ShopStageView
extends CAStageBaseView

# Authentic 800x600 Crazy Arcade Shop Stage View mirroring:
#   - CShopStageNew + CShopContext / CShopItemMan / CShopOrderMan / CShopSearchInfo / CShopTypeDlg
#   - CPreviewAssist / CPortraitWnd (live character avatar try-on & bomb preview)
#   - CShopPlayWnd / CShopPlayMap / CShopAction* (interactive preview playground)
#   - Binds live to ctx.shop_catalog, ctx.item_inventory, and ctx.lucci_display.

signal buy_item_requested(shop_item: ShopItem)
signal gift_item_requested(shop_item: ShopItem)
signal rent_item_requested(shop_item: ShopItem)
signal open_inventory_requested
signal open_special_shop_requested
signal open_pet_window_requested
signal back_to_lobby_requested

const CMD_BACK: int = 9001
const CMD_OPEN_INVEN: int = 9002
const CMD_OPEN_SPECIAL: int = 9003
const CMD_OPEN_PET: int = 9004
const CMD_PREV_PAGE: int = 9005
const CMD_NEXT_PAGE: int = 9006
const CMD_TRY_RESET: int = 9007
const CMD_BUY_SELECTED: int = 9008
const CMD_GIFT_SELECTED: int = 9009
const CMD_RENT_SELECTED: int = 9010

const ITEMS_PER_PAGE: int = 8

var active_category: int = -1 # -1 = All, else UserItem.CATEGORY_*
var search_keyword: String = ""
var current_page: int = 0
var filtered_items: Array[ShopItem] = []
var selected_item: ShopItem = null
var preview_cosmetic_name: String = "Mặc định"

var _cat_tabs: CACtrlTab = null
var _search_edit: CACtrlEdit = null
var _grid_box: GridContainer = null
var _page_lbl: Label = null
var _lucci_lbl: Label = null
var _cash_lbl: Label = null
var _preview_avatar: CAAvatarRenderer = null
var _preview_info_lbl: Label = null
var _status_lbl: Label = null
var _btn_buy: CACtrlButton = null
var _btn_gift: CACtrlButton = null
var _btn_rent: CACtrlButton = null
var _btn_inven: CACtrlButton = null
var _btn_sp: CACtrlButton = null
var _btn_pet: CACtrlButton = null
var _btn_back: CACtrlButton = null
var _btn_reset: CACtrlButton = null


func _init() -> void:
	super._init("ShopStage")
	_build_ui()
	command_received.connect(_on_command)


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib, p_win_man: CAWindowManagerView = null) -> void:
	bind_stage_services(p_ctx, p_img_lib, p_win_man)
	load_stage_background(CAUISkinRegistry.get_stage_backgrounds("shop"))
	if img_lib != null:
		CAUISkinRegistry.bind_button(_btn_inven, img_lib, "shop_inven", "Kho đồ", Vector2(78.0, 28.0), "green")
		CAUISkinRegistry.bind_button(_btn_sp, img_lib, "shop_special", "Chợ ĐB", Vector2(76.0, 28.0), "blue")
		CAUISkinRegistry.bind_button(_btn_pet, img_lib, "shop_pet", "Thú cưng", Vector2(78.0, 28.0), "blue")
		CAUISkinRegistry.bind_button(_btn_back, img_lib, "shop_back", "Quay lại", Vector2(78.0, 28.0), "red")
		CAUISkinRegistry.bind_button(_btn_buy, img_lib, "shop_buy", "MUA VẬT PHẨM", Vector2(200.0, 32.0), "gold")
		CAUISkinRegistry.bind_button(_btn_gift, img_lib, "shop_gift", "Tặng quà", Vector2(96.0, 28.0), "blue")
		CAUISkinRegistry.bind_button(_btn_rent, img_lib, "shop_rent", "Thuê nhanh", Vector2(96.0, 28.0), "green")
		CAUISkinRegistry.bind_button(_btn_reset, img_lib, "shop_reset", "Đặt lại mặc thử", Vector2(200.0, 26.0), "blue")
		CAUISkinRegistry.bind_tree_buttons(self, img_lib, {
			CMD_PREV_PAGE: "nav_prev",
			CMD_NEXT_PAGE: "nav_next",
		})
	if ctx != null:
		ctx.ensure_manifest_and_events_loaded()
		ctx.ensure_shop_catalog_loaded()
		ctx.hydrate_manifest_catalog()
		if _preview_avatar != null:
			_preview_avatar.bind_context(img_lib, null, ctx.selected_character_id, ctx.get_active_cosmetic_loadout())
	refresh_balances()
	rebuild_catalog_view()


func refresh_balances() -> void:
	var lucci: int = 5000
	var cash: int = 0
	if ctx != null and ctx.item_inventory != null:
		lucci = ctx.item_inventory.lucci_balance
		cash = ctx.item_inventory.cash_balance
	if _lucci_lbl != null:
		_lucci_lbl.text = "Lucci: %d" % lucci
	if _cash_lbl != null:
		_cash_lbl.text = "Cash: %d" % cash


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

	var total_pages: int = maxi(1, int(ceil(float(filtered_items.size()) / float(ITEMS_PER_PAGE))))
	current_page = clampi(current_page, 0, total_pages - 1)
	if _page_lbl != null:
		_page_lbl.text = "Trang %d / %d (%d món)" % [current_page + 1, total_pages, filtered_items.size()]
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
		var empty_lbl := Label.new()
		empty_lbl.text = "Không có vật phẩm nào phù hợp bộ lọc."
		CAOrigUI.style_label_body(empty_lbl, 12, CAOrigUI.COL_TEXT_NAVY)
		_grid_box.add_child(empty_lbl)


func _make_item_card(si: ShopItem) -> Control:
	var is_sel: bool = selected_item != null and selected_item.shop_id == si.shop_id
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(124.0, 142.0)
	card.add_theme_stylebox_override(
		"panel",
		CAOrigUI.make_box(
			Color(1.0, 0.96, 0.80, 0.98) if is_sel else Color(0.92, 0.96, 1.0, 0.95),
			Color(1.0, 0.72, 0.10) if is_sel else Color(0.36, 0.66, 0.96),
			8, 2, 6, 6, 1
		)
	)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 3)
	card.add_child(vb)

	var badge_str: String = ""
	if si.sale_percent > 0:
		badge_str = "-%d%%" % si.sale_percent
	elif si.is_hot:
		badge_str = "HOT"
	elif si.is_new:
		badge_str = "NEW"
	elif not si.badge.is_empty():
		badge_str = si.badge

	var top_lbl := Label.new()
	top_lbl.text = badge_str if not badge_str.is_empty() else si.get_currency_label()
	top_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	CAOrigUI.style_label_body(top_lbl, 9, Color(0.86, 0.22, 0.14) if not badge_str.is_empty() else Color(0.18, 0.42, 0.74))
	vb.add_child(top_lbl)

	var slot := CACtrlSlotLayout.new(si.shop_id, Vector2(44.0, 44.0))
	slot.icon_renderer = icon_renderer
	slot.set_slot_item(si.item_id, maxi(1, si.stack_count), si.icon_png_path)
	slot.selected = is_sel
	slot.slot_clicked.connect(func(_s: int, _id: int) -> void: _select_shop_item(si))
	var slot_center := CenterContainer.new()
	slot_center.add_child(slot)
	vb.add_child(slot_center)

	var name_lbl := Label.new()
	name_lbl.text = si.item_name
	name_lbl.clip_text = true
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CAOrigUI.style_label_body(name_lbl, 11, CAOrigUI.COL_TEXT_NAVY)
	vb.add_child(name_lbl)

	var price_lbl := Label.new()
	price_lbl.text = "%d %s" % [si.get_final_price(), si.get_currency_label()]
	price_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CAOrigUI.style_label_body(price_lbl, 10, Color(0.10, 0.48, 0.18) if si.currency_type == ShopItem.CURRENCY_LUCCI else Color(0.68, 0.22, 0.74))
	vb.add_child(price_lbl)

	var btn_try := Button.new()
	btn_try.text = "Chọn / Thử"
	btn_try.add_theme_font_size_override("font_size", 10)
	CAOrigUI.style_button(btn_try, "gold" if is_sel else "blue")
	btn_try.pressed.connect(func() -> void: _select_shop_item(si))
	vb.add_child(btn_try)

	return card


func _select_shop_item(si: ShopItem) -> void:
	selected_item = si
	preview_cosmetic_name = si.item_name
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
	if _preview_avatar != null and ctx != null:
		var preview_ld: Dictionary = CosmeticRegistry.apply_preview_item_to_loadout(
			ctx.get_active_cosmetic_loadout(),
			si.item_id,
			ctx.selected_character_id
		)
		_preview_avatar.bind_context(img_lib, null, ctx.selected_character_id, preview_ld)
	if ctx != null and si.equip_slot == CosmeticRegistry.SLOT_FLAG:
		ctx.emit_flag_fanfare(CosmeticRegistry.get_spec(si.item_id), ctx.selected_character_id, true)
	if _status_lbl != null:
		_status_lbl.text = "Đang xem thử: %s" % si.item_name
	_render_grid_page()


func _build_ui() -> void:
	# Top header bar
	var top := PanelContainer.new()
	top.position = Vector2(12.0, 10.0)
	top.size = Vector2(776.0, 48.0)
	CAOrigUI.style_dialog_panel(top)
	add_child(top)

	var thb := HBoxContainer.new()
	thb.add_theme_constant_override("separation", 8)
	top.add_child(thb)

	var title := Label.new()
	title.text = "CỬA HÀNG BOOM ONLINE (CShopStageNew)"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_label_title(title, 15, Color(1.0, 0.94, 0.36))
	thb.add_child(title)

	_lucci_lbl = Label.new()
	_lucci_lbl.text = "Lucci: 5000"
	CAOrigUI.style_label_title(_lucci_lbl, 12, Color(1.0, 0.90, 0.34))
	thb.add_child(_lucci_lbl)

	_cash_lbl = Label.new()
	_cash_lbl.text = "Cash: 0"
	CAOrigUI.style_label_title(_cash_lbl, 12, Color(0.84, 0.96, 1.0))
	thb.add_child(_cash_lbl)

	_btn_inven = CACtrlButton.new(CMD_OPEN_INVEN, Vector2.ZERO)
	_btn_inven.click_sound_wave = "Bt_c_Pop"
	_btn_inven.bind_sprite(null, [], Vector2.ZERO, "Kho đồ", Vector2(78.0, 28.0), "green", false)
	_btn_inven.command_triggered.connect(_on_command)
	thb.add_child(_btn_inven)

	_btn_sp = CACtrlButton.new(CMD_OPEN_SPECIAL, Vector2.ZERO)
	_btn_sp.click_sound_wave = "Bt_c_Pop"
	_btn_sp.bind_sprite(null, [], Vector2.ZERO, "Chợ ĐB", Vector2(76.0, 28.0), "blue", false)
	_btn_sp.command_triggered.connect(_on_command)
	thb.add_child(_btn_sp)

	_btn_pet = CACtrlButton.new(CMD_OPEN_PET, Vector2.ZERO)
	_btn_pet.click_sound_wave = "Bt_c_Pop"
	_btn_pet.bind_sprite(null, [], Vector2.ZERO, "Thú cưng", Vector2(78.0, 28.0), "blue", false)
	_btn_pet.command_triggered.connect(_on_command)
	thb.add_child(_btn_pet)

	_btn_back = CACtrlButton.new(CMD_BACK, Vector2.ZERO)
	_btn_back.click_sound_wave = "Bt_c_Out"
	_btn_back.bind_sprite(null, [], Vector2.ZERO, "Quay lại", Vector2(78.0, 28.0), "red", false)
	_btn_back.command_triggered.connect(_on_command)
	thb.add_child(_btn_back)

	# Left Panel: Character Try-On Preview (CPreviewAssist / CPortraitWnd)
	var left := PanelContainer.new()
	left.position = Vector2(12.0, 66.0)
	left.size = Vector2(224.0, 522.0)
	CAOrigUI.style_dialog_panel(left)
	add_child(left)

	var lvb := VBoxContainer.new()
	lvb.add_theme_constant_override("separation", 8)
	left.add_child(lvb)

	var prev_title := Label.new()
	prev_title.text = "XEM THỬ NHÂN VẬT"
	prev_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CAOrigUI.style_label_title(prev_title, 13, Color(1.0, 0.94, 0.56))
	lvb.add_child(prev_title)

	var av_frame := PanelContainer.new()
	av_frame.custom_minimum_size = Vector2(200.0, 196.0)
	CAOrigUI.style_inner_panel(av_frame)
	lvb.add_child(av_frame)

	var av_center := CenterContainer.new()
	av_frame.add_child(av_center)

	_preview_avatar = CAAvatarRenderer.new(CAAvatarRenderer.EContextMode.MODE_MY_INFO, Vector2(140.0, 176.0))
	av_center.add_child(_preview_avatar)

	var info_box := PanelContainer.new()
	info_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(info_box)
	lvb.add_child(info_box)

	_preview_info_lbl = Label.new()
	_preview_info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_preview_info_lbl.text = "Chọn một vật phẩm bên phải để xem chi tiết, mặc thử hoặc mua."
	CAOrigUI.style_label_body(_preview_info_lbl, 11, CAOrigUI.COL_TEXT_NAVY)
	info_box.add_child(_preview_info_lbl)

	_btn_buy = CACtrlButton.new(CMD_BUY_SELECTED, Vector2.ZERO)
	_btn_buy.click_sound_wave = "Bt_c_Buy"
	_btn_buy.bind_sprite(null, [], Vector2.ZERO, "MUA VẬT PHẨM", Vector2(200.0, 32.0), "gold", false)
	_btn_buy.command_triggered.connect(_on_command)
	lvb.add_child(_btn_buy)

	var sub_row := HBoxContainer.new()
	sub_row.add_theme_constant_override("separation", 6)
	lvb.add_child(sub_row)

	_btn_gift = CACtrlButton.new(CMD_GIFT_SELECTED, Vector2.ZERO)
	_btn_gift.click_sound_wave = "Bt_c_Buy"
	_btn_gift.bind_sprite(null, [], Vector2.ZERO, "Tặng quà", Vector2(96.0, 28.0), "blue", false)
	_btn_gift.command_triggered.connect(_on_command)
	sub_row.add_child(_btn_gift)

	_btn_rent = CACtrlButton.new(CMD_RENT_SELECTED, Vector2.ZERO)
	_btn_rent.click_sound_wave = "Bt_c_Buy"
	_btn_rent.bind_sprite(null, [], Vector2.ZERO, "Thuê nhanh", Vector2(96.0, 28.0), "green", false)
	_btn_rent.command_triggered.connect(_on_command)
	sub_row.add_child(_btn_rent)

	_btn_reset = CACtrlButton.new(CMD_TRY_RESET, Vector2.ZERO)
	_btn_reset.click_sound_wave = "Bt_c_Cancle"
	_btn_reset.bind_sprite(null, [], Vector2.ZERO, "Đặt lại mặc thử", Vector2(200.0, 26.0), "blue", false)
	_btn_reset.command_triggered.connect(_on_command)
	lvb.add_child(_btn_reset)

	# Right Panel: Category Tabs + Search + Paginated 4x2 Catalog Grid
	var right := PanelContainer.new()
	right.position = Vector2(244.0, 66.0)
	right.size = Vector2(544.0, 522.0)
	CAOrigUI.style_dialog_panel(right)
	add_child(right)

	var rvb := VBoxContainer.new()
	rvb.add_theme_constant_override("separation", 8)
	right.add_child(rvb)

	_cat_tabs = CACtrlTab.new(9020, Vector2.ZERO, Vector2(520.0, 28.0))
	_cat_tabs.default_tab_size = Vector2(82.0, 26.0)
	_cat_tabs.add_tab("Tất cả")
	_cat_tabs.add_tab("Tiêu hao")
	_cat_tabs.add_tab("Trang phục")
	_cat_tabs.add_tab("Thú cưng")
	_cat_tabs.add_tab("Trang bị")
	_cat_tabs.add_tab("Trang trí")
	_cat_tabs.tab_selected.connect(_on_cat_tab_selected)
	rvb.add_child(_cat_tabs)

	var search_row := HBoxContainer.new()
	search_row.add_theme_constant_override("separation", 6)
	rvb.add_child(search_row)

	var s_lbl := Label.new()
	s_lbl.text = "Tìm nhanh:"
	CAOrigUI.style_label_body(s_lbl, 12, Color(0.92, 0.98, 1.0))
	search_row.add_child(s_lbl)

	_search_edit = CACtrlEdit.new(9021, 32, false)
	_search_edit.placeholder_text = "Nhập tên hoặc mã vật phẩm..."
	_search_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_search_edit.custom_minimum_size = Vector2(0.0, 26.0)
	_search_edit.apply_orig_style(false, 12)
	_search_edit.text_changed.connect(func(t: String) -> void:
		search_keyword = t
		current_page = 0
		rebuild_catalog_view()
	)
	search_row.add_child(_search_edit)

	var grid_panel := PanelContainer.new()
	grid_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(grid_panel)
	rvb.add_child(grid_panel)

	_grid_box = GridContainer.new()
	_grid_box.columns = 4
	_grid_box.add_theme_constant_override("h_separation", 6)
	_grid_box.add_theme_constant_override("v_separation", 6)
	grid_panel.add_child(_grid_box)

	var pager := HBoxContainer.new()
	pager.alignment = BoxContainer.ALIGNMENT_CENTER
	pager.add_theme_constant_override("separation", 10)
	rvb.add_child(pager)

	var btn_prev := CACtrlButton.new(CMD_PREV_PAGE, Vector2.ZERO)
	btn_prev.bind_sprite(null, [], Vector2.ZERO, "◀ Trước", Vector2(88.0, 26.0), "blue", false)
	btn_prev.command_triggered.connect(_on_command)
	pager.add_child(btn_prev)

	_page_lbl = Label.new()
	_page_lbl.text = "Trang 1 / 1"
	CAOrigUI.style_label_body(_page_lbl, 12, Color(1.0, 0.96, 0.80))
	pager.add_child(_page_lbl)

	var btn_next := CACtrlButton.new(CMD_NEXT_PAGE, Vector2.ZERO)
	btn_next.bind_sprite(null, [], Vector2.ZERO, "Sau ▶", Vector2(88.0, 26.0), "blue", false)
	btn_next.command_triggered.connect(_on_command)
	pager.add_child(btn_next)

	_status_lbl = Label.new()
	_status_lbl.text = "Sẵn sàng mua sắm."
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CAOrigUI.style_label_body(_status_lbl, 11, Color(0.86, 0.96, 1.0))
	rvb.add_child(_status_lbl)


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
		CMD_PREV_PAGE:
			if current_page > 0:
				current_page -= 1
				rebuild_catalog_view()
		CMD_NEXT_PAGE:
			var total_pages: int = maxi(1, int(ceil(float(filtered_items.size()) / float(ITEMS_PER_PAGE))))
			if current_page + 1 < total_pages:
				current_page += 1
				rebuild_catalog_view()
		CMD_TRY_RESET:
			selected_item = null
			preview_cosmetic_name = "Mặc định"
			if _preview_avatar != null and ctx != null:
				_preview_avatar.bind_context(img_lib, null, ctx.selected_character_id, ctx.get_active_cosmetic_loadout())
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
