# @orig_class: CLayerPopupDlg, CLevelUpDlg
# @c_ref: sub_5E6AD0, sub_5E6B9B, sub_5E72BA, sub_5E74C7, sub_5E77EC, sub_5E78F6, sub_5E796B, sub_5E79FD, sub_5E7A9A, sub_5E7BD6
# @port_phase: P2_UI_CORE
class_name CALayerPopupDlg
extends CAWndView

# Direct port of CLayerPopupDlg (ca_part1.c:402408-403612).
# Verified C behavior (sub_5E6AD0, sub_5E6B9B, sub_5E72BA, sub_5E74C7):
#   - 4-state lifecycle (this[53]):
#       0 = DELAY (duration this[65] ms, default 0, alpha = 0)
#       1 = FADE_IN (duration this[66] ms, default 26 in sub_5E72BA, alpha 0->255)
#       2 = HOLD (duration this[68] ms, default 33, alpha = 255)
#       3 = FADE_OUT (duration this[67] ms, default 26 in sub_5E72BA, alpha 255->0)
#   - SFX trigger (sub_5E6B9B): when entering state this[69] (default 1), plays SFX this[70] (default 253, -1 = none).
#   - Close button (sub_5E74C7): ID = 2, optional (created when caller sets close sprite path & (x, y) pos).
# Verified assets in assets_compact.txt:
#   - Dialog/LayerPopUp_LevelUp, Dialog/LayerPopUp_Present
#   - Dialog/LayerPopup_SnowFightLevelUp, SnowFightWin, SnowFightLose
#   - AIBattle/LayerPopup_SuperStarLevelUp, AIBattle/LayerPopup_Image
#   - Sound: Wave/Ui_LayerPopup

signal popup_closed()

enum ELifeState {
	STATE_DELAY = 0,
	STATE_FADE_IN = 1,
	STATE_HOLD = 2,
	STATE_FADE_OUT = 3,
}

const CTRL_ID_CLOSE: int = 2
const DEFAULT_DELAY_MS: int = 0
const DEFAULT_FADE_IN_MS: int = 26
const DEFAULT_HOLD_MS: int = 33
const DEFAULT_FADE_OUT_MS: int = 26
const DEFAULT_SFX_TRIGGER_STATE: int = 1
const DEFAULT_SFX_ID: int = 253

const ASSET_LEVEL_UP: String = "Dialog/LayerPopUp_LevelUp"
const ASSET_PRESENT: String = "Dialog/LayerPopUp_Present"
const ASSET_SNOW_FIGHT_LEVEL_UP: String = "Dialog/LayerPopup_SnowFightLevelUp"
const ASSET_SNOW_FIGHT_WIN: String = "Dialog/LayerPopup_SnowFightWin"
const ASSET_SNOW_FIGHT_LOSE: String = "Dialog/LayerPopup_SnowFightLose"
const ASSET_SUPER_STAR_LEVEL_UP: String = "AIBattle/LayerPopup_SuperStarLevelUp"
const ASSET_AIBATTLE_IMAGE: String = "AIBattle/LayerPopup_Image"
const SOUND_LAYER_POPUP: String = "Wave/Ui_LayerPopup"

var layer_sprite_path: String = ""
var close_btn_sprite_path: String = ""
var close_btn_pos: Vector2 = Vector2.ZERO
var param_primary: int = 0
var param_secondary: int = 0
var delay_ms: int = DEFAULT_DELAY_MS
var fade_in_ms: int = DEFAULT_FADE_IN_MS
var fade_out_ms: int = DEFAULT_FADE_OUT_MS
var hold_ms: int = DEFAULT_HOLD_MS
var sfx_trigger_state: int = DEFAULT_SFX_TRIGGER_STATE
var sfx_id: int = DEFAULT_SFX_ID
var life_state: int = ELifeState.STATE_DELAY
var state_end_ms: int = 0
var is_closed: bool = false

var btn_confirm: CACtrlButton = null


# @c_ref: sub_5E77EC, sub_5E72BA (ca_part1.c:403072-403425)
func _init(p_id: int = 0, p_layer_sprite: String = "", p_param1: int = 0, p_param2: int = 0) -> void:
	super._init(p_id, Vector2.ZERO, Vector2.ZERO)
	layer_sprite_path = p_layer_sprite
	param_primary = p_param1
	param_secondary = p_param2
	btn_confirm = CACtrlButton.new(CTRL_ID_CLOSE, Vector2.ZERO)
	btn_confirm.no_fallback_draw = true
	btn_confirm.visible = false
	register_ctrl(CTRL_ID_CLOSE, btn_confirm)


# @c_ref: sub_5E74C7 (ca_part1.c:403270-403289)
func configure_close_button(sprite_path: String, pos: Vector2) -> void:
	close_btn_sprite_path = sprite_path
	close_btn_pos = pos
	if btn_confirm != null:
		btn_confirm.set_orig_pos(pos.x, pos.y)
		btn_confirm.visible = not close_btn_sprite_path.is_empty()


# @c_ref: sub_5E6B9B (ca_part1.c:402690-402728)
func set_life_state(new_state: int, now_ms: int) -> int:
	life_state = new_state
	var dur: int = 0
	match life_state:
		ELifeState.STATE_DELAY:
			dur = delay_ms
		ELifeState.STATE_FADE_IN:
			dur = fade_in_ms
		ELifeState.STATE_HOLD:
			dur = hold_ms
		ELifeState.STATE_FADE_OUT:
			dur = fade_out_ms
	state_end_ms = now_ms + dur
	if life_state == sfx_trigger_state and sfx_id != -1:
		return sfx_id
	return -1


# @c_ref: sub_5E6AD0 (ca_part1.c:402628-402687)
func compute_alpha(now_ms: int) -> int:
	match life_state:
		ELifeState.STATE_DELAY:
			return 0
		ELifeState.STATE_FADE_IN:
			if fade_in_ms <= 0:
				return 255
			var rem: int = maxi(0, state_end_ms - now_ms)
			return clampi(int(round((1.0 - float(rem) / float(fade_in_ms)) * 255.0)), 0, 255)
		ELifeState.STATE_HOLD:
			return 255
		ELifeState.STATE_FADE_OUT:
			if fade_out_ms <= 0:
				return 0
			var rem_out: int = maxi(0, state_end_ms - now_ms)
			return clampi(int(round((float(rem_out) / float(fade_out_ms)) * 255.0)), 0, 255)
	return 0


func bind_assets(img_lib: CAImageLib, p_layer_sprite: String = "") -> bool:
	if not p_layer_sprite.is_empty():
		layer_sprite_path = p_layer_sprite
	if img_lib == null:
		return false
	var any_ok: bool = false
	if not layer_sprite_path.is_empty():
		var res: CAImageResource = img_lib.load_sprite(layer_sprite_path)
		if res != null and res.is_valid():
			set_bg_image(res, true)
			any_ok = true
	if btn_confirm != null and not close_btn_sprite_path.is_empty():
		if btn_confirm.bind_sprite(img_lib, [close_btn_sprite_path], close_btn_pos, "", Vector2.ZERO, "blue", true):
			btn_confirm.visible = true
			any_ok = true
	return any_ok


func close_popup() -> void:
	is_closed = true
	show_wnd(false)
	popup_closed.emit()


func _on_child_command(cid: int) -> void:
	super._on_child_command(cid)
	if cid == CTRL_ID_CLOSE or cid == 1:
		close_popup()
