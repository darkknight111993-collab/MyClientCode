# @orig_class: CCollidingObjectMan
# @c_ref: ca_part1.c:588710-588739, 588966-589062, 589304-589389, 589701-589904 (code_0294.c: sub_6D9D68, sub_6DA1B6, sub_6DA23D, sub_6DA2EA, sub_6DA6F5, sub_6DA739, sub_6DA775, sub_6DABDB, sub_6DAC2C, sub_6DAD18, sub_6DAD59, sub_6DADCE)
# @status: partial
class_name CollidingObjectMan
extends RefCounted

const PRUNE_INTERVAL_TICKS: int = 100 # 0x64 in sub_6DAD59
const PENDING_ATTACH_EXPIRE_DIFF: int = 0x42 # 66 in sub_6D9D68 ((unsigned)(last_step_arg - ts) >= 0x42)

const LIST_PRIMARY: int = 0 # this + 0 (ticked+pruned by sub_6DA6F5, indexed by map_60, paired with pending_92)
const LIST_SECONDARY: int = 1 # this + 12 (ticked+pruned by sub_6DA6F5, indexed by map_76)
const LIST_EFFECT_AREA: int = 2 # this + 24 (ticked+pruned by sub_6DA6F5, scanned by sub_6DA2EA)
const LIST_AUX_3: int = 3 # this + 36 (pruned only by sub_6DA739, scanned by sub_6DAC2C, reg by sub_6DA775 a4==0)
const LIST_COLLIDING: int = 4 # this + 48 (pruned only by sub_6DA739, scanned by sub_6DA1B6, reg by sub_6DA775 a4==1)

var tick_count: int = 0 # this + 108
var last_step_arg: int = 0 # this + 112

var lists: Array[Array] = [[], [], [], [], []] # 5 colliding object lists (+0, +12, +24, +36, +48)
var map_primary: Dictionary = {} # this + 60 (id -> obj)
var map_secondary: Dictionary = {} # this + 76 (id -> obj)
var pending_attachments: Dictionary = {} # this + 92 (id -> {"payload": Variant, "timestamp": int})

# Optional override for non-ICollidingObject entries; native vtable+16 is is_expired().
var is_entry_alive_cb: Callable = Callable()
# TODO_VERIFY: sub_57A232 exact attachment callback signature on native target object.
var apply_attachment_cb: Callable = Callable()


# @orig_method: 0x006DAD18 CCollidingObjectMan::CCollidingObjectMan
# @c_ref: ca_part1.c:589803-589814 (sub_6DAD18)
func _init() -> void:
	tick_count = 0
	last_step_arg = 0
	lists = [[], [], [], [], []]
	map_primary = {}
	map_secondary = {}
	pending_attachments = {}


func _is_entry_expired(entry: Variant) -> bool:
	if entry == null:
		return true
	if entry is Object and (entry as Object).has_method("is_expired"):
		return bool((entry as Object).call("is_expired"))
	if is_entry_alive_cb.is_valid():
		return not bool(is_entry_alive_cb.call(entry))
	return false


# @orig_method: 0x006DA6F5 CCollidingObjectMan::StepAndPruneActiveList
# @c_ref: ca_part1.c:589304-589333 (sub_6DA6F5)
func _step_and_prune_list(list_idx: int) -> void:
	var kept: Array = []
	for entry in lists[list_idx]:
		if _is_entry_expired(entry):
			continue
		if entry is Object and (entry as Object).has_method("step_tick"):
			(entry as Object).call("step_tick")
		kept.append(entry)
	lists[list_idx] = kept


# @orig_method: 0x006DA739 CCollidingObjectMan::PrunePassiveList
# @c_ref: ca_part1.c:589336-589364 (sub_6DA739)
func _prune_list_only(list_idx: int) -> void:
	var kept: Array = []
	for entry in lists[list_idx]:
		if not _is_entry_expired(entry):
			kept.append(entry)
	lists[list_idx] = kept


# @orig_method: 0x006DABDB CCollidingObjectMan::PruneObjectMap
# @c_ref: ca_part1.c:589701-589732 (sub_6DABDB)
func _prune_object_map(obj_map: Dictionary) -> void:
	for k in obj_map.keys():
		if _is_entry_expired(obj_map[k]):
			obj_map.erase(k)


# @orig_method: 0x006D9D68 CCollidingObjectMan::PrunePendingAttachments
# @c_ref: ca_part1.c:588710-588739 (sub_6D9D68)
func _prune_pending_attachments() -> void:
	for k in pending_attachments.keys():
		var rec: Variant = pending_attachments[k]
		var ts: int = int(rec.get("timestamp", 0)) if rec is Dictionary else 0
		var diff: int = (last_step_arg - ts) & 0xFFFFFFFF
		if diff >= PENDING_ATTACH_EXPIRE_DIFF:
			pending_attachments.erase(k)


# @orig_method: 0x006DAD59 CCollidingObjectMan::Step
# @c_ref: ca_part1.c:589817-589835 (sub_6DAD59 -> sub_6DA6F5 x3, sub_6DA739 x2, sub_6DABDB x2, sub_6D9D68)
func step(p_arg: int = 0) -> bool:
	last_step_arg = p_arg
	_step_and_prune_list(LIST_PRIMARY)
	_step_and_prune_list(LIST_SECONDARY)
	_step_and_prune_list(LIST_EFFECT_AREA)
	_prune_list_only(LIST_AUX_3)
	_prune_list_only(LIST_COLLIDING)
	tick_count += 1
	if tick_count % PRUNE_INTERVAL_TICKS == 0:
		_prune_object_map(map_primary)
		_prune_object_map(map_secondary)
		_prune_pending_attachments()
		return true
	return false


