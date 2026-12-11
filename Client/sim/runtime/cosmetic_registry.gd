class_name CosmeticRegistry
extends RefCounted

# Canonical Boom Online / Crazy Arcade VN cosmetic equip slots (within DataI16Avatar 0..12)
const SLOT_HEAD: int = 1       # Non / Mu / Toc (AvatarDeco *_10_*)
const SLOT_ACCESSORY: int = 2  # Canh / Duoi dung chung (CharDeco 4-dir)
const SLOT_CLOTH: int = 3      # Ao / Trang phuc theo nhom nhan vat (AvatarDeco *_41_*)
const SLOT_FACE: int = 4       # Kinh / Mat / Phu kien mat (AvatarDeco *_21_*)
const SLOT_EFFECT: int = 6     # Hao quang / Hieu ung dung chung (CharDeco Default)
const SLOT_FRAME: int = 7      # Khung nhan vat / Cap bac (GradeDeco)
const SLOT_BOMB: int = 8       # Trang tri bong nuoc (BombDeco)
const SLOT_FLAG: int = 9       # Co hieu / Huy hieu Dau Hang (LadderDeco)
const SLOT_PET: int = 10       # Thu cung (Pet)
const SLOT_MOTION_BLUR: int = 11 # Vet bong mo khi chay (MotionBlur/*)

# Character body groups matching CharTEObjectTable AvatarDeco prefixes
const GROUP_SHARED: String = ""
const GROUP_AUTO: String = "AUTO"
const GROUP_A02: String = "A02" # Dao (C00), Bazzi (C01), Dizni (C02)
const GROUP_A06: String = "A06" # Marid (C03), Uni (C04), Ethi (C06)
const GROUP_A10: String = "A10" # Kephi (C05), Mos (C07)

const KIND_AVATAR_HEAD: String = "head"
const KIND_AVATAR_FACE: String = "face"
const KIND_AVATAR_CLOTH: String = "cloth"
const KIND_CHAR_DECO_WING: String = "accessory"
const KIND_CHAR_DECO_AURA: String = "effect"
const KIND_FRAME: String = "frame"
const KIND_FLAG: String = "flag"
const KIND_BOMB: String = "bomb"
const KIND_PET: String = "pet"
const KIND_MOTION_BLUR: String = "motion_blur"

static var _catalog: Dictionary = {}


