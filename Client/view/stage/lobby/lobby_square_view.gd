# @orig_class: CLobbySquareStage, CLobbySquareLeftSideUI, CLobbySquareMiniMap, CLobbySquareGameContext, CLobbySquareGameContextMan, CGOLobbySquareBigTree, CGOLobbySquareQuestNpc, CMapActionLobbySquareDefault, CMapScriptLobbySquare, CCmdLobbySquareAutoJoin, CCmdLobbySquareJoinUserRoom, CCmdLobbySquareFollowUserArea, CCmdLobbySquareWaitSessionInfo, CCmdLobbySquareEventNoticePopup, CCmdLobbySquareInduceSimpleGameUserTransNotify
# @port_phase: P3_3_LOBBY_PREPARE
class_name LobbySquareView
extends CAStageBaseView

# Crazy Arcade Lobby Square (Quảng trường) view mirroring CLobbySquareStage:
#   - Interactive square ground with Big Tree & Quest NPC markers
#   - Left-side shortcut menu (CLobbySquareLeftSideUI)
#   - Top-right square minimap (CLobbySquareMiniMap)

signal square_npc_interacted(npc_id: String)
signal square_quick_join_requested
signal back_to_lobby_requested

var _minimap: Control = null
var _player_pos: Vector2 = Vector2(400.0, 320.0)
var _npc_spots: Array[Dictionary] = [
	{"id": "big_tree", "label": "Cây Cổ Thụ Sự Kiện", "pos": Vector2(400.0, 190.0), "color": Color(0.24, 0.78, 0.32)},
	{"id": "quest_npc", "label": "NPC Nhiệm Vụ", "pos": Vector2(240.0, 310.0), "color": Color(1.0, 0.80, 0.18)},
	{"id": "portal_room", "label": "Cổng Vào Phòng Nhanh", "pos": Vector2(560.0, 310.0), "color": Color(0.32, 0.74, 1.0)},
]


func _init() -> void:
	super._init("LobbySquareStage")
	_build_ui()


func _build_ui() -> void:
	# Left side UI panel (CLobbySquareLeftSideUI)
	var left_panel := PanelContainer.new()
	left_panel.position = Vector2(12.0, 64.0)
	left_panel.size = Vector2(148.0, 210.0)
	CAOrigUI.style_dialog_panel(left_panel)
	add_child(left_panel)

	var lvb := VBoxContainer.new()
	lvb.add_theme_constant_override("separation", 8)
	left_panel.add_child(lvb)

	var lbl := Label.new()
	lbl.text = "QUẢNG TRƯỜNG"
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CAOrigUI.style_label_title(lbl, 13, Color(1.0, 0.94, 0.56))
	lvb.add_child(lbl)

	for spot: Dictionary in _npc_spots:
		var sid: String = str(spot.get("id", ""))
		var b := CACtrlButton.new(0, Vector2.ZERO)
		b.bind_sprite(null, [], Vector2.ZERO, str(spot.get("label", "")), Vector2(124.0, 30.0), "blue", false)
		b.pressed.connect(func() -> void:
			_player_pos = spot.get("pos", Vector2(400.0, 320.0)) as Vector2
			if sid == "portal_room":
				square_quick_join_requested.emit()
			else:
				square_npc_interacted.emit(sid)
			queue_redraw()
		)
		lvb.add_child(b)

	var btn_back := CACtrlButton.new(0, Vector2.ZERO)
	btn_back.bind_sprite(null, [], Vector2.ZERO, "VỀ SẢNH CHỜ", Vector2(124.0, 30.0), "gold", false)
	btn_back.pressed.connect(func() -> void: back_to_lobby_requested.emit())
	lvb.add_child(btn_back)

	# Top-right MiniMap (CLobbySquareMiniMap)
	_minimap = PanelContainer.new()
	_minimap.position = Vector2(636.0, 14.0)
	_minimap.size = Vector2(150.0, 112.0)
	CAOrigUI.style_dialog_panel(_minimap)
	add_child(_minimap)


func _draw() -> void:
	super._draw()
	for spot: Dictionary in _npc_spots:
		var p: Vector2 = spot.get("pos", Vector2.ZERO) as Vector2
		var col: Color = spot.get("color", Color.WHITE) as Color
		draw_circle(p, 22.0, col)
		draw_arc(p, 22.0, 0.0, TAU, 24, Color(0.06, 0.14, 0.30), 2.5)
	draw_circle(_player_pos, 10.0, Color(1.0, 0.92, 0.24))
