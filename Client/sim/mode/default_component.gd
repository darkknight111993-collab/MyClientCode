# @orig_class: CDefaultComponent
# @c_ref: ca_part1.c:819646-819857 (code_0403.c: sub_7DF28E ctor, sub_7DEFC5 dtor, sub_7DF05C..sub_7DF18F spawners, sub_7DF1F1 packet handler)
# @status: partial
class_name DefaultComponent
extends GameComponent

const MAP_ID_MONSTER_A: int = 238 # sub_7DF1F1 (v4 != 238 && v4 != 98)
const MAP_ID_MONSTER_B: int = 98  # sub_7DF1F1
const MONSTER_ADDON_ID: int = ComponentAddOnMonster.ADDON_ID_MONSTER # 3

var monster_addon: ComponentAddOnMonster = null # sub_7DF28E allocates 64B sub_7BF16D and attaches via sub_73CF68


# @orig_method: 0x007DF28E CDefaultComponent::CDefaultComponent
# @c_ref: ca_part1.c:819818-819857 (sub_7DF28E -> sub_73D1FF(0), sub_7BF16D, sub_73CF68)
func _init(p_mode_id: int = 0) -> void:
	super._init(p_mode_id, "CDefaultComponent")
	monster_addon = ComponentAddOnMonster.new()
	add_addon(monster_addon)


# @orig_method: 0x007DEFC5 CDefaultComponent::~CDefaultComponent
# @c_ref: ca_part1.c:819646-819651 (sub_7DEFC5 -> sub_73D26E)
func dispose() -> void:
	addons.clear()
	monster_addon = null


# @orig_method: 0x007DF1F1 CDefaultComponent::OnInitStage (vtable check map 238/98 -> bind CComponentAddOnMonster via sub_7BEBB9)
# @c_ref: ca_part1.c:819784-819815 (sub_7DF1F1 -> sub_73CFCF / sub_73C38B / sub_7BEBB9)
func handle_monster_packet(current_map_id: int, opcode: int, payload: Dictionary = {}) -> bool:
	if current_map_id != MAP_ID_MONSTER_A and current_map_id != MAP_ID_MONSTER_B:
		addons.erase(monster_addon)
		monster_addon = null
		return false
	if monster_addon != null:
		return monster_addon.handle_addon_packet(opcode, payload)
	return false


# @c_ref: ca_part1.c:sub_7DF1F1 (L819784-819815): on maps 238 or 98 retains addon 3 and binds stage via sub_7BEBB9; otherwise detaches addon 3 via sub_73CFCF
func bind_stage_map(current_map_id: int, owner_stage: RefCounted = null) -> bool:
	if current_map_id != MAP_ID_MONSTER_A and current_map_id != MAP_ID_MONSTER_B:
		addons.erase(monster_addon)
		monster_addon = null
		return false
	if monster_addon != null:
		monster_addon.bind_owner_stage(owner_stage)
		return true
	return false


# @c_ref: vtable CDefaultComponent +64 = GameComponent::sub_73C6B2 (delegates to attached addons)
func on_packet(opcode: int, payload: Variant = null) -> bool:
	if monster_addon != null and payload is Dictionary:
		if monster_addon.handle_addon_packet(opcode, payload as Dictionary):
			return true
	return super.on_packet(opcode, payload)


# @c_ref: ca_part1.c:sub_7DF05C (1376B + 173), sub_7DF0C6 (1676B), sub_7DF12B (1676B + 78), sub_7DF18F (1064B)
# TODO_VERIFY: concrete native obstacle object classes (sub_5847CD/sub_5854EE/sub_584EC1/sub_5851FE) & register callback (sub_6E17DB).
const OBSTACLE_ARG_7DF05C: int = 173
const OBSTACLE_ARG_7DF12B: int = 78
var spawn_obstacle_cb: Callable = Callable()


func spawn_obstacle_by_kind(kind: int, pos_x: int, pos_y: int, extra_arg: int = 0) -> Variant:
	if not spawn_obstacle_cb.is_valid():
		return null
	match kind:
		0:
			return spawn_obstacle_cb.call(0x7DF05C, pos_x, pos_y, extra_arg, OBSTACLE_ARG_7DF05C)
		1:
			return spawn_obstacle_cb.call(0x7DF0C6, pos_x, pos_y, extra_arg, 0)
		2:
			return spawn_obstacle_cb.call(0x7DF12B, pos_x, pos_y, OBSTACLE_ARG_7DF12B, 0)
		3:
			return spawn_obstacle_cb.call(0x7DF18F, pos_x, pos_y, extra_arg, 0)
		_:
			return null