static func _ensure_catalog() -> void:
	if not _catalog.is_empty():
		return
	# --- 1. AvatarDeco: Non / Mu theo nhom nhan vat (SLOT_HEAD = 1) ---
	_reg(2001, "Mũ Thuyền Trưởng (Nhóm A02)", UserItem.CATEGORY_AVATAR, SLOT_HEAD, KIND_AVATAR_HEAD, GROUP_A02,
		"AvatarDeco/A02_10_0001", "hat_pirate", Color(0.16, 0.14, 0.22), Color(1.0, 0.82, 0.18))
	_reg(2003, "Mũ Tốc Độ Tia Chớp (Nhóm A06)", UserItem.CATEGORY_AVATAR, SLOT_HEAD, KIND_AVATAR_HEAD, GROUP_A06,
		"AvatarDeco/A06_10_0001", "hat_speed", Color(0.14, 0.62, 0.96), Color(1.0, 0.92, 0.28))
	_reg(2005, "Mũ Giáp Đấu Sĩ (Nhóm A10)", UserItem.CATEGORY_AVATAR, SLOT_HEAD, KIND_AVATAR_HEAD, GROUP_A10,
		"AvatarDeco/A10_10_0001", "hat_knight", Color(0.76, 0.18, 0.18), Color(0.95, 0.80, 0.30))
	_reg(2007, "Vương Miện Hoàng Gia (Mọi NV)", UserItem.CATEGORY_AVATAR, SLOT_HEAD, KIND_AVATAR_HEAD, GROUP_AUTO,
		"AvatarDeco/{GROUP}_10_0002", "hat_crown", Color(1.0, 0.82, 0.14), Color(0.92, 0.22, 0.32))

	# --- 2. AvatarDeco: Ao / Trang phuc theo nhom nhan vat (SLOT_CLOTH = 3) ---
	_reg(2101, "Áo Choàng Hải Tặc (Nhóm A02)", UserItem.CATEGORY_AVATAR, SLOT_CLOTH, KIND_AVATAR_CLOTH, GROUP_A02,
		"AvatarDeco/A02_41_0001", "cloth_pirate", Color(0.84, 0.16, 0.22), Color(1.0, 0.86, 0.26))
	_reg(2102, "Áo Đua Siêu Tốc (Nhóm A06)", UserItem.CATEGORY_AVATAR, SLOT_CLOTH, KIND_AVATAR_CLOTH, GROUP_A06,
		"AvatarDeco/A06_41_0001", "cloth_speed", Color(0.12, 0.56, 0.92), Color(0.96, 0.98, 1.0))
	_reg(2103, "Áo Giáp Săn Boss (Nhóm A10)", UserItem.CATEGORY_AVATAR, SLOT_CLOTH, KIND_AVATAR_CLOTH, GROUP_A10,
		"AvatarDeco/A10_41_0001", "cloth_armor", Color(0.32, 0.36, 0.48), Color(1.0, 0.72, 0.18))

	# --- 3. AvatarDeco: Kinh / Mat (SLOT_FACE = 4) ---
	_reg(2201, "Kính Râm Ngôi Sao (Mọi NV)", UserItem.CATEGORY_AVATAR, SLOT_FACE, KIND_AVATAR_FACE, GROUP_AUTO,
		"AvatarDeco/{GROUP}_21_0002", "glasses_star", Color(0.12, 0.14, 0.20), Color(1.0, 0.88, 0.22))
	_reg(2202, "Kính Chiến Thuật (Nhóm A06)", UserItem.CATEGORY_AVATAR, SLOT_FACE, KIND_AVATAR_FACE, GROUP_A06,
		"AvatarDeco/A06_21_0003", "glasses_visor", Color(0.10, 0.86, 0.94), Color(0.08, 0.28, 0.52))

	# --- 4. CharDeco: Trang tri dung chung — Canh / Duoi & Hao quang (SLOT_ACCESSORY = 2, SLOT_EFFECT = 6) ---
	_reg(2002, "Cánh Thiên Thần (Dùng chung)", UserItem.CATEGORY_DECO, SLOT_ACCESSORY, KIND_CHAR_DECO_WING, GROUP_SHARED,
		"CharDeco/CharDeco_A0015", "wings_angel", Color(0.98, 0.99, 1.0), Color(0.68, 0.90, 1.0))
	_reg(5002, "Cánh Lửa Phượng Hoàng (Dùng chung)", UserItem.CATEGORY_DECO, SLOT_ACCESSORY, KIND_CHAR_DECO_WING, GROUP_SHARED,
		"CharDeco/CharDeco_A0018", "wings_fire", Color(1.0, 0.42, 0.12), Color(1.0, 0.88, 0.22))
	_reg(5001, "Hào Quang Ngôi Sao (Dùng chung)", UserItem.CATEGORY_DECO, SLOT_EFFECT, KIND_CHAR_DECO_AURA, GROUP_SHARED,
		"CharDeco/CharDeco_A0012", "aura_star", Color(1.0, 0.88, 0.24), Color(0.46, 0.90, 1.0))
	_reg(5003, "Vòng Cầu Vồng Sắc Màu (Dùng chung)", UserItem.CATEGORY_DECO, SLOT_EFFECT, KIND_CHAR_DECO_AURA, GROUP_SHARED,
		"CharDeco/CharDeco_A0016", "aura_rainbow", Color(1.0, 0.44, 0.78), Color(0.36, 0.92, 0.72))

	# --- 5. GradeDeco & LadderDeco: Khung nhan vat & Co hieu (SLOT_FRAME = 7, SLOT_FLAG = 9) ---
	_reg(6001, "Khung Hoàng Kim VIP", UserItem.CATEGORY_DECO, SLOT_FRAME, KIND_FRAME, GROUP_SHARED,
		"GradeDeco/GradeDeco_S001_01", "frame_gold", Color(1.0, 0.82, 0.18), Color(0.72, 0.44, 0.04))
	_reg(6002, "Khung Ngọc Bích Hải Dương", UserItem.CATEGORY_DECO, SLOT_FRAME, KIND_FRAME, GROUP_SHARED,
		"GradeDeco/GradeDeco_S002_01", "frame_jade", Color(0.18, 0.88, 0.72), Color(0.06, 0.44, 0.56))
	_reg(6003, "Khung Huyền Thoại Rực Lửa", UserItem.CATEGORY_DECO, SLOT_FRAME, KIND_FRAME, GROUP_SHARED,
		"GradeDeco/GradeDeco_S003_01", "frame_flame", Color(1.0, 0.34, 0.16), Color(1.0, 0.82, 0.20))
	_reg(6004, "Khung Ngân Hà Huyền Bí", UserItem.CATEGORY_DECO, SLOT_FRAME, KIND_FRAME, GROUP_SHARED,
		"GradeDeco/GradeDeco_S004_01", "frame_galaxy", Color(0.58, 0.36, 0.98), Color(0.32, 0.90, 1.0))
	_reg(6101, "Cờ Đấu Hạng Cao Thủ", UserItem.CATEGORY_DECO, SLOT_FLAG, KIND_FLAG, GROUP_SHARED,
		"LadderDeco/LadderDeco_A001", "flag_master", Color(1.0, 0.78, 0.16), Color(0.84, 0.18, 0.22))
	_reg(6102, "Cờ Đấu Hạng Chiến Thần", UserItem.CATEGORY_DECO, SLOT_FLAG, KIND_FLAG, GROUP_SHARED,
		"LadderDeco/LadderDeco_A005", "flag_legend", Color(0.68, 0.26, 0.96), Color(1.0, 0.90, 0.28))

	# --- 6. BombDeco: Trang tri bong nuoc (SLOT_BOMB = 8) ---
	_reg(7001, "Bóng Nước Sao Vàng", UserItem.CATEGORY_DECO, SLOT_BOMB, KIND_BOMB, GROUP_SHARED,
		"BombDeco/Bomb001", "bomb_star", Color(1.0, 0.80, 0.14), Color(1.0, 0.98, 0.72), 1, "BombExplosion/BombExplosion001")
	_reg(7002, "Bóng Nước Trái Tim Hồng", UserItem.CATEGORY_DECO, SLOT_BOMB, KIND_BOMB, GROUP_SHARED,
		"BombDeco/Bomb005", "bomb_heart", Color(1.0, 0.34, 0.62), Color(1.0, 0.82, 0.90), 5, "BombExplosion/BombExplosion002")
	_reg(7003, "Bóng Nước Đầu Lâu Hải Tặc", UserItem.CATEGORY_DECO, SLOT_BOMB, KIND_BOMB, GROUP_SHARED,
		"BombDeco/Bomb010", "bomb_skull", Color(0.22, 0.22, 0.30), Color(0.96, 0.94, 0.86), 10, "BombExplosion/BombExplosion003")
	_reg(7004, "Bóng Nước Rồng Lửa", UserItem.CATEGORY_DECO, SLOT_BOMB, KIND_BOMB, GROUP_SHARED,
		"BombDeco/Bomb018", "bomb_dragon", Color(0.96, 0.24, 0.12), Color(1.0, 0.84, 0.22), 18, "BombExplosion/BombExplosion004")
	_reg(7005, "Bóng Nước Pha Lê Băng", UserItem.CATEGORY_DECO, SLOT_BOMB, KIND_BOMB, GROUP_SHARED,
		"BombDeco/Bomb025", "bomb_ice", Color(0.24, 0.82, 1.0), Color(0.90, 0.98, 1.0), 25, "BombExplosion/BombExplosion001")

	# --- 7. Pet (SLOT_PET = 10) ---
	_reg(4001, "Rescue Puppy Pet", UserItem.CATEGORY_PET, SLOT_PET, KIND_PET, GROUP_SHARED,
		"Pet/Pet_001", "pet_puppy", Color(0.95, 0.76, 0.44), Color(1.0, 0.95, 0.85))
	_reg(4002, "Baby Dragon Pet", UserItem.CATEGORY_PET, SLOT_PET, KIND_PET, GROUP_SHARED,
		"Pet/Pet_002", "pet_dragon", Color(0.24, 0.76, 0.42), Color(1.0, 0.82, 0.24))


