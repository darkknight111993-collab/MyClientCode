# @orig_class: CGOTileStaticButton
# @status: done
class_name GOTileStaticButton
extends GOTileStatic

const ACTION_FRIEND_SEARCH: int = 208
const ACTION_GAME_PLAY: int = 77
const FISHING_BOARD_RES: String = "LobbySquare/SquareBtFishingBoardBt"
const TOOLTIP_RES: String = "GlobalUI/Glob_ToolTip"
const TOOLTIP_MSG_KEY: String = "LobbyFishing_BoardMsg"

var button_active: bool = false
var button_res: String = ""
var offset_x: int = 0
var offset_y: int = 0
var button_id: int = -1
var button_state: int = 0
var button_x: int = 0
var button_y: int = 0
var tooltip_enabled: bool = false
var tooltip_key: String = ""
var tooltip_res: String = ""
var tooltip_x: int = 0
var tooltip_y: int = 0
var action_code: int = -1
var tooltip_offset_x: int = 0
var tooltip_offset_y: int = 0


# @orig_method: 0x005C189F CGOTileStaticButton::CGOTileStaticButton
func _init(p_template_source: String = "") -> void:
	super._init()
	button_active = false
	offset_x = 0
	offset_y = 0
	button_id = -1
	button_state = 0
	button_x = 0
	button_y = 0
	tooltip_enabled = false
	tooltip_key = ""
	tooltip_res = ""
	tooltip_x = 0
	tooltip_y = 0
	action_code = -1
	tooltip_offset_x = 0
	tooltip_offset_y = 0

	var has_prefix: bool = false
	if p_template_source.begins_with("TileSquare/"):
		button_res = "Square/%sBt" % p_template_source.substr("TileSquare/".length())
		has_prefix = true
	elif p_template_source.begins_with("TileLobbySquare/"):
		button_res = "LobbySquare/%sBt" % p_template_source.substr("TileLobbySquare/".length())
		has_prefix = true
	else:
		button_res = p_template_source

	if has_prefix:
		if p_template_source.contains("SquareStaticBtFriendSearch"):
			action_code = ACTION_FRIEND_SEARCH
		elif p_template_source.contains("SquareStaticBtGamePlay"):
			action_code = ACTION_GAME_PLAY


# @orig_method: 0x005C168E CGOTileStaticButton::StepAnim
func step_anim() -> int:
	var res: int = step_fixed_anim()
	if button_active and res == 2 and get_state() == 1:
		set_state_and_reset(2)
	return res


# @orig_method: 0x005C16DC CGOTileStaticButton::UpdateButtonLayout
func update_button_layout(cam_x: int = 0, cam_y: int = 0) -> void:
	var pos: Vector2i = get_pos()
	button_x = s32(pos.x + cam_x + offset_x)
	button_y = s32(pos.y + cam_y + offset_y)
	tooltip_x = s32(button_x + tooltip_offset_x)
	tooltip_y = s32(button_y + tooltip_offset_y)


# @orig_method: 0x005C1770 CGOTileStaticButton::Draw
func should_draw_button() -> bool:
	return button_active and button_state != 1


# @orig_method: 0x005C1A6C CGOTileStaticButton::SetupButton
func setup_button(btn_id: int, off_x: int, off_y: int, cam_x: int = 0, cam_y: int = 0) -> void:
	button_id = s32(btn_id)
	offset_x = s32(off_x)
	offset_y = s32(off_y)
	if button_res != FISHING_BOARD_RES:
		tooltip_enabled = true
		tooltip_res = TOOLTIP_RES
		tooltip_key = TOOLTIP_MSG_KEY
		tooltip_offset_x = -2
		tooltip_offset_y = -5
	else:
		tooltip_enabled = false
		tooltip_res = ""
		tooltip_key = ""
		tooltip_offset_x = 0
		tooltip_offset_y = 0
	button_active = true
	update_button_layout(cam_x, cam_y)
