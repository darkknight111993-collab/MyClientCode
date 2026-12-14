# @orig_class: CQuestWnd, CQuestDialog, CQuestBasicWnd, CQuestAttachWnd, CQuestExtensiveWnd, CQuestExtensiveDlg, CQuestNoticeDlg, CQuestWidget, CQuestStringMan, CGameQuestWnd, CDailyQuestDlg, CGODailyQuestButton, CGOCAHeroMissionObject, COneClickQuestPopup, CUserQuestLog, CUserQuestMan, CTitleWnd, CTitleMissionView, CTitleWordView, CGOUserTitleTag, CUserTitleDoneNotifier
# @port_phase: P5_SOCIAL_MODES
class_name QuestTitleWndView
extends CAUIPanel

# Authentic Crazy Arcade Quest Log, Daily Quest & Player Title Window mirroring:
#   - CQuestWnd / CQuestDialog / CDailyQuestDlg / CQuestWidget / CUserQuestLog / CUserQuestMan
#   - CTitleWnd / CTitleMissionView / CTitleWordView / CGOUserTitleTag / CUserTitleDoneNotifier

signal quest_reward_claimed(quest_id: String, lucci_reward: int)
signal title_equipped(title_id: String, title_text: String)
signal dialog_closed

const CMD_CLAIM_QUEST: int = 9881
const CMD_EQUIP_TITLE: int = 9882
const CMD_CLOSE: int = 9883

var ctx: AppContext = null
var img_lib: CAImageLib = null
var quests: Array[Dictionary] = [
	{"id": "dq_play_1", "title": "[Hàng ngày] Hoàn thành 1 trận đấu bất kỳ", "progress": "1/1", "lucci": 300, "done": true, "claimed": false},
	{"id": "dq_pop_5", "title": "[Hàng ngày] Làm nổ 5 bóng nước đối thủ", "progress": "5/5", "lucci": 500, "done": true, "claimed": false},
	{"id": "sq_boss", "title": "[Cốt truyện] Đánh bại Boss Hải Tặc", "progress": "0/1", "lucci": 1200, "done": false, "claimed": false},
]
var titles: Array[Dictionary] = [
	{"id": "t_rookie", "name": "[Tân Binh Làng Khò Khò]", "bonus": "+5% EXP", "equipped": true},
	{"id": "t_bomber", "name": "[Bậc Thầy Bóng Nước]", "bonus": "+5% Lucci", "equipped": false},
	{"id": "t_hero", "name": "[Anh Hùng CA Hero]", "bonus": "+10% EXP", "equipped": false},
]
var selected_quest_idx: int = 0
var selected_title_idx: int = 0

var _frame: PanelContainer = null
var _body: PanelContainer = null
var _tabs: CACtrlTab = null
var _quest_badge_img: CACtrlImage = null
var _quest_list: CACtrlListCombo = null
var _title_list: CACtrlListCombo = null
var _status_lbl: CACtrlLabel = null


func _init() -> void:
	super._init(9880, Vector2(106.0, 74.0), Vector2(588.0, 448.0))
	visible = false
	draw_fallback_frame = false
	_build_ui()
	command_received.connect(_on_command)


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib) -> void:
	ctx = p_ctx
	img_lib = p_img_lib
	if img_lib != null:
		var bg: CAImageResource = img_lib.load_sprite_candidates([
			"BnbNavi/DailyQuest_Img_Bg",
			"Quest/Dlg_ItemSelect",
		])
		if bg != null and bg.is_valid():
			set_bg_image(bg)
		if _quest_badge_img != null:
			_quest_badge_img.bind_sprite(img_lib, [
				"BnbNavi/DailyQuest_Img_DefaultReward",
				"BnbNavi/ContentListWnd_Img_NewIcon",
			], Vector2.ZERO)
		CAUISkinRegistry.bind_tree_buttons(self, img_lib, {
			CMD_CLAIM_QUEST: "rpg_reward",
			CMD_EQUIP_TITLE: "inven_equip",
			CMD_CLOSE: "rpg_close",
		})
	if has_valid_bg_sprite():
		if _frame != null:
			_frame.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.0, 0.0, 0.0, 0.0), Color(0.0, 0.0, 0.0, 0.0), 0, 0, 10, 10, 0))
		if _body != null:
			CAOrigUI.style_inner_panel(_body, Color(0.95, 0.99, 1.0, 0.76))
	_refresh_lists()


func open_quests(tab_idx: int = 0) -> void:
	_refresh_lists()
	if _tabs != null:
		_tabs.select_tab(tab_idx, false)
	visible = true
	move_spring_to(Vector2(106.0, 74.0), Vector2(106.0, 48.0))


func close_dialog() -> void:
	visible = false
	dialog_closed.emit()


func _refresh_lists() -> void:
	if _quest_list != null:
		_quest_list.clear_items()
		for q: Dictionary in quests:
			var tag: String = "[Đã nhận]" if bool(q.get("claimed", false)) else ("[Hoàn thành]" if bool(q.get("done", false)) else "[Đang làm]")
			_quest_list.add_entry("%s %s (%s) — +%d Lucci" % [
				tag, str(q.get("title", "")), str(q.get("progress", "")), int(q.get("lucci", 0))
			])
		_quest_list.select_entry(clampi(selected_quest_idx, 0, maxi(0, quests.size() - 1)))
	if _title_list != null:
		_title_list.clear_items()
		for t: Dictionary in titles:
			var eq: String = " ★ Đang đeo" if bool(t.get("equipped", false)) else ""
			_title_list.add_entry("%s (%s)%s" % [str(t.get("name", "")), str(t.get("bonus", "")), eq])
		_title_list.select_entry(clampi(selected_title_idx, 0, maxi(0, titles.size() - 1)))


