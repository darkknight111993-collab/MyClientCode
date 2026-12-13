# @orig_class: CExchangeDlg, CExchangeProposeDlg, CExchangeSuccessDlg, CCmdStageRetNoticeBox, CBaseScrollViewItem, IScrollViewItem, CScrollViewItemBigBall, CScrollViewItemSmallBall, CScrollViewItemButton, CScrollViewItemHorizonLink, CScrollViewItemVerticalLink, CScrollViewItemPointer, CScrollViewItemRewardTooltip, CDropDownListItem, CDropDownListEndItem, IDropDownListItem
# @port_phase: P4_SHOP_ECONOMY
class_name ExchangeAndScrollViews
extends CAUIPanel

# Authentic Crazy Arcade Player-to-Player Trade / Exchange Dialog & ScrollView Reward Track mirroring:
#   - CExchangeDlg / CExchangeProposeDlg / CExchangeSuccessDlg / CCmdStageRetNoticeBox
#   - CBaseScrollViewItem / IScrollViewItem / BigBall / SmallBall / Button / HorizonLink / VerticalLink / Pointer / RewardTooltip
#   - CDropDownListItem / CDropDownListEndItem / IDropDownListItem

signal trade_confirmed(partner_name: String, offered_lucci: int, offered_items: Array)
signal trade_cancelled
signal scroll_node_selected(node_index: int, reward_label: String)

const CMD_LOCK_OFFER: int = 9601
const CMD_CONFIRM_TRADE: int = 9602
const CMD_CANCEL_TRADE: int = 9603

var ctx: AppContext = null
var img_lib: CAImageLib = null
var partner_name: String = "test02"
var my_locked: bool = false
var partner_locked: bool = true
var my_offer_slots: Array[CACtrlSlotLayout] = []
var partner_offer_slots: Array[CACtrlSlotLayout] = []
var scroll_track_nodes: Array[Dictionary] = [
	{"label": "Mốc 1", "big": false, "reward": "+200 Lucci", "claimed": true},
	{"label": "Mốc 2", "big": false, "reward": "Kim Châm x3", "claimed": true},
	{"label": "Mốc 3", "big": true, "reward": "Hộp Quà Vàng", "claimed": false},
	{"label": "Mốc 4", "big": false, "reward": "+500 Lucci", "claimed": false},
	{"label": "Mốc 5", "big": true, "reward": "Bom Siêu Cấp", "claimed": false},
]

var _header_lbl: Label = null
var _lucci_edit: CACtrlEdit = null
var _partner_lucci_lbl: Label = null
var _dropdown_preset: CACtrlListCombo = null
var _track_canvas: Control = null
var _status_lbl: Label = null
var _btn_lock: CACtrlButton = null
var _btn_confirm: CACtrlButton = null


func _init() -> void:
	super._init(9600, Vector2(96.0, 68.0), Vector2(608.0, 460.0))
	visible = false
	draw_fallback_frame = false
	_build_ui()
	command_received.connect(_on_command)


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib) -> void:
	ctx = p_ctx
	img_lib = p_img_lib
	if img_lib != null:
		var bg: CAImageResource = img_lib.load_sprite_candidates([
			"Exchange/Ex_DlgExchange",
			"Exchange/CAStage",
		])
		if bg != null and bg.is_valid():
			set_bg_image(bg)
		CAUISkinRegistry.bind_tree_buttons(self, img_lib, {
			CMD_LOCK_OFFER: "common_ok",
			CMD_CONFIRM_TRADE: "exchange_ok",
			CMD_CANCEL_TRADE: "exchange_cancel",
		})


func open_exchange(p_partner: String = "test02") -> void:
	partner_name = p_partner
	my_locked = false
	partner_locked = true
	if _header_lbl != null:
		_header_lbl.text = "Đối tác giao dịch: %s (Đã sẵn sàng khóa đề nghị)" % partner_name
	if _lucci_edit != null:
		_lucci_edit.text = "0"
		_lucci_edit.editable = true
	if _btn_confirm != null:
		_btn_confirm.enable_btn(false)
	_set_status("Nhập số Lucci hoặc chọn vật phẩm trao đổi, sau đó nhấn KHÓA ĐỀ NGHỊ.")
	visible = true
	move_spring_to(Vector2(96.0, 68.0), Vector2(96.0, 44.0))


func close_exchange() -> void:
	visible = false


