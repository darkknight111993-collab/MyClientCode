# @orig_class: CGameSlot
# @c_ref: game_slot_matrix.md (CGameSlot 98x98, 4-Pass render pipeline, embedded actors, offsets)
# @status: done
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
var auto_emotion: GameSlotAutoEmotion = null
var fanfare: GameSlotFanfare = null
var has_pet: bool = false
var grade_deco_path: String = ""
var pre_img_index: int = -1


# @orig_method: 0x006500F4 CGameSlot::CGameSlot
func _init(p_slot: int = -1) -> void:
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
	auto_emotion = GameSlotAutoEmotion.new()
	fanfare = GameSlotFanfare.new()


# @orig_method: 0x0065023B CGameSlot::UpdateFromState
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


# @c_ref: game_slot_matrix.md (4-Pass draw plan & Slot00/Fanfare visibility rules)
func build_render_passes() -> Array[Dictionary]:
	var passes: Array[Dictionary] = []
	var slot00_cover: bool = slot_decorator != null and slot_decorator.is_slot00_cover_active()
	var fanfare_active: bool = (fanfare_actor != null and fanfare_actor.active) or (fanfare != null and fanfare.active)

	# Pass 1: Slot backgrounds & Slot00..08
	passes.append({
		"pass": 1,
		"name": "slot_background",
		"layers": slot_decorator.get_visible_slot_layers() if slot_decorator != null else [],
		"slot00_cover": slot00_cover,
	})

	# Pass 2: Avatar / CharDeco / EmotionActor (hidden if Fanfare overrides full slot)
	var show_avatar: bool = not fanfare_active
	var draw_emotion_instead: bool = emotion_actor != null and emotion_actor.is_active()
	passes.append({
		"pass": 2,
		"name": "avatar_body",
		"visible": show_avatar,
		"use_emotion_actor": draw_emotion_instead,
		"anchor": POS_AVATAR_ANCHOR + POS_AVATAR_DELTA,
	})

	# Pass 3: Overlays (GradeDeco, LevelIcons, PRE_Img, Fanfare)
	passes.append({
		"pass": 3,
		"name": "slot_overlays",
		"grade_deco": {"visible": not slot00_cover and not grade_deco_path.is_empty(), "pos": POS_GRADE_DECO, "path": grade_deco_path},
		"level_icon": {"visible": not slot00_cover, "pos": POS_LEVEL_ICON, "key": level_icon_effector.sprite_key if level_icon_effector != null else ""},
		"pre_img": {"visible": pre_img_index >= 0 and pre_img_index < 10, "pos": POS_PRE_IMG, "index": pre_img_index},
		"fanfare": {"visible": fanfare_active, "path": fanfare_actor.sprite_path if fanfare_actor != null else ""},
	})

	# Pass 4: Unclipped Pet outside 98x98 bounds
	passes.append({
		"pass": 4,
		"name": "unclipped_pet",
		"visible": has_pet and not fanfare_active,
		"pos": POS_PET_OUTSIDE_CLIP,
		"clip_to_slot": false,
	})
	return passes
