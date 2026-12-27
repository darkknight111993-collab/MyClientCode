# @orig_class: CItemBuyDlg, CBuyItemListDlg, CShopItemPurchase, CShopPresentDlg, CPresentConfirmDlg, CPresentCPDlg, CPresentExpDlg, CShopRentDlg, CShopModifyDlg, CShopInventoryPopupDlg, CCashInventoryDlg, CTimeLimitShopDlg, CTimeLimitShopBuyDlg, COneClickGameShopPopup, CChangeLucciDlg
# @port_phase: P4_SHOP_ECONOMY
class_name ShopBuyPresentDlgView
extends CAUIPanel

# Unified native CShopBuyDlg (sub_6354E5, sub_639D20, sub_636FE2) using Shop/S_DlgBuy (393x349)
# & Shop/S_DlgBuy_CP (393x401). Old PanelContainer fallback removed.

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
const ID_BTN_BUY: int = 8000     # sub_639D20: Shop/S_BtPBuy (15, 299)
const ID_BTN_GIFT: int = 8001    # sub_639D20: Shop/S_BtPSendGift (127, 299)
const ID_BTN_CANCEL: int = 2     # sub_639D20: Etc/BtCancel (271, 304)

const DLG_BUY_SIZE := Vector2(393.0, 349.0)
const DLG_BUY_CP_SIZE := Vector2(393.0, 401.0)
const DLG_BUY_POS := Vector2(203.0, 125.0)

var ctx: AppContext = null
var img_lib: CAImageLib = null
var active_mode: int = EShopDlgMode.MODE_BUY
var current_item: ShopItem = null

var _buy_root: Control = null
var _buy_bg: CACtrlImage = null
var _buy_icon: CACtrlSlotLayout = null
var _buy_icon_renderer: CAIconRenderer = null
var _buy_level_draw: Control = null
var _buy_lbl_name: CACtrlLabel = null
var _buy_val_name: CACtrlLabel = null
var _buy_lbl_level: CACtrlLabel = null
var _buy_lbl_term: CACtrlLabel = null
var _buy_val_term: CACtrlLabel = null
var _buy_lbl_price: CACtrlLabel = null
var _buy_val_price: CACtrlLabel = null
var _buy_desc_lbl: CACtrlLabel = null
var _buy_status_lbl: CACtrlLabel = null
var _buy_edit_recipient: CACtrlEdit = null
var _buy_btn_buy: CACtrlButton = null
var _buy_btn_gift: CACtrlButton = null
var _buy_btn_cancel: CACtrlButton = null
var _buy_level_value: int = 0
var _rent_days: int = 7

var time_limit_sim: TimeLimitShopDlg = TimeLimitShopDlg.new()


func _init() -> void:
	super._init(9100, DLG_BUY_POS, DLG_BUY_SIZE)
	visible = false
	draw_fallback_frame = false
	_build_buy_ui()
	command_received.connect(_on_command)


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib) -> void:
	ctx = p_ctx
	img_lib = p_img_lib
	if img_lib != null and _buy_icon_renderer == null:
		_buy_icon_renderer = CAIconRenderer.new(img_lib)
	_refresh_buy_ui()


func open_for_item(shop_item: ShopItem, mode: int = EShopDlgMode.MODE_BUY) -> void:
	current_item = shop_item
	active_mode = mode
	_refresh_buy_ui()
	visible = true
	var is_cp: bool = (current_item != null and current_item.currency_type > ShopItem.CURRENCY_CASH)
	position = Vector2(203.0, 99.0) if is_cp else DLG_BUY_POS


func open_lucci_exchange() -> void:
	current_item = null
	active_mode = EShopDlgMode.MODE_CHANGE_LUCCI
	_refresh_buy_ui()
	visible = true
	position = DLG_BUY_POS


func close_dialog() -> void:
	visible = false
	dialog_closed.emit()


