# @orig_class: CMagicBoxDlg, CMagicBoxAdditionalView, CMagicBoxMaterialView, CMagicBoxResultView, CMagicBoxSelectTypeView, CRPGItemStrengthenDlg, CBigLuckBoxDlg, CTresureBoxReceiveDlg, CHooUDolfPresentDlg, CFishingCatchBoxDialog, CFishingToolBoxDialog, CEventCombineNoticeDlg, CUpgradeBomberNoticeDlg, CTakeCareOfEventDlgForConfirmRewardItem, CCmdStagePresentReceiveDlg, CCmdStagePresentReceiveDlgParam, CCmdEventMessageBox, CCmdStageNoticeBox
# @port_phase: P4_SHOP_ECONOMY
class_name MagicBoxAndRewardDlgView
extends CAUIPanel

# Unified Crazy Arcade Synthesis / Strengthening & Reward Box Dialog mirroring:
#   - CMagicBoxDlg (SelectType / Material / Additional / Result views)
#   - CRPGItemStrengthenDlg (+1..+10 equipment upgrade & Bomber upgrade notice)
#   - CBigLuckBoxDlg / CTresureBoxReceiveDlg / CHooUDolfPresentDlg / CFishingCatchBoxDialog / CFishingToolBoxDialog

signal synthesis_completed(reward_name: String, item_id: int)
signal box_opened(box_type: String, reward_text: String)
signal dialog_closed

const CMD_COMBINE: int = 9501
const CMD_STRENGTHEN: int = 9502
const CMD_OPEN_BOX: int = 9503
const CMD_CLAIM_GIFT: int = 9504
const CMD_CLOSE: int = 9505

const MAGIC_RECIPES: Array = [
	{"name": "Ghép Kim Châm Siêu Cấp (x5)", "cost": 300, "item_id": 5101, "qty": 5},
	{"name": "Ghép Khiên Bảo Hộ Vàng (x3)", "cost": 450, "item_id": 5102, "qty": 3},
	{"name": "Ghép Bom Rồng Xanh (Vĩnh viễn)", "cost": 1200, "item_id": 5103, "qty": 1},
]

const REWARD_BOXES: Array = [
	{"key": "big_luck", "label": "Hộp May Mắn Lớn (CBigLuckBoxDlg)", "lucci": 750, "item_name": "Kim Châm x5", "item_id": 5201},
	{"key": "treasure", "label": "Rương Kho Báu (CTresureBoxReceiveDlg)", "lucci": 1200, "item_name": "Phi Tiêu x3", "item_id": 5202},
	{"key": "hooudolf", "label": "Quà Tuần Lộc (CHooUDolfPresentDlg)", "lucci": 500, "item_name": "Mũ Tuần Lộc", "item_id": 5203},
	{"key": "fishing", "label": "Rương Cá Câu Được (CFishingCatchBoxDialog)", "lucci": 600, "item_name": "Mồi Câu Cao Cấp x5", "item_id": 5204},
]

var ctx: AppContext = null
var img_lib: CAImageLib = null
var selected_recipe_idx: int = 0
var selected_box_idx: int = 0
var strengthen_level: int = 0

var _body_box: PanelContainer = null
var _box_icon_img: CACtrlImage = null
var _tabs: CACtrlTab = null
var _recipe_list: CACtrlListCombo = null
var _box_list: CACtrlListCombo = null
var _str_bar: CACtrlBarSlider = null
var _str_lbl: CACtrlLabel = null
var _result_lbl: CACtrlLabel = null


func _init() -> void:
	super._init(9500, Vector2(110.0, 82.0), Vector2(580.0, 444.0))
	visible = false
	draw_fallback_frame = false
	_build_ui()
	command_received.connect(_on_command)


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib) -> void:
	ctx = p_ctx
	img_lib = p_img_lib
	if img_lib != null:
		var has_bg: bool = apply_dialog_bg_skin(img_lib, "magic_box")
		if _body_box != null:
			if has_bg:
				_body_box.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.92, 0.97, 1.0, 0.36), Color(0.32, 0.68, 0.98, 0.56), 8, 1, 8, 8, 0))
			else:
				CAOrigUI.style_inner_panel(_body_box)
		_refresh_box_icon(0)
		CAUISkinRegistry.bind_tree_buttons(self, img_lib, {
			CMD_COMBINE: "shop_magic_open",
			CMD_STRENGTHEN: "pet_upgrade",
			CMD_OPEN_BOX: "shop_magic_open",
			CMD_CLAIM_GIFT: "navi_reward",
			CMD_CLOSE: "common_close",
		})


