# @orig_class: CMyPageWnd, CMyPageDialog, CUserPageWnd, CUserPageDialog, CGamePartyWnd, CUserListUIWnd, CSelectUserDlg, CGameIdListDlg, CNormalPortraitWnd, CEmotionWnd, CEmotionPopupDlg, CBomberDecoDlg, CGradeIconDrawer, CGradeIconTab, CAutoMatchingWnd, CRoomDetailInfoDialog, CGlobalButtonDlg, CGlobalButtonMenuDlg, CSquareSelfMenuDlg, CSquareOtherMenuDlg, CMainWnd, CGameWnd, CLoadingDlg, CLoadingDlgEx, CMoveAreaLoadingDlg, CConfusedFightLoading, CConfusedFightInfoDlg, CWaitForConnSvrDlg, CFailedToConnSvrDlg, CNoticeDlgWithoutButton, CLevelNoticeDlg, CMapStartTooltip, CContractDlg, CRegulationDlg, CRefundDlg, CSelectedShutDownCertifyDlg, CSelectedShutDownInduceDlg, CSimpleGameUserTransNotifyDlg, CNewMemberShipRegDlg, CNewUserDlg, CNewUserSuccessDlg, CNewUserWelcomeDlg, CSimpleNewUserDlg, CNMMainFrameDlg, CNMPopupDlg, CSmsDlg, CSmsDeleteDlg, CWebWnd, CWebDlg, CWebControl
# @port_phase: P5_SOCIAL_MODES
class_name ProfilePartySystemDlgView
extends CAUIPanel

# Unified Crazy Arcade Personal Info (CMyPageWnd / CMyInfoDlg), Direct Equipment/Wardrobe
# (CInventoryWndStrategyMyInfo), Emote/Grade Drawer, Party/AutoMatch & System Notice Hub.

signal emotion_triggered(emote_code: String)
signal auto_match_requested(mode_label: String)
signal item_equipped_changed(item_sn: int, equipped: bool)
signal dialog_closed

const CMD_AUTO_MATCH: int = 9951
const CMD_CLOSE: int = 9952
const CMD_SAVE_MEMO: int = 9953
const CMD_GO_EQUIP: int = 9954
const CMD_EQUIP: int = 9961
const CMD_UNEQUIP: int = 9962
const CMD_LOCK_TOGGLE: int = 9963
const CMD_UNEQUIP_ALL: int = 9964

const EMOTES: Array = [
	{"code": "smile", "label": "😊 Cười tươi"},
	{"code": "wink", "label": "😉 Nháy mắt"},
	{"code": "angry", "label": "😠 Tức giận"},
	{"code": "cry", "label": "😢 Khóc nhè"},
	{"code": "cheer", "label": "🎉 Cổ vũ"},
	{"code": "gg", "label": "👍 Hay lắm!"},
]

const SLOT_LABELS: Dictionary = {
	CosmeticRegistry.SLOT_HEAD: "Mũ / Nón",
	CosmeticRegistry.SLOT_ACCESSORY: "Cánh / Phụ kiện",
	CosmeticRegistry.SLOT_CLOTH: "Áo / Trang phục",
	CosmeticRegistry.SLOT_FACE: "Kính / Mặt",
	CosmeticRegistry.SLOT_SLOT_BG: "Nền ô phòng",
	CosmeticRegistry.SLOT_EFFECT: "Hào quang",
	CosmeticRegistry.SLOT_FRAME: "Khung cấp bậc",
	CosmeticRegistry.SLOT_BOMB: "Bóng nước",
	CosmeticRegistry.SLOT_FLAG: "Cờ hiệu",
	CosmeticRegistry.SLOT_PET: "Thú cưng",
	CosmeticRegistry.SLOT_MOTION_BLUR: "Vệt chạy",
	CosmeticRegistry.SLOT_ID_DECO: "Khung tên",
	CosmeticRegistry.SLOT_EMOTE: "Biểu cảm",
	CosmeticRegistry.SLOT_SHIP: "Phương tiện",
}

const EQUIP_SLOT_ORDER: Array[int] = [
	CosmeticRegistry.SLOT_HEAD,
	CosmeticRegistry.SLOT_FACE,
	CosmeticRegistry.SLOT_CLOTH,
	CosmeticRegistry.SLOT_ACCESSORY,
	CosmeticRegistry.SLOT_EFFECT,
	CosmeticRegistry.SLOT_BOMB,
	CosmeticRegistry.SLOT_FLAG,
	CosmeticRegistry.SLOT_FRAME,
	CosmeticRegistry.SLOT_SLOT_BG,
	CosmeticRegistry.SLOT_ID_DECO,
	CosmeticRegistry.SLOT_PET,
	CosmeticRegistry.SLOT_MOTION_BLUR,
	CosmeticRegistry.SLOT_SHIP,
]

var ctx: AppContext = null
var img_lib: CAImageLib = null
var icon_renderer: CAIconRenderer = null

var active_category: int = -1
var search_text: String = ""
var visible_items: Array[UserItem] = []
var selected_item: UserItem = null
var _has_orig_bg: bool = false

