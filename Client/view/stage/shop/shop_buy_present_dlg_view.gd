# @orig_class: CItemBuyDlg, CBuyItemListDlg, CShopItemPurchase, CShopPresentDlg, CPresentConfirmDlg, CPresentCPDlg, CPresentExpDlg, CShopRentDlg, CShopModifyDlg, CShopInventoryPopupDlg, CCashInventoryDlg, CTimeLimitShopDlg, CTimeLimitShopBuyDlg, COneClickGameShopPopup, CChangeLucciDlg
# @port_phase: P4_SHOP_ECONOMY
class_name ShopBuyPresentDlgView
extends CAUIPanel

# Unified Crazy Arcade Shop Transaction Dialog mirroring:
#   - CItemBuyDlg / CBuyItemListDlg / CShopItemPurchase / COneClickGameShopPopup
#   - CShopPresentDlg / CPresentConfirmDlg / CPresentCPDlg / CPresentExpDlg
#   - CShopRentDlg / CShopModifyDlg / CTimeLimitShopDlg / CTimeLimitShopBuyDlg

signal purchase_completed(shop_item: ShopItem, user_item: UserItem)
signal gift_sent(shop_item: ShopItem, recipient: String, message: String)
signal lucci_exchanged(cash_spent: int, lucci_gained: int)
signal dialog_closed

enum EShopDlgMode {
	MODE_BUY = 0,
	MODE_PRESENT = 1,
	MODE_RENT = 2,
	MODE_TIME_LIMIT = 3,
	MODE_CHANGE_LUCCI = 4,
}

const CMD_CONFIRM: int = 9101
const CMD_CANCEL: int = 9102

var ctx: AppContext = null
var img_lib: CAImageLib = null
var active_mode: int = EShopDlgMode.MODE_BUY
var current_item: ShopItem = null

var _inner_box: PanelContainer = null
var _title_lbl: CACtrlLabel = null
var _item_icon_img: CACtrlImage = null
var _preview_slot_view: CAGameSlotView = null
var _item_summary_lbl: CACtrlLabel = null
var _gift_box: VBoxContainer = null
var _edit_recipient: CACtrlEdit = null
var _edit_gift_msg: CACtrlEdit = null
var _rent_combo: CACtrlListCombo = null
var _rent_days: int = 7
var _status_lbl: CACtrlLabel = null
var _btn_ok: CACtrlButton = null
var _btn_cancel: CACtrlButton = null

var time_limit_sim: TimeLimitShopDlg = TimeLimitShopDlg.new()


func _init() -> void:
	super._init(9100, Vector2(180.0, 120.0), Vector2(440.0, 356.0))
	visible = false
	draw_fallback_frame = false
	_build_ui()
	command_received.connect(_on_command)


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib) -> void:
	ctx = p_ctx
	img_lib = p_img_lib
	if img_lib != null:
		var has_bg: bool = apply_dialog_bg_skin(img_lib, "shop_buy")
		_sync_inner_transparency(has_bg)
		CAUISkinRegistry.bind_tree_buttons(self, img_lib, {
			CMD_CONFIRM: "shop_buy",
			CMD_CANCEL: "common_cancel",
		})


func _sync_inner_transparency(has_orig_bg: bool) -> void:
	if _inner_box == null:
		return
	if has_orig_bg:
		_inner_box.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.94, 0.98, 1.0, 0.36), Color(0.32, 0.68, 0.98, 0.56), 8, 1, 8, 8, 0))
	else:
		CAOrigUI.style_inner_panel(_inner_box)


func open_for_item(shop_item: ShopItem, mode: int = EShopDlgMode.MODE_BUY) -> void:
	current_item = shop_item
	active_mode = mode
	_refresh_mode_ui()
	visible = true
	move_spring_to(Vector2(180.0, 120.0), Vector2(180.0, 92.0))


func open_lucci_exchange() -> void:
	current_item = null
	active_mode = EShopDlgMode.MODE_CHANGE_LUCCI
	_refresh_mode_ui()
	visible = true
	move_spring_to(Vector2(180.0, 120.0), Vector2(180.0, 92.0))


func close_dialog() -> void:
	visible = false
	dialog_closed.emit()


