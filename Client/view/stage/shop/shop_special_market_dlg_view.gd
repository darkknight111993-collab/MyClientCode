# @orig_class: CBbokkiShopDlg, CFishingShopDialog, CGCouponShopDlg, CMagicBookMarketBuyDlg, CUserMarketBuyDlg, CLucciEnterDlg, CLucciEvent, CMon2LucciBoxComponentUI, CPlayGameDlg, CPlayMapInfoList, CPracticeDlg
# @port_phase: P4_SHOP_ECONOMY
class_name ShopSpecialMarketDlgView
extends CAUIPanel

# Unified Crazy Arcade Special Economy & Market Shop Dialog mirroring:
#   - CBbokkiShopDlg (Gachapon / Lucky Draw Shop)
#   - CFishingShopDialog (Fishing Bait & Rod Shop)
#   - CGCouponShopDlg (G-Coupon Exchange)
#   - CMagicBookMarketBuyDlg / CUserMarketBuyDlg (Player Auction & Magic Book Market)
#   - CLucciEnterDlg / CLucciEvent / CMon2LucciBoxComponentUI
#   - CPlayGameDlg / CPlayMapInfoList / CPracticeDlg

signal special_purchase_made(market_key: String, item_name: String, cost_lucci: int)
signal practice_map_launched(map_name: String)
signal dialog_closed

const CMD_BUY_SPECIAL: int = 9201
const CMD_ROLL_BBOKKI: int = 9202
const CMD_START_PRACTICE: int = 9203
const CMD_CLOSE: int = 9204

const SPECIAL_LISTINGS: Array = [
	{"market": "bbokki", "name": "Vé Quay Bbokki Cao Cấp (x1)", "cost": 500, "item_id": 4101},
	{"market": "fishing", "name": "Cần Câu Vàng + 20 Mồi Thơm", "cost": 800, "item_id": 4201},
	{"market": "coupon", "name": "Gói Đổi G-Coupon — Kim Châm x10", "cost": 300, "item_id": 4301},
	{"market": "market", "name": "[Chợ Người Chơi] Sách Phép Băng Giá", "cost": 1200, "item_id": 4401},
	{"market": "lucci_box", "name": "Rương Lucci Monster2 May Mắn", "cost": 400, "item_id": 4501},
]

const PRACTICE_MAPS: Array = [
	"Patrit01 (Làng Khò Khò)",
	"Forest01 (Rừng Xanh)",
	"Pirate01 (Đảo Hải Tặc)",
	"Ice01 (Vương Quốc Tuyết)",
	"Factory01 (Nhà Máy)",
]

var ctx: AppContext = null
var img_lib: CAImageLib = null
var selected_listing_idx: int = 0
var selected_map_idx: int = 0

var _tabs: CACtrlTab = null
var _market_list: CACtrlListCombo = null
var _map_list: CACtrlListCombo = null
var _lucci_lbl: Label = null
var _status_lbl: Label = null


func _init() -> void:
	super._init(9200, Vector2(110.0, 80.0), Vector2(580.0, 436.0))
	visible = false
	draw_fallback_frame = false
	_build_ui()
	command_received.connect(_on_command)


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib) -> void:
	ctx = p_ctx
	img_lib = p_img_lib
	if img_lib != null:
		var bg: CAImageResource = img_lib.load_sprite_candidates([
			"UserMarket/Stage",
			"MagicBookMarket/Stage",
			"Shop/Stage",
		])
		if bg != null and bg.is_valid():
			set_bg_image(bg)
		CAUISkinRegistry.bind_tree_buttons(self, img_lib, {
			CMD_BUY_SPECIAL: "market_buy",
			CMD_ROLL_BBOKKI: "shop_magic_open",
			CMD_START_PRACTICE: "common_ok",
			CMD_CLOSE: "market_back",
		})
	_refresh_balance()


func open_market(tab_idx: int = 0) -> void:
	_refresh_balance()
	if _tabs != null:
		_tabs.select_tab(tab_idx, false)
	visible = true
	move_spring_to(Vector2(110.0, 80.0), Vector2(110.0, 56.0))


func close_dialog() -> void:
	visible = false
	dialog_closed.emit()


func _refresh_balance() -> void:
	var lucci: int = ctx.item_inventory.lucci_balance if ctx != null and ctx.item_inventory != null else 5000
	if _lucci_lbl != null:
		_lucci_lbl.text = "Số dư Lucci hiện tại: %d Lucci" % lucci