var _frame: PanelContainer = null
var _body: PanelContainer = null
var _tabs: CACtrlTab = null
# Tab 0: Personal Profile
var _avatar_view: CAGameSlotView = null
var _char_stats_lbl: CACtrlLabel = null
var _memo_edit: CACtrlEdit = null
var _identity_lbl: CACtrlLabel = null
var _exp_bar: CACtrlBarSlider = null
var _combat_lbl: CACtrlLabel = null
var _social_lbl: CACtrlLabel = null
var _equipped_summary_lbl: CACtrlLabel = null
var _grade_badge_img: CACtrlImage = null
var _couple_badge_img: CACtrlImage = null
# Tab 1: Direct Equipment / Wardrobe
var _equip_avatar_view: CAGameSlotView = null
var _equipped_list: ItemList = null
var _equipped_list_sns: Array[int] = []
var _cat_tabs: CACtrlTab = null
var _search_edit: CACtrlEdit = null
var _equip_grid: GridContainer = null
var _item_detail_lbl: CACtrlLabel = null
# Tab 2 & 3
var _party_list: CACtrlListCombo = null
var _loading_bar: CACtrlBarSlider = null
var _notice_img: CACtrlImage = null
var _notice_lbl: CACtrlLabel = null
var _status_lbl: CACtrlLabel = null


func _init() -> void:
	super._init(9950, Vector2(56.0, 38.0), Vector2(688.0, 524.0))
	visible = false
	draw_fallback_frame = false
	_build_ui()
	command_received.connect(_on_command)


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib) -> void:
	ctx = p_ctx
	img_lib = p_img_lib
	icon_renderer = CAIconRenderer.new(img_lib, null)
	_has_orig_bg = false
	if img_lib != null:
		var bg: CAImageResource = img_lib.load_sprite_candidates([
			"MyInfo/MP_BackProfile",
			"MyInfo/Dlg_MI-Dialog",
			"RPGMyInfo/RPG_MP_Stage",
			"Couple/CC_BackMyinfoCouple",
		])
		if bg != null and bg.is_valid():
			set_bg_image(bg)
			_has_orig_bg = true
		CAUISkinRegistry.bind_tree_buttons(self, img_lib, {
			CMD_SAVE_MEMO: "common_ok",
			CMD_GO_EQUIP: "inven_equip",
			CMD_EQUIP: "inven_equip",
			CMD_UNEQUIP: "inven_unequip",
			CMD_LOCK_TOGGLE: "inven_lock",
			CMD_UNEQUIP_ALL: "shop_reset",
			CMD_AUTO_MATCH: "lobby_quick",
			CMD_CLOSE: "common_close",
		})
		if _grade_badge_img != null:
			_grade_badge_img.bind_sprite(img_lib, ["MyInfo/MP_BackInfoRecord", "MyInfo/MP_BackProfile"], Vector2.ZERO, false, Vector2(36.0, 36.0), false)
		if _couple_badge_img != null:
			_couple_badge_img.bind_sprite(img_lib, ["Couple/CC_CoupleRing", "MyInfo/MP_Back_MyinfoGuild"], Vector2.ZERO, false, Vector2(32.0, 32.0), false)
		if _notice_img != null:
			_notice_img.bind_sprite(img_lib, ["MyInfo/Event_Back", "NoticeImg/Notice2PW"], Vector2.ZERO, false, Vector2(64.0, 48.0), false)
	if _frame != null:
		if _has_orig_bg:
			_frame.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		else:
			CAOrigUI.style_dialog_panel(_frame)
	if _body != null:
		if _has_orig_bg:
			_body.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.95, 0.98, 1.0, 0.80), Color(0.56, 0.78, 0.96, 0.90), 8, 1, 8, 8, 0))
		else:
			CAOrigUI.style_inner_panel(_body)
	_refresh_all()


func open_profile(tab_idx: int = 0) -> void:
	if ctx != null:
		ctx.ensure_shop_catalog_loaded()
	_refresh_all()
	if _tabs != null:
		_tabs.select_tab(tab_idx, false)
	visible = true
	if ctx != null:
		ctx.emit_ui_sound("Bt_c_Pop")
	move_spring_to(Vector2(56.0, 38.0), Vector2(56.0, 20.0))


func show_system_notice(message: String, loading_pct: float = 100.0) -> void:
	if _notice_lbl != null:
		_notice_lbl.text = message
	if _loading_bar != null:
		_loading_bar.set_bar_value(clampf(loading_pct, 0.0, 100.0), false)
	open_profile(3)


func close_dialog() -> void:
	visible = false
	dialog_closed.emit()


static func _compute_grade_label(level: int) -> String:
	if level >= 50:
		return "Huyền Thoại (Lv.%d)" % level
	if level >= 35:
		return "Kim Cương (Lv.%d)" % level
	if level >= 20:
		return "Bạch Kim (Lv.%d)" % level
	if level >= 10:
		return "Vàng (Lv.%d)" % level
	if level >= 5:
		return "Bạc (Lv.%d)" % level
	return "Tân Binh Đồng (Lv.%d)" % maxi(1, level)


static func _get_slot_label(slot_id: int) -> String:
	if SLOT_LABELS.has(slot_id):
		return str(SLOT_LABELS[slot_id])
	if slot_id < 0:
		return "Tiêu hao"
	return "Ô #%d" % slot_id


func _resolve_title_label(title_id: int) -> String:
	if title_id <= 0:
		return "Chưa đeo danh hiệu"
	match title_id:
		1:
			return "[Tân Binh Làng Khò Khò]"
		2:
			return "[Bậc Thầy Bóng Nước]"
		3:
			return "[Anh Hùng CA Hero]"
		_:
			return "Danh hiệu #%d" % title_id


func _refresh_all() -> void:
	_refresh_profile()
	_refresh_equip_tab()


