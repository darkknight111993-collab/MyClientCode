# @orig_class: CEmotionPopupDlg
# @c_ref: shop_emote_matrix.md, shop_myinfo_character_emote_matrix.md (CEmotionPopupDlg embeds GOAvatar + GOEmotionActor)
# @status: done
class_name EmotionPopupDlg
extends UIDialog

const BTN_ID_NO_ENTER: int = 8002
const SPRITE_DIG_EMOTION: String = "MyInfo/MP_DigEmotion"
const SPRITE_BT_NO_ENTER: String = "MyInfo/MP_BtNoenter"
const SPRITE_MP_IMG: String = "MyInfo/MP_Img"

var preview_avatar: GOAvatar = null
var emotion_actor: GOEmotionActor = null
var char_id: int = 0
var team_color: int = 0
var last_sound_path: String = ""


# @c_ref: CEmotionPopupDlg::CEmotionPopupDlg
func _init(p_char_id: int = 0, p_team_color: int = 0) -> void:
	super._init()
	preview_avatar = GOAvatar.new()
	emotion_actor = GOEmotionActor.new()
	char_id = p_char_id
	team_color = p_team_color
	preview_avatar.avatar_char_id = p_char_id
	emotion_actor.set_char_id(p_char_id)
	emotion_actor.set_team_color(p_team_color)
	last_sound_path = ""


# @c_ref: CEmotionPopupDlg::PreviewEmotion
func preview_emotion(cat: int, anim_id: int, loop: bool = false) -> bool:
	var ok: bool = emotion_actor.play_emotion(char_id, team_color, cat, anim_id, loop)
	if ok:
		last_sound_path = emotion_actor.sound_path
	return ok


func stop_preview() -> void:
	emotion_actor.stop_emotion()
	last_sound_path = ""