func _build_ui() -> void:
	var frame := PanelContainer.new()
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	CAOrigUI.style_dialog_panel(frame)
	add_child(frame)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	frame.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("CHỢ ĐẶC BIỆT, BBOKKI, CÂU CÁ & LUYỆN TẬP", Callable(self, "close_dialog")))

	_lucci_lbl = Label.new()
	_lucci_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	CAOrigUI.style_label_title(_lucci_lbl, 12, Color(1.0, 0.92, 0.42))
	vb.add_child(_lucci_lbl)

	_tabs = CACtrlTab.new(9210, Vector2.ZERO, Vector2(556.0, 30.0))
	_tabs.default_tab_size = Vector2(175.0, 28.0)
	vb.add_child(_tabs)

	var body := PanelContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(body)
	vb.add_child(body)

	# Page 0: Special Markets (Bbokki / Fishing / G-Coupon / UserMarket / LucciBox)
	var p_market := VBoxContainer.new()
	p_market.add_theme_constant_override("separation", 8)
	body.add_child(p_market)

	_market_list = CACtrlListCombo.new(9211, CACtrlListCombo.EListMode.MODE_LISTBOX, Vector2(536.0, 175.0))
	for raw in SPECIAL_LISTINGS:
		var d: Dictionary = raw as Dictionary
		_market_list.add_entry("%s — %d Lucci" % [str(d.get("name", "")), int(d.get("cost", 0))])
	_market_list.item_selected.connect(func(idx: int, _t: String) -> void: selected_listing_idx = idx)
	_market_list.select_entry(0)
	p_market.add_child(_market_list)

	var m_btns := HBoxContainer.new()
	m_btns.add_theme_constant_override("separation", 10)
	p_market.add_child(m_btns)

	var btn_buy := CACtrlButton.new(CMD_BUY_SPECIAL, Vector2.ZERO)
	btn_buy.bind_sprite(null, [], Vector2.ZERO, "MUA MỤC ĐÃ CHỌN", Vector2(160.0, 32.0), "gold", false)
	btn_buy.command_triggered.connect(_on_command)
	m_btns.add_child(btn_buy)

	var btn_roll := CACtrlButton.new(CMD_ROLL_BBOKKI, Vector2.ZERO)
	btn_roll.bind_sprite(null, [], Vector2.ZERO, "QUAY BBOKKI (500 L)", Vector2(166.0, 32.0), "green", false)
	btn_roll.command_triggered.connect(_on_command)
	m_btns.add_child(btn_roll)

	# Page 1: Practice / Play Map Selector (CPlayGameDlg / CPlayMapInfoList / CPracticeDlg)
	var p_prac := VBoxContainer.new()
	p_prac.visible = false
	p_prac.add_theme_constant_override("separation", 8)
	body.add_child(p_prac)

	_map_list = CACtrlListCombo.new(9212, CACtrlListCombo.EListMode.MODE_LISTBOX, Vector2(536.0, 175.0))
	for m_str in PRACTICE_MAPS:
		_map_list.add_entry(str(m_str))
	_map_list.item_selected.connect(func(idx: int, _t: String) -> void: selected_map_idx = idx)
	_map_list.select_entry(0)
	p_prac.add_child(_map_list)

	var btn_prac := CACtrlButton.new(CMD_START_PRACTICE, Vector2.ZERO)
	btn_prac.bind_sprite(null, [], Vector2.ZERO, "VÀO PHÒNG LUYỆN TẬP", Vector2(190.0, 32.0), "gold", false)
	btn_prac.command_triggered.connect(_on_command)
	p_prac.add_child(btn_prac)

	_tabs.add_tab("Chợ Đặc Biệt & Bbokki", null, [], p_market)
	_tabs.add_tab("Bản Đồ Luyện Tập", null, [], p_prac)

	_status_lbl = Label.new()
	_status_lbl.text = "Chọn vật phẩm chợ đặc biệt hoặc quay Bbokki may mắn."
	CAOrigUI.style_label_body(_status_lbl, 11, Color(1.0, 0.96, 0.78))
	vb.add_child(_status_lbl)

	var btn_close := CACtrlButton.new(CMD_CLOSE, Vector2.ZERO)
	btn_close.bind_sprite(null, [], Vector2.ZERO, "ĐÓNG", Vector2(110.0, 30.0), "blue", false)
	btn_close.command_triggered.connect(_on_command)
	vb.add_child(btn_close)


func _on_command(cid: int) -> void:
	if cid == CMD_CLOSE:
		close_dialog()
	elif cid == CMD_BUY_SPECIAL:
		if selected_listing_idx < 0 or selected_listing_idx >= SPECIAL_LISTINGS.size():
			return
		var entry: Dictionary = SPECIAL_LISTINGS[selected_listing_idx] as Dictionary
		var cost: int = int(entry.get("cost", 0))
		var nm: String = str(entry.get("name", "Vật phẩm"))
		var iid: int = int(entry.get("item_id", 4100))
		var mkey: String = str(entry.get("market", "special"))
		if ctx != null and ctx.item_inventory != null:
			if ctx.item_inventory.lucci_balance < cost:
				_set_status("Không đủ Lucci để mua %s!" % nm)
				return
			ctx.item_inventory.lucci_balance -= cost
			ctx.item_inventory.add_user_item(iid, nm, UserItem.CATEGORY_CONSUME, UserItem.SLOT_NONE, 1, -1)
			_refresh_balance()
		_set_status("Đã mua thành công: %s (-%d Lucci)" % [nm, cost])
		special_purchase_made.emit(mkey, nm, cost)
	elif cid == CMD_ROLL_BBOKKI:
		if ctx != null and ctx.item_inventory != null:
			if ctx.item_inventory.lucci_balance < 500:
				_set_status("Cần 500 Lucci để quay Bbokki!")
				return
			ctx.item_inventory.lucci_balance -= 500
			var reward_lucci: int = [200, 500, 1000, 1500][randi() % 4]
			ctx.item_inventory.lucci_balance += reward_lucci
			_refresh_balance()
			_set_status("Quay Bbokki trúng thưởng +%d Lucci!" % reward_lucci)
			special_purchase_made.emit("bbokki_roll", "Lucci Bonus", 500)
	elif cid == CMD_START_PRACTICE:
		var m_label: String = str(PRACTICE_MAPS[clampi(selected_map_idx, 0, PRACTICE_MAPS.size() - 1)])
		var map_code: String = m_label.split(" ")[0]
		close_dialog()
		practice_map_launched.emit(map_code)


func _set_status(msg: String) -> void:
	if _status_lbl != null:
		_status_lbl.text = msg
