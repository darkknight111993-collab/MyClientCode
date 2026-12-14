# @orig_class: CTakeCareOfEventWidgetBase, CTakeCareOfEventComponent, CTakeCareOfEventComponentCat, CTakeCareOfEventComponentDog, CTakeCareOfEventDlgForConfirmEXIT, CUserPetMan, CUserPetTable, CDataI16Pet, IPetOwner, CMon2PetComponentUI, CECardDlg, CECardNumberDlg, CGameCardWnd, CLuckyCardSelectDlg, CDlgAntarcticDailyRecord, CGOFighterOfLegendNPCEvent, CMapActionEventMessage, CSecondaryPwdAuthQnAView
# @port_phase: P5_SOCIAL_MODES
class_name MinigameCareDlgView
extends CAUIPanel

# Authentic Crazy Arcade Event Care (Cat/Dog) + Lucky Card Flip + Antarctic Daily Record Dialog mirroring:
#   - CTakeCareOfEventWidgetBase / Component / Cat / Dog / ConfirmEXIT
#   - CUserPetMan / CUserPetTable / CDataI16Pet / IPetOwner / CMon2PetComponentUI
#   - CLuckyCardSelectDlg / CGameCardWnd / CECardDlg / CECardNumberDlg / CDlgAntarcticDailyRecord

signal lucky_card_flipped(card_idx: int, reward_lucci: int)
signal pet_care_updated(pet_type: String, affection: int)
signal dialog_closed

const CMD_CARE_CAT: int = 9931
const CMD_CARE_DOG: int = 9932
const CMD_RESET_CARDS: int = 9933
const CMD_CLOSE: int = 9934

var ctx: AppContext = null
var img_lib: CAImageLib = null
var cat_affection: int = 45
var dog_affection: int = 60
var card_flipped: bool = false

var _frame: PanelContainer = null
var _body: PanelContainer = null
var _tabs: CACtrlTab = null
var _cat_bar: CACtrlBarSlider = null
var _dog_bar: CACtrlBarSlider = null
var _cat_img: CACtrlImage = null
var _dog_img: CACtrlImage = null
var _card_btns: Array[CACtrlButton] = []
var _record_lbl: CACtrlLabel = null
var _status_lbl: CACtrlLabel = null


func _init() -> void:
	super._init(9930, Vector2(120.0, 82.0), Vector2(560.0, 434.0))
	visible = false
	draw_fallback_frame = false
	_build_ui()
	command_received.connect(_on_command)


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib) -> void:
	ctx = p_ctx
	img_lib = p_img_lib
	if img_lib != null:
		var bg: CAImageResource = img_lib.load_sprite_candidates([
			"LuckyCard/LuckyCard_Dlg_Back",
			"TakeCareOfEvent/TakeCareOf_RewardPopup_LobbyBg_Cat",
		])
		if bg != null and bg.is_valid():
			set_bg_image(bg)
		for i in range(_card_btns.size()):
			var b: CACtrlButton = _card_btns[i]
			b.bind_sprite(img_lib, ["LuckyCard/LuckyCard_CardButton"], Vector2.ZERO, b.text, Vector2(106.0, 118.0), "blue", false)
		if _cat_img != null:
			_cat_img.bind_sprite(img_lib, [
				"TakeCareOfEvent/TakeCareOf_LoginEventPopup_Cat",
				"TakeCareOfEvent/TakeCareOf_Coupon_Cat",
			], Vector2.ZERO)
		if _dog_img != null:
			_dog_img.bind_sprite(img_lib, [
				"TakeCareOfEvent/TakeCareOf_FightingPopup_Cat",
				"LuckyCard/LuckyCard_1P2P",
			], Vector2.ZERO)
		CAUISkinRegistry.bind_tree_buttons(self, img_lib, {
			CMD_RESET_CARDS: "shop_reset",
			CMD_CARE_CAT: "pet_feed",
			CMD_CARE_DOG: "pet_feed",
			CMD_CLOSE: "common_close",
		})
	if has_valid_bg_sprite():
		if _frame != null:
			_frame.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.0, 0.0, 0.0, 0.0), Color(0.0, 0.0, 0.0, 0.0), 0, 0, 10, 10, 0))
		if _body != null:
			CAOrigUI.style_inner_panel(_body, Color(0.95, 0.99, 1.0, 0.76))


func open_minigame(tab_idx: int = 0) -> void:
	if _tabs != null:
		_tabs.select_tab(tab_idx, false)
	visible = true
	move_spring_to(Vector2(120.0, 82.0), Vector2(120.0, 56.0))


func close_dialog() -> void:
	visible = false
	dialog_closed.emit()