func _refresh_box_icon(tab_idx: int) -> void:
	if _box_icon_img == null or img_lib == null:
		return
	_box_icon_img.keep_aspect = true
	var cands: Array = ["Dialog/Mix_BtMagicBox_00", "Dialog/Mix_Img"]
	if tab_idx == 1:
		cands = ["RPGMyInfo/RPG_MP_Dig_Strengthen", "Dialog/Mix_Img"]
	elif tab_idx == 2:
		cands = ["Shop/S_DlgBigLuckBox_Appear", "Dialog/Mix_BtMagicBox_00"]
	_box_icon_img.bind_sprite(img_lib, cands, Vector2.ZERO, false, Vector2(52.0, 52.0), true)


func open_dialog(tab_index: int = 0) -> void:
	if _tabs != null:
		_tabs.select_tab(tab_index, false)
	_refresh_box_icon(tab_index)
	visible = true
	move_spring_to(Vector2(110.0, 82.0), Vector2(110.0, 56.0))


func close_dialog() -> void:
	visible = false
	dialog_closed.emit()


func _build_ui() -> void:
	var frame := PanelContainer.new()
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	CAOrigUI.style_dialog_panel(frame)
	add_child(frame)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	frame.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("HỘP PHÉP THUẬT, CƯỜNG HÓA & MỞ RƯƠNG QUÀ", Callable(self, "close_dialog")))

	var top_hb := HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 8)
	vb.add_child(top_hb)

	_box_icon_img = CACtrlImage.new(0, Vector2.ZERO, Vector2(52.0, 52.0))
	_box_icon_img.fallback_fill = Color(0.86, 0.94, 1.0, 0.45)
	_box_icon_img.fallback_border = Color(0.32, 0.66, 0.96, 0.78)
	top_hb.add_child(_box_icon_img)

	_tabs = CACtrlTab.new(9510, Vector2.ZERO, Vector2(496.0, 30.0))
	_tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tabs.default_tab_size = Vector2(158.0, 28.0)
	_tabs.tab_selected.connect(func(idx: int) -> void: _refresh_box_icon(idx))
	top_hb.add_child(_tabs)

	_body_box = PanelContainer.new()
	_body_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(_body_box)
	vb.add_child(_body_box)

	# Tab 0: Magic Box Synthesis (CMagicBoxDlg)
	var p_magic := VBoxContainer.new()
	p_magic.add_theme_constant_override("separation", 8)
	_body_box.add_child(p_magic)

	_recipe_list = CACtrlListCombo.new(9511, CACtrlListCombo.EListMode.MODE_LISTBOX, Vector2(536.0, 165.0))
	for raw in MAGIC_RECIPES:
		var r: Dictionary = raw as Dictionary
		_recipe_list.add_entry("%s — Phí ghép: %d Lucci" % [str(r.get("name", "")), int(r.get("cost", 0))])
	_recipe_list.item_selected.connect(func(idx: int, _t: String) -> void: selected_recipe_idx = idx)
	_recipe_list.select_entry(0)
	p_magic.add_child(_recipe_list)

	var btn_comb := CACtrlButton.new(CMD_COMBINE, Vector2.ZERO)
	btn_comb.bind_sprite(null, [], Vector2.ZERO, "GHÉP HỘP PHÉP THUẬT", Vector2(196.0, 32.0), "gold", false)
	btn_comb.command_triggered.connect(_on_command)
	p_magic.add_child(btn_comb)

	# Tab 1: RPG Item Strengthen (CRPGItemStrengthenDlg)
	var p_str := VBoxContainer.new()
	p_str.visible = false
	p_str.add_theme_constant_override("separation", 10)
	_body_box.add_child(p_str)

	_str_lbl = CACtrlLabel.new(0, "Cấp cường hóa trang bị hiện tại: +0 / +10 (Phí: 200 Lucci / lượt)")
	_str_lbl.apply_body_style(12, CAOrigUI.COL_TEXT_NAVY)
	p_str.add_child(_str_lbl)

	_str_bar = CACtrlBarSlider.new(9512, CACtrlBarSlider.EBarMode.MODE_PROGRESS, Vector2(520.0, 20.0))
	_str_bar.fill_color = Color(1.0, 0.72, 0.14, 0.98)
	_str_bar.show_percent_text = true
	_str_bar.set_bar_value(0.0, false)
	p_str.add_child(_str_bar)

	var btn_str := CACtrlButton.new(CMD_STRENGTHEN, Vector2.ZERO)
	btn_str.bind_sprite(null, [], Vector2.ZERO, "CƯỜNG HÓA (+1)", Vector2(160.0, 32.0), "gold", false)
	btn_str.command_triggered.connect(_on_command)
	p_str.add_child(btn_str)

	# Tab 2: Treasure / Luck / Gift Box Opener
	var p_box := VBoxContainer.new()
	p_box.visible = false
	p_box.add_theme_constant_override("separation", 8)
	_body_box.add_child(p_box)

	_box_list = CACtrlListCombo.new(9513, CACtrlListCombo.EListMode.MODE_LISTBOX, Vector2(536.0, 165.0))
	for raw_b in REWARD_BOXES:
		var b: Dictionary = raw_b as Dictionary
		_box_list.add_entry(str(b.get("label", "")))
	_box_list.item_selected.connect(func(idx: int, _t: String) -> void: selected_box_idx = idx)
	_box_list.select_entry(0)
	p_box.add_child(_box_list)

	var bx_row := HBoxContainer.new()
	bx_row.add_theme_constant_override("separation", 10)
	p_box.add_child(bx_row)

	var btn_open := CACtrlButton.new(CMD_OPEN_BOX, Vector2.ZERO)
	btn_open.bind_sprite(null, [], Vector2.ZERO, "MỞ RƯƠNG NGAY", Vector2(154.0, 32.0), "gold", false)
	btn_open.command_triggered.connect(_on_command)
	bx_row.add_child(btn_open)

	var btn_gift := CACtrlButton.new(CMD_CLAIM_GIFT, Vector2.ZERO)
	btn_gift.bind_sprite(null, [], Vector2.ZERO, "NHẬN HỘP QUÀ SỰ KIỆN", Vector2(174.0, 32.0), "green", false)
	btn_gift.command_triggered.connect(_on_command)
	bx_row.add_child(btn_gift)

	_tabs.add_tab("Hộp Phép Thuật", null, [], p_magic)
	_tabs.add_tab("Cường Hóa RPG", null, [], p_str)
	_tabs.add_tab("Mở Rương & Quà", null, [], p_box)

	_result_lbl = CACtrlLabel.new(0, "Chọn công thức ghép, cường hóa hoặc mở rương phần thưởng.")
	_result_lbl.apply_outline_style(11, Color(1.0, 0.96, 0.78), Color(0.03, 0.14, 0.36), 2)
	_result_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(_result_lbl)

	var btn_close := CACtrlButton.new(CMD_CLOSE, Vector2.ZERO)
	btn_close.bind_sprite(null, [], Vector2.ZERO, "ĐÓNG", Vector2(110.0, 30.0), "blue", false)
	btn_close.command_triggered.connect(_on_command)
	vb.add_child(btn_close)


