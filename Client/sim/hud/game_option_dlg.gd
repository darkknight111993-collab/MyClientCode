# @orig_class: CGameOptionDlg
# @status: done
class_name GameOptionDlg
extends UIDialog

# Resolved game_unknown_16 (game_screen_matrix.md): CGameOptionDlg window title & sprites
const CWND_TITLE: String = "Game Option Dialog"
const SPRITE_OPTION_BG: String = "Etc/Dlg_Option"
const SPRITE_OPTION_BG_GAME: String = "Etc/Dlg_Option_Back_Game"

var bgm_volume: int = 80
var sfx_volume: int = 85
var bgm_muted: bool = false
var sfx_muted: bool = false
var show_minimap: bool = true
var show_id_tags: bool = true


# @orig_method: 0x005DAF75 CGameOptionDlg::CGameOptionDlg
func _init() -> void:
	super._init()
	bgm_volume = 80
	sfx_volume = 85
	bgm_muted = false
	sfx_muted = false
	show_minimap = true
	show_id_tags = true


# @orig_method: 0x005DB3D6 CGameOptionDlg::ApplyToAudio
func apply_to_audio(sound_man: SoundManRenew) -> void:
	if sound_man == null:
		return
	sound_man.bgm_muted = bgm_muted
	sound_man.sfx_muted = sfx_muted
	sound_man.muted = bgm_muted and sfx_muted
	sound_man.bgm_volume = 0.0 if bgm_muted else float(clampi(bgm_volume, 0, 100)) / 100.0
	sound_man.sfx_volume = 0.0 if sfx_muted else float(clampi(sfx_volume, 0, 100)) / 100.0


func open_options() -> void:
	create({"dialog_id": 8200, "modal": true, "z_order": 60}, true)
