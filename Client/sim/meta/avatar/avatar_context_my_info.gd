# @orig_class: CAvatarContextMyInfo
# @c_ref: shop_myinfo_character_emote_matrix.md (sub_8D4CB4, sub_8D4F2B, sub_8D4E6B, 2P x 2 GOAvatar, 13-color cycle)
# @status: done
class_name AvatarContextMyInfo
extends RefCounted

const PLAYER_COUNT: int = 2
const AVATARS_PER_PLAYER: int = 2
const COLOR_CYCLE_COUNT: int = 13

# Resolved UNK_01 (shop_myinfo_character_emote_matrix.md): CBomberAttr string field offsets
const BOMBER_ATTR_OFF_BASE_SPRITE: int = 144    # sub_970F0C -> "Character/Cxx"
const BOMBER_ATTR_OFF_PREPARE: int = 208        # "Prepare/Cxx"
const BOMBER_ATTR_OFF_DISPLAY: int = 272        # "Character/Cxx_Display"
const BOMBER_ATTR_OFF_PORTRAIT: int = 336       # sub_970F51 -> "Character/Cxx_Portrait"
const BOMBER_ATTR_OFF_EMOTION: int = 400        # "Character/Cxx_Emotion"


# @c_ref: sub_970F0C (+144), sub_970F51 (+336), UNK_01
static func format_bomber_attr_sprite(char_code: String, field_offset: int) -> String:
	var c: String = char_code.strip_edges()
	match field_offset:
		BOMBER_ATTR_OFF_BASE_SPRITE:
			return "Character/%s" % c
		BOMBER_ATTR_OFF_PREPARE:
			return "Prepare/%s" % c
		BOMBER_ATTR_OFF_DISPLAY:
			return "Character/%s_Display" % c
		BOMBER_ATTR_OFF_PORTRAIT:
			return "Character/%s_Portrait" % c
		BOMBER_ATTR_OFF_EMOTION:
			return "Character/%s_Emotion" % c
		_:
			return "Character/%s" % c

var preview_data: DataI16Avatar = null
var preview_facing: int = GOBomberBase.DIR_DOWN
var dirty: bool = false

# 2 players x 2 GOAvatar + GOCharDecoratorSet per player
var player_char_ids: Array[int] = [0, 0]
var player_color_indices: Array[int] = [0, 0]
var player_avatars: Array = [] # [ [GOAvatar, GOAvatar], [GOAvatar, GOAvatar] ]
var player_deco_sets: Array[GOCharDecoratorSet] = []


# @orig_method: 0x008D4CB4 CAvatarContextMyInfo::CAvatarContextMyInfo
func _init(p_char_id: int = 0) -> void:
	preview_data = DataI16Avatar.new(p_char_id)
	preview_facing = GOBomberBase.DIR_DOWN
	dirty = false
	player_char_ids = [p_char_id, p_char_id]
	player_color_indices = [0, 0]
	player_avatars = []
	player_deco_sets = []
	for p in range(PLAYER_COUNT):
		var pair: Array[GOAvatar] = [GOAvatar.new(), GOAvatar.new()]
		for av: GOAvatar in pair:
			av.avatar_char_id = p_char_id
		player_avatars.append(pair)
		player_deco_sets.append(GOCharDecoratorSet.new())


# @orig_method: 0x014CF0B4 CAvatarContextMyInfo::EquipPreview
func equip_preview(slot: int, item_id: int) -> void:
	preview_data.set_part(slot, item_id)
	dirty = true


func rotate_preview(step: int = 1) -> int:
	preview_facing = posmod(preview_facing + step, 4)
	return preview_facing


# @c_ref: sub_8D4E6B (cycle 13 colors % 13 on right-click in CharDecoWnd / Shop)
func cycle_team_color(player_idx: int = 0, step: int = 1) -> int:
	if player_idx < 0 or player_idx >= PLAYER_COUNT:
		return 0
	player_color_indices[player_idx] = posmod(player_color_indices[player_idx] + step, COLOR_CYCLE_COUNT)
	var pair: Array = player_avatars[player_idx]
	for av in pair:
		if av is GOAvatar:
			(av as GOAvatar).avatar_color_id = player_color_indices[player_idx]
	dirty = true
	return player_color_indices[player_idx]