func _refresh_buy_ui() -> void:
	var is_gift: bool = (active_mode == EShopDlgMode.MODE_PRESENT)
	var is_rent: bool = (active_mode == EShopDlgMode.MODE_RENT)
	var is_exch: bool = (active_mode == EShopDlgMode.MODE_CHANGE_LUCCI)
	var is_cp: bool = (not is_exch and current_item != null and current_item.currency_type > ShopItem.CURRENCY_CASH)
	var dlg_sz: Vector2 = DLG_BUY_CP_SIZE if is_cp else DLG_BUY_SIZE
	var y_off: float = 53.0 if is_cp else 0.0 # sub_639D20 (0x639d56)

	size = dlg_sz
	custom_minimum_size = dlg_sz
	if _buy_root != null:
		_buy_root.size = dlg_sz

	if _buy_bg != null:
		var bg_spr: Array = ["Shop/S_DlgBuy_CP", "Shop/S_DlgBuy"] if is_cp else ["Shop/S_DlgBuy"]
		_buy_bg.bind_sprite(img_lib, bg_spr, Vector2.ZERO, false, dlg_sz, false, false)

	if _buy_btn_buy != null:
		_buy_btn_buy.position = Vector2(15.0, 299.0 + y_off)
		var buy_spr: Array = ["Shop/S_BtPSendGift"] if is_gift else ["Shop/S_BtPBuy"]
		var buy_txt: String = "TẶNG" if is_gift else ("ĐỔI" if is_exch else "MUA")
		_buy_btn_buy.bind_sprite(img_lib, buy_spr, Vector2(15.0, 299.0 + y_off), buy_txt, Vector2(110.0, 38.0), "gold", true)

	var can_gift: bool = (not is_gift and not is_exch and current_item != null and current_item.currency_type <= ShopItem.CURRENCY_CASH)
	if _buy_btn_gift != null:
		_buy_btn_gift.visible = can_gift
		_buy_btn_gift.position = Vector2(127.0, 299.0 + y_off)
		_buy_btn_gift.bind_sprite(img_lib, ["Shop/S_BtPSendGift"], Vector2(127.0, 299.0 + y_off), "TẶNG QUÀ", Vector2(110.0, 38.0), "blue", true)

	if _buy_btn_cancel != null:
		_buy_btn_cancel.position = Vector2(271.0, 304.0 + y_off)
		_buy_btn_cancel.bind_sprite(img_lib, ["Etc/BtCancel"], Vector2(271.0, 304.0 + y_off), "HỦY", Vector2(102.0, 30.0), "red", true)

	if _buy_edit_recipient != null:
		_buy_edit_recipient.visible = is_gift
		if is_gift:
			_buy_edit_recipient.text = ""
	if _buy_status_lbl != null:
		_buy_status_lbl.visible = not is_gift

	if is_exch:
		var cur_cash: int = ctx.item_inventory.cash_balance if (ctx != null and ctx.item_inventory != null) else 0
		if _buy_icon != null:
			_buy_icon.clear_slot()
		_buy_level_value = 1
		if _buy_level_draw != null:
			_buy_level_draw.queue_redraw()
		if _buy_val_name != null:
			_buy_val_name.text = "Đổi 100 Xu → 2.000 Vàng"
		if _buy_lbl_term != null:
			_buy_lbl_term.text = "Hiện có"
		if _buy_val_term != null:
			_buy_val_term.text = "%d Xu" % cur_cash
		if _buy_val_price != null:
			_buy_val_price.text = "Tiền XU 100"
			_buy_val_price.set_text_color(Color(1.0, 0.94, 0.48))
		if _buy_desc_lbl != null:
			_buy_desc_lbl.text = "Đổi 100 Xu sang 2.000 Vàng ngay lập tức."
		if _buy_status_lbl != null:
			_buy_status_lbl.text = "Bạn có muốn đổi Xu sang Vàng?"
			_buy_status_lbl.set_text_color(Color.WHITE)
		return

	if current_item == null:
		return

	if _buy_icon != null:
		_buy_icon.icon_renderer = _buy_icon_renderer
		_buy_icon.set_slot_item(current_item.item_id, maxi(1, current_item.stack_count), current_item.icon_png_path)

	var req_lv_var: Variant = current_item.get("required_level")
	_buy_level_value = maxi(1, int(req_lv_var)) if req_lv_var != null else 1
	if _buy_level_draw != null:
		_buy_level_draw.queue_redraw()

	if _buy_val_name != null:
		_buy_val_name.text = current_item.item_name

	var is_qty: bool = (not is_rent and current_item.duration_days < 0 and current_item.stack_count > 1)
	if _buy_lbl_term != null:
		_buy_lbl_term.text = "Số cái" if is_qty else "Thời hạn"
	if _buy_val_term != null:
		if is_rent:
			_buy_val_term.text = "%d ngày (Thuê)" % _rent_days
		elif is_qty:
			_buy_val_term.text = "%d Cái" % current_item.stack_count
		elif current_item.duration_days < 0:
			_buy_val_term.text = "Vĩnh viễn"
		else:
			_buy_val_term.text = "%d ngày" % current_item.duration_days

	var price: int = current_item.get_final_price()
	if is_rent:
		price = maxi(100, int(round(float(price) * 0.35)))
	var unit: String = "Tiền Bạc" if current_item.currency_type > ShopItem.CURRENCY_CASH else ("Tiền Vàng" if current_item.currency_type == ShopItem.CURRENCY_LUCCI else "Tiền XU")
	var pcol: Color = Color(0.45, 0.92, 1.0) if current_item.currency_type > ShopItem.CURRENCY_CASH else (Color8(138, 255, 122) if current_item.currency_type == ShopItem.CURRENCY_LUCCI else Color(1.0, 0.94, 0.48))
	if _buy_val_price != null:
		_buy_val_price.text = "%s %d" % [unit, price]
		_buy_val_price.set_text_color(pcol)

	var cur_bal: int = 0
	if ctx != null and ctx.item_inventory != null:
		if current_item.currency_type > ShopItem.CURRENCY_CASH:
			cur_bal = ctx.item_inventory.point_balance
		elif current_item.currency_type == ShopItem.CURRENCY_LUCCI:
			cur_bal = ctx.item_inventory.lucci_balance
		else:
			cur_bal = ctx.item_inventory.cash_balance
	var rem_bal: int = cur_bal - price

	if _buy_desc_lbl != null:
		_buy_desc_lbl.text = "Giá toàn bộ:%s %d\nSố tiền còn lại sau khi mua:%s %d" % [unit, price, unit, rem_bal]

	if _buy_status_lbl != null:
		var verb: String = "thuê" if is_rent else "mua"
		_buy_status_lbl.text = "Bạn có muốn %s %s?\nSau khi thanh toán bạn không thể hủy bỏ việc %s" % [verb, current_item.item_name, verb]
		_buy_status_lbl.set_text_color(Color.WHITE)