func _refresh_profile() -> void:
	var pname: String = ctx.player_name if ctx != null and not ctx.player_name.is_empty() else "Player1"
	var acc_id: String = ctx.active_account_id if ctx != null and not ctx.active_account_id.is_empty() else "local_guest"
	var role: String = ctx.active_account_role if ctx != null and not ctx.active_account_role.is_empty() else "PLAYER"
	var gname: String = ctx.active_guild_name if ctx != null and not ctx.active_guild_name.is_empty() else "Chưa gia nhập Bang"
	var lucci: int = ctx.item_inventory.lucci_balance if ctx != null and ctx.item_inventory != null else 5000
	var cash: int = ctx.item_inventory.cash_balance if ctx != null and ctx.item_inventory != null else 0
	var char_id: int = ctx.selected_character_id if ctx != null else 0
	var loadout: Dictionary = ctx.get_active_cosmetic_loadout() if ctx != null else {}
	var p_lv: int = ctx.profile_mgr.level if (ctx != null and ctx.profile_mgr != null) else 1

	if _avatar_view != null:
		_avatar_view.bind_slot(img_lib, null, char_id, loadout, pname, "myinfo", -1, p_lv)
	if _equip_avatar_view != null:
		_equip_avatar_view.bind_slot(img_lib, null, char_id, loadout, pname, "myinfo", -1, p_lv)

	# Character name + real BomberAttr base/max stats
	var cname: String = CAOrigUI.get_char_vn_name(char_id)
	var ccode: String = CharacterCatalog.get_char_code(char_id)
	var cstats: Dictionary = MatchController._get_char_base_stats(char_id)
	if _char_stats_lbl != null:
		_char_stats_lbl.text = "%s (%s)\nBóng: %d/%d  •  Tia: %d/%d  •  Tốc: %d/%d" % [
			cname,
			ccode,
			int(cstats.get("bombs_init", 1)),
			int(cstats.get("bombs_max", 8)),
			int(cstats.get("power_init", 1)),
			int(cstats.get("power_max", 7)),
			int(cstats.get("speed_init", 5)),
			int(cstats.get("speed_max", 8)),
		]

	# ProfileMgr: Level, EXP, Wins/Losses/Draws, Title, Status Memo
	var lvl: int = 1
	var cur_exp: int = 0
	var req_exp: int = 200
	var wins: int = 0
	var losses: int = 0
	var draws: int = 0
	var title_id: int = -1
	var memo: String = ""
	if ctx != null and ctx.profile_mgr != null:
		lvl = ctx.profile_mgr.level
		cur_exp = ctx.profile_mgr.exp
		req_exp = maxi(1, ctx.profile_mgr.get_required_exp_for_next_level())
		wins = ctx.profile_mgr.wins
		losses = ctx.profile_mgr.losses
		draws = ctx.profile_mgr.draws
		title_id = ctx.profile_mgr.equipped_title_id
		memo = ctx.profile_mgr.status_message

	if _memo_edit != null and _memo_edit.text != memo:
		_memo_edit.text = memo

	if _identity_lbl != null:
		_identity_lbl.text = "%s  [%s • %s]\nCấp bậc: %s  |  EXP: %d / %d\nSố dư: %d Lucci  •  %d Cash" % [
			pname,
			acc_id,
			role,
			_compute_grade_label(lvl),
			cur_exp,
			req_exp,
			lucci,
			cash,
		]

	if _exp_bar != null:
		var pct: float = clampf((float(cur_exp) / float(req_exp)) * 100.0, 0.0, 100.0)
		_exp_bar.set_bar_value(pct, false)

	# Combat & Ladder Stats
	var total_m: int = wins + losses + draws
	var win_rate: float = (float(wins) / float(total_m) * 100.0) if total_m > 0 else 0.0
	var lad_rating: int = 1000
	var lad_season: String = "Season 1"
	var lad_record: String = "0T-0B"
	if ctx != null and ctx.ladder_man != null:
		if ctx.ladder_man.current_season != null:
			lad_season = ctx.ladder_man.current_season.season_title
		var linfo: LadderInfo = ctx.ladder_man.my_ladder_info
		if linfo != null:
			lad_rating = linfo.rating
			lad_record = "%dT-%dB-%dH" % [linfo.wins, linfo.losses, linfo.draws]

	if _combat_lbl != null:
		_combat_lbl.text = "THÀNH TÍCH CHIẾN ĐẤU:\n• Tổng: %d trận  |  Thắng: %d  •  Thua: %d  •  Hòa: %d  (%.1f%%)\n• Đấu Hạng (%s): %d điểm (%s)" % [
			total_m,
			wins,
			losses,
			draws,
			win_rate,
			lad_season,
			lad_rating,
			lad_record,
		]

	# Social (Guild, Couple, Title, Privileges)
	var couple_str: String = "Độc thân"
	if ctx != null and ctx.couple_mgr != null and ctx.couple_mgr.is_coupled():
		var clv: int = CoupleHelper.compute_couple_level(ctx.couple_mgr.love_points)
		var cbon: int = CoupleHelper.get_bonus_exp_percent(ctx.couple_mgr.love_points)
		couple_str = "%s (%s • Lv.%d, +%d%% EXP)" % [ctx.couple_mgr.partner_name, ctx.couple_mgr.ring_name, clv, cbon]

	var priv_str: String = "Thường (x1.0 EXP / x1.0 Lucci)"
	if ctx != null:
		var ps: Dictionary = ctx.get_privilege_summary()
		var tags: Array = ps.get("tags", []) as Array
		var tag_txt: String = ", ".join(tags) if not tags.is_empty() else "Cơ bản"
		priv_str = "%s (x%.1f EXP • x%.1f Lucci)" % [
			tag_txt,
			float(ps.get("exp_mult", 1.0)),
			float(ps.get("lucci_mult", 1.0)),
		]

	if _social_lbl != null:
		_social_lbl.text = "XÃ HỘI & ĐẶC QUYỀN:\n• Bang hội: %s  |  Danh hiệu: %s\n• Cặp đôi: %s\n• Đặc quyền: %s" % [
			gname,
			_resolve_title_label(title_id),
			couple_str,
			priv_str,
		]

	# Equipped Gear Summary
	if _equipped_summary_lbl != null:
		var lines: Array[String] = []
		if ctx != null and ctx.item_inventory != null:
			for sid: int in EQUIP_SLOT_ORDER:
				var sn: int = int(ctx.item_inventory.equipped_sn_by_slot.get(sid, -1))
				if sn >= 0:
					var ui: UserItem = ctx.item_inventory.find_by_sn(sn)
					if ui != null:
						lines.append("%s: %s" % [_get_slot_label(sid), ui.item_name])
		if lines.is_empty():
			_equipped_summary_lbl.text = "ĐANG MẶC (0 món): Chưa trang bị vật phẩm nào — mở tab 'Trang Bị & Kho Đồ' để mặc đồ!"
		else:
			_equipped_summary_lbl.text = "ĐANG MẶC (%d món): %s" % [lines.size(), "  •  ".join(lines)]


