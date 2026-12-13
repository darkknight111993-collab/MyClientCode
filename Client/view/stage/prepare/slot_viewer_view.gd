# @orig_class: CGameSlot, CGameSessionSlot, CIDSlot, CSlotList, CSlotListMain, CSlotViewer, CSlotWndViewer, CSlotDecoWnd, CGOSlotDecorator, CGameSlotAutoEmotion, CGameSlotFanfare, CShopSlotWnd, CMarketSlotWnd, CMagicBookMarketSlotWnd, CSlotViewerStrategy, CSlotViewerStrategyAccessory, CSlotViewerStrategyAvatar, CSlotViewerStrategyCharDeco, CSlotViewerStrategyEmotion, CSlotViewerStrategyMaster, CSlotViewerStrategyPremium
# @port_phase: P3_3_LOBBY_PREPARE
class_name CASlotViewerView
extends PanelContainer

# Authentic Crazy Arcade Prepare Room player slot widget mirroring CSlotViewer + CGameSlot.
# Displays Avatar composite, Nickname, Master crown, READY banner, Team color bar, and Bot/Closed states.

signal slot_clicked(slot_index: int)

var slot_index: int = 0
var _avatar: CAAvatarRenderer = null
var _name_lbl: Label = null
var _badge_lbl: Label = null
var _occupied: bool = false


func _init(p_slot_index: int = 0) -> void:
	slot_index = p_slot_index
	custom_minimum_size = Vector2(118.0, 154.0)
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	CAOrigUI.style_inner_panel(self)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 3)
	add_child(vb)

	_badge_lbl = Label.new()
	_badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CAOrigUI.style_label_title(_badge_lbl, 10, Color(1.0, 0.84, 0.20))
	vb.add_child(_badge_lbl)

	var center := CenterContainer.new()
	vb.add_child(center)
	_avatar = CAAvatarRenderer.new(CAAvatarRenderer.EContextMode.MODE_MY_INFO, Vector2(88.0, 96.0))
	center.add_child(_avatar)

	_name_lbl = Label.new()
	_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CAOrigUI.style_label_body(_name_lbl, 11, CAOrigUI.COL_TEXT_NAVY)
	vb.add_child(_name_lbl)

	set_empty()


func apply_slot_data(data: Dictionary, img_lib: CAImageLib = null) -> void:
	_occupied = bool(data.get("occupied", true))
	if not _occupied:
		set_empty(bool(data.get("closed", false)))
		return
	var nick: String = str(data.get("name", "Player %d" % (slot_index + 1)))
	var is_master: bool = bool(data.get("master", false))
	var is_ready: bool = bool(data.get("ready", false))
	var is_bot: bool = bool(data.get("bot", false))
	var cid: int = int(data.get("char_id", 0))

	if is_master:
		_badge_lbl.text = "★ CHỦ PHÒNG"
	elif is_bot:
		_badge_lbl.text = "[AI BOT]"
	elif is_ready:
		_badge_lbl.text = "READY!"
	else:
		_badge_lbl.text = "CHỜ..."

	_name_lbl.text = nick
	_avatar.visible = true
	var slot_ld_v: Variant = data.get("loadout", {})
	var slot_ld: Dictionary = slot_ld_v as Dictionary if slot_ld_v is Dictionary else {}
	_avatar.bind_context(img_lib, null, cid, slot_ld)


func set_empty(closed: bool = false) -> void:
	_occupied = false
	_badge_lbl.text = "ĐÓNG" if closed else "TRỐNG"
	_name_lbl.text = "—" if closed else "Nhấn để mở/thêm"
	_avatar.visible = false


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			slot_clicked.emit(slot_index)
			accept_event()