func _refresh_mode_ui() -> void:
	var is_gift: bool = active_mode == EShopDlgMode.MODE_PRESENT
	var is_rent: bool = active_mode == EShopDlgMode.MODE_RENT
	var is_exch: bool = active_mode == EShopDlgMode.MODE_CHANGE_LUCCI

	if img_lib != null:
		var bg_key: String = "shop_buy"
		if is_gift:
			bg_key = "shop_gift_dlg"
		elif is_rent:
			bg_key = "shop_rent_dlg"
		var has_bg: bool = apply_dialog_bg_skin(img_lib, bg_key)
		_sync_inner_transparency(has_bg)

	if _gift_box != null:
		_gift_box.visible = is_gift
	if _rent_combo != null:
		_rent_combo.visible = is_rent

	if _title_lbl != null:
		match active_mode:
			EShopDlgMode.MODE_PRESENT:
				_title_lbl.text = "TẶNG QUÀ BẠN BÈ (CShopPresentDlg)"
			EShopDlgMode.MODE_RENT:
				_title_lbl.text = "THUÊ VẬT PHẨM (CShopRentDlg)"
			EShopDlgMode.MODE_TIME_LIMIT:
				_title_lbl.text = "MUA GIỚI HẠN THỜI GIAN (CTimeLimitShopDlg)"
			EShopDlgMode.MODE_CHANGE_LUCCI:
				_title_lbl.text = "ĐỔI CASH SANG LUCCI (CChangeLucciDlg)"
			_:
				_title_lbl.text = "XÁC NHẬN MUA HÀNG (CItemBuyDlg)"

	if _item_icon_img != null and img_lib != null:
		_item_icon_img.keep_aspect = true
		if is_exch:
			_item_icon_img.bind_sprite(img_lib, ["Shop/S_BtLucci", "Shop/S_MoneyCount"], Vector2.ZERO, false, Vector2(48.0, 48.0), false)
		elif current_item != null:
			var icon_cands: Array = []
			if not current_item.icon_png_path.is_empty():
				icon_cands.append(current_item.icon_png_path)
			icon_cands.append("Shop/S_ItemBack")
			_item_icon_img.bind_sprite(img_lib, icon_cands, Vector2.ZERO, false, Vector2(48.0, 48.0), false)

	if _item_summary_lbl != null:
		if is_exch:
			var cur_cash: int = ctx.item_inventory.cash_balance if ctx != null and ctx.item_inventory != null else 0
			_item_summary_lbl.text = "Đổi 100 Cash -> 2.000 Lucci ngay lập tức.\nCash hiện có: %d Cash" % cur_cash
		elif current_item != null:
			var price: int = current_item.get_final_price()
			if is_rent:
				price = maxi(100, int(round(float(price) * 0.35)))
			_item_summary_lbl.text = "Vật phẩm: %s (x%d)\nTổng giá: %d %s\nThời hạn: %s" % [
				current_item.item_name,
				maxi(1, current_item.stack_count),
				price,
				current_item.get_currency_label(),
				("%d ngày (Thuê)" % _rent_days) if is_rent else ("Vĩnh viễn" if current_item.duration_days < 0 else ("%d ngày" % current_item.duration_days)),
			]
	if _status_lbl != null:
		_status_lbl.text = "Nhấn XÁC NHẬN để thực hiện giao dịch."
		_status_lbl.set_text_color(Color(0.14, 0.36, 0.68))

	_sync_time_limit_preview()