func _refresh_equip_tab() -> void:
	visible_items.clear()
	var kw: String = search_text.strip_edges().to_lower()
	if ctx != null and ctx.item_inventory != null:
		for ui: UserItem in ctx.item_inventory.items:
			if active_category >= 0 and ui.category != active_category:
				continue
			if not kw.is_empty() and not ui.item_name.to_lower().contains(kw):
				continue
			visible_items.append(ui)
	# Keep selected_item valid if still present
	if selected_item != null and (ctx == null or ctx.item_inventory == null or ctx.item_inventory.find_by_sn(selected_item.item_sn) == null):
		selected_item = null

	_render_equipped_slot_list()
	_render_equip_grid()
	_refresh_item_detail()


func _render_equipped_slot_list() -> void:
	if _equipped_list == null:
		return
	_equipped_list.clear()
	_equipped_list_sns.clear()
	if ctx == null or ctx.item_inventory == null:
		return
	for sid: int in EQUIP_SLOT_ORDER:
		var sn: int = int(ctx.item_inventory.equipped_sn_by_slot.get(sid, -1))
		if sn >= 0:
			var ui: UserItem = ctx.item_inventory.find_by_sn(sn)
			if ui != null:
				_equipped_list.add_item("[%s] %s" % [_get_slot_label(sid), ui.item_name])
				_equipped_list_sns.append(ui.item_sn)
	if _equipped_list.item_count == 0:
		_equipped_list.add_item("(Chưa trang bị món nào)")
		_equipped_list_sns.append(-1)


func _render_equip_grid() -> void:
	if _equip_grid == null:
		return
	for ch: Node in _equip_grid.get_children():
		ch.queue_free()

	for i in range(visible_items.size()):
		var ui: UserItem = visible_items[i]
		var slot := CACtrlSlotLayout.new(i, Vector2(60.0, 60.0))
		slot.icon_renderer = icon_renderer
		var icon_path: String = ""
		if ctx != null:
			var si: ShopItem = ctx.get_shop_item_for_inventory_id(ui.item_id)
			if si != null:
				icon_path = si.icon_png_path
		slot.set_slot_item(ui.item_id, ui.quantity, icon_path)
		slot.locked = ui.locked
		slot.equipped = ui.equipped
		slot.selected = (selected_item != null and selected_item.item_sn == ui.item_sn)
		slot.tooltip_text = "%s (%s)%s — Nhấp đúp để trang bị/tháo" % [
			ui.item_name,
			_get_slot_label(ui.equip_slot),
			" [Đang mặc]" if ui.equipped else "",
		]
		slot.slot_clicked.connect(func(_idx: int, _iid: int) -> void:
			selected_item = ui
			_render_equip_grid()
			_refresh_item_detail()
		)
		slot.slot_double_clicked.connect(func(_idx: int, _iid: int) -> void:
			selected_item = ui
			_toggle_equip_selected()
		)
		_equip_grid.add_child(slot)

	if visible_items.is_empty():
		var empty := CACtrlLabel.new(9980, "Không có vật phẩm nào trong mục này.")
		empty.apply_body_style(12, CAOrigUI.COL_TEXT_NAVY)
		_equip_grid.add_child(empty)


func _refresh_item_detail() -> void:
	if _item_detail_lbl == null:
		return
	if selected_item == null:
		_item_detail_lbl.text = "Chọn 1 vật phẩm ở lưới bên phải (hoặc nhấp đúp) để Trang bị / Tháo ngay cho %s." % (
			CAOrigUI.get_char_vn_name(ctx.selected_character_id) if ctx != null else "nhân vật"
		)
		return
	var dur: String = "Vĩnh viễn" if selected_item.is_permanent() else ("%d ngày" % selected_item.remaining_days)
	var eq_str: String = "ĐANG TRANG BỊ" if selected_item.equipped else "Trong kho"
	var lk_str: String = "Đã khóa" if selected_item.locked else "Mở"
	var compat_str: String = ""
	if ctx != null and selected_item.equip_slot >= 0:
		var compat: Dictionary = CosmeticRegistry.can_char_equip_item(selected_item.item_id, ctx.selected_character_id)
		compat_str = "Tương thích" if bool(compat.get("ok", true)) else ("Không hợp dáng: %s" % str(compat.get("reason", "")))
	else:
		compat_str = "Vật phẩm tiêu hao"
	_item_detail_lbl.text = "%s (x%d) — %s\nTrạng thái: %s | Khóa: %s | Hạn: %s\n%s" % [
		selected_item.item_name,
		selected_item.quantity,
		_get_slot_label(selected_item.equip_slot),
		eq_str,
		lk_str,
		dur,
		compat_str,
	]