# @c_ref: sub_8D4F2B (rebuild 2x2 GOAvatar & CharDecoSet from UserInventoryMan)
func rebuild_from_inventory(inv_man: UserInventoryMan, player_idx: int = 0, base_slot: int = 0) -> void:
	if inv_man == null or player_idx < 0 or player_idx >= PLAYER_COUNT:
		return
	var eff_char: int = inv_man.get_effective_char(base_slot)
	player_char_ids[player_idx] = eff_char
	var pair: Array = player_avatars[player_idx]
	var dset: GOCharDecoratorSet = player_deco_sets[player_idx]
	for av in pair:
		if av is GOAvatar:
			var g_av: GOAvatar = av as GOAvatar
			g_av.avatar_char_id = eff_char
			g_av.clear_avatar_deco_slots()
			for raw_it in inv_man.get_table(UserInventoryMan.TABLE_AVATAR):
				if raw_it is ItemInfo:
					var ii: ItemInfo = raw_it as ItemInfo
					if ii.slot_index != UserInventoryMan.SLOT_UNEQUIPPED and ii.is_usable():
						g_av.equip_from_tuple(ii.item_char_id, ii.item_slot_or_cat, ii.item_num)
				elif raw_it is UserItem:
					var it: UserItem = raw_it as UserItem
					if it.equipped and not it.is_expired():
						g_av.equip_from_tuple(it.item_char_id, it.equip_slot, it.item_num)
			g_av.resolve_composite_layers()
	if dset != null:
		for s in range(GOCharDecoratorSet.MAX_SLOTS):
			dset.clear_slot(s)
		for raw_it2 in inv_man.get_table(UserInventoryMan.TABLE_CHAR_DECO):
			if raw_it2 is ItemInfo:
				var ii2: ItemInfo = raw_it2 as ItemInfo
				if ii2.slot_index != UserInventoryMan.SLOT_UNEQUIPPED and ii2.is_usable():
					dset.equip_slot_tuple(ii2.item_slot_or_cat, eff_char, ii2.item_slot_or_cat, ii2.item_num)
			elif raw_it2 is UserItem:
				var it2: UserItem = raw_it2 as UserItem
				if it2.equipped and not it2.is_expired():
					dset.equip_slot_tuple(it2.equip_slot, eff_char, it2.equip_slot, it2.item_num)
	dirty = false


# @c_ref: sub_8D4E6B (apply a single live slot equip/unequip immediately to preview avatars)
func apply_slot_live(player_idx: int, item_type: int, item_char_id: int, slot: int, item_num: int) -> bool:
	if player_idx < 0 or player_idx >= PLAYER_COUNT:
		return false
	var pair: Array = player_avatars[player_idx]
	var dset: GOCharDecoratorSet = player_deco_sets[player_idx]
	var cur_char: int = player_char_ids[player_idx]
	# Enforce mutual exclusion (sub_8BE9E1)
	var excl: Dictionary = GOAvatar.get_mutual_exclusion_targets(item_type, slot)
	if item_num > 0:
		for av in pair:
			if av is GOAvatar:
				for av_s: int in excl.get("avatar_slots", []):
					(av as GOAvatar).set_avatar_deco_slot(av_s, "", 0)
		if dset != null:
			for cd_s: int in excl.get("char_deco_slots", []):
				dset.clear_slot(cd_s)
	if item_type == 19: # AvatarDeco
		var ok: bool = true
		for av in pair:
			if av is GOAvatar:
				var g_av: GOAvatar = av as GOAvatar
				if item_num <= 0:
					g_av.set_avatar_deco_slot(slot, "", 0)
					g_av.resolve_composite_layers()
				else:
					ok = g_av.equip_from_tuple(item_char_id, slot, item_num) and ok
		dirty = true
		return ok
	elif item_type == 12 and dset != null: # CharDeco
		if item_num <= 0:
			dset.clear_slot(slot)
		else:
			dset.equip_slot_tuple(slot, cur_char, slot, item_num)
		dirty = true
		return true
	return false