static func _reg(
	item_id: int,
	name_vn: String,
	category: int,
	equip_slot: int,
	kind: String,
	body_group: String,
	template: String,
	visual_style: String,
	primary_color: Color,
	secondary_color: Color,
	bomb_deco_id: int = 0,
	explosion_tpl: String = ""
) -> void:
	_catalog[item_id] = {
		"item_id": item_id,
		"name_vn": name_vn,
		"category": category,
		"equip_slot": equip_slot,
		"kind": kind,
		"body_group": body_group,
		"template": template,
		"visual_style": visual_style,
		"primary_color": primary_color,
		"secondary_color": secondary_color,
		"bomb_deco_id": bomb_deco_id,
		"explosion_tpl": explosion_tpl,
	}


static func register_dynamic_spec(
	item_id: int,
	name_vn: String,
	category: int,
	equip_slot: int,
	body_group: String,
	template: String,
	bomb_deco_id: int = 0,
	blur_type: int = GOMotionBlur.BLUR_NONE
) -> void:
	_ensure_catalog()
	if _catalog.has(item_id):
		return
	var kind: String = KIND_FRAME
	var style: String = "frame_gold"
	var c1: Color = Color(0.28, 0.72, 1.0)
	var c2: Color = Color(0.95, 0.98, 1.0)
	match equip_slot:
		SLOT_HEAD:
			kind = KIND_AVATAR_HEAD
			style = "hat_pirate"
			c1 = Color(0.24, 0.46, 0.86)
			c2 = Color(1.0, 0.84, 0.24)
		SLOT_FACE:
			kind = KIND_AVATAR_FACE
			style = "glasses_star"
			c1 = Color(0.14, 0.18, 0.28)
			c2 = Color(1.0, 0.86, 0.24)
		SLOT_CLOTH:
			kind = KIND_AVATAR_CLOTH
			style = "cloth_speed"
			c1 = Color(0.20, 0.54, 0.90)
			c2 = Color(0.96, 0.98, 1.0)
		SLOT_ACCESSORY:
			kind = KIND_CHAR_DECO_WING
			style = "wings_angel"
			c1 = Color(0.96, 0.98, 1.0)
			c2 = Color(0.62, 0.88, 1.0)
		SLOT_EFFECT:
			kind = KIND_CHAR_DECO_AURA
			style = "aura_star"
			c1 = Color(1.0, 0.86, 0.24)
			c2 = Color(0.46, 0.90, 1.0)
		SLOT_FRAME:
			kind = KIND_FRAME
			style = "frame_gold"
			c1 = Color(0.96, 0.76, 0.16)
			c2 = Color(0.18, 0.60, 0.92)
		SLOT_FLAG:
			kind = KIND_FLAG
			style = "flag_master"
			c1 = Color(1.0, 0.78, 0.16)
			c2 = Color(0.84, 0.18, 0.22)
		SLOT_BOMB:
			kind = KIND_BOMB
			style = "bomb_star"
			c1 = Color(0.24, 0.72, 1.0)
			c2 = Color(0.92, 0.98, 1.0)
		SLOT_PET:
			kind = KIND_PET
			style = "pet_puppy"
			c1 = Color(0.95, 0.76, 0.44)
			c2 = Color(1.0, 0.95, 0.85)
		SLOT_MOTION_BLUR:
			kind = KIND_MOTION_BLUR
			var bid: int = blur_type if blur_type != GOMotionBlur.BLUR_NONE else GOMotionBlur.get_blur_id_from_code(template)
			var binfo: Dictionary = GOMotionBlur.get_blur_style_info(bid)
			style = str(binfo.get("shape", "spark"))
			c1 = binfo.get("c1", Color(0.42, 0.86, 1.0)) as Color
			c2 = binfo.get("c2", Color(0.95, 0.98, 1.0)) as Color
			_reg(item_id, name_vn, category, equip_slot, kind, body_group, template, style, c1, c2, bomb_deco_id)
			(_catalog[item_id] as Dictionary)["blur_type"] = bid
			return
	_reg(item_id, name_vn, category, equip_slot, kind, body_group, template, style, c1, c2, bomb_deco_id)


