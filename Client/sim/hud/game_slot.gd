# @orig_class: CGameSlot
# @c_ref: game_slot_matrix.md (CGameSlot 98x98, 4-Pass render pipeline, embedded actors, offsets)
# @status: partial
class_name GameSlot
extends RefCounted

# Exact CGameSlot layout constants from game_slot_matrix.md
const SLOT_SIZE: Vector2i = Vector2i(98, 98)
const POS_PRE_IMG: Vector2i = Vector2i(57, 46)       # PRE_Img[10]
const POS_LEVEL_ICON: Vector2i = Vector2i(72, 60)    # LevelIcons
const POS_AVATAR_ANCHOR: Vector2i = Vector2i(12, 94) # Base avatar anchor
const POS_AVATAR_DELTA: Vector2i = Vector2i(17, -9)  # Secondary offset (+17, -9)
const POS_PET_OUTSIDE_CLIP: Vector2i = Vector2i(-8, 95) # CGOPet outside 98x98 clip
const POS_GRADE_DECO: Vector2i = Vector2i(-3, 6)     # GradeDeco

# Resolved binary fields & .rdata tables from game_slot_matrix.md §5.1
const FIELD_OFFSET_4176_VN_VALUE: int = 0             # this[1044]: always 0 in VN (only read if region=='T' 84; 0 setters in VN)
const COUPLE_RING_SPRITE: String = "Item/ItemCoupleRing_S" # 0x00C48980 (CGameSlotFanfare)
const ID_SLOT_LEVEL_ICON_EFFECTOR_OFFSET: int = 84    # CIDSlot::CLevelIconEffector offset (+84)

# Resolved dword_E3CA38/3C (CChattingStage 12-slot 6x2 grid, stride 126x149, hit-test 98x98)
const CHATTING_STAGE_SLOT_STRIDE: Vector2i = Vector2i(126, 149)
const CHATTING_STAGE_SLOT_POSITIONS_E3CA38_3C: Array[Vector2i] = [
	Vector2i(36, 82),  Vector2i(162, 82),  Vector2i(288, 82),  Vector2i(414, 82),  Vector2i(540, 82),  Vector2i(666, 82),
	Vector2i(36, 231), Vector2i(162, 231), Vector2i(288, 231), Vector2i(414, 231), Vector2i(540, 231), Vector2i(666, 231),
]

var slot_index: int = -1
var display_name: String = ""
var team_color: int = GameplayEnums.ETeamColor.TEAM_NONE
var char_id: int = 0
var is_alive: bool = true
var is_trapped: bool = false
var max_bombs: int = 1
var bomb_power: int = 1
var speed: int = 4
var needles: int = 0

# Embedded CGameSlot actors
var avatar: GOAvatar = null
var char_deco_set: GOCharDecoratorSet = null
var emotion_actor: GOEmotionActor = null
var slot_decorator: GOSlotDecorator = null
var fanfare_actor: GOFanfareActor = null
var level_icon_effector: LevelIconEffector = null
var grade_icon_tab: GradeIconTab = null
var auto_emotion: GameSlotAutoEmotion = null
var fanfare: GameSlotFanfare = null
var has_pet: bool = false
var couple_ring_active: bool = false
var grade_deco_path: String = ""
var pre_img_index: int = -1


# @orig_method: 0x0065023B CGameSlot::CGameSlot
# @c_ref: ca_part1.c:480944-480966 (sub_65023B)
func _init(p_slot: int = -1, p_attach_helpers: bool = true) -> void:
	slot_index = p_slot
	display_name = "P%d" % (p_slot + 1) if p_slot >= 0 else ""
	team_color = GameplayEnums.ETeamColor.TEAM_NONE
	char_id = 0
	is_alive = true
	is_trapped = false
	max_bombs = 1
	bomb_power = 1
	speed = 4
	needles = 0
	avatar = GOAvatar.new()
	char_deco_set = GOCharDecoratorSet.new()
	emotion_actor = GOEmotionActor.new()
	slot_decorator = GOSlotDecorator.new(maxi(0, p_slot))
	fanfare_actor = GOFanfareActor.new()
	level_icon_effector = LevelIconEffector.new(1)
	grade_icon_tab = GradeIconTab.new()
	if p_attach_helpers:
		auto_emotion = GameSlotAutoEmotion.new()
		fanfare = GameSlotFanfare.new()


