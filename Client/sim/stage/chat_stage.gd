# @orig_class: CChatStage
# @status: done
class_name ChatStage
extends Stage

const MAX_CHAT_HISTORY: int = 200

var chat_messages: Array[Dictionary] = []
var chat_channel_id: int = 0
var chat_input_enabled: bool = true
var muted_users: Array[String] = []


# @orig_method: 0x00687465 CChatStage::CChatStage
func _init(p_stage_id: int = StageEnums.EStageId.STAGE_CHAT) -> void:
	super._init(p_stage_id)
	chat_messages = []
	chat_channel_id = 0
	chat_input_enabled = true
	muted_users = []


# @orig_method: 0x00687083 CChatStage::~CChatStage
func on_leave() -> void:
	chat_messages.clear()
	super.on_leave()


func append_chat_message(sender: String, text: String, channel: int = 0) -> bool:
	if muted_users.has(sender):
		return false
	chat_messages.append({
		"sender": sender,
		"text": text,
		"channel": channel,
	})
	if chat_messages.size() > MAX_CHAT_HISTORY:
		chat_messages.pop_front()
	return true


func mute_user(user_name: String) -> void:
	if not user_name.is_empty() and not muted_users.has(user_name):
		muted_users.append(user_name)


func unmute_user(user_name: String) -> void:
	muted_users.erase(user_name)