func _toggle_equip_selected() -> void:
	if selected_item == null or ctx == null or ctx.item_inventory == null:
		return
	if selected_item.equipped:
		ctx.item_inventory.unequip_slot(selected_item.equip_slot)
		ctx.sync_privileges_from_inventory()
		ctx.emit_ui_sound("Bt_c_Cancle")
		_set_status("Đã tháo trang bị: %s" % selected_item.item_name)
		item_equipped_changed.emit(selected_item.item_sn, false)
	else:
		var res: Dictionary = ctx.item_inventory.equip_by_sn_for_char(selected_item.item_sn, ctx.selected_character_id)
		if bool(res.get("ok", false)):
			ctx.sync_privileges_from_inventory()
			if selected_item.equip_slot == CosmeticRegistry.SLOT_FLAG:
				ctx.emit_flag_fanfare(CosmeticRegistry.get_spec(selected_item.item_id), ctx.selected_character_id, true)
			else:
				ctx.emit_ui_sound("Bt_c_Success")
			_set_status("Đã trang bị thành công: %s" % selected_item.item_name)
			item_equipped_changed.emit(selected_item.item_sn, true)
		else:
			ctx.emit_ui_sound("Bt_c_Cancle")
			var err_msg: String = str(res.get("error", res.get("reason", "Vật phẩm này không thể trang bị trực tiếp.")))
			_set_status(err_msg)
	_refresh_all()


func _unequip_all_items() -> void:
	if ctx == null or ctx.item_inventory == null:
		return
	var slots: Array = ctx.item_inventory.equipped_sn_by_slot.keys().duplicate()
	if slots.is_empty():
		_set_status("Hiện không có trang bị nào đang mặc.")
		return
	for sid_v in slots:
		ctx.item_inventory.unequip_slot(int(sid_v))
	ctx.sync_privileges_from_inventory()
	ctx.emit_ui_sound("Bt_c_Cancle")
	_set_status("Đã tháo toàn bộ %d món trang bị." % slots.size())
	item_equipped_changed.emit(-1, false)
	_refresh_all()