# @orig_method: 0x006500F4 CGameSlot::~CGameSlot
# @c_ref: ca_part1.c:480893-480906 (sub_6500F4)
func dispose() -> void:
	auto_emotion = null
	fanfare = null


# TODO_VERIFY: local-server HUD sync helper (not CGameSlot ctor 0x0065023B).
func update_from_state(bomber: GOBomber, stats: Dictionary) -> void:
	if bomber == null:
		return
	var was_trapped: bool = is_trapped
	var was_alive: bool = is_alive
	team_color = bomber.team_color
	char_id = bomber.char_id
	is_alive = not bomber.is_dead
	is_trapped = bomber.is_trapped
	speed = bomber.base_speed
	max_bombs = int(stats.get("max_bombs", max_bombs))
	bomb_power = int(stats.get("bomb_power", bomb_power))
	needles = int(stats.get("needles", needles))

	if is_trapped and not was_trapped:
		auto_emotion.trigger_emotion(GameSlotAutoEmotion.EMO_PANIC, 45)
	elif not is_alive and was_alive:
		auto_emotion.trigger_emotion(GameSlotAutoEmotion.EMO_CRY, 60)
	auto_emotion.step_tick()
	fanfare.step_tick()
	fanfare_actor.step_tick()


# @c_ref: game_slot_matrix.md (Sync slot decorators, actors, level & grade from cosmetic_loadout)
func apply_loadout_decorators(
	p_char_id: int,
	p_loadout: Dictionary,
	p_team_color: int,
	p_level: int,
	p_grade: int,
	p_display_name: String = "",
	p_is_ai_npc: bool = false
) -> void:
	char_id = p_char_id
	team_color = p_team_color
	if not p_display_name.is_empty():
		display_name = p_display_name
	var eff_level: int = p_level
	var eff_grade: int = clampi(p_grade, 1, 8) if p_grade >= 1 else -1
	if level_icon_effector != null:
		level_icon_effector.enabled = (char_id >= 0 and not p_is_ai_npc and eff_level >= 1)
		if eff_level >= 1:
			level_icon_effector.set_level(eff_level)
	if grade_icon_tab != null and eff_grade >= 1:
		grade_icon_tab.register_grade(eff_grade, 1)
		grade_icon_tab.select_grade(eff_grade)
	if avatar != null:
		avatar.avatar_char_id = char_id
		avatar.avatar_color_id = team_color
		if avatar.avatar_data != null:
			avatar.avatar_data.char_id = char_id
		avatar.apply_cosmetic_loadout_to_avatar_slots(p_loadout, char_id)

	var pet_v: Variant = p_loadout.get("pet", null)
	has_pet = (pet_v is Dictionary and not (pet_v as Dictionary).is_empty()) or (int(p_loadout.get("pet_id", 0)) > 0)

	grade_deco_path = ""
	var g_spec: Variant = p_loadout.get("grade_deco", null)
	if g_spec is Dictionary and not (g_spec as Dictionary).is_empty():
		grade_deco_path = str((g_spec as Dictionary).get("resolved_template", (g_spec as Dictionary).get("template", ""))).strip_edges()
	elif grade_icon_tab != null and char_id >= 0 and not p_is_ai_npc and eff_grade >= 1:
		grade_deco_path = grade_icon_tab.get_sprite_path(eff_grade)

	if slot_decorator != null:
		slot_decorator.clear_slot_layers()
		for i: int in range(GOSlotDecorator.SLOT_LAYER_COUNT):
			var skey: String = "slot_deco_%d" % i
			if p_loadout.has(skey):
				var sv: Variant = p_loadout[skey]
				var stpl: String = str((sv as Dictionary).get("resolved_template", (sv as Dictionary).get("template", ""))) if sv is Dictionary else str(sv)
				if not stpl.strip_edges().is_empty():
					slot_decorator.set_slot_layer_path(i, stpl)
		var bg_v: Variant = p_loadout.get("slot_bg", null)
		if bg_v is Dictionary and not (bg_v as Dictionary).is_empty():
			var bg_tpl: String = str((bg_v as Dictionary).get("resolved_template", (bg_v as Dictionary).get("template", ""))).strip_edges()
			if not bg_tpl.is_empty():
				var bg_idx: int = CosmeticRegistry._extract_slot_deco_index(bg_tpl, 1)
				if slot_decorator.slot_layers[bg_idx].is_empty():
					slot_decorator.set_slot_layer_path(bg_idx, bg_tpl)
		var fr_v: Variant = p_loadout.get("frame", null)
		if fr_v is Dictionary and not (fr_v as Dictionary).is_empty():
			var fr_tpl: String = str((fr_v as Dictionary).get("resolved_template", (fr_v as Dictionary).get("template", ""))).strip_edges()
			var fr_low: String = fr_tpl.replace("\\", "/").to_lower()
			if fr_low.begins_with("slot/") or fr_low.begins_with("emote/slot/"):
				var fr_idx: int = CosmeticRegistry._extract_slot_deco_index(fr_tpl, 6)
				if slot_decorator.slot_layers[fr_idx].is_empty():
					slot_decorator.set_slot_layer_path(fr_idx, fr_tpl)


