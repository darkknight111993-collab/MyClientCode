# @orig_class: CPetWnd, CPetBagDialog, CPetAI, CPetAIFollowOwner, CPetAIRoaming, CPetOwnerPlayer, CPetOwnerSquareNpc, CRPGSkillChargeDash, CGORPGSkillChargeDash, CPeerPlayerHackCheck, CPermissionMan, CPosStateReplayEntry
# @port_phase: P4_SHOP_ECONOMY
class_name PetAndCompanionWndView
extends CAUIPanel

# Authentic Crazy Arcade Pet Care Window & Pet Bag Dialog mirroring:
#   - CPetWnd / CPetBagDialog (pet roster, equip/unequip, feed, hunger & intimacy gauges)
#   - CPetAI / CPetAIFollowOwner / CPetAIRoaming / CPetOwnerPlayer / CPetOwnerSquareNpc

signal pet_equipped(pet_id: String, ai_mode: int)
signal pet_fed(pet_id: String, intimacy: int)
signal dialog_closed

enum EPetAIMode {
	AI_FOLLOW_OWNER = 0,
	AI_ROAMING = 1,
}

const CMD_EQUIP_PET: int = 9301
const CMD_FEED_PET: int = 9302
const CMD_TOGGLE_AI: int = 9303
const CMD_CLOSE: int = 9304

var ctx: AppContext = null
var img_lib: CAImageLib = null
var pets: Array[Dictionary] = [
	{"id": "pet_turtle", "name": "Rùa Xanh Nhanh Nhẹn", "sprite": "Pet/Pet001_WalkingDown", "hunger": 82, "intimacy": 65, "ai": EPetAIMode.AI_FOLLOW_OWNER, "equipped": true},
	{"id": "pet_owl", "name": "Cú Mèo Tinh Anh", "sprite": "Pet/Pet002_WalkingDown", "hunger": 64, "intimacy": 40, "ai": EPetAIMode.AI_ROAMING, "equipped": false},
	{"id": "pet_ufo", "name": "Đĩa Bay Mini", "sprite": "Pet/Pet003_WalkingDown", "hunger": 95, "intimacy": 90, "ai": EPetAIMode.AI_FOLLOW_OWNER, "equipped": false},
]
var selected_pet_idx: int = 0

var _inner_box: PanelContainer = null
var _pet_preview_img: CACtrlImage = null
var _heart_icon_img: CACtrlImage = null
var _pet_list: CACtrlListCombo = null
var _hunger_bar: CACtrlBarSlider = null
var _intimacy_bar: CACtrlBarSlider = null
var _info_lbl: CACtrlLabel = null
var _status_lbl: CACtrlLabel = null


func _init() -> void:
	super._init(9300, Vector2(140.0, 96.0), Vector2(520.0, 412.0))
	visible = false
	draw_fallback_frame = false
	_build_ui()
	command_received.connect(_on_command)


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib) -> void:
	ctx = p_ctx
	img_lib = p_img_lib
	if img_lib != null:
		var has_orig_bg: bool = apply_dialog_bg_skin(img_lib, "pet")
		if _inner_box != null:
			if has_orig_bg:
				_inner_box.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.92, 0.97, 1.0, 0.36), Color(0.32, 0.68, 0.98, 0.58), 8, 1, 8, 8, 0))
			else:
				CAOrigUI.style_inner_panel(_inner_box)
		if _heart_icon_img != null:
			_heart_icon_img.keep_aspect = true
			_heart_icon_img.bind_sprite(img_lib, ["MyInfo/MP_Pet_Heart"], Vector2.ZERO, false, Vector2(18.0, 18.0), false)
		CAUISkinRegistry.bind_tree_buttons(self, img_lib, {
			CMD_EQUIP_PET: "inven_equip",
			CMD_FEED_PET: "pet_feed",
			CMD_TOGGLE_AI: "pet_upgrade",
			CMD_CLOSE: "common_close",
		})
	_refresh_selected_pet()


func open_pet_window() -> void:
	_refresh_pet_list()
	_refresh_selected_pet()
	visible = true
	move_spring_to(Vector2(140.0, 96.0), Vector2(140.0, 68.0))


func close_dialog() -> void:
	visible = false
	dialog_closed.emit()