func _build_ui() -> void:
	_frame = PanelContainer.new()
	_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	CAOrigUI.style_dialog_panel(_frame)
	add_child(_frame)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	_frame.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("MINI-GAME LẬT THẺ, CHĂM SÓC THÚ & KỶ LỤC BẮC CỰC", Callable(self, "close_dialog")))

	_tabs = CACtrlTab.new(9935, Vector2.ZERO, Vector2(536.0, 30.0))
	_tabs.default_tab_size = Vector2(170.0, 28.0)
	vb.add_child(_tabs)

	_body = PanelContainer.new()
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(_body)
	vb.add_child(_body)

	# Tab 0: Lucky Card Flip (CLuckyCardSelectDlg / CGameCardWnd / CECardDlg)
	var p_card := VBoxContainer.new()
	p_card.add_theme_constant_override("separation", 10)
	_body.add_child(p_card)

	var c_lbl := CACtrlLabel.new(9938, "Chọn 1 trong 4 thẻ bài may mắn (CLuckyCardSelectDlg):")
	CAOrigUI.style_label_body(c_lbl, 12, CAOrigUI.COL_TEXT_NAVY)
	p_card.add_child(c_lbl)

	var c_row := HBoxContainer.new()
	c_row.alignment = BoxContainer.ALIGNMENT_CENTER
	c_row.add_theme_constant_override("separation", 10)
	p_card.add_child(c_row)

	for i in range(4):
		var b := CACtrlButton.new(9940 + i, Vector2.ZERO)
		b.bind_sprite(null, [], Vector2.ZERO, "THẺ #%d\n(?)" % (i + 1), Vector2(106.0, 118.0), "blue", false)
		var cap_i: int = i
		b.pressed.connect(func() -> void: _on_card_clicked(cap_i))
		c_row.add_child(b)
		_card_btns.append(b)

	var btn_rst := CACtrlButton.new(CMD_RESET_CARDS, Vector2.ZERO)
	btn_rst.bind_sprite(null, [], Vector2.ZERO, "XÁO LẠI THẺ BÀI", Vector2(150.0, 28.0), "gold", false)
	btn_rst.command_triggered.connect(_on_command)
	p_card.add_child(btn_rst)

	# Tab 1: Event Pet Care Cat & Dog (CTakeCareOfEventComponentCat / Dog)
	var p_care := VBoxContainer.new()
	p_care.visible = false
	p_care.add_theme_constant_override("separation", 10)
	_body.add_child(p_care)

	var cat_row := HBoxContainer.new()
	cat_row.add_theme_constant_override("separation", 8)
	p_care.add_child(cat_row)

	_cat_img = CACtrlImage.new(9945, Vector2.ZERO, Vector2(36.0, 36.0))
	_cat_img.set_playing(true, true)
	cat_row.add_child(_cat_img)

	var cat_lbl := CACtrlLabel.new(9946, "Mèo Con Sự Kiện (CTakeCareOfEventComponentCat):")
	cat_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_label_body(cat_lbl, 12, CAOrigUI.COL_TEXT_NAVY)
	cat_row.add_child(cat_lbl)

	_cat_bar = CACtrlBarSlider.new(9936, CACtrlBarSlider.EBarMode.MODE_PROGRESS, Vector2(500.0, 18.0))
	_cat_bar.fill_color = Color(1.0, 0.64, 0.24, 0.98)
	_cat_bar.show_percent_text = true
	_cat_bar.set_bar_value(float(cat_affection), false)
	p_care.add_child(_cat_bar)

	var dog_row := HBoxContainer.new()
	dog_row.add_theme_constant_override("separation", 8)
	p_care.add_child(dog_row)

	_dog_img = CACtrlImage.new(9947, Vector2.ZERO, Vector2(36.0, 36.0))
	_dog_img.set_playing(true, true)
	dog_row.add_child(_dog_img)

	var dog_lbl := CACtrlLabel.new(9948, "Cún Con Sự Kiện (CTakeCareOfEventComponentDog):")
	dog_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_label_body(dog_lbl, 12, CAOrigUI.COL_TEXT_NAVY)
	dog_row.add_child(dog_lbl)

	_dog_bar = CACtrlBarSlider.new(9937, CACtrlBarSlider.EBarMode.MODE_PROGRESS, Vector2(500.0, 18.0))
	_dog_bar.fill_color = Color(0.28, 0.72, 0.98, 0.98)
	_dog_bar.show_percent_text = true
	_dog_bar.set_bar_value(float(dog_affection), false)
	p_care.add_child(_dog_bar)

	var care_row := HBoxContainer.new()
	care_row.add_theme_constant_override("separation", 10)
	p_care.add_child(care_row)

	var btn_cat := CACtrlButton.new(CMD_CARE_CAT, Vector2.ZERO)
	btn_cat.bind_sprite(null, [], Vector2.ZERO, "Chăm Mèo (+10%)", Vector2(144.0, 30.0), "gold", false)
	btn_cat.command_triggered.connect(_on_command)
	care_row.add_child(btn_cat)

	var btn_dog := CACtrlButton.new(CMD_CARE_DOG, Vector2.ZERO)
	btn_dog.bind_sprite(null, [], Vector2.ZERO, "Chăm Cún (+10%)", Vector2(144.0, 30.0), "green", false)
	btn_dog.command_triggered.connect(_on_command)
	care_row.add_child(btn_dog)

	# Tab 2: Antarctic Daily Record (CDlgAntarcticDailyRecord)
	var p_rec := VBoxContainer.new()
	p_rec.visible = false
	p_rec.add_theme_constant_override("separation", 8)
	_body.add_child(p_rec)

	_record_lbl = CACtrlLabel.new(9949, "KỶ LỤC BẮC CỰC HÀNG NGÀY (CDlgAntarcticDailyRecord):\n• Số trận Snow Fight hôm nay: 3 trận\n• Kỷ lục đánh bại Gấu Tuyết nhanh nhất: 01:42\n• Chuỗi thắng Cao Thủ Huyền Thoại (Fighter of Legend): 2")
	_record_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_record_lbl, 12, CAOrigUI.COL_TEXT_NAVY)
	p_rec.add_child(_record_lbl)

	_tabs.add_tab("Lật Thẻ May Mắn", null, [], p_card)
	_tabs.add_tab("Chăm Thú Sự Kiện", null, [], p_care)
	_tabs.add_tab("Kỷ Lục Bắc Cực", null, [], p_rec)

	_status_lbl = CACtrlLabel.new(9950, "Chọn thẻ may mắn hoặc chăm sóc thú cưng sự kiện.")
	CAOrigUI.style_label_body(_status_lbl, 11, Color(1.0, 0.96, 0.78))
	vb.add_child(_status_lbl)

	var btn_close := CACtrlButton.new(CMD_CLOSE, Vector2.ZERO)
	btn_close.bind_sprite(null, [], Vector2.ZERO, "ĐÓNG", Vector2(110.0, 30.0), "blue", false)
	btn_close.command_triggered.connect(_on_command)
	vb.add_child(btn_close)