func _build_ui() -> void:
	_frame = PanelContainer.new()
	_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	CAOrigUI.style_dialog_panel(_frame)
	add_child(_frame)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	_frame.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("THÔNG TIN CÁ NHÂN & TRANG BỊ (CMyPageWnd)", Callable(self, "close_dialog")))

	_tabs = CACtrlTab.new(9955, Vector2.ZERO, Vector2(664.0, 28.0))
	_tabs.default_tab_size = Vector2(160.0, 26.0)
	vb.add_child(_tabs)

	_body = PanelContainer.new()
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(_body)
	vb.add_child(_body)

	# ==========================================================================
	# TAB 0: PERSONAL PROFILE (CMyPageWnd / MP_BackProfile / MP_BackInfoRecord)
	# ==========================================================================
	var p_prof := VBoxContainer.new()
	p_prof.add_theme_constant_override("separation", 6)
	_body.add_child(p_prof)

	var prof_hb := HBoxContainer.new()
	prof_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	prof_hb.add_theme_constant_override("separation", 10)
	p_prof.add_child(prof_hb)

	# Left: Avatar preview + character base stats + editable memo
	var left_col := VBoxContainer.new()
	left_col.custom_minimum_size = Vector2(190.0, 0.0)
	left_col.add_theme_constant_override("separation", 5)
	prof_hb.add_child(left_col)

	var av_card := PanelContainer.new()
	av_card.custom_minimum_size = Vector2(186.0, 152.0)
	CAOrigUI.style_inner_panel(av_card, Color(0.95, 0.99, 1.0, 0.88))
	left_col.add_child(av_card)

	var av_center := CenterContainer.new()
	av_card.add_child(av_center)
	_avatar_view = CAGameSlotView.new("myinfo", true, "bottom")
	av_center.add_child(_avatar_view)

	var cstat_card := PanelContainer.new()
	CAOrigUI.style_inner_panel(cstat_card, Color(0.92, 0.97, 1.0, 0.88))
	left_col.add_child(cstat_card)

	_char_stats_lbl = CACtrlLabel.new(9981, "")
	_char_stats_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_char_stats_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_char_stats_lbl.apply_body_style(11, CAOrigUI.COL_TEXT_NAVY)
	cstat_card.add_child(_char_stats_lbl)

	var memo_lbl := CACtrlLabel.new(9982, "Giới thiệu bản thân:")
	memo_lbl.apply_body_style(11, CAOrigUI.COL_TEXT_SUB)
	left_col.add_child(memo_lbl)

	var memo_row := HBoxContainer.new()
	memo_row.add_theme_constant_override("separation", 4)
	left_col.add_child(memo_row)

	_memo_edit = CACtrlEdit.new(9958, 48, false)
	_memo_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_memo_edit.placeholder_text = "Nhập câu giới thiệu..."
	_memo_edit.custom_minimum_size = Vector2(0.0, 26.0)
	_memo_edit.apply_orig_style(false, 11)
	_memo_edit.text_submitted.connect(func(_t: String) -> void: _save_memo())
	memo_row.add_child(_memo_edit)

	var btn_save_memo := CACtrlButton.new(CMD_SAVE_MEMO, Vector2.ZERO)
	btn_save_memo.bind_sprite(null, [], Vector2.ZERO, "Lưu", Vector2(48.0, 26.0), "blue", false)
	btn_save_memo.command_triggered.connect(_on_command)
	memo_row.add_child(btn_save_memo)

	var btn_go_eq := CACtrlButton.new(CMD_GO_EQUIP, Vector2.ZERO)
	btn_go_eq.bind_sprite(null, [], Vector2.ZERO, "Trang bị đồ ngay ▸", Vector2(186.0, 28.0), "gold", false)
	btn_go_eq.command_triggered.connect(_on_command)
	left_col.add_child(btn_go_eq)

	# Right: Identity + EXP Bar + Combat/Ladder + Social + Equipped Summary + Emotes
	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 5)
	prof_hb.add_child(right_col)

	var id_card := PanelContainer.new()
	CAOrigUI.style_inner_panel(id_card, Color(0.98, 0.96, 0.86, 0.90))
	right_col.add_child(id_card)

	var id_vb := VBoxContainer.new()
	id_vb.add_theme_constant_override("separation", 4)
	id_card.add_child(id_vb)

	var id_top := HBoxContainer.new()
	id_top.add_theme_constant_override("separation", 8)
	id_vb.add_child(id_top)

	_grade_badge_img = CACtrlImage.new(9983, Vector2.ZERO, Vector2(36.0, 36.0))
	_grade_badge_img.custom_minimum_size = Vector2(36.0, 36.0)
	_grade_badge_img.fallback_fill = Color(1.0, 0.82, 0.24, 0.28)
	_grade_badge_img.fallback_border = Color(0.86, 0.62, 0.14, 0.65)
	id_top.add_child(_grade_badge_img)

	_identity_lbl = CACtrlLabel.new(9984, "")
	_identity_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_identity_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_identity_lbl.apply_body_style(12, CAOrigUI.COL_TEXT_NAVY)
	id_top.add_child(_identity_lbl)

	_exp_bar = CACtrlBarSlider.new(9959, CACtrlBarSlider.EBarMode.MODE_PROGRESS, Vector2(420.0, 14.0))
	_exp_bar.fill_color = Color(0.22, 0.78, 0.36, 0.98)
	_exp_bar.show_percent_text = true
	id_vb.add_child(_exp_bar)

	var combat_card := PanelContainer.new()
	CAOrigUI.style_inner_panel(combat_card, Color(0.94, 0.98, 1.0, 0.88))
	right_col.add_child(combat_card)

	_combat_lbl = CACtrlLabel.new(9985, "")
	_combat_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_combat_lbl.apply_body_style(11, CAOrigUI.COL_TEXT_NAVY)
	combat_card.add_child(_combat_lbl)

	var social_card := PanelContainer.new()
	CAOrigUI.style_inner_panel(social_card, Color(0.95, 0.97, 1.0, 0.88))
	right_col.add_child(social_card)

	var soc_hb := HBoxContainer.new()
	soc_hb.add_theme_constant_override("separation", 6)
	social_card.add_child(soc_hb)

	_couple_badge_img = CACtrlImage.new(9986, Vector2.ZERO, Vector2(32.0, 32.0))
	_couple_badge_img.custom_minimum_size = Vector2(32.0, 32.0)
	_couple_badge_img.fallback_fill = Color(0.96, 0.56, 0.76, 0.25)
	_couple_badge_img.fallback_border = Color(0.88, 0.36, 0.62, 0.65)
	soc_hb.add_child(_couple_badge_img)

	_social_lbl = CACtrlLabel.new(9987, "")
	_social_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_social_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_social_lbl.apply_body_style(11, CAOrigUI.COL_TEXT_NAVY)
	soc_hb.add_child(_social_lbl)

	var gear_card := PanelContainer.new()
	gear_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(gear_card, Color(0.92, 0.98, 0.94, 0.88))
	right_col.add_child(gear_card)

	_equipped_summary_lbl = CACtrlLabel.new(9988, "")
	_equipped_summary_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_equipped_summary_lbl.apply_body_style(11, Color(0.08, 0.36, 0.18))
	gear_card.add_child(_equipped_summary_lbl)

	# Quick Emote Bar
	var em_grid := GridContainer.new()
	em_grid.columns = 6
	em_grid.add_theme_constant_override("h_separation", 4)
	p_prof.add_child(em_grid)

	for ei in range(EMOTES.size()):
		var ed: Dictionary = EMOTES[ei] as Dictionary
		var eb := CACtrlButton.new(9970 + ei, Vector2.ZERO)
		eb.bind_sprite(null, [], Vector2.ZERO, str(ed.get("label", "")), Vector2(96.0, 26.0), "blue", false)
		eb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		eb.add_theme_font_size_override("font_size", 10)
		var cap_code: String = str(ed.get("code", "smile"))
		var cap_lbl: String = str(ed.get("label", ""))
		eb.pressed.connect(func() -> void:
			_set_status("Đã biểu diễn biểu cảm: %s" % cap_lbl)
			emotion_triggered.emit(cap_code)
		)
		em_grid.add_child(eb)

	# ==========================================================================
	# TAB 1: DIRECT EQUIPMENT & WARDROBE (CInventoryWndStrategyMyInfo)
	# ==========================================================================
	var p_equip := HBoxContainer.new()
	p_equip.visible = false
	p_equip.add_theme_constant_override("separation", 8)
	_body.add_child(p_equip)

	var eq_left := VBoxContainer.new()
	eq_left.custom_minimum_size = Vector2(216.0, 0.0)
	eq_left.add_theme_constant_override("separation", 5)
	p_equip.add_child(eq_left)

	var eq_av_box := PanelContainer.new()
	eq_av_box.custom_minimum_size = Vector2(212.0, 138.0)
	CAOrigUI.style_inner_panel(eq_av_box, Color(0.95, 0.99, 1.0, 0.88))
	eq_left.add_child(eq_av_box)

	var eq_av_c := CenterContainer.new()
	eq_av_box.add_child(eq_av_c)
	_equip_avatar_view = CAGameSlotView.new("myinfo", true, "bottom")
	eq_av_c.add_child(_equip_avatar_view)

	var eq_list_lbl := CACtrlLabel.new(9989, "Các ô đang trang bị:")
	eq_list_lbl.apply_body_style(11, CAOrigUI.COL_TEXT_SUB)
	eq_left.add_child(eq_list_lbl)

	_equipped_list = ItemList.new()
	_equipped_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_item_list(_equipped_list)
	_equipped_list.item_selected.connect(func(idx: int) -> void:
		if idx >= 0 and idx < _equipped_list_sns.size():
			var sn: int = _equipped_list_sns[idx]
			if sn >= 0 and ctx != null and ctx.item_inventory != null:
				selected_item = ctx.item_inventory.find_by_sn(sn)
				_render_equip_grid()
				_refresh_item_detail()
	)
	_equipped_list.item_activated.connect(func(idx: int) -> void:
		if idx >= 0 and idx < _equipped_list_sns.size():
			var sn: int = _equipped_list_sns[idx]
			if sn >= 0 and ctx != null and ctx.item_inventory != null:
				selected_item = ctx.item_inventory.find_by_sn(sn)
				_toggle_equip_selected()
	)
	eq_left.add_child(_equipped_list)

	var eq_btn_row1 := HBoxContainer.new()
	eq_btn_row1.add_theme_constant_override("separation", 5)
	eq_left.add_child(eq_btn_row1)

	var btn_eq := CACtrlButton.new(CMD_EQUIP, Vector2.ZERO)
	btn_eq.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_eq.bind_sprite(null, [], Vector2.ZERO, "Trang bị", Vector2(102.0, 28.0), "gold", false)
	btn_eq.command_triggered.connect(_on_command)
	eq_btn_row1.add_child(btn_eq)

	var btn_un := CACtrlButton.new(CMD_UNEQUIP, Vector2.ZERO)
	btn_un.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_un.bind_sprite(null, [], Vector2.ZERO, "Tháo ra", Vector2(102.0, 28.0), "blue", false)
	btn_un.command_triggered.connect(_on_command)
	eq_btn_row1.add_child(btn_un)

	var eq_btn_row2 := HBoxContainer.new()
	eq_btn_row2.add_theme_constant_override("separation", 5)
	eq_left.add_child(eq_btn_row2)

	var btn_lock := CACtrlButton.new(CMD_LOCK_TOGGLE, Vector2.ZERO)
	btn_lock.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_lock.bind_sprite(null, [], Vector2.ZERO, "Khóa / Mở", Vector2(102.0, 26.0), "blue", false)
	btn_lock.command_triggered.connect(_on_command)
	eq_btn_row2.add_child(btn_lock)

	var btn_un_all := CACtrlButton.new(CMD_UNEQUIP_ALL, Vector2.ZERO)
	btn_un_all.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_un_all.bind_sprite(null, [], Vector2.ZERO, "Tháo hết", Vector2(102.0, 26.0), "red", false)
	btn_un_all.command_triggered.connect(_on_command)
	eq_btn_row2.add_child(btn_un_all)

	# Right side: Category filter + Search + 6-col Slot Grid + Detail Box
	var eq_right := VBoxContainer.new()
	eq_right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	eq_right.add_theme_constant_override("separation", 5)
	p_equip.add_child(eq_right)

	_cat_tabs = CACtrlTab.new(9965, Vector2.ZERO, Vector2(420.0, 26.0))
	_cat_tabs.default_tab_size = Vector2(80.0, 24.0)
	_cat_tabs.add_tab("Tất cả")
	_cat_tabs.add_tab("Trang phục")
	_cat_tabs.add_tab("Trang trí")
	_cat_tabs.add_tab("Trang bị")
	_cat_tabs.add_tab("Tiêu hao")
	_cat_tabs.tab_selected.connect(_on_equip_cat_selected)
	eq_right.add_child(_cat_tabs)

	_search_edit = CACtrlEdit.new(9966, 32, false)
	_search_edit.placeholder_text = "Tìm nhanh vật phẩm để mặc hoặc tháo..."
	_search_edit.custom_minimum_size = Vector2(0.0, 26.0)
	_search_edit.apply_orig_style(false, 11)
	_search_edit.text_changed.connect(func(t: String) -> void:
		search_text = t
		_refresh_equip_tab()
	)
	eq_right.add_child(_search_edit)

	var grid_panel := PanelContainer.new()
	grid_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(grid_panel, Color(0.92, 0.97, 1.0, 0.85))
	eq_right.add_child(grid_panel)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid_panel.add_child(scroll)

	_equip_grid = GridContainer.new()
	_equip_grid.columns = 6
	_equip_grid.add_theme_constant_override("h_separation", 6)
	_equip_grid.add_theme_constant_override("v_separation", 6)
	scroll.add_child(_equip_grid)

	var det_card := PanelContainer.new()
	det_card.custom_minimum_size = Vector2(0.0, 56.0)
	CAOrigUI.style_inner_panel(det_card, Color(0.98, 0.96, 0.86, 0.92))
	eq_right.add_child(det_card)

	_item_detail_lbl = CACtrlLabel.new(9990, "")
	_item_detail_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_item_detail_lbl.apply_body_style(11, CAOrigUI.COL_TEXT_NAVY)
	det_card.add_child(_item_detail_lbl)

	# ==========================================================================
	# TAB 2: PARTY & AUTO-MATCHING (CGamePartyWnd / CAutoMatchingWnd)
	# ==========================================================================
	var p_party := VBoxContainer.new()
	p_party.visible = false
	p_party.add_theme_constant_override("separation", 8)
	_body.add_child(p_party)

	_party_list = CACtrlListCombo.new(9956, CACtrlListCombo.EListMode.MODE_LISTBOX, Vector2(630.0, 220.0))
	_party_list.add_entry("[Trưởng nhóm] test01 — Sẵn sàng")
	_party_list.add_entry("[Thành viên] test02 — Sẵn sàng")
	p_party.add_child(_party_list)

	var btn_am := CACtrlButton.new(CMD_AUTO_MATCH, Vector2.ZERO)
	btn_am.bind_sprite(null, [], Vector2.ZERO, "GHÉP TRẬN TỰ ĐỘNG (AUTO MATCH)", Vector2(246.0, 32.0), "gold", false)
	btn_am.command_triggered.connect(_on_command)
	p_party.add_child(btn_am)

	# ==========================================================================
	# TAB 3: SYSTEM NOTICE / TERMS (CLoadingDlg / CContractDlg)
	# ==========================================================================
	var p_sys := VBoxContainer.new()
	p_sys.visible = false
	p_sys.add_theme_constant_override("separation", 10)
	_body.add_child(p_sys)

	var n_top := HBoxContainer.new()
	n_top.add_theme_constant_override("separation", 10)
	p_sys.add_child(n_top)

	_notice_img = CACtrlImage.new(9991, Vector2.ZERO, Vector2(64.0, 48.0))
	_notice_img.custom_minimum_size = Vector2(64.0, 48.0)
	_notice_img.fallback_fill = Color(0.18, 0.46, 0.86, 0.25)
	_notice_img.fallback_border = Color(0.56, 0.80, 1.0, 0.70)
	n_top.add_child(_notice_img)

	_notice_lbl = CACtrlLabel.new(9992, "Trạng thái hệ thống: Đang hoạt động ổn định (Offline / Local Host).\nQuy định trò chơi & Điều khoản (CContractDlg / CRegulationDlg): Đã chấp nhận.")
	_notice_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_notice_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_notice_lbl.apply_body_style(12, CAOrigUI.COL_TEXT_NAVY)
	n_top.add_child(_notice_lbl)

	_loading_bar = CACtrlBarSlider.new(9957, CACtrlBarSlider.EBarMode.MODE_PROGRESS, Vector2(600.0, 18.0))
	_loading_bar.fill_color = Color(0.24, 0.78, 1.0, 0.98)
	_loading_bar.show_percent_text = true
	_loading_bar.set_bar_value(100.0, false)
	p_sys.add_child(_loading_bar)

	_tabs.add_tab("Hồ Sơ Cá Nhân", null, [], p_prof)
	_tabs.add_tab("Trang Bị & Kho Đồ", null, [], p_equip)
	_tabs.add_tab("Tổ Đội & Ghép Trận", null, [], p_party)
	_tabs.add_tab("Thông Báo", null, [], p_sys)

	# Footer
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 8)
	vb.add_child(foot)

	_status_lbl = CACtrlLabel.new(9993, "Xem hồ sơ cá nhân hoặc chọn vật phẩm trong tab 'Trang Bị & Kho Đồ' để mặc ngay.")
	_status_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status_lbl.apply_body_style(11, Color(1.0, 0.96, 0.78))
	foot.add_child(_status_lbl)

	var btn_close := CACtrlButton.new(CMD_CLOSE, Vector2.ZERO)
	btn_close.bind_sprite(null, [], Vector2.ZERO, "ĐÓNG", Vector2(102.0, 28.0), "red", false)
	btn_close.command_triggered.connect(_on_command)
	foot.add_child(btn_close)