# @orig_method: 0x006DADCE CCollidingObjectMan::RegisterObject
# @c_ref: ca_part1.c:589838-589904 (sub_6DADCE)
func register_object(obj: Variant, list_kind: int, obj_id: int = -1) -> void:
	if obj == null:
		return
	if list_kind == LIST_PRIMARY:
		lists[LIST_PRIMARY].append(obj)
		if obj_id >= 0:
			map_primary[obj_id] = obj
			if pending_attachments.has(obj_id):
				var rec: Variant = pending_attachments[obj_id]
				var payload: Variant = rec.get("payload", rec) if rec is Dictionary and rec.has("payload") else rec
				pending_attachments.erase(obj_id)
				if apply_attachment_cb.is_valid():
					apply_attachment_cb.call(obj, payload)
	elif list_kind == LIST_SECONDARY:
		lists[LIST_SECONDARY].append(obj)
		if obj_id >= 0:
			map_secondary[obj_id] = obj
	elif list_kind == LIST_EFFECT_AREA:
		lists[LIST_EFFECT_AREA].append(obj)


# @orig_method: 0x006DA775 CCollidingObjectMan::RegisterColliding
# @c_ref: ca_part1.c:589367-589389 (sub_6DA775)
func register_colliding(obj: Variant, mode_a4: int = 1) -> void:
	if obj == null:
		return
	if mode_a4 == 0:
		lists[LIST_AUX_3].append(obj)
	elif mode_a4 == 1:
		lists[LIST_COLLIDING].append(obj)


# @orig_method: 0x006DA23D CCollidingObjectMan::AttachOrDefer
# @c_ref: ca_part1.c:588996-589035 (sub_6DA23D)
func attach_or_defer(obj_id: int, a4_mode: int, payload: Variant) -> bool:
	if a4_mode != 0:
		return false
	if map_primary.has(obj_id):
		if apply_attachment_cb.is_valid():
			apply_attachment_cb.call(map_primary[obj_id], payload)
		return true
	pending_attachments[obj_id] = {
		"payload": payload,
		"timestamp": last_step_arg,
	}
	return false


# @orig_method: 0x006DA2EA CCollidingObjectMan::QueryEffectArea
# @c_ref: ca_part1.c:589038-589062 (sub_6DA2EA) -> CEffectArea +20 (sub_57A5D3) & +0/+28/+36/+40 (sub_57A622)
func query_effect_area(target: Variant, point: Vector2i = Vector2i.ZERO) -> Dictionary:
	var query_arg: Variant = target if target != null else point
	for entry in lists[LIST_EFFECT_AREA]:
		if entry is EffectArea:
			var ea: EffectArea = entry as EffectArea
			if ea.check_hit(query_arg):
				var p: Dictionary = ea.export_params()
				return {
					"area_type": int(p.get("area_type", 0)),
					"force_x": int(p.get("force_x", 0)),
					"force_y": int(p.get("force_y", 0)),
					"max_speed": int(p.get("max_speed", 0)),
					"target": target,
				}
	return {}


func _extract_colliding_hit(entry: Variant) -> Dictionary:
	var obj := entry as Object
	return {
		"hit": true,
		"obj": entry,
		"uid": obj.call("get_uid") if obj != null and obj.has_method("get_uid") else 0,
		"sub_type": int(obj.call("get_sub_type")) if obj != null and obj.has_method("get_sub_type") else -1,
		"damage": int(obj.call("get_damage")) if obj != null and obj.has_method("get_damage") else 0,
		"rect": obj.call("get_rect") if obj != null and obj.has_method("get_rect") else Rect2i(),
		"hit_kind": int(obj.call("get_hit_kind")) if obj != null and obj.has_method("get_hit_kind") else 0,
	}


# @orig_method: 0x006DA1B6 CCollidingObjectMan::QueryColliding
# @c_ref: ca_part1.c:588966-588993 (sub_6DA1B6)
func query_colliding_rect(rect: Rect2i) -> Dictionary:
	for entry in lists[LIST_COLLIDING]:
		if _is_entry_expired(entry):
			continue
		if entry is Object and (entry as Object).has_method("check_rect_hit"):
			if bool((entry as Object).call("check_rect_hit", rect)):
				return _extract_colliding_hit(entry)
	return {}


# @orig_method: 0x006DAC2C CCollidingObjectMan::QueryAux3
# @c_ref: ca_part1.c:589735-589786 (sub_6DAC2C)
func query_aux3_rect(rect: Rect2i) -> Array[Dictionary]:
	var hits: Array[Dictionary] = []
	for entry in lists[LIST_AUX_3]:
		if _is_entry_expired(entry):
			continue
		if entry is Object and (entry as Object).has_method("check_rect_hit"):
			if bool((entry as Object).call("check_rect_hit", rect)):
				hits.append(_extract_colliding_hit(entry))
	return hits


# Legacy predicate helper retained for callers passing a Callable matcher.
func query_colliding(matcher: Callable) -> Variant:
	if not matcher.is_valid():
		return null
	for entry in lists[LIST_COLLIDING]:
		if bool(matcher.call(entry)):
			return entry
	return null
