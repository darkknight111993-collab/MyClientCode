# @orig_class: CGOCAHeroDlgBomber
# @status: done
class_name GOCAHeroDlgBomber
extends GameObject

const DEFAULT_HERO_SLOT: int = -2

var avatar_character_id: int = GameplayEnums.ECharacterId.CHAR_C00
var decorator_ids: Array[int] = []
var emotion_id: int = -1
var emotion_elapsed_ms: int = 0
var chat_balloon_text: String = ""
var chat_balloon_remain_ms: int = 0
var hero_slot_index: int = DEFAULT_HERO_SLOT


# @orig_method: 0x0041DDFE CGOCAHeroDlgBomber::CGOCAHeroDlgBomber
func _init() -> void:
	super._init()
	decorator_ids = []
	hero_slot_index = DEFAULT_HERO_SLOT


# @orig_method: 0x0041DE82 CGOCAHeroDlgBomber::~CGOCAHeroDlgBomber
func dispose() -> void:
	chat_balloon_text = ""
	chat_balloon_remain_ms = 0
	emotion_id = -1
	decorator_ids.clear()


func play_emotion(new_emotion_id: int) -> void:
	emotion_id = new_emotion_id
	emotion_elapsed_ms = 0


func show_chat_balloon(text: String, duration_ms: int = 3000) -> void:
	chat_balloon_text = text
	chat_balloon_remain_ms = maxi(duration_ms, 0)


func update(delta_ms: int) -> void:
	if delta_ms <= 0:
		return
	if emotion_id >= 0:
		emotion_elapsed_ms += delta_ms
	if chat_balloon_remain_ms > 0:
		chat_balloon_remain_ms = maxi(chat_balloon_remain_ms - delta_ms, 0)
		if chat_balloon_remain_ms == 0:
			chat_balloon_text = ""