static func get_spec(item_id: int) -> Dictionary:
	_ensure_catalog()
	if _catalog.has(item_id):
		return (_catalog[item_id] as Dictionary).duplicate(true)
	return {}


static func get_spec_by_bomb_deco_id(deco_id: int) -> Dictionary:
	_ensure_catalog()
	if deco_id <= 0:
		return {}
	for v in _catalog.values():
		var d: Dictionary = v as Dictionary
		if int(d.get("bomb_deco_id", 0)) == deco_id:
			return d.duplicate(true)
	return {
		"item_id": 0,
		"kind": KIND_BOMB,
		"template": BombDecoMan.format_bomb_deco_path(deco_id),
		"visual_style": "bomb_star",
		"primary_color": Color(0.28, 0.72, 1.0),
		"secondary_color": Color(0.92, 0.98, 1.0),
		"bomb_deco_id": deco_id,
		"explosion_tpl": "",
	}


static func get_char_body_group(char_id: int) -> String:
	match char_id:
		GameplayEnums.ECharacterId.CHAR_C00, GameplayEnums.ECharacterId.CHAR_C01, GameplayEnums.ECharacterId.CHAR_C02:
			return GROUP_A02
		GameplayEnums.ECharacterId.CHAR_C03, GameplayEnums.ECharacterId.CHAR_C04, GameplayEnums.ECharacterId.CHAR_C06:
			return GROUP_A06
		GameplayEnums.ECharacterId.CHAR_C05, GameplayEnums.ECharacterId.CHAR_C07:
			return GROUP_A10
		_:
			return GROUP_A02


