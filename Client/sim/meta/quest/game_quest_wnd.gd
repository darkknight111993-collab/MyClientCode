# @orig_class: CGameQuestWnd
# @c_ref: ca_part1.c:sub_7E54F0 (0x007E54F0 ctor, L825184-825228), sub_7E55F0 (0x007E55F0 dtor, L825229-825236)
# @status: partial
class_name GameQuestWnd
extends GameWnd

# @c_ref: ca_part1.c:sub_7E54F0 (L825203-825226) — 3 quest display slots (x=626, y=53+33*i, w=149, h=29) & 3x840B controls
const QUEST_SLOT_COUNT: int = 3
const QUEST_SLOT_X: int = 626
const QUEST_SLOT_Y_START: int = 53
const QUEST_SLOT_Y_STEP: int = 33
const QUEST_SLOT_W: int = 149
const QUEST_SLOT_H: int = 29
const QUEST_CTRL_STRIDE_BYTES: int = 840 # sub_9DC18E(this + 206, 840, 3, sub_A7CDCC, sub_A7CE4E)

# Native CGameQuestWnd fields initialized in sub_7E54F0:
var c_field_188: int = 0
var c_field_189: int = 0
var c_field_190: int = 0
var quest_slot_rects: Array[Rect2i] = [] # this+191 (3 x 16B rect)
var quest_slot_ids: Array[int] = [-1, -1, -1] # this+203..205 = -1
var c_field_836_844: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0, 0] # this[836..844]

# TODO_VERIFY: local objective text helper retained for test_guild_quest_social.gd compatibility.
var active_objectives: Array[String] = []


# @orig_method: 0x007E54F0 CGameQuestWnd::CGameQuestWnd
# @c_ref: ca_part1.c:sub_7E54F0 (L825184-825228) -> calls CGameWnd::sub_7E63BA
func _init() -> void:
	super._init(false)
	c_field_188 = 0
	c_field_189 = 0
	c_field_190 = 0
	quest_slot_rects = []
	quest_slot_ids = []
	for i: int in range(QUEST_SLOT_COUNT):
		quest_slot_rects.append(Rect2i(QUEST_SLOT_X, QUEST_SLOT_Y_START + i * QUEST_SLOT_Y_STEP, QUEST_SLOT_W, QUEST_SLOT_H))
		quest_slot_ids.append(-1)
	c_field_836_844 = [0, 0, 0, 0, 0, 0, 0, 0, 0]
	active_objectives = []


# @orig_method: 0x007E55F0 CGameQuestWnd::~CGameQuestWnd
# @c_ref: ca_part1.c:sub_7E55F0 (L825229-825236) -> sub_7E53B1, sub_9DC12B(this+206, 840, 3), sub_7E6366
func dispose() -> void:
	quest_slot_rects.clear()
	quest_slot_ids.clear()
	active_objectives.clear()
	super.dispose()


# TODO_VERIFY: local sim helper; native CGameQuestWnd quest rendering/update methods not yet ported.
func sync_objectives(log: UserQuestLog) -> void:
	active_objectives.clear()
	if log == null:
		return
	for q: Dictionary in log.get_active_quests():
		active_objectives.append("%s %d/%d" % [str(q["title"]), int(q["progress"]), int(q["goal"])])