func _sync_time_limit_preview() -> void:
	if _preview_slot_view == null:
		return
	var is_exch: bool = active_mode == EShopDlgMode.MODE_CHANGE_LUCCI
	var is_wearable: bool = current_item != null and (
		current_item.category == UserItem.CATEGORY_AVATAR
		or current_item.category == UserItem.CATEGORY_EQUIP
		or current_item.category == UserItem.CATEGORY_DECO
		or active_mode == EShopDlgMode.MODE_TIME_LIMIT
	)
	_preview_slot_view.visible = (not is_exch) and is_wearable
	if not _preview_slot_view.visible or current_item == null:
		_preview_slot_view.stop_fanfare()
		return
	var cid: int = ctx.selected_character_id if ctx != null else 0
	var loadout: Dictionary = ctx.get_active_cosmetic_loadout().duplicate(true) if ctx != null else {}
	loadout = CosmeticRegistry.apply_preview_item_to_loadout(loadout, current_item.item_id, cid)
	var lv: int = ctx.user_dynamic_info.level if (ctx != null and ctx.user_dynamic_info != null) else 1
	_preview_slot_view.bind_slot(img_lib, null, cid, loadout, "", "shop", -1, lv)
	if time_limit_sim != null:
		var itype: int = 18 if current_item.equip_slot == CosmeticRegistry.SLOT_FLAG else (4 if current_item.item_code.begins_with("IDDeco") else 19)
		if active_mode == EShopDlgMode.MODE_TIME_LIMIT:
			time_limit_sim.set_offers([{"item_id": current_item.item_id, "name": current_item.item_name, "price": current_item.get_final_price()}], maxi(0, current_item.duration_days) * 86400)
		time_limit_sim.preview_offer(itype, cid, current_item.equip_slot, current_item.item_id)
	if current_item.equip_slot == CosmeticRegistry.SLOT_FLAG:
		_preview_slot_view.play_fanfare(maxi(1, current_item.item_id), 60, false)
	else:
		_preview_slot_view.stop_fanfare()


func _build_ui() -> void:
	var frame := PanelContainer.new()
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	CAOrigUI.style_dialog_panel(frame)
	add_child(frame)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	frame.add_child(vb)

	var hdr := CAOrigUI.make_dialog_header("GIAO DỊCH CỬA HÀNG", Callable(self, "close_dialog"))
	vb.add_child(hdr)

	_title_lbl = CACtrlLabel.new(0, "")
	_title_lbl.apply_title_style(13, Color(1.0, 0.94, 0.48), HORIZONTAL_ALIGNMENT_CENTER)
	vb.add_child(_title_lbl)

	_inner_box = PanelContainer.new()
	_inner_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(_inner_box)
	vb.add_child(_inner_box)

	var ivb := VBoxContainer.new()
	ivb.add_theme_constant_override("separation", 8)
	_inner_box.add_child(ivb)

	var top_item_hb := HBoxContainer.new()
	top_item_hb.add_theme_constant_override("separation", 10)
	ivb.add_child(top_item_hb)

	_item_icon_img = CACtrlImage.new(0, Vector2.ZERO, Vector2(48.0, 48.0))
	_item_icon_img.fallback_fill = Color(0.84, 0.94, 1.0, 0.50)
	_item_icon_img.fallback_border = Color(0.32, 0.66, 0.96, 0.85)
	top_item_hb.add_child(_item_icon_img)

	_preview_slot_view = CAGameSlotView.new("shop", false)
	_preview_slot_view.visible = false
	top_item_hb.add_child(_preview_slot_view)

	_item_summary_lbl = CACtrlLabel.new(0, "")
	_item_summary_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_item_summary_lbl.apply_body_style(12, CAOrigUI.COL_TEXT_NAVY, true)
	top_item_hb.add_child(_item_summary_lbl)

	_rent_combo = CACtrlListCombo.new(9110, CACtrlListCombo.EListMode.MODE_COMBOBOX, Vector2(360.0, 28.0))
	_rent_combo.add_entry("Thuê 7 ngày (35% giá)")
	_rent_combo.add_entry("Thuê 30 ngày (60% giá)")
	_rent_combo.select_entry(0)
	_rent_combo.item_selected.connect(func(idx: int, _t: String) -> void:
		_rent_days = 7 if idx == 0 else 30
		_refresh_mode_ui()
	)
	_rent_combo.visible = false
	ivb.add_child(_rent_combo)

	_gift_box = VBoxContainer.new()
	_gift_box.add_theme_constant_override("separation", 6)
	_gift_box.visible = false
	ivb.add_child(_gift_box)

	_edit_recipient = CACtrlEdit.new(9111, 24, false)
	_edit_recipient.placeholder_text = "Tên nhân vật nhận quà (vd: test02)..."
	_edit_recipient.custom_minimum_size = Vector2(0.0, 28.0)
	_edit_recipient.apply_orig_style(false, 12)
	_gift_box.add_child(_edit_recipient)

	_edit_gift_msg = CACtrlEdit.new(9112, 80, false)
	_edit_gift_msg.placeholder_text = "Lời nhắn tặng quà..."
	_edit_gift_msg.custom_minimum_size = Vector2(0.0, 28.0)
	_edit_gift_msg.apply_orig_style(false, 12)
	_gift_box.add_child(_edit_gift_msg)

	_status_lbl = CACtrlLabel.new(0, "")
	_status_lbl.apply_body_style(11, Color(0.14, 0.36, 0.68), true)
	ivb.add_child(_status_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 12)
	vb.add_child(btn_row)

	_btn_ok = CACtrlButton.new(CMD_CONFIRM, Vector2.ZERO)
	_btn_ok.bind_sprite(null, [], Vector2.ZERO, "XÁC NHẬN", Vector2(140.0, 32.0), "gold", false)
	_btn_ok.command_triggered.connect(_on_command)
	btn_row.add_child(_btn_ok)

	_btn_cancel = CACtrlButton.new(CMD_CANCEL, Vector2.ZERO)
	_btn_cancel.bind_sprite(null, [], Vector2.ZERO, "HỦY BỎ", Vector2(110.0, 32.0), "red", false)
	_btn_cancel.command_triggered.connect(_on_command)
	btn_row.add_child(_btn_cancel)