static func get_group_vn_label(body_group: String) -> String:
	match body_group:
		GROUP_A02:
			return "Nhóm A02 (Dao / Bazzi / Dizni)"
		GROUP_A06:
			return "Nhóm A06 (Marid / Uni / Ethi)"
		GROUP_A10:
			return "Nhóm A10 (Kephi / Mos)"
		GROUP_AUTO:
			return "Tự khớp mọi nhóm NV"
		_:
			return "Dùng chung mọi NV"


static func get_slot_vn_label(equip_slot: int) -> String:
	match equip_slot:
		SLOT_HEAD:
			return "Nón/Mũ"
		SLOT_ACCESSORY:
			return "Cánh/Đuôi"
		SLOT_CLOTH:
			return "Áo/Đồ"
		SLOT_FACE:
			return "Kính/Mặt"
		SLOT_EFFECT:
			return "Hào quang"
		SLOT_FRAME:
			return "Khung NV"
		SLOT_BOMB:
			return "Bóng nước"
		SLOT_FLAG:
			return "Cờ hiệu"
		SLOT_PET:
			return "Pet"
		SLOT_MOTION_BLUR:
			return "Vệt chạy"
		_:
			return "Tiêu hao"


static func can_char_equip_item(item_id: int, char_id: int) -> Dictionary:
	var spec: Dictionary = get_spec(item_id)
	if spec.is_empty():
		return {"ok": true, "reason": ""}
	var req_group: String = str(spec.get("body_group", GROUP_SHARED))
	if req_group.is_empty() or req_group == GROUP_AUTO:
		return {"ok": true, "reason": ""}
	var cur_group: String = get_char_body_group(char_id)
	if cur_group != req_group:
		return {
			"ok": false,
			"reason": "Chỉ dùng cho %s (nhân vật hiện tại thuộc %s)." % [
				get_group_vn_label(req_group),
				get_group_vn_label(cur_group),
			],
		}
	return {"ok": true, "reason": ""}


static func resolve_template_for_char(spec: Dictionary, char_id: int) -> String:
	var tpl: String = str(spec.get("template", ""))
	if "{GROUP}" in tpl:
		tpl = tpl.replace("{GROUP}", get_char_body_group(char_id))
	return tpl


static func format_item_badge(item_id: int, equip_slot: int) -> String:
	var spec: Dictionary = get_spec(item_id)
	var slot_txt: String = get_slot_vn_label(equip_slot)
	if spec.is_empty():
		return "[%s]" % slot_txt
	var bg: String = str(spec.get("body_group", ""))
	if bg == GROUP_A02 or bg == GROUP_A06 or bg == GROUP_A10:
		return "[%s • %s]" % [slot_txt, bg]
	return "[%s • Chung]" % slot_txt