func _refresh_pet_list() -> void:
	if _pet_list == null:
		return
	_pet_list.clear_items()
	for p: Dictionary in pets:
		var eq_tag: String = " [Đang mang]" if bool(p.get("equipped", false)) else ""
		var ai_tag: String = "Đi theo" if int(p.get("ai", 0)) == EPetAIMode.AI_FOLLOW_OWNER else "Tự do"
		_pet_list.add_entry("%s%s — AI: %s" % [str(p.get("name", "Pet")), eq_tag, ai_tag])
	selected_pet_idx = clampi(selected_pet_idx, 0, maxi(0, pets.size() - 1))
	_pet_list.select_entry(selected_pet_idx)


func _refresh_selected_pet() -> void:
	if pets.is_empty():
		return
	var p: Dictionary = pets[clampi(selected_pet_idx, 0, pets.size() - 1)]
	var hunger: int = int(p.get("hunger", 80))
	var intimacy: int = int(p.get("intimacy", 50))
	var ai_mode: int = int(p.get("ai", EPetAIMode.AI_FOLLOW_OWNER))
	var spr: String = str(p.get("sprite", "Pet/Pet001_WalkingDown"))
	if _pet_preview_img != null and img_lib != null:
		_pet_preview_img.keep_aspect = true
		_pet_preview_img.bind_sprite(img_lib, [spr, "Pet/Pet001_WalkingDown"], Vector2.ZERO, false, Vector2(82.0, 82.0), true)
	if _hunger_bar != null:
		_hunger_bar.set_bar_value(float(hunger), false)
	if _intimacy_bar != null:
		_intimacy_bar.set_bar_value(float(intimacy), false)
	if _info_lbl != null:
		_info_lbl.text = "Thú cưng: %s\nHành vi AI: %s\nKỹ năng đồng hành: RPG Charge Dash (+Tốc độ & Đẩy lùi)" % [
			str(p.get("name", "")),
			"Đi theo chủ nhân (CPetAIFollowOwner)" if ai_mode == EPetAIMode.AI_FOLLOW_OWNER else "Tự do dạo chơi (CPetAIRoaming)",
		]