func _build_ui() -> void:
	var frame := PanelContainer.new()
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	CAOrigUI.style_dialog_panel(frame)
	add_child(frame)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	frame.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("GIAO DỊCH NGƯỜI CHƠI & CHUỖI MỐC THƯỞNG (CExchangeDlg)", Callable(self, "_on_cancel")))

	_header_lbl = Label.new()
	_header_lbl.text = "Đối tác giao dịch: test02"
	CAOrigUI.style_label_title(_header_lbl, 12, Color(1.0, 0.94, 0.48))
	vb.add_child(_header_lbl)

	var inner := PanelContainer.new()
	inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(inner)
	vb.add_child(inner)

	var ivb := VBoxContainer.new()
	ivb.add_theme_constant_override("separation", 8)
	inner.add_child(ivb)

	# Dual trade columns: My Offer vs Partner Offer
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 12)
	ivb.add_child(cols)

	# Left: My Offer
	var my_box := VBoxContainer.new()
	my_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	my_box.add_theme_constant_override("separation", 6)
	cols.add_child(my_box)

	var my_lbl := Label.new()
	my_lbl.text = "Vật phẩm của bạn:"
	CAOrigUI.style_label_body(my_lbl, 12, CAOrigUI.COL_TEXT_NAVY)
	my_box.add_child(my_lbl)

	var my_grid := GridContainer.new()
	my_grid.columns = 3
	my_grid.add_theme_constant_override("h_separation", 6)
	my_grid.add_theme_constant_override("v_separation", 6)
	my_box.add_child(my_grid)
	for i in range(6):
		var s := CACtrlSlotLayout.new(i, Vector2(54.0, 54.0))
		my_grid.add_child(s)
		my_offer_slots.append(s)

	var l_row := HBoxContainer.new()
	l_row.add_theme_constant_override("separation", 6)
	my_box.add_child(l_row)
	var ll := Label.new()
	ll.text = "Lucci:"
	CAOrigUI.style_label_body(ll, 11, CAOrigUI.COL_TEXT_NAVY)
	l_row.add_child(ll)
	_lucci_edit = CACtrlEdit.new(9610, 10, false)
	_lucci_edit.text = "0"
	_lucci_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lucci_edit.custom_minimum_size = Vector2(0.0, 26.0)
	_lucci_edit.apply_orig_style(false, 12)
	l_row.add_child(_lucci_edit)

	# Right: Partner Offer
	var pt_box := VBoxContainer.new()
	pt_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pt_box.add_theme_constant_override("separation", 6)
	cols.add_child(pt_box)

	var pt_lbl := Label.new()
	pt_lbl.text = "Vật phẩm đối tác:"
	CAOrigUI.style_label_body(pt_lbl, 12, CAOrigUI.COL_TEXT_NAVY)
	pt_box.add_child(pt_lbl)

	var pt_grid := GridContainer.new()
	pt_grid.columns = 3
	pt_grid.add_theme_constant_override("h_separation", 6)
	pt_grid.add_theme_constant_override("v_separation", 6)
	pt_box.add_child(pt_grid)
	for j in range(6):
		var ps := CACtrlSlotLayout.new(100 + j, Vector2(54.0, 54.0))
		if j == 0:
			ps.set_slot_item(5301, 2)
		pt_grid.add_child(ps)
		partner_offer_slots.append(ps)

	_partner_lucci_lbl = Label.new()
	_partner_lucci_lbl.text = "Lucci đối tác đề nghị: 300 Lucci"
	CAOrigUI.style_label_body(_partner_lucci_lbl, 11, Color(0.10, 0.46, 0.22))
	pt_box.add_child(_partner_lucci_lbl)

	# Quick Dropdown List Item selector (CDropDownListItem / IDropDownListItem)
	_dropdown_preset = CACtrlListCombo.new(9611, CACtrlListCombo.EListMode.MODE_COMBOBOX, Vector2(560.0, 26.0))
	_dropdown_preset.add_entry("Đặt nhanh: +100 Lucci")
	_dropdown_preset.add_entry("Đặt nhanh: +500 Lucci")
	_dropdown_preset.add_entry("Đặt nhanh: Kim Châm x1 vào Ô 1")
	_dropdown_preset.item_selected.connect(_on_preset_selected)
	ivb.add_child(_dropdown_preset)

	# Reusable ScrollView Reward Track (CScrollViewItemBigBall / SmallBall / HorizonLink / Pointer)
	var track_lbl := Label.new()
	track_lbl.text = "Chuỗi mốc thưởng giao dịch (IScrollViewItem):"
	CAOrigUI.style_label_body(track_lbl, 11, CAOrigUI.COL_TEXT_NAVY)
	ivb.add_child(track_lbl)

	_track_canvas = Control.new()
	_track_canvas.custom_minimum_size = Vector2(560.0, 56.0)
	_track_canvas.draw.connect(_draw_scroll_track)
	_track_canvas.gui_input.connect(_on_track_input)
	ivb.add_child(_track_canvas)

	_status_lbl = Label.new()
	_status_lbl.text = "Sẵn sàng giao dịch."
	CAOrigUI.style_label_body(_status_lbl, 11, Color(0.14, 0.36, 0.68))
	ivb.add_child(_status_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 10)
	vb.add_child(btn_row)

	_btn_lock = CACtrlButton.new(CMD_LOCK_OFFER, Vector2.ZERO)
	_btn_lock.bind_sprite(null, [], Vector2.ZERO, "KHÓA ĐỀ NGHỊ", Vector2(138.0, 32.0), "blue", false)
	_btn_lock.command_triggered.connect(_on_command)
	btn_row.add_child(_btn_lock)

	_btn_confirm = CACtrlButton.new(CMD_CONFIRM_TRADE, Vector2.ZERO)
	_btn_confirm.bind_sprite(null, [], Vector2.ZERO, "XÁC NHẬN GIAO DỊCH", Vector2(168.0, 32.0), "gold", false)
	_btn_confirm.enable_btn(false)
	_btn_confirm.command_triggered.connect(_on_command)
	btn_row.add_child(_btn_confirm)

	var btn_cancel := CACtrlButton.new(CMD_CANCEL_TRADE, Vector2.ZERO)
	btn_cancel.bind_sprite(null, [], Vector2.ZERO, "HỦY", Vector2(96.0, 32.0), "red", false)
	btn_cancel.command_triggered.connect(_on_command)
	btn_row.add_child(btn_cancel)


