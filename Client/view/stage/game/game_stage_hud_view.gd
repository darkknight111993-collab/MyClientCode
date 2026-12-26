# @orig_class: CGameStage, CNormalGameStrategy, CPortraitWnd
# @orig_source: ca_part1.c (sub_7E979D, sub_7EA6C9, sub_7EAAA1, sub_7EAE1D, sub_7382DE)
# @status: verified
class_name GameStageHudView
extends Control

# Lightweight authentic HUD overlay mirroring CNormalGameStrategy (used if mounted standalone).
# All primary runtime match rendering is handled by GameStageView using exact C coordinates.

signal exit_match_requested
signal messenger_requested
signal item_slot_used(slot_index: int)

const CTRL_ID_EXIT: int = 4002
const CTRL_ID_MESSENGER: int = 4003

var img_lib: CAImageLib = null
var _btn_messenger: CACtrlButton = null
var _btn_exit: CACtrlButton = null


func _init() -> void:
	position = Vector2.ZERO
	size = Vector2(800.0, 600.0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_hud()


func bind_image_lib(p_img_lib: CAImageLib) -> void:
	img_lib = p_img_lib
	if img_lib == null:
		return
	if _btn_messenger != null:
		_btn_messenger.bind_sprite(img_lib, ["GlobalUI/BtMessenger", "Game/BtMessenger"], Vector2(764.0, 5.0), "", Vector2(30.0, 26.0), "blue", true)
	if _btn_exit != null:
		_btn_exit.bind_sprite(img_lib, ["Game/BtExit", "GlobalUI/BtExit"], Vector2(647.0, 561.0), "Thoát", Vector2(140.0, 32.0), "red", true)


func _build_hud() -> void:
	_btn_messenger = CACtrlButton.new(CTRL_ID_MESSENGER, Vector2(764.0, 5.0))
	_btn_messenger.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_btn_messenger.no_fallback_draw = true
	_btn_messenger.fixed_hitbox_size = Vector2(30.0, 26.0)
	_btn_messenger.hover_sound_wave = "Bt_r_Default"
	_btn_messenger.click_sound_wave = "Bt_c_Pop"
	_btn_messenger.pressed.connect(func() -> void: messenger_requested.emit())
	add_child(_btn_messenger)

	_btn_exit = CACtrlButton.new(CTRL_ID_EXIT, Vector2(647.0, 561.0))
	_btn_exit.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_btn_exit.no_fallback_draw = true
	_btn_exit.fixed_hitbox_size = Vector2(140.0, 32.0)
	_btn_exit.hover_sound_wave = "Bt_r_Default"
	_btn_exit.click_sound_wave = "Bt_c_Out"
	_btn_exit.pressed.connect(func() -> void: exit_match_requested.emit())
	add_child(_btn_exit)
