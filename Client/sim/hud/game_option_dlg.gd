# @orig_class: CGameOptionDlg
# @c_ref: ca_part1.c:sub_5DB3D6 (0x005DB3D6 ctor, L394040-394088), sub_5DAF75 (0x005DAF75 dtor, L393844-393861)
# @status: partial
class_name GameOptionDlg
extends UIDialog

# Verified C string literals (Drive strings.txt: 0xC3953C, 0xC39550, 0xC39560) & assets_compact.txt:
#   fx/Etc/Dlg_Option/ [FIMST], fx/Etc/Dlg_Option_Back_Game/ [FIMST]
const CWND_TITLE: String = "Game Option Dialog"
const SPRITE_OPTION_BG: String = "Etc/Dlg_Option"
const SPRITE_OPTION_BG_GAME: String = "Etc/Dlg_Option_Back_Game"

# @c_ref: ca_part1.c:sub_5DB3D6 (L394061-394069) — native subobject pool geometry
const SUBOBJ_299_COUNT: int = 2
const SUBOBJ_299_STRIDE: int = 912
const SUBOBJ_1467_COUNT: int = 14
const SUBOBJ_3959_COUNT: int = 14
const SUBOBJ_712_STRIDE: int = 712

# Native scalar fields initialized in sub_5DB3D6:
var c_field_6451: int = 0 # this[6451] = 0
var c_field_6452_sprite_key: String = SPRITE_OPTION_BG_GAME # this[6452] = sub_A28C50("Etc/Dlg_Option_Back_Game")
var c_field_6453: int = 0 # this[6453] = 0

# TODO_VERIFY: local sim/audio compatibility helpers (not direct scalar members of sub_5DB3D6).
var bgm_volume: int = 80
var sfx_volume: int = 85
var bgm_muted: bool = false
var sfx_muted: bool = false
var show_minimap: bool = true
var show_id_tags: bool = true


# @orig_method: 0x005DB3D6 CGameOptionDlg::CGameOptionDlg
# @c_ref: ca_part1.c:sub_5DB3D6 (L394040-394088) — TSingleton<CGameOptionDlg> (dword_E63FC4)
func _init() -> void:
	super._init()
	c_field_6451 = 0
	c_field_6452_sprite_key = SPRITE_OPTION_BG_GAME
	c_field_6453 = 0
	bgm_volume = 80
	sfx_volume = 85
	bgm_muted = false
	sfx_muted = false
	show_minimap = true
	show_id_tags = true


# @orig_method: 0x005DAF75 CGameOptionDlg::~CGameOptionDlg
# @c_ref: ca_part1.c:sub_5DAF75 (L393844-393861) — clears dword_E63FC4 and destroys pools in reverse order
func dispose() -> void:
	c_field_6451 = 0
	c_field_6453 = 0
	close()


# TODO_VERIFY: local audio helper retained for SoundManRenew / test_hud_and_battle_fx.gd compatibility (NOT 0x005DB3D6).
func apply_to_audio(sound_man: SoundManRenew) -> void:
	if sound_man == null:
		return
	sound_man.bgm_muted = bgm_muted
	sound_man.sfx_muted = sfx_muted
	sound_man.muted = bgm_muted and sfx_muted
	sound_man.bgm_volume = 0.0 if bgm_muted else float(clampi(bgm_volume, 0, 100)) / 100.0
	sound_man.sfx_volume = 0.0 if sfx_muted else float(clampi(sfx_volume, 0, 100)) / 100.0


# TODO_VERIFY: local dialog open helper; native creation runs via sub_A705CC in sub_5DB3D6.
func open_options() -> void:
	create({"title": CWND_TITLE, "dialog_id": 8200, "modal": true, "z_order": 60}, true)
