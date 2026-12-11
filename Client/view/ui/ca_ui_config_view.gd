# @orig_class: CUIConfig
# @port_phase: P2_UI_CORE
class_name CAUIConfigView
extends RefCounted

# Bridges Client/sim/ui/ui_config.gd (CUIConfig) to runtime View styling parameters:
# dialog opacity (EtcDlgOpacity), chat opacity, tooltip delay, and sprite/font hints.

var sim_config: UIConfig = null
var dialog_opacity: float = 1.0
var chat_opacity: float = 0.80
var tooltip_delay_sec: float = 0.18


func _init(p_sim: UIConfig = null) -> void:
	sim_config = p_sim if p_sim != null else UIConfig.new()
	sync_from_sim()


func load_from_dict(data: Dictionary) -> void:
	if sim_config == null:
		sim_config = UIConfig.new()
	sim_config.load_config(data)
	sync_from_sim()


func sync_from_sim() -> void:
	if sim_config == null:
		return
	var raw_op: int = sim_config.get_int("EtcDlgOpacity", sim_config.default_opacity)
	dialog_opacity = clampf(float(raw_op) / 255.0, 0.25, 1.0)
	var raw_chat: int = sim_config.get_int("ChatDlgOpacity", 204)
	chat_opacity = clampf(float(raw_chat) / 255.0, 0.20, 1.0)
	var raw_tip_ms: int = sim_config.get_int("TooltipDelayMs", 180)
	tooltip_delay_sec = clampf(float(raw_tip_ms) / 1000.0, 0.0, 1.5)


func apply_to_window(wnd: Control, is_chat_panel: bool = false) -> void:
	if wnd == null:
		return
	var alpha: float = chat_opacity if is_chat_panel else dialog_opacity
	var c: Color = wnd.modulate
	c.a = alpha
	wnd.modulate = c


func set_dialog_opacity_percent(pct: float) -> void:
	var clamped: float = clampf(pct, 25.0, 100.0)
	dialog_opacity = clamped / 100.0
	if sim_config != null:
		sim_config.set_value("EtcDlgOpacity", int(round(dialog_opacity * 255.0)))