func _draw_buy_level_icon() -> void:
	if _buy_level_draw == null or img_lib == null:
		return
	var lv_res: CAImageResource = img_lib.load_sprite_candidates([LevelIconDrawer.get_sprite_key()])
	if lv_res != null and lv_res.is_valid():
		for lv_idx: int in LevelIconDrawer.get_composite_frames(_buy_level_value):
			if lv_idx >= 0 and lv_idx < lv_res.get_frame_count():
				var ltex: Texture2D = lv_res.get_frame_texture(lv_idx)
				if ltex != null:
					_buy_level_draw.draw_texture(ltex, lv_res.get_frame_offset(lv_idx))


func _build_buy_ui() -> void:
	_buy_root = Control.new()
	_buy_root.position = Vector2.ZERO
	_buy_root.size = DLG_BUY_SIZE
	add_child(_buy_root)

	_buy_bg = CACtrlImage.new(0, Vector2.ZERO, DLG_BUY_SIZE)
	_buy_bg.fallback_fill = Color(0.0, 0.72, 1.0, 0.96)
	_buy_bg.fallback_border = Color(0.0, 0.35, 0.72)
	_buy_root.add_child(_buy_bg)

	# Icon inside carved well (24..99, 70..146) — sub_636FE2 (43, 141)
	_buy_icon = CACtrlSlotLayout.new(0, Vector2(76.0, 77.0))
	_buy_icon.position = Vector2(24.0, 70.0)
	_buy_icon.no_fallback_draw = true
	_buy_root.add_child(_buy_icon)

	# 4 Label/Value rows matching sub_636FE2 & S_DlgBuy carved wells
	_buy_lbl_name = _make_buy_label("Tên", Vector2(104.0, 70.0), Vector2(83.0, 23.0), HORIZONTAL_ALIGNMENT_CENTER, Color(0.84, 0.95, 1.0))
	_buy_val_name = _make_buy_label("", Vector2(197.0, 70.0), Vector2(166.0, 23.0), HORIZONTAL_ALIGNMENT_LEFT, Color.WHITE)
	_buy_val_name.clip_text = true

	_buy_lbl_level = _make_buy_label("Cấp", Vector2(104.0, 97.0), Vector2(83.0, 23.0), HORIZONTAL_ALIGNMENT_CENTER, Color(0.84, 0.95, 1.0))
	_buy_level_draw = Control.new()
	_buy_level_draw.position = Vector2(199.0, 103.0)
	_buy_level_draw.size = Vector2(20.0, 16.0)
	_buy_level_draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_buy_level_draw.draw.connect(_draw_buy_level_icon)
	_buy_root.add_child(_buy_level_draw)

	_buy_lbl_term = _make_buy_label("Thời hạn", Vector2(104.0, 124.0), Vector2(83.0, 23.0), HORIZONTAL_ALIGNMENT_CENTER, Color(0.84, 0.95, 1.0))
	_buy_val_term = _make_buy_label("", Vector2(197.0, 124.0), Vector2(166.0, 23.0), HORIZONTAL_ALIGNMENT_LEFT, Color.WHITE)

	_buy_lbl_price = _make_buy_label("Giá cả", Vector2(104.0, 151.0), Vector2(83.0, 23.0), HORIZONTAL_ALIGNMENT_CENTER, Color(0.84, 0.95, 1.0))
	_buy_val_price = _make_buy_label("", Vector2(197.0, 151.0), Vector2(166.0, 23.0), HORIZONTAL_ALIGNMENT_LEFT, Color(1.0, 0.94, 0.48))

	# Description dark navy box (27..364, 185..225)
	_buy_desc_lbl = CACtrlLabel.new(0, "")
	_buy_desc_lbl.position = Vector2(34.0, 188.0)
	_buy_desc_lbl.size = Vector2(324.0, 35.0)
	_buy_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_buy_desc_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_buy_desc_lbl.apply_body_style(11, Color(0.88, 0.96, 1.0), true)
	_buy_root.add_child(_buy_desc_lbl)

	# Confirm / status notice box (24..367, 237..282)
	_buy_status_lbl = CACtrlLabel.new(0, "")
	_buy_status_lbl.position = Vector2(34.0, 239.0)
	_buy_status_lbl.size = Vector2(326.0, 42.0)
	_buy_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_buy_status_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_buy_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_buy_status_lbl.apply_outline_style(11, Color.WHITE, Color8(0, 56, 115), 2, HORIZONTAL_ALIGNMENT_LEFT)
	_buy_root.add_child(_buy_status_lbl)

	# Inline recipient edit inside notice box when MODE_PRESENT is active
	_buy_edit_recipient = CACtrlEdit.new(9111, 24, false)
	_buy_edit_recipient.position = Vector2(38.0, 246.0)
	_buy_edit_recipient.size = Vector2(316.0, 28.0)
	_buy_edit_recipient.placeholder_text = "Nhập tên nhân vật nhận quà (vd: test02)..."
	_buy_edit_recipient.apply_orig_style(false, 12)
	_buy_edit_recipient.visible = false
	_buy_root.add_child(_buy_edit_recipient)

	# 3 authentic buttons from sub_639D20: 8000 Buy (15, 299), 8001 Gift (127, 299), 2 Cancel (271, 304)
	_buy_btn_buy = CACtrlButton.new(ID_BTN_BUY, Vector2(15.0, 299.0))
	_buy_btn_buy.click_sound_wave = "Bt_c_Ok"
	_buy_btn_buy.command_triggered.connect(_on_command)
	_buy_root.add_child(_buy_btn_buy)

	_buy_btn_gift = CACtrlButton.new(ID_BTN_GIFT, Vector2(127.0, 299.0))
	_buy_btn_gift.click_sound_wave = "Bt_c_Ok"
	_buy_btn_gift.command_triggered.connect(_on_command)
	_buy_root.add_child(_buy_btn_gift)

	_buy_btn_cancel = CACtrlButton.new(ID_BTN_CANCEL, Vector2(271.0, 304.0))
	_buy_btn_cancel.click_sound_wave = "Bt_c_Cancle"
	_buy_btn_cancel.command_triggered.connect(_on_command)
	_buy_root.add_child(_buy_btn_cancel)