func trigger_emotion(p_cat: int, p_anim_id: int, p_loop: bool = false, template_validator: Callable = Callable()) -> bool:
	if emotion_actor == null:
		return false
	return emotion_actor.play_emotion(char_id, team_color, p_cat, p_anim_id, p_loop, template_validator)


func stop_emotion() -> void:
	if emotion_actor != null:
		emotion_actor.stop_emotion()


func trigger_auto_emotion(emotion_id: int, duration_ticks: int = 40) -> void:
	if auto_emotion != null:
		auto_emotion.trigger_emotion(emotion_id, duration_ticks)


func play_fanfare(p_fanfare_id: int, duration_ticks: int = 60, with_couple_ring: bool = false, p_loop: bool = false, p_play_sound: bool = true) -> bool:
	var ok: bool = false
	if fanfare_actor != null:
		ok = fanfare_actor.play(p_fanfare_id, duration_ticks, p_loop, p_play_sound)
	if fanfare != null and ok and p_fanfare_id >= 0:
		fanfare.play_fanfare(maxi(1, p_fanfare_id), duration_ticks)
	elif fanfare != null and p_fanfare_id == -1:
		fanfare.active = false
		fanfare.fanfare_type = 0
		fanfare.remaining_ticks = 0
	couple_ring_active = ok and with_couple_ring and p_fanfare_id >= 0
	return ok


func stop_fanfare() -> void:
	if fanfare_actor != null:
		fanfare_actor.stop()
	if fanfare != null:
		fanfare.active = false
		fanfare.fanfare_type = 0
		fanfare.remaining_ticks = 0
	couple_ring_active = false


func queue_pending_fanfare(p_fanfare_id: int) -> void:
	if fanfare == null:
		return
	fanfare.pending_fanfare = 1
	fanfare.c_field_1053 = p_fanfare_id