func _on_preset_selected(idx: int, _txt: String) -> void:
	if my_locked:
		return
	if idx == 0 and _lucci_edit != null:
		_lucci_edit.text = "100"
	elif idx == 1 and _lucci_edit != null:
		_lucci_edit.text = "500"
	elif idx == 2 and not my_offer_slots.is_empty():
		my_offer_slots[0].set_slot_item(5302, 1)


func _draw_scroll_track() -> void:
	if _track_canvas == null:
		return
	var sz: Vector2 = _track_canvas.size
	var n: int = scroll_track_nodes.size()
	if n <= 0:
		return
	var y_mid: float = sz.y * 0.44
	var x_start: float = 42.0
	var x_end: float = maxf(x_start + 10.0, sz.x - 42.0)
	var step: float = (x_end - x_start) / float(maxi(1, n - 1))

	# Horizontal link line (CScrollViewItemHorizonLink)
	_track_canvas.draw_line(Vector2(x_start, y_mid), Vector2(x_end, y_mid), Color(0.32, 0.62, 0.94), 4.0)

	var font: Font = ThemeDB.fallback_font
	for i in range(n):
		var nd: Dictionary = scroll_track_nodes[i]
		var cx: float = x_start + step * float(i)
		var is_big: bool = bool(nd.get("big", false))
		var claimed: bool = bool(nd.get("claimed", false))
		var rad: float = 14.0 if is_big else 10.0
		var fill: Color = Color(1.0, 0.84, 0.22) if claimed else Color(0.20, 0.50, 0.86)
		_track_canvas.draw_circle(Vector2(cx, y_mid), rad, fill)
		_track_canvas.draw_arc(Vector2(cx, y_mid), rad, 0.0, TAU, 20, Color(1.0, 0.98, 0.90), 2.0)
		if font != null:
			_track_canvas.draw_string(font, Vector2(cx - 28.0, sz.y - 4.0), str(nd.get("reward", "")), HORIZONTAL_ALIGNMENT_CENTER, 56.0, 9, CAOrigUI.COL_TEXT_NAVY)


func _on_track_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton:
		var mb: InputEventMouseButton = ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed and _track_canvas != null:
			var n: int = scroll_track_nodes.size()
			var x_start: float = 42.0
			var x_end: float = maxf(x_start + 10.0, _track_canvas.size.x - 42.0)
			var step: float = (x_end - x_start) / float(maxi(1, n - 1))
			for i in range(n):
				var cx: float = x_start + step * float(i)
				if absf(mb.position.x - cx) <= 20.0:
					var nd: Dictionary = scroll_track_nodes[i]
					nd["claimed"] = true
					_track_canvas.queue_redraw()
					_set_status("Đã chọn mốc %s: %s" % [str(nd.get("label", "")), str(nd.get("reward", ""))])
					scroll_node_selected.emit(i, str(nd.get("reward", "")))
					return


func _on_cancel() -> void:
	close_exchange()
	trade_cancelled.emit()


func _on_command(cid: int) -> void:
	if cid == CMD_CANCEL_TRADE:
		_on_cancel()
	elif cid == CMD_LOCK_OFFER:
		my_locked = true
		if _lucci_edit != null:
			_lucci_edit.editable = false
		if _btn_confirm != null:
			_btn_confirm.enable_btn(partner_locked)
		_set_status("Đã khóa đề nghị! Nhấn XÁC NHẬN GIAO DỊCH để hoàn tất.")
	elif cid == CMD_CONFIRM_TRADE and my_locked and partner_locked:
		var offer_lucci: int = int(_lucci_edit.text.to_int()) if _lucci_edit != null else 0
		if ctx != null and ctx.item_inventory != null:
			if offer_lucci > ctx.item_inventory.lucci_balance:
				_set_status("Không đủ Lucci để thực hiện giao dịch.")
				return
			ctx.item_inventory.lucci_balance = ctx.item_inventory.lucci_balance - offer_lucci + 300
		var offered: Array = []
		for sl: CACtrlSlotLayout in my_offer_slots:
			if sl.item_id >= 0 and sl.stack_count > 0:
				offered.append({"item_id": sl.item_id, "count": sl.stack_count})
		close_exchange()
		trade_confirmed.emit(partner_name, offer_lucci, offered)


func _set_status(msg: String) -> void:
	if _status_lbl != null:
		_status_lbl.text = msg