func _build_ui() -> void:
	_frame = PanelContainer.new()
	_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	CAOrigUI.style_dialog_panel(_frame)
	add_child(_frame)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	_frame.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("NHIỆM VỤ & DANH HIỆU NHÂN VẬT (CQuestWnd / CTitleWnd)", Callable(self, "close_dialog")))

	_tabs = CACtrlTab.new(9885, Vector2.ZERO, Vector2(564.0, 30.0))
	_tabs.default_tab_size = Vector2(260.0, 28.0)
	vb.add_child(_tabs)

	_body = PanelContainer.new()
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(_body)
	vb.add_child(_body)

	# Tab 0: Quests
	var p_q := VBoxContainer.new()
	p_q.add_theme_constant_override("separation", 8)
	_body.add_child(p_q)

	var q_hdr := HBoxContainer.new()
	q_hdr.add_theme_constant_override("separation", 8)
	p_q.add_child(q_hdr)

	_quest_badge_img = CACtrlImage.new(9888, Vector2.ZERO, Vector2(34.0, 34.0))
	_quest_badge_img.set_playing(true, true)
	q_hdr.add_child(_quest_badge_img)

	var q_hint := CACtrlLabel.new(9889, "Danh sách nhiệm vụ hàng ngày & cốt truyện (CDailyQuestDlg / CQuestWnd):")
	q_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_label_body(q_hint, 12, CAOrigUI.COL_TEXT_NAVY)
	q_hdr.add_child(q_hint)

	_quest_list = CACtrlListCombo.new(9886, CACtrlListCombo.EListMode.MODE_LISTBOX, Vector2(540.0, 162.0))
	_quest_list.item_selected.connect(func(idx: int, _t: String) -> void: selected_quest_idx = idx)
	p_q.add_child(_quest_list)

	var btn_cl := CACtrlButton.new(CMD_CLAIM_QUEST, Vector2.ZERO)
	btn_cl.bind_sprite(null, [], Vector2.ZERO, "NHẬN THƯỞNG NHIỆM VỤ", Vector2(204.0, 32.0), "gold", false)
	btn_cl.command_triggered.connect(_on_command)
	p_q.add_child(btn_cl)

	# Tab 1: Titles
	var p_t := VBoxContainer.new()
	p_t.visible = false
	p_t.add_theme_constant_override("separation", 8)
	_body.add_child(p_t)

	_title_list = CACtrlListCombo.new(9887, CACtrlListCombo.EListMode.MODE_LISTBOX, Vector2(540.0, 196.0))
	_title_list.item_selected.connect(func(idx: int, _t: String) -> void: selected_title_idx = idx)
	p_t.add_child(_title_list)

	var btn_eq := CACtrlButton.new(CMD_EQUIP_TITLE, Vector2.ZERO)
	btn_eq.bind_sprite(null, [], Vector2.ZERO, "ĐEO DANH HIỆU NÀY", Vector2(180.0, 32.0), "green", false)
	btn_eq.command_triggered.connect(_on_command)
	p_t.add_child(btn_eq)

	_tabs.add_tab("Nhiệm Vụ Hàng Ngày & Cốt Truyện", null, [], p_q)
	_tabs.add_tab("Danh Hiệu Nhân Vật", null, [], p_t)

	_status_lbl = CACtrlLabel.new(9890, "Hoàn thành nhiệm vụ để nhận Lucci và mở khóa Danh hiệu.")
	CAOrigUI.style_label_body(_status_lbl, 11, Color(1.0, 0.96, 0.78))
	vb.add_child(_status_lbl)

	var btn_close := CACtrlButton.new(CMD_CLOSE, Vector2.ZERO)
	btn_close.bind_sprite(null, [], Vector2.ZERO, "ĐÓNG", Vector2(110.0, 30.0), "blue", false)
	btn_close.command_triggered.connect(_on_command)
	vb.add_child(btn_close)

	_refresh_lists()


func _on_command(cid: int) -> void:
	if cid == CMD_CLOSE:
		close_dialog()
	elif cid == CMD_CLAIM_QUEST and not quests.is_empty():
		var q: Dictionary = quests[clampi(selected_quest_idx, 0, quests.size() - 1)]
		if bool(q.get("claimed", false)):
			_set_status("Nhiệm vụ này đã được nhận thưởng rồi.")
			return
		if not bool(q.get("done", false)):
			_set_status("Nhiệm vụ chưa hoàn thành điều kiện.")
			return
		q["claimed"] = true
		var lucci: int = int(q.get("lucci", 0))
		if ctx != null and ctx.item_inventory != null:
			ctx.item_inventory.lucci_balance += lucci
		_refresh_lists()
		_set_status("Nhận thưởng thành công: +%d Lucci!" % lucci)
		quest_reward_claimed.emit(str(q.get("id", "")), lucci)
	elif cid == CMD_EQUIP_TITLE and not titles.is_empty():
		for t: Dictionary in titles:
			t["equipped"] = false
		var tidx: int = clampi(selected_title_idx, 0, titles.size() - 1)
		var sel: Dictionary = titles[tidx]
		sel["equipped"] = true
		if ctx != null and ctx.profile_mgr != null:
			ctx.profile_mgr.equipped_title_id = tidx + 1
		_refresh_lists()
		_set_status("Đã đeo danh hiệu: %s" % str(sel.get("name", "")))
		title_equipped.emit(str(sel.get("id", "")), str(sel.get("name", "")))


func _set_status(msg: String) -> void:
	if _status_lbl != null:
		_status_lbl.text = msg