func _build_ui() -> void:
	var frame := PanelContainer.new()
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	CAOrigUI.style_dialog_panel(frame)
	add_child(frame)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	frame.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("THÚ CƯNG & TÚI THÚ CƯNG (CPetWnd / CPetBagDialog)", Callable(self, "close_dialog")))

	_inner_box = PanelContainer.new()
	_inner_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(_inner_box)
	vb.add_child(_inner_box)

	var ivb := VBoxContainer.new()
	ivb.add_theme_constant_override("separation", 8)
	_inner_box.add_child(ivb)

	var top_split := HBoxContainer.new()
	top_split.add_theme_constant_override("separation", 10)
	ivb.add_child(top_split)

	_pet_preview_img = CACtrlImage.new(0, Vector2.ZERO, Vector2(84.0, 84.0))
	_pet_preview_img.fallback_fill = Color(0.84, 0.94, 1.0, 0.50)
	_pet_preview_img.fallback_border = Color(0.32, 0.66, 0.96, 0.85)
	top_split.add_child(_pet_preview_img)

	_pet_list = CACtrlListCombo.new(9310, CACtrlListCombo.EListMode.MODE_LISTBOX, Vector2(380.0, 108.0))
	_pet_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pet_list.item_selected.connect(func(idx: int, _t: String) -> void:
		selected_pet_idx = idx
		_refresh_selected_pet()
	)
	top_split.add_child(_pet_list)

	_info_lbl = CACtrlLabel.new(0, "")
	_info_lbl.apply_body_style(12, CAOrigUI.COL_TEXT_NAVY, true)
	ivb.add_child(_info_lbl)

	var h_row := HBoxContainer.new()
	h_row.add_theme_constant_override("separation", 8)
	ivb.add_child(h_row)
	var h_lbl := CACtrlLabel.new(0, "Độ no bụng:")
	h_lbl.custom_minimum_size = Vector2(96.0, 0.0)
	h_lbl.apply_body_style(11, CAOrigUI.COL_TEXT_NAVY)
	h_row.add_child(h_lbl)
	_hunger_bar = CACtrlBarSlider.new(9311, CACtrlBarSlider.EBarMode.MODE_PROGRESS, Vector2(320.0, 16.0))
	_hunger_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hunger_bar.fill_color = Color(0.28, 0.84, 0.36, 0.98)
	_hunger_bar.show_percent_text = true
	h_row.add_child(_hunger_bar)

	var i_row := HBoxContainer.new()
	i_row.add_theme_constant_override("separation", 6)
	ivb.add_child(i_row)
	_heart_icon_img = CACtrlImage.new(0, Vector2.ZERO, Vector2(18.0, 18.0))
	i_row.add_child(_heart_icon_img)
	var i_lbl := CACtrlLabel.new(0, "Độ thân mật:")
	i_lbl.custom_minimum_size = Vector2(82.0, 0.0)
	i_lbl.apply_body_style(11, CAOrigUI.COL_TEXT_NAVY)
	i_row.add_child(i_lbl)
	_intimacy_bar = CACtrlBarSlider.new(9312, CACtrlBarSlider.EBarMode.MODE_PROGRESS, Vector2(310.0, 16.0))
	_intimacy_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_intimacy_bar.fill_color = Color(0.96, 0.44, 0.72, 0.98)
	_intimacy_bar.show_percent_text = true
	i_row.add_child(_intimacy_bar)

	_status_lbl = CACtrlLabel.new(0, "Chọn thú cưng để trang bị, cho ăn hoặc đổi chế độ AI.")
	_status_lbl.apply_body_style(11, Color(0.14, 0.42, 0.70))
	ivb.add_child(_status_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 8)
	vb.add_child(btn_row)

	var btn_eq := CACtrlButton.new(CMD_EQUIP_PET, Vector2.ZERO)
	btn_eq.bind_sprite(null, [], Vector2.ZERO, "MANG THEO", Vector2(114.0, 30.0), "gold", false)
	btn_eq.command_triggered.connect(_on_command)
	btn_row.add_child(btn_eq)

	var btn_feed := CACtrlButton.new(CMD_FEED_PET, Vector2.ZERO)
	btn_feed.bind_sprite(null, [], Vector2.ZERO, "CHO ĂN (50 L)", Vector2(118.0, 30.0), "green", false)
	btn_feed.command_triggered.connect(_on_command)
	btn_row.add_child(btn_feed)

	var btn_ai := CACtrlButton.new(CMD_TOGGLE_AI, Vector2.ZERO)
	btn_ai.bind_sprite(null, [], Vector2.ZERO, "ĐỔI AI", Vector2(96.0, 30.0), "blue", false)
	btn_ai.command_triggered.connect(_on_command)
	btn_row.add_child(btn_ai)

	var btn_close := CACtrlButton.new(CMD_CLOSE, Vector2.ZERO)
	btn_close.bind_sprite(null, [], Vector2.ZERO, "ĐÓNG", Vector2(88.0, 30.0), "red", false)
	btn_close.command_triggered.connect(_on_command)
	btn_row.add_child(btn_close)

	_refresh_pet_list()
	_refresh_selected_pet()


func _on_command(cid: int) -> void:
	if cid == CMD_CLOSE:
		close_dialog()
		return
	if pets.is_empty():
		return
	var p: Dictionary = pets[clampi(selected_pet_idx, 0, pets.size() - 1)]
	if cid == CMD_EQUIP_PET:
		for other: Dictionary in pets:
			other["equipped"] = false
		p["equipped"] = true
		_refresh_pet_list()
		_refresh_selected_pet()
		if _status_lbl != null:
			_status_lbl.text = "Đã mang theo thú cưng: %s" % str(p.get("name", ""))
		pet_equipped.emit(str(p.get("id", "")), int(p.get("ai", 0)))
	elif cid == CMD_FEED_PET:
		if ctx != null and ctx.item_inventory != null and ctx.item_inventory.lucci_balance >= 50:
			ctx.item_inventory.lucci_balance -= 50
		p["hunger"] = mini(100, int(p.get("hunger", 80)) + 15)
		p["intimacy"] = mini(100, int(p.get("intimacy", 50)) + 5)
		_refresh_selected_pet()
		if _status_lbl != null:
			_status_lbl.text = "Đã cho %s ăn ngon lành! (+15 No, +5 Thân mật)" % str(p.get("name", ""))
		pet_fed.emit(str(p.get("id", "")), int(p.get("intimacy", 50)))
	elif cid == CMD_TOGGLE_AI:
		var cur: int = int(p.get("ai", EPetAIMode.AI_FOLLOW_OWNER))
		p["ai"] = EPetAIMode.AI_ROAMING if cur == EPetAIMode.AI_FOLLOW_OWNER else EPetAIMode.AI_FOLLOW_OWNER
		_refresh_pet_list()
		_refresh_selected_pet()