func _on_command(cid: int) -> void:
	if cid == CMD_CLOSE:
		close_dialog()
	elif cid == CMD_COMBINE:
		var r: Dictionary = MAGIC_RECIPES[clampi(selected_recipe_idx, 0, MAGIC_RECIPES.size() - 1)] as Dictionary
		var cost: int = int(r.get("cost", 300))
		var rname: String = str(r.get("name", "Vật phẩm ghép"))
		var iid: int = int(r.get("item_id", 5100))
		var qty: int = int(r.get("qty", 1))
		if ctx != null and ctx.item_inventory != null:
			if ctx.item_inventory.lucci_balance < cost:
				_set_result("Không đủ Lucci để ghép (%d Lucci)." % cost)
				return
			ctx.item_inventory.lucci_balance -= cost
			ctx.item_inventory.add_user_item(iid, rname, UserItem.CATEGORY_CONSUME, UserItem.SLOT_NONE, qty, -1)
		_set_result("Ghép thành công: %s! Đã chuyển vào Kho đồ." % rname)
		synthesis_completed.emit(rname, iid)
	elif cid == CMD_STRENGTHEN:
		if strengthen_level >= 10:
			_set_result("Trang bị đã đạt cấp cường hóa tối đa (+10)!")
			return
		if ctx != null and ctx.item_inventory != null:
			if ctx.item_inventory.lucci_balance < 200:
				_set_result("Cần 200 Lucci để cường hóa.")
				return
			ctx.item_inventory.lucci_balance -= 200
		strengthen_level += 1
		if _str_bar != null:
			_str_bar.set_bar_value(float(strengthen_level) * 10.0, false)
		if _str_lbl != null:
			_str_lbl.text = "Cấp cường hóa trang bị hiện tại: +%d / +10 (Phí: 200 Lucci / lượt)" % strengthen_level
		_set_result("Cường hóa thành công lên +%d! (+%d%% lực nổ RPG)" % [strengthen_level, strengthen_level * 5])
	elif cid == CMD_OPEN_BOX or cid == CMD_CLAIM_GIFT:
		var b: Dictionary = REWARD_BOXES[clampi(selected_box_idx, 0, REWARD_BOXES.size() - 1)] as Dictionary
		var l_gain: int = int(b.get("lucci", 500))
		var it_name: String = str(b.get("item_name", "Quà sự kiện"))
		var iid2: int = int(b.get("item_id", 5200))
		if ctx != null and ctx.item_inventory != null:
			ctx.item_inventory.lucci_balance += l_gain
			ctx.item_inventory.add_user_item(iid2, it_name, UserItem.CATEGORY_CONSUME, UserItem.SLOT_NONE, 1, -1)
		var msg: String = "Nhận thưởng thành công: +%d Lucci & %s!" % [l_gain, it_name]
		_set_result(msg)
		box_opened.emit(str(b.get("key", "event")), msg)


func _set_result(msg: String) -> void:
	if _result_lbl != null:
		_result_lbl.text = msg
