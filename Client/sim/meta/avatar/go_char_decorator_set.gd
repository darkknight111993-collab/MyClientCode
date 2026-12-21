# @orig_class: CGOCharDecoratorSet
# @status: done
class_name GOCharDecoratorSet
extends GameObject

const MAX_SLOTS: int = 9

var enabled: bool = true
var variant_id: int = -1 # Resolved from dword_C4890C[char_id] via GOCharDecorator.CHAR_VARIANT_TABLE_C4890C
var slots: Array[GOCharDecorator] = []
var decorators: Array[GOCharDecorator] = []


# @orig_method: 0x005AA2F4 CGOCharDecoratorSet::CGOCharDecoratorSet
func _init() -> void:
	super._init()
	enabled = true
	variant_id = -1
	slots = []
	slots.resize(MAX_SLOTS)
	for i in range(MAX_SLOTS):
		slots[i] = null
	decorators = []
	set_valid(true)


# @c_ref: dword_C4890C (shop_emote_matrix.md §3, UNK_02)
func apply_char_default_variant(p_char_id: int) -> int:
	variant_id = GOCharDecorator.get_default_variant_for_char(p_char_id)
	return variant_id


func set_slot(slot_idx: int, deco: GOCharDecorator) -> void:
	if slot_idx < 0 or slot_idx >= MAX_SLOTS:
		return
	slots[slot_idx] = deco


# @c_ref: sub_5AA665, sub_64FCEC
func equip_slot_tuple(slot_idx: int, char_id: int, slot_cat: int, item_num: int) -> GOCharDecorator:
	if slot_idx < 0 or slot_idx >= MAX_SLOTS:
		return null
	var d: GOCharDecorator = slots[slot_idx]
	if d == null:
		d = GOCharDecorator.new(item_num)
		slots[slot_idx] = d
	d.bind_from_tuple(char_id, slot_cat, item_num)
	return d


func clear_slot(slot_idx: int) -> void:
	if slot_idx < 0 or slot_idx >= MAX_SLOTS:
		return
	slots[slot_idx] = null


# @orig_method: 0x005A941E CGOCharDecoratorSet::SetAllPos
func set_all_pos(x: int, y: int) -> void:
	for i in range(mini(slots.size(), MAX_SLOTS)):
		var d: GOCharDecorator = slots[i]
		if d != null:
			d.set_pos(x, y)


# @orig_method: 0x005A9C8B CGOCharDecoratorSet::SetAllDirState
func set_all_dir_state(dir_state: int, force: bool = false) -> void:
	for i in range(mini(slots.size(), MAX_SLOTS)):
		var d: GOCharDecorator = slots[i]
		if d != null and d.is_valid and not d.template_name.is_empty():
			d.set_dir_state(dir_state, force)


# @orig_method: 0x005A9F3E CGOCharDecoratorSet::StepAnim
func step_all() -> int:
	if not enabled:
		return 0
	for i in range(mini(slots.size(), MAX_SLOTS)):
		var d: GOCharDecorator = slots[i]
		if d != null and d.is_valid and not d.template_name.is_empty():
			d.step_anim()
	return 4


# @orig_method: 0x005A9BE6 CGOCharDecoratorSet::DrawBack
func get_back_slots() -> Array[GOCharDecorator]:
	var out: Array[GOCharDecorator] = []
	if not enabled:
		return out
	for i in range(mini(slots.size(), MAX_SLOTS)):
		var d: GOCharDecorator = slots[i]
		if d != null and d.should_draw_back():
			out.append(d)
	return out


# @orig_method: 0x005A9CCC CGOCharDecoratorSet::DrawFront
func get_front_slots() -> Array[GOCharDecorator]:
	var out: Array[GOCharDecorator] = []
	if not enabled:
		return out
	for i in range(mini(slots.size(), MAX_SLOTS)):
		var d: GOCharDecorator = slots[i]
		if d != null and d.should_draw_front():
			out.append(d)
	return out


func add_decorator(deco: GOCharDecorator) -> void:
	if deco != null:
		decorators.append(deco)


func update_for_bomber(bomber: GOBomber) -> void:
	for d: GOCharDecorator in decorators:
		if d is GOCharDecoratorFollower:
			(d as GOCharDecoratorFollower).follow_bomber(bomber)
		else:
			d.attach_to_bomber(bomber)