func _make_buy_label(txt: String, pos: Vector2, sz: Vector2, align: int, col: Color) -> CACtrlLabel:
	var lbl := CACtrlLabel.new(0, txt)
	lbl.position = pos
	lbl.size = sz
	lbl.horizontal_alignment = align
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.apply_outline_style(11, col, Color8(0, 56, 115), 2, align)
	_buy_root.add_child(lbl)
	return lbl


func _on_command(cid: int) -> void:
	if cid == CMD_CANCEL or cid == ID_BTN_CANCEL:
		close_dialog()
	elif cid == ID_BTN_GIFT:
		if current_item != null:
			open_for_item(current_item, EShopDlgMode.MODE_PRESENT)
	elif cid == CMD_CONFIRM or cid == ID_BTN_BUY:
		_execute_transaction()


func _execute_transaction() -> void:
	if ctx == null or ctx.item_inventory == null:
		close_dialog()
		return

	if active_mode == EShopDlgMode.MODE_CHANGE_LUCCI:
		if ctx.item_inventory.cash_balance < 100:
			_set_status("Không đủ Xu (cần tối thiểu 100 Xu).", Color(1.0, 0.45, 0.45))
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
		var recip: String = _buy_edit_recipient.text.strip_edges() if _buy_edit_recipient != null else ""
		if recip.is_empty():
			_set_status("Vui lòng nhập tên người nhận quà.", Color(1.0, 0.45, 0.45))
			return
		var cost: int = current_item.get_final_price()
		if current_item.currency_type == ShopItem.CURRENCY_LUCCI:
			if ctx.item_inventory.lucci_balance < cost:
				_set_status("Không đủ Vàng để tặng quà.", Color(1.0, 0.45, 0.45))
				return
			ctx.item_inventory.lucci_balance -= cost
		else:
			if ctx.item_inventory.cash_balance < cost:
				_set_status("Không đủ Xu để tặng quà.", Color(1.0, 0.45, 0.45))
				return
			ctx.item_inventory.cash_balance -= cost
		ctx.sync_active_account_snapshot()
		close_dialog()
		gift_sent.emit(current_item, recip, "")
		return

	var ui: UserItem = ctx.item_inventory.purchase_shop_item(current_item)
	if ui == null:
		_set_status("Số dư không đủ để mua '%s'!" % current_item.item_name, Color(1.0, 0.45, 0.45))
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
	if _buy_edit_recipient != null:
		_buy_edit_recipient.visible = false
	if _buy_status_lbl != null:
		_buy_status_lbl.visible = true
		_buy_status_lbl.text = msg
		_buy_status_lbl.set_text_color(col)