static func build_bomber_loadout(inventory: ItemInventoryNew, char_id: int) -> Dictionary:
	var out: Dictionary = {
		"char_id": char_id,
		"body_group": get_char_body_group(char_id),
		"head": {},
		"face": {},
		"cloth": {},
		"accessory": {},
		"effect": {},
		"frame": {},
		"flag": {},
		"motion_blur": {},
		"blur_type": GOMotionBlur.BLUR_NONE,
		"adv_motion_blur": false,
		"bomb_deco_id": 0,
		"bomb_spec": {},
		"pet_id": 0,
	}
	if inventory == null:
		return out
	for it_all: UserItem in inventory.items:
		if it_all != null and not it_all.is_expired() and it_all.quantity > 0:
			var nm_low: String = it_all.item_name.to_lower()
			if "bóng mờ cao cấp" in nm_low or "advmotionblur" in nm_low:
				out["adv_motion_blur"] = true
	for slot_key in inventory.equipped_sn_by_slot.keys():
		var it: UserItem = inventory.find_by_sn(int(inventory.equipped_sn_by_slot[slot_key]))
		if it == null or it.is_expired():
			continue
		var compat: Dictionary = can_char_equip_item(it.item_id, char_id)
		if not bool(compat.get("ok", true)):
			continue
		if get_spec(it.item_id).is_empty() and it.category == UserItem.CATEGORY_DECO:
			if (out.get("accessory", {}) as Dictionary).is_empty():
				out["accessory"] = {
					"item_id": it.item_id,
					"name_vn": it.item_name,
					"kind": KIND_CHAR_DECO_WING,
					"template": "",
					"resolved_template": "",
				}
		else:
			_apply_spec_to_loadout(out, it.item_id, char_id)
	return out


static func build_loadout_from_account_dict(acc: Dictionary, char_id: int) -> Dictionary:
	var out: Dictionary = {
		"char_id": char_id,
		"body_group": get_char_body_group(char_id),
		"head": {},
		"face": {},
		"cloth": {},
		"accessory": {},
		"effect": {},
		"frame": {},
		"flag": {},
		"motion_blur": {},
		"blur_type": GOMotionBlur.BLUR_NONE,
		"adv_motion_blur": false,
		"bomb_deco_id": 0,
		"bomb_spec": {},
		"pet_id": 0,
	}
	var raw_inv: Variant = acc.get("inventory", [])
	if raw_inv is Array:
		for raw_it in (raw_inv as Array):
			if not (raw_it is Dictionary):
				continue
			var d: Dictionary = raw_it as Dictionary
			if int(d.get("remaining_days", -1)) == 0:
				continue
			var nm_low: String = str(d.get("item_name", "")).to_lower()
			if "bóng mờ cao cấp" in nm_low or "advmotionblur" in nm_low:
				out["adv_motion_blur"] = true
			if not bool(d.get("equipped", false)):
				continue
			var iid: int = int(d.get("item_id", 0))
			var compat: Dictionary = can_char_equip_item(iid, char_id)
			if not bool(compat.get("ok", true)):
				continue
			_apply_spec_to_loadout(out, iid, char_id)
	return out


static func _apply_spec_to_loadout(out: Dictionary, item_id: int, char_id: int) -> void:
	var spec: Dictionary = get_spec(item_id)
	if spec.is_empty():
		return
	spec["resolved_template"] = resolve_template_for_char(spec, char_id)
	var kind: String = str(spec.get("kind", ""))
	match kind:
		KIND_AVATAR_HEAD:
			out["head"] = spec
		KIND_AVATAR_FACE:
			out["face"] = spec
		KIND_AVATAR_CLOTH:
			out["cloth"] = spec
		KIND_CHAR_DECO_WING:
			out["accessory"] = spec
		KIND_CHAR_DECO_AURA:
			out["effect"] = spec
		KIND_FRAME:
			out["frame"] = spec
		KIND_FLAG:
			out["flag"] = spec
		KIND_MOTION_BLUR:
			out["motion_blur"] = spec
			var bid: int = int(spec.get("blur_type", GOMotionBlur.BLUR_NONE))
			if bid == GOMotionBlur.BLUR_NONE:
				bid = GOMotionBlur.get_blur_id_from_code(str(spec.get("template", "")))
			out["blur_type"] = bid
		KIND_BOMB:
			out["bomb_deco_id"] = int(spec.get("bomb_deco_id", 0))
			out["bomb_spec"] = spec
		KIND_PET:
			out["pet_id"] = item_id


static func count_active_cosmetics(loadout: Dictionary) -> int:
	var n: int = 0
	for k in ["head", "face", "cloth", "accessory", "effect", "frame", "flag", "motion_blur"]:
		if not (loadout.get(k, {}) as Dictionary).is_empty():
			n += 1
	if int(loadout.get("bomb_deco_id", 0)) > 0:
		n += 1
	return n
