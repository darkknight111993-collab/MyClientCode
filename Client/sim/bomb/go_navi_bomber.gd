# @orig_class: CGONaviBomber
# @status: done
class_name GONaviBomber
extends GOAvatar

var avatar_character_id: int = GameplayEnums.ECharacterId.CHAR_C00
var char_decorator_set: GOCharDecoratorSet = null
var nav_step_index: int = 0 # @orig_field: this[803]
var nav_step_width: int = 0 # @orig_field: this[804]
var navi_flag: int = 0      # @orig_field: +3220 (exact C++ name [UNKNOWN])
var decorator_ids: Array[int] = []
var navi_state: int = 0
var target_tile: Vector2i = Vector2i.ZERO
var anim_elapsed_ms: int = 0


# @orig_method: 0x00451FCE CGONaviBomber::CGONaviBomber
func _init() -> void:
	super._init()
	char_decorator_set = GOCharDecoratorSet.new()
	nav_step_index = 0
	nav_step_width = 0
	navi_flag = 0
	decorator_ids = []
	navi_state = 0


# @orig_method: 0x0045201E CGONaviBomber::~CGONaviBomber
func dispose() -> void:
	decorator_ids.clear()
	navi_state = 0
	if char_decorator_set != null:
		for i in range(GOCharDecoratorSet.MAX_SLOTS):
			char_decorator_set.clear_slot(i)


# @orig_method: 0x00452076 CGONaviBomber::SetPos
func set_pos(x: int, y: int) -> void:
	super.set_pos(x, y)
	if char_decorator_set != null:
		char_decorator_set.set_all_pos(x, y)


# @orig_method: 0x00452137 CGONaviBomber::SetNaviMoveState
func set_navi_move_state(mode: int) -> int:
	var target: int = state
	if mode == 0:
		target = 14
	elif mode == 1:
		target = 22
	if state != target:
		set_state_and_reset(target)
	return target


# @orig_method: 0x00452177 CGONaviBomber::IsNaviWalking
func is_navi_walking() -> bool:
	return state == 22


# @orig_method: 0x004520D8 CGONaviBomber::StepAnim
func step_anim() -> int:
	var target_x: int = s32(s32(nav_step_index * nav_step_width) + 18)
	var moving: int = 0
	if pos_x < target_x:
		set_pos(s32(pos_x + 1), pos_y)
		moving = 1
	if int(is_navi_walking()) != moving:
		set_navi_move_state(moving)
	if char_decorator_set != null:
		char_decorator_set.step_all()
	return super.step_anim()


func set_navi_target(tile: Vector2i, state_code: int = 1) -> void:
	target_tile = tile
	navi_state = state_code


func update(delta_ms: int) -> void:
	if delta_ms > 0:
		anim_elapsed_ms += delta_ms