func step_actors_tick(game_type: int = 0, stage_alpha: int = 256) -> bool:
	var changed: bool = false
	var was_fanfare: bool = (fanfare_actor != null and fanfare_actor.active) or (fanfare != null and fanfare.active)
	var was_emote: bool = (emotion_actor != null and emotion_actor.is_active())
	if fanfare != null and fanfare.should_auto_trigger(game_type, stage_alpha):
		fanfare.pending_fanfare = 0
		play_fanfare(fanfare.c_field_1053, 60, false, false, true)
		changed = true
	if auto_emotion != null and auto_emotion.remaining_ticks > 0:
		auto_emotion.step_tick()
		changed = true
	if fanfare != null and fanfare.active:
		fanfare.step_tick()
		changed = true
	if fanfare_actor != null and fanfare_actor.active:
		fanfare_actor.step_tick()
		changed = true
	if emotion_actor != null and emotion_actor.is_active():
		emotion_actor.step_anim()
		changed = true
	var now_fanfare: bool = (fanfare_actor != null and fanfare_actor.active) or (fanfare != null and fanfare.active)
	var now_emote: bool = (emotion_actor != null and emotion_actor.is_active())
	if was_fanfare and not now_fanfare:
		couple_ring_active = false
		changed = true
	if was_emote and not now_emote:
		changed = true
	return changed


# @c_ref: game_slot_matrix.md (4-Pass draw plan & Slot00/Fanfare visibility rules)
func build_render_passes() -> Array[Dictionary]:
	var passes: Array[Dictionary] = []
	var slot00_cover: bool = slot_decorator != null and slot_decorator.is_slot00_cover_active()
	var fanfare_active: bool = (fanfare_actor != null and fanfare_actor.active) or (fanfare != null and fanfare.active)

	# Pass 1: Slot backgrounds, Slot00..04, couple ring (all hidden while Fanfare plays per sub_65056A / sub_651B4B)
	passes.append({
		"pass": 1,
		"name": "slot_background",
		"layers": [] if fanfare_active else (slot_decorator.get_visible_slot_layers() if slot_decorator != null else []),
		"slot00_cover": slot00_cover,
		"couple_ring": {"visible": (not fanfare_active) and couple_ring_active, "path": COUPLE_RING_SPRITE},
	})

	# Pass 2: Avatar / CharDeco (hidden if Fanfare or EmotionActor overrides full slot)
	var draw_emotion_instead: bool = emotion_actor != null and emotion_actor.is_active()
	var show_avatar: bool = not fanfare_active and not draw_emotion_instead
	passes.append({
		"pass": 2,
		"name": "avatar_body",
		"visible": show_avatar,
		"use_emotion_actor": draw_emotion_instead,
		"anchor": POS_AVATAR_ANCHOR + POS_AVATAR_DELTA,
	})

	# Pass 3: Unclipped Pet outside 98x98 bounds (sub_6500CE)
	passes.append({
		"pass": 3,
		"name": "unclipped_pet",
		"visible": has_pet and not fanfare_active,
		"pos": POS_PET_OUTSIDE_CLIP,
		"clip_to_slot": false,
	})

	# Pass 4: Overlays (Slot05..08, EmotionActor, GradeDeco, LevelIcons, PRE_Img, Fanfare)
	passes.append({
		"pass": 4,
		"name": "slot_overlays",
		"grade_deco": {"visible": (not fanfare_active) and (not slot00_cover) and (not grade_deco_path.is_empty()), "pos": POS_GRADE_DECO, "path": grade_deco_path},
		"level_icon": {"visible": (not fanfare_active) and (not slot00_cover), "pos": POS_LEVEL_ICON, "key": level_icon_effector.sprite_key if level_icon_effector != null else ""},
		"pre_img": {"visible": (not fanfare_active) and pre_img_index >= 0 and pre_img_index < 10, "pos": POS_PRE_IMG, "index": pre_img_index},
		"emotion_actor": {"visible": not fanfare_active and draw_emotion_instead, "template": emotion_actor.template_name if emotion_actor != null else ""},
		"fanfare": {"visible": fanfare_active, "path": fanfare_actor.sprite_path if fanfare_actor != null else ""},
	})
	return passes