func _on_card_clicked(idx: int) -> void:
	if card_flipped:
		return
	card_flipped = true
	var rewards: Array = [100, 300, 500, 1000]
	var win_lucci: int = int(rewards[randi() % rewards.size()])
	for i in range(_card_btns.size()):
		var b: CACtrlButton = _card_btns[i]
		if i == idx:
			b.text = "TRÚNG!\n+%d L" % win_lucci
			b.fallback_label = b.text
			CAOrigUI.style_button(b, "gold")
		else:
			b.text = "Thẻ #%d\n(%d L)" % [i + 1, int(rewards[i])]
			b.fallback_label = b.text
	if ctx != null and ctx.item_inventory != null:
		ctx.item_inventory.lucci_balance += win_lucci
	if _status_lbl != null:
		_status_lbl.text = "Chúc mừng lật trúng +%d Lucci!" % win_lucci
	lucky_card_flipped.emit(idx, win_lucci)


func _on_command(cid: int) -> void:
	if cid == CMD_CLOSE:
		close_dialog()
	elif cid == CMD_RESET_CARDS:
		card_flipped = false
		for i in range(_card_btns.size()):
			var b: CACtrlButton = _card_btns[i]
			b.bind_sprite(img_lib, ["LuckyCard/LuckyCard_CardButton"], Vector2.ZERO, "THẺ #%d\n(?)" % (i + 1), Vector2(106.0, 118.0), "blue", false)
	elif cid == CMD_CARE_CAT:
		cat_affection = mini(100, cat_affection + 10)
		if _cat_bar != null:
			_cat_bar.set_bar_value(float(cat_affection), false)
		if _status_lbl != null:
			_status_lbl.text = "Mèo Con rất vui! Độ thân thiết: %d%%" % cat_affection
		pet_care_updated.emit("cat", cat_affection)
	elif cid == CMD_CARE_DOG:
		dog_affection = mini(100, dog_affection + 10)
		if _dog_bar != null:
			_dog_bar.set_bar_value(float(dog_affection), false)
		if _status_lbl != null:
			_status_lbl.text = "Cún Con rất vui! Độ thân thiết: %d%%" % dog_affection
		pet_care_updated.emit("dog", dog_affection)
