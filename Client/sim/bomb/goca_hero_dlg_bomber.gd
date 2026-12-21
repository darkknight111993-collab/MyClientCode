# @orig_class: CGOCAHeroDlgBomber
# @status: done
class_name GOCAHeroDlgBomber
extends GOAvatar

const DEFAULT_HERO_SLOT: int = -2

var avatar_character_id: int = GameplayEnums.ECharacterId.CHAR_C00
var char_decorator_set: GOCharDecoratorSet = null
var emotion_actor: GOEmotionActor = null
var chat_balloon_pos: Vector2i = Vector2i.ZERO
var decorator_ids: Array[int] = []
var emotion_id: int = -1
var emotion_elapsed_ms: int = 0
var chat_balloon_text: String = ""
var chat_balloon_remain_ms: int = 0
var hero_slot_index: int = DEFAULT_HERO_SLOT # @orig_field: this[853] (hero_dir / facing slot)


# @orig_method: 0x0041DDFE CGOCAHeroDlgBomber::CGOCAHeroDlgBomber
func _init() -> void:
	super._init()
	char_decorator_set = GOCharDecoratorSet.new()
	emotion_actor = GOEmotionActor.new()
	emotion_actor.stop_emotion()
	decorator_ids = []
	hero_slot_index = DEFAULT_HERO_SLOT
	chat_balloon_pos = Vector2i(s32(pos_x + 20), s32(pos_y - 80))


# @orig_method: 0x0041DE82 CGOCAHeroDlgBomber::~CGOCAHeroDlgBomber
func dispose() -> void:
	chat_balloon_text = ""
	chat_balloon_remain_ms = 0
	emotion_id = -1
	if emotion_actor != null:
		emotion_actor.stop_emotion()
	if char_decorator_set != null:
		for i in range(GOCharDecoratorSet.MAX_SLOTS):
			char_decorator_set.clear_slot(i)
	decorator_ids.clear()


# @orig_method: 0x0041E09E CGOCAHeroDlgBomber::SetPos
func set_pos(x: int, y: int) -> void:
	super.set_pos(x, y)
	if char_decorator_set != null:
		char_decorator_set.set_all_pos(x, y)
	chat_balloon_pos = Vector2i(s32(x + 20), s32(y - 80))
	if emotion_actor != null:
		emotion_actor.set_pos(x, y)
	stop_emotion()


# @orig_method: 0x0041DF68 CGOCAHeroDlgBomber::SetAction
# Assembly (0x0041DFAC..0x0041DFC9) adds +12 / +16 / +20 (NOT Hex-Rays scaled +3/+4/+5).
func set_action(action: int, p_dir: int = -1) -> int:
	if p_dir != -1:
		hero_slot_index = s32(p_dir)
		if char_decorator_set != null:
			char_decorator_set.set_all_dir_state(p_dir, true)
	var target: int = state
	if action == 0:
		target = 24
	elif action == 1:
		target = s32(hero_slot_index + 12)
	elif action == 2:
		target = s32(hero_slot_index + 20)
	elif action == 4:
		target = s32(hero_slot_index + 16)
	if state != target:
		set_state_and_reset(target)
	return target


# @orig_method: 0x0041DFE5 CGOCAHeroDlgBomber::GetActionType
func get_action_type() -> int:
	if state >= 16 and state <= 19:
		return 4
	if state >= 20 and state <= 23:
		return 2
	if state == 24:
		return 0
	return 1


# @orig_method: 0x0041E016 CGOCAHeroDlgBomber::GetHeroDir
func get_hero_dir() -> int:
	return hero_slot_index


# @orig_method: 0x0041E02D CGOCAHeroDlgBomber::StopEmotion
func stop_emotion() -> void:
	if emotion_actor != null:
		emotion_actor.stop_emotion()


# @orig_method: 0x0041DEE1 CGOCAHeroDlgBomber::Draw
func get_draw_order() -> Array[String]:
	if emotion_actor != null and emotion_actor.is_active():
		return ["emotion", "chat_balloon"]
	return ["deco_back", "avatar", "deco_front", "chat_balloon"]


# @orig_method: 0x0041E0EE CGOCAHeroDlgBomber::StepAnim
func step_anim() -> int:
	if emotion_actor != null and emotion_actor.is_active():
		emotion_actor.step_anim()
	if char_decorator_set != null:
		char_decorator_set.step_all()
	var v2: int = super.step_anim()
	var act: int = get_action_type()
	if act == 0:
		if anim_index <= 20 and char_decorator_set != null:
			char_decorator_set.set_all_dir_state(3 - (anim_index % 4), true)
		if v2 == 2:
			set_action(1, 3)
	elif act == 4 and v2 == 2:
		var udir: int = hero_slot_index & 0xFFFFFFFF
		if udir < 2:
			set_action(1, 0)
		elif udir == 2 or udir == 3:
			set_action(1, 2)
	return v2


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