func _save_memo() -> void:
	if ctx != null and ctx.profile_mgr != null and _memo_edit != null:
		ctx.profile_mgr.status_message = _memo_edit.text.strip_edges()
		ctx.emit_ui_sound("Bt_c_Success")
		_set_status("Đã lưu lời giới thiệu cá nhân!")


func _on_equip_cat_selected(idx: int) -> void:
	match idx:
		0:
			active_category = -1
		1:
			active_category = UserItem.CATEGORY_AVATAR
		2:
			active_category = UserItem.CATEGORY_DECO
		3:
			active_category = UserItem.CATEGORY_EQUIP
		_:
			active_category = UserItem.CATEGORY_CONSUME
	_refresh_equip_tab()


func _on_command(cid: int) -> void:
	match cid:
		CMD_CLOSE:
			close_dialog()
		CMD_SAVE_MEMO:
			_save_memo()
		CMD_GO_EQUIP:
			if _tabs != null:
				_tabs.select_tab(1, false)
			_refresh_equip_tab()
		CMD_EQUIP:
			if selected_item != null and not selected_item.equipped:
				_toggle_equip_selected()
			elif selected_item == null:
				_set_status("Hãy chọn một vật phẩm trong kho để trang bị.")
		CMD_UNEQUIP:
			if selected_item != null and selected_item.equipped:
				_toggle_equip_selected()
			elif selected_item == null:
				_set_status("Hãy chọn một vật phẩm đang trang bị để tháo.")
		CMD_LOCK_TOGGLE:
			if selected_item != null:
				selected_item.locked = not selected_item.locked
				_set_status("Đã %s vật phẩm %s." % ["khóa bảo vệ" if selected_item.locked else "mở khóa", selected_item.item_name])
				_refresh_equip_tab()
		CMD_UNEQUIP_ALL:
			_unequip_all_items()
		CMD_AUTO_MATCH:
			close_dialog()
			auto_match_requested.emit("Normal 2v2")


func _set_status(msg: String) -> void:
	if _status_lbl != null:
		_status_lbl.text = msg