func _on_command(cid: int) -> void:
	if cid == CMD_CANCEL:
		close_dialog()
	elif cid == CMD_CONFIRM:
		_execute_transaction()


func _execute_transaction() -> void:
	if ctx == null or ctx.item_inventory == null:
		close_dialog()
		return

	if active_mode == EShopDlgMode.MODE_CHANGE_LUCCI:
		if ctx.item_inventory.cash_balance < 100:
			_set_status("Không đủ Cash (cần tối thiểu 100 Cash).", Color(0.82, 0.16, 0.14))
			return
		ctx.item_inventory.cash_balance -= 100
		ctx.item_inventory.lucci_balance += 2000
		if ctx.lucci_display != null:
			ctx.lucci_display.set_lucci(ctx.item_inventory.lucci_balance, false)
		close_dialog()
		lucci_exchanged.emit(100, 2000)
		return

	if current_item == null:
		return

	if active_mode == EShopDlgMode.MODE_PRESENT:
		var recip: String = _edit_recipient.text.strip_edges() if _edit_recipient != null else ""
		var msg: String = _edit_gift_msg.text.strip_edges() if _edit_gift_msg != null else ""
		if recip.is_empty():
			_set_status("Vui lòng nhập tên người nhận quà.", Color(0.82, 0.16, 0.14))
			return
		var cost: int = current_item.get_final_price()
		if current_item.currency_type == ShopItem.CURRENCY_LUCCI:
			if ctx.item_inventory.lucci_balance < cost:
				_set_status("Không đủ Lucci để tặng quà.", Color(0.82, 0.16, 0.14))
				return
			ctx.item_inventory.lucci_balance -= cost
		else:
			if ctx.item_inventory.cash_balance < cost:
				_set_status("Không đủ Cash để tặng quà.", Color(0.82, 0.16, 0.14))
				return
			ctx.item_inventory.cash_balance -= cost
		ctx.sync_active_account_snapshot()
		close_dialog()
		gift_sent.emit(current_item, recip, msg)
		return

	var ui: UserItem = ctx.item_inventory.purchase_shop_item(current_item)
	if ui == null:
		_set_status("Số dư không đủ để mua '%s'!" % current_item.item_name, Color(0.82, 0.16, 0.14))
		return
	if active_mode == EShopDlgMode.MODE_RENT:
		ui.remaining_days = _rent_days
	if ctx.lucci_display != null:
		ctx.lucci_display.set_lucci(ctx.item_inventory.lucci_balance, false)
	ctx.sync_privileges_from_inventory()
	ctx.sync_active_account_snapshot()
	close_dialog()
	purchase_completed.emit(current_item, ui)


func _set_status(msg: String, col: Color) -> void:
	if _status_lbl != null:
		_status_lbl.text = msg
		_status_lbl.set_text_color(col)
