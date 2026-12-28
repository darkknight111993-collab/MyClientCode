class_name MockAccountStore
extends RefCounted

const DEFAULT_SAVE_PATH: String = "user://accounts_save.json"

var schema_version: int = 2
var session: Dictionary = {}
var accounts: Array[Dictionary] = []
var guilds: Dictionary = {}
var channels: Array[Dictionary] = []
var _accounts_by_id: Dictionary = {} # lower(account_id/user_id) -> index
var _accounts_by_nick: Dictionary = {} # lower(nickname) -> index
var auto_save_enabled: bool = false
var save_file_path: String = DEFAULT_SAVE_PATH
var base_fingerprint: String = ""


static func _compute_base_fingerprint(raw: Dictionary) -> String:
	return JSON.stringify(raw, "", true).sha256_text()


func load_from_dict(raw: Dictionary) -> int:
	schema_version = int(raw.get("schema_version", 2))
	session.clear()
	accounts.clear()
	guilds.clear()
	channels.clear()
	_accounts_by_id.clear()
	_accounts_by_nick.clear()

	var raw_session: Variant = raw.get("session", {})
	if raw_session is Dictionary:
		session = (raw_session as Dictionary).duplicate(true)

	var raw_guilds: Variant = raw.get("guilds", {})
	if raw_guilds is Dictionary:
		guilds = (raw_guilds as Dictionary).duplicate(true)

	var raw_channels: Variant = raw.get("channels", [])
	if raw_channels is Array:
		for ch in (raw_channels as Array):
			if ch is Dictionary:
				channels.append((ch as Dictionary).duplicate(true))

	var raw_accounts: Variant = raw.get("users", raw.get("accounts", []))
	if raw_accounts is Array:
		for raw_acc in (raw_accounts as Array):
			if not (raw_acc is Dictionary):
				continue
			var acc: Dictionary = (raw_acc as Dictionary).duplicate(true)
			var aid: String = str(acc.get("user_id", acc.get("account_id", ""))).strip_edges()
			var nick: String = str(acc.get("nickname", aid)).strip_edges()
			if aid.is_empty():
				continue
			acc["user_id"] = aid
			acc.erase("account_id")
			acc["nickname"] = nick if not nick.is_empty() else aid
			var idx: int = accounts.size()
			accounts.append(acc)
			_accounts_by_id[aid.to_lower()] = idx
			_accounts_by_nick[str(acc["nickname"]).to_lower()] = idx
	return accounts.size()


func _rebuild_account_indices() -> void:
	_accounts_by_id.clear()
	_accounts_by_nick.clear()
	for i: int in range(accounts.size()):
		var acc: Dictionary = accounts[i]
		var aid: String = str(acc.get("user_id", "")).strip_edges()
		var nick: String = str(acc.get("nickname", aid)).strip_edges()
		if not aid.is_empty():
			_accounts_by_id[aid.to_lower()] = i
		if not nick.is_empty():
			_accounts_by_nick[nick.to_lower()] = i


func register_account(raw_acc: Dictionary) -> bool:
	if raw_acc.is_empty():
		return false
	var acc: Dictionary = raw_acc.duplicate(true)
	var aid: String = str(acc.get("user_id", acc.get("account_id", ""))).strip_edges()
	var nick: String = str(acc.get("nickname", aid)).strip_edges()
	if aid.is_empty() or _accounts_by_id.has(aid.to_lower()):
		return false
	acc["user_id"] = aid
	acc.erase("account_id")
	acc["nickname"] = nick if not nick.is_empty() else aid
	var idx: int = accounts.size()
	accounts.append(acc)
	_accounts_by_id[aid.to_lower()] = idx
	_accounts_by_nick[str(acc["nickname"]).to_lower()] = idx
	if auto_save_enabled and not save_file_path.is_empty():
		save_to_disk(save_file_path)
	return true


func save_to_disk(target_path: String = "") -> bool:
	var path: String = target_path if not target_path.is_empty() else save_file_path
	if path.is_empty():
		return false
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(export_all_dict(), "\t"))
	f.close()
	return true


func load_from_disk(source_path: String = "") -> int:
	var path: String = source_path if not source_path.is_empty() else save_file_path
	if path.is_empty() or not FileAccess.file_exists(path):
		return 0
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return 0
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if not (parsed is Dictionary):
		return 0
	return load_from_dict(parsed as Dictionary)


func load_with_persistence(base_raw: Dictionary, p_save_path: String = DEFAULT_SAVE_PATH, p_auto_save: bool = true) -> int:
	load_from_dict(base_raw)
	base_fingerprint = _compute_base_fingerprint(base_raw)
	save_file_path = p_save_path if not p_save_path.is_empty() else DEFAULT_SAVE_PATH
	auto_save_enabled = p_auto_save
	if FileAccess.file_exists(save_file_path):
		var f: FileAccess = FileAccess.open(save_file_path, FileAccess.READ)
		if f != null:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			f.close()
			if parsed is Dictionary:
				var saved: Dictionary = parsed as Dictionary
				var saved_fp: String = str(saved.get("base_fingerprint", ""))
				var base_matches: bool = (not saved_fp.is_empty()) and (saved_fp == base_fingerprint)
				var saved_users: Variant = saved.get("users", saved.get("accounts", []))
				if saved_users is Array:
					for su_v in (saved_users as Array):
						if not (su_v is Dictionary):
							continue
						var su: Dictionary = (su_v as Dictionary).duplicate(true)
						var aid: String = str(su.get("user_id", su.get("account_id", ""))).strip_edges()
						if aid.is_empty():
							continue
						su["user_id"] = aid
						su.erase("account_id")
						if str(su.get("nickname", "")).strip_edges().is_empty():
							su["nickname"] = aid
						var existing_idx: int = find_account_index(aid)
						if existing_idx >= 0:
							# Only restore saved snapshot over base mock_accounts.json when base file is unchanged.
							if base_matches:
								accounts[existing_idx] = su
						else:
							accounts.append(su)
					_rebuild_account_indices()
				if not base_matches and auto_save_enabled and not save_file_path.is_empty():
					save_to_disk(save_file_path)
	return accounts.size()


func get_account_count() -> int:
	return accounts.size()


func find_account_index(id_or_nick: String) -> int:
	var key: String = id_or_nick.strip_edges().to_lower()
	if key.is_empty():
		return -1
	if _accounts_by_id.has(key):
		return int(_accounts_by_id[key])
	if _accounts_by_nick.has(key):
		return int(_accounts_by_nick[key])
	return -1


func find_account(id_or_nick: String) -> Dictionary:
	var idx: int = find_account_index(id_or_nick)
	if idx < 0 or idx >= accounts.size():
		return {}
	return accounts[idx]


func authenticate(id_or_nick: String, password: String, allow_empty_password: bool = false) -> Dictionary:
	var idx: int = find_account_index(id_or_nick)
	if idx < 0:
		return {"ok": false, "code": "not_found", "error": "Không tìm thấy tài khoản '%s'." % id_or_nick, "account": {}}
	var acc: Dictionary = accounts[idx]
	var rest: Dictionary = acc.get("restrictions", {}) as Dictionary
	var is_banned: bool = bool(acc.get("banned", false)) or int(rest.get("restrict_mask", 0)) != 0
	if is_banned:
		var reason: String = str(acc.get("ban_reason", "Tài khoản đang bị khóa."))
		if reason.is_empty():
			reason = "Tài khoản đang bị khóa."
		return {"ok": false, "code": "banned", "error": "Tài khoản bị khóa: %s" % reason, "account": acc}
	var expected_pw: String = str(acc.get("password", ""))
	if not expected_pw.is_empty() and not (allow_empty_password and password.is_empty()):
		if password != expected_pw:
			var aid_str: String = str(acc.get("user_id", acc.get("account_id", "")))
			return {"ok": false, "code": "wrong_password", "error": "Sai mật khẩu cho tài khoản '%s' (mật khẩu test: %s)." % [aid_str, expected_pw], "account": {}}
	return {"ok": true, "code": "ok", "error": "", "account": acc}


func seed_world_to_context(ctx: AppContext) -> void:
	if ctx == null:
		return
	# Seed all virtual channels if present in JSON.
	if ctx.channel_cache != null and not channels.is_empty():
		for ch: Dictionary in channels:
			var cid: int = int(ch.get("id", 1))
			var cname: String = str(ch.get("name", "Channel %d" % cid))
			var ctype: int = int(ch.get("type", ChannelInfo.TYPE_FREE))
			var cur_u: int = int(ch.get("current_users", 0))
			var max_u: int = int(ch.get("max_users", 200))
			ctx.channel_cache.upsert_channel(ChannelInfo.new(cid, cname, ctype, cur_u, max_u))

	# Seed all virtual accounts onto the Ladder leaderboard.
	if ctx.ladder_man != null and not accounts.is_empty():
		ctx.ladder_man.entries_by_name.clear()
		for acc: Dictionary in accounts:
			var nick: String = str(acc.get("nickname", acc.get("user_id", acc.get("account_id", "Player"))))
			var lad: Dictionary = acc.get("ladder", {}) as Dictionary
			var li := LadderInfo.new(nick, int(lad.get("rating", 1000)))
			li.wins = int(lad.get("wins", 0))
			li.losses = int(lad.get("losses", 0))
			li.draws = int(lad.get("draws", 0))
			li.tier_id = LadderInfo._compute_tier(li.rating)
			ctx.ladder_man.entries_by_name[nick] = li


func _resolve_guild_name_from_account(acc: Dictionary) -> String:
	var gname: String = str(acc.get("guild_name", "")).strip_edges()
	if not gname.is_empty():
		return gname
	var raw_guild: Variant = acc.get("guild", null)
	if raw_guild is Dictionary:
		var gd: Dictionary = raw_guild as Dictionary
		gname = str(gd.get("guild_name", "")).strip_edges()
		if not gname.is_empty():
			return gname
		var gid: int = int(gd.get("guild_id", 0))
		if gid > 0:
			for k in guilds.keys():
				var gentry: Variant = guilds[k]
				if gentry is Dictionary and int((gentry as Dictionary).get("guild_id", 0)) == gid:
					return str(k)
	return ""


func _resolve_item_cat_and_slot(ctx: AppContext, item_id: int, slot_wire: int, it_d: Dictionary) -> Array[int]:
	var cat: int = int(it_d.get("category", -1))
	var eq_slot: int = UserItem.SLOT_NONE
	var has_explicit_slot: bool = it_d.has("equip_slot")
	if has_explicit_slot:
		eq_slot = int(it_d.get("equip_slot", UserItem.SLOT_NONE))

	# 1. Always resolve canonical category & equip_slot from item_master_table.json by item_id first.
	if not has_explicit_slot and ctx != null:
		var master: Dictionary = ctx.get_master_item_entry(item_id, cat, UserItem.SLOT_NONE)
		if not master.is_empty():
			var mapped: Array[int] = AppContext._map_master_slot_type(
				str(master.get("slot_type", "")),
				str(master.get("item_code", "")),
				master
			)
			if cat < 0:
				cat = mapped[0]
			eq_slot = mapped[1]
			return [cat, eq_slot]

	# 2. Fallback to CosmeticRegistry for items not listed in item_master_table.json (e.g. SlotDeco/Emote/Pet).
	var spec: Dictionary = CosmeticRegistry.get_spec(item_id)
	if eq_slot < 0 and not has_explicit_slot:
		if not spec.is_empty():
			eq_slot = int(spec.get("equip_slot", UserItem.SLOT_NONE))
			if cat < 0:
				cat = int(spec.get("category", UserItem.CATEGORY_DECO))
		elif slot_wire >= 0 and slot_wire != 255:
			eq_slot = slot_wire

	if cat < 0:
		cat = _infer_category_from_slot(ctx, item_id, eq_slot)
	return [cat, eq_slot]


func _infer_category_from_slot(ctx: AppContext, item_id: int, eq_slot: int) -> int:
	if eq_slot == CosmeticRegistry.SLOT_PET or (item_id >= 4001 and item_id <= 4027):
		return UserItem.CATEGORY_PET
	if eq_slot in [CosmeticRegistry.SLOT_HEAD, CosmeticRegistry.SLOT_CLOTH, CosmeticRegistry.SLOT_FACE]:
		return UserItem.CATEGORY_AVATAR
	if eq_slot >= 0:
		return UserItem.CATEGORY_DECO
	if ctx != null:
		var spec: Dictionary = CosmeticRegistry.get_spec(item_id)
		if not spec.is_empty() and spec.has("category"):
			return int(spec["category"])
	return UserItem.CATEGORY_CONSUME


func _resolve_remaining_days_from_dict(it_d: Dictionary) -> int:
	if it_d.has("remaining_days"):
		return int(it_d.get("remaining_days", -1))
	var ole_date: float = float(it_d.get("expire_ole_date", 73050.0))
	var rem_dur: int = int(it_d.get("remain_duration", -1))
	if ole_date <= 0.0 or rem_dur == 0:
		return 0
	if ole_date >= 73050.0 or rem_dur < 0:
		return -1
	return maxi(1, int(ceil(float(rem_dur) / 24.0)))


func apply_account_to_context(ctx: AppContext, acc: Dictionary, is_p2: bool = false) -> bool:
	if ctx == null or acc.is_empty():
		return false
	var aid: String = str(acc.get("user_id", acc.get("account_id", "")))
	var nick: String = str(acc.get("nickname", aid))
	var char_id: int = clampi(int(acc.get("selected_character_id", acc.get("preferred_character_id", 0))), 0, 18)

	if is_p2:
		ctx.active_account_p2_id = aid
		ctx.set_player2_name(nick)
		ctx.selected_character_id_p2 = char_id
		ctx.active_p2_loadout = CosmeticRegistry.build_loadout_from_account_dict(acc, char_id)
		ctx.active_starter_belt_p2.clear()
		var raw_belt_p2: Variant = acc.get("starter_belt", [])
		if raw_belt_p2 is Array:
			for raw_b2 in (raw_belt_p2 as Array):
				if raw_b2 is Dictionary:
					ctx.active_starter_belt_p2.append({
						"item_code": int((raw_b2 as Dictionary).get("item_code", 0)),
						"count": maxi(int((raw_b2 as Dictionary).get("count", 1)), 1),
					})
		return true

	# Refresh shared leaderboard/channels first.
	seed_world_to_context(ctx)

	ctx.active_account_id = aid
	ctx.active_account_role = str(acc.get("role", "PLAYER"))
	ctx.set_player_name(nick)
	ctx.selected_character_id = char_id
	var pref_map: String = str(acc.get("preferred_map", ""))
	if not pref_map.is_empty():
		ctx.selected_map_name = pref_map
	ctx.selected_game_mode = int(acc.get("preferred_mode", GameplayEnums.EGameMode.MODE_NORMAL))
	ctx.ai_battle_tier = clampi(int(acc.get("ai_battle_tier", 2)), 1, 5)
	for i_lv: int in range(ctx.ai_slot_levels.size()):
		ctx.ai_slot_levels[i_lv] = ctx.ai_battle_tier
	ctx.pve_difficulty = clampi(int(acc.get("pve_difficulty", 1)), 1, 3)

	# Profile & dynamic account info (canonical UserDynamicInfo)
	if ctx.user_dynamic_info != null:
		ctx.user_dynamic_info.apply_from_account_dict(acc, session)
		ctx.user_dynamic_info.player_nickname = nick
		ctx.user_dynamic_info.selected_character_id = char_id

	# Currency & Inventory (supports account_schema.json slots + item_count/slot_index/item_state/expire_ole_date)
	ctx.ensure_item_master_loaded()
	var cur: Dictionary = acc.get("currency", {}) as Dictionary
	var slots_d: Dictionary = acc.get("slots", {}) as Dictionary
	if ctx.item_inventory != null:
		ctx.item_inventory.items.clear()
		ctx.item_inventory.equipped_sn_by_slot.clear()
		ctx.item_inventory.equipped_slot_deco_sn_by_layer.clear()
		var pages_cfg: int = int(slots_d.get("inventory_slot_pages", 0))
		var extra_rows: int = int(slots_d.get("extra_slot_rows", 0))
		var computed_slots: int = 8 * pages_cfg + 4 * extra_rows if pages_cfg > 0 else int(acc.get("max_bag_slots", 40))
		ctx.item_inventory.max_bag_slots = clampi(computed_slots, 40, 120)
		var raw_lucci: int = maxi(int(acc.get("lucci", cur.get("lucci", 5000))), 0)
		var lucci_mult: int = maxi(int(acc.get("lucci_limit_multiplier", 1)), 1)
		ctx.item_inventory.lucci_balance = mini(raw_lucci, 3000000 * lucci_mult)
		ctx.item_inventory.cash_balance = maxi(int(acc.get("cash", cur.get("cash", 0))), 0)
		ctx.item_inventory.point_balance = maxi(int(acc.get("point", cur.get("point", 0))), 0)

		var equipped_pet_item_id: int = -1
		var raw_inv: Variant = acc.get("inventory", [])
		if raw_inv is Array:
			for raw_it in (raw_inv as Array):
				if not (raw_it is Dictionary):
					continue
				var it_d: Dictionary = raw_it as Dictionary
				var raw_id: int = int(it_d.get("item_id", 0))
				var slot_wire: int = int(it_d.get("slot_index", 255))
				var resolved_meta: Array[int] = _resolve_item_cat_and_slot(ctx, raw_id, slot_wire, it_d)
				var cat: int = resolved_meta[0]
				var eq_slot: int = resolved_meta[1]
				var raw_name: String = str(it_d.get("item_name", "Item"))
				var qty: int = maxi(int(it_d.get("item_count", it_d.get("quantity", 1))), 1)
				var rem_days: int = _resolve_remaining_days_from_dict(it_d)
				var is_locked: bool = bool(it_d.get("locked", int(it_d.get("item_state", 0)) == 2))
				var is_equipped: bool = bool(it_d.get("equipped", slot_wire != 255 and eq_slot >= 0))

				var resolved_name: String = ctx.resolve_item_name_by_id(raw_id, raw_name, cat, eq_slot)
				var created: UserItem = ctx.item_inventory.add_user_item(
					raw_id,
					resolved_name,
					cat,
					qty,
					eq_slot,
					rem_days
				)
				if created != null:
					created.locked = is_locked
					if is_locked:
						created.item_state = ItemInfo.STATE_LOCKED_MARKET
					if is_equipped:
						var eq_res: Dictionary = ctx.item_inventory.equip_by_sn_for_char(created.item_sn, char_id)
						if bool(eq_res.get("ok", false)) and (cat == UserItem.CATEGORY_PET or eq_slot == CosmeticRegistry.SLOT_PET):
							equipped_pet_item_id = raw_id

		# Hydrate pet bag from account_schema.json pets[] when pure C-schema input omits pet items in inventory[]
		if ctx.item_inventory.get_items_in_bag(ItemBagMapper.BAG_PET).is_empty():
			var raw_pets: Variant = acc.get("pets", [])
			if raw_pets is Array:
				for p_idx: int in range((raw_pets as Array).size()):
					var raw_p: Variant = (raw_pets as Array)[p_idx]
					if not (raw_p is Dictionary):
						continue
					var pd: Dictionary = raw_p as Dictionary
					var pid: int = int(pd.get("pet_id", 1))
					var pet_item_id: int = int(pd.get("pet_item_id", 4001 if pid == 1 else (4002 if pid == 2 else 4000 + pid)))
					var pname: String = str(pd.get("pet_name", "Pet"))
					var p_created: UserItem = ctx.item_inventory.add_user_item(
						pet_item_id,
						ctx.resolve_item_name_by_id(pet_item_id, pname, UserItem.CATEGORY_PET, CosmeticRegistry.SLOT_PET),
						UserItem.CATEGORY_PET,
						1,
						CosmeticRegistry.SLOT_PET,
						-1
					)
					if p_created != null and p_idx == 0:
						ctx.item_inventory.equip_by_sn(p_created.item_sn)
						equipped_pet_item_id = pet_item_id

		if ctx.user_pet_man != null:
			ctx.user_pet_man.load_from_account_pets(acc.get("pets", []), equipped_pet_item_id)
		if ctx.lucci_display != null:
			ctx.lucci_display.set_lucci(ctx.item_inventory.lucci_balance, true)
		if ctx.avatar_context != null:
			if ctx.avatar_context.avatar_data != null:
				ctx.avatar_context.avatar_data.char_id = char_id
			ctx.avatar_context.apply_from_inventory(ctx.item_inventory)
		ctx.sync_inventory_managers()

	# Starter active item belt for offline testing
	ctx.active_starter_belt.clear()
	var raw_belt: Variant = acc.get("starter_belt", [])
	if raw_belt is Array:
		for raw_b in (raw_belt as Array):
			if raw_b is Dictionary:
				ctx.active_starter_belt.append({
					"item_code": int((raw_b as Dictionary).get("item_code", 0)),
					"count": maxi(int((raw_b as Dictionary).get("count", 1)), 1),
				})

	# Quests (supports BOTH account_schema.json {records:[...]} and legacy Array)
	if ctx.quest_log != null:
		ctx.quest_log.load_from_account_quests(acc.get("quests", []))
		ctx.quest_log.sync_to_quest_man(ctx.user_quest_man)

	# Couple
	if ctx.couple_mgr != null:
		var raw_couple: Variant = acc.get("couple", null)
		if raw_couple is Dictionary and not str((raw_couple as Dictionary).get("partner_name", "")).is_empty():
			var cd: Dictionary = raw_couple as Dictionary
			ctx.couple_mgr.partner_name = str(cd.get("partner_name", ""))
			ctx.couple_mgr.ring_name = str(cd.get("ring_name", "Promise Ring"))
			ctx.couple_mgr.love_points = maxi(int(cd.get("love_points", 100)), 0)
			ctx.couple_mgr.days_together = maxi(int(cd.get("days_together", 1)), 1)
		else:
			ctx.couple_mgr.partner_name = ""
			ctx.couple_mgr.ring_name = ""
			ctx.couple_mgr.love_points = 0
			ctx.couple_mgr.days_together = 0

	# Friends
	ctx.active_friends.clear()
	var raw_fr: Variant = acc.get("friends", [])
	if raw_fr is Array:
		for fn in (raw_fr as Array):
			var fs: String = str(fn).strip_edges()
			if not fs.is_empty():
				ctx.active_friends.append(fs)

	# Guild notice & messages
	var gname: String = _resolve_guild_name_from_account(acc)
	ctx.active_guild_name = gname
	if ctx.guild_msg_mgr != null:
		ctx.guild_msg_mgr.messages.clear()
		if not gname.is_empty() and guilds.has(gname):
			var gd: Dictionary = guilds[gname] as Dictionary
			ctx.guild_msg_mgr.set_notice("[%s] %s" % [gname, str(gd.get("notice", ""))])
			var msgs: Variant = gd.get("messages", [])
			if msgs is Array:
				for gm in (msgs as Array):
					if gm is Dictionary:
						var gmd: Dictionary = gm as Dictionary
						ctx.guild_msg_mgr.push_message(str(gmd.get("sender", "?")), str(gmd.get("body", "")), int(gmd.get("tick", 0)))
		else:
			ctx.guild_msg_mgr.set_notice("Chưa gia nhập Bang hội nào.")

	# Bind Ladder my_ladder_info to active player
	if ctx.ladder_man != null:
		var mine: LadderInfo = ctx.ladder_man.entries_by_name.get(nick, null) as LadderInfo
		if mine == null:
			mine = LadderInfo.new(nick, 1000)
			ctx.ladder_man.entries_by_name[nick] = mine
		ctx.ladder_man.my_ladder_info = mine

	# Emote slots (8 hotkeys) & Ladder show flag
	ctx.ladder_show_enabled = bool(acc.get("ladder_show", true))
	ctx.emote_slots.clear()
	ctx.ensure_emote_slots_size()
	var raw_em: Variant = acc.get("emote_slots", [])
	if raw_em is Array:
		var arr_em: Array = raw_em as Array
		for ei: int in range(mini(8, arr_em.size())):
			var raw_slot: Variant = arr_em[ei]
			if raw_slot is Dictionary:
				var sd: Dictionary = raw_slot as Dictionary
				var em_iid: int = int(sd.get("item_id", 0))
				var em_txt: String = str(sd.get("text", ""))
				if em_iid > 0:
					if ei == 7 and (ctx.couple_mgr == null or not ctx.couple_mgr.is_coupled()):
						continue
					if em_txt.is_empty():
						em_txt = CosmeticRegistry.get_emote_preset_text(em_iid)
					ctx.emote_slots[ei] = {"item_id": em_iid, "text": em_txt}

	return true


func sync_context_back_to_account(ctx: AppContext) -> bool:
	if ctx == null or ctx.active_account_id.is_empty():
		return false
	var idx: int = find_account_index(ctx.active_account_id)
	if idx < 0:
		return false
	var acc: Dictionary = accounts[idx]
	acc["selected_character_id"] = ctx.selected_character_id
	acc.erase("preferred_character_id")
	acc.erase("account_id")
	acc.erase("profile")
	acc.erase("currency")
	acc.erase("max_bag_slots")
	acc["preferred_map"] = ctx.selected_map_name
	acc["preferred_mode"] = ctx.selected_game_mode
	acc["ai_battle_tier"] = ctx.ai_battle_tier
	acc["pve_difficulty"] = ctx.pve_difficulty
	if ctx.user_dynamic_info != null:
		ctx.user_dynamic_info.selected_character_id = ctx.selected_character_id
		acc["level"] = ctx.user_dynamic_info.level
		acc["medal_tier"] = ctx.user_dynamic_info.get_medal_tier()
		var stats_d: Dictionary = (acc.get("stats", {}) as Dictionary).duplicate(true)
		var prev_total_wins: int = int(stats_d.get("channel72_73_win_count", 0)) + int(stats_d.get("channel74_win_count", 0))
		if ctx.user_dynamic_info.wins > prev_total_wins:
			stats_d["channel72_73_win_count"] = int(stats_d.get("channel72_73_win_count", 0)) + (ctx.user_dynamic_info.wins - prev_total_wins)
		stats_d.erase("wins")
		stats_d["exp"] = ctx.user_dynamic_info.exp
		stats_d["losses"] = ctx.user_dynamic_info.losses
		stats_d["draws"] = ctx.user_dynamic_info.draws
		stats_d["equipped_title_id"] = ctx.user_dynamic_info.equipped_title_id
		stats_d["status_message"] = ctx.user_dynamic_info.status_message
		acc["stats"] = stats_d
	if ctx.item_inventory != null:
		acc["lucci"] = ctx.item_inventory.lucci_balance
		acc["cash"] = ctx.item_inventory.cash_balance
		acc["point"] = ctx.item_inventory.point_balance
		var inv_out: Array = []
		for ui: UserItem in ctx.item_inventory.items:
			var slot_idx_wire: int = ui.equip_slot if (ui.equipped and ui.equip_slot >= 0) else 255
			var expire_ole: float = 73050.0 if ui.remaining_days < 0 else (0.0 if ui.remaining_days == 0 else float(46376 + ui.remaining_days))
			var rem_dur: int = -1 if ui.remaining_days < 0 else (0 if ui.remaining_days == 0 else ui.remaining_days * 24)
			inv_out.append({
				"item_id": ui.item_id,
				"slot_index": slot_idx_wire,
				"item_count": ui.quantity,
				"item_extra_str": "",
				"expire_ole_date": expire_ole,
				"remain_duration": rem_dur,
				"item_state": 2 if ui.locked else 0,
			})
		acc["inventory"] = inv_out
		var prev_slots: Dictionary = acc.get("slots", {}) as Dictionary
		var extra_rows: int = int(prev_slots.get("extra_slot_rows", 0))
		acc["slots"] = {
			"inventory_slot_pages": maxi(1, int((ctx.item_inventory.max_bag_slots - 4 * extra_rows) / 8)),
			"extra_slot_rows": extra_rows,
		}
	if ctx.user_pet_man != null and not ctx.user_pet_man.owned_pets.is_empty():
		acc["pets"] = ctx.user_pet_man.export_account_pets()
	if ctx.quest_log != null:
		acc["quests"] = ctx.quest_log.export_account_quests()
	if ctx.ladder_man != null and ctx.ladder_man.my_ladder_info != null:
		var li: LadderInfo = ctx.ladder_man.my_ladder_info
		acc["ladder"] = {
			"rating": li.rating,
			"wins": li.wins,
			"losses": li.losses,
			"draws": li.draws,
		}
	acc["ladder_show"] = ctx.ladder_show_enabled
	ctx.ensure_emote_slots_size()
	acc["emote_slots"] = ctx.emote_slots.duplicate(true)
	acc["starter_belt"] = ctx.active_starter_belt.duplicate(true)
	accounts[idx] = acc
	if auto_save_enabled and not save_file_path.is_empty():
		save_to_disk(save_file_path)
	return true


func export_all_dict() -> Dictionary:
	return {
		"schema_version": schema_version,
		"schema_ref": "account_schema.json#1.0.0",
		"base_fingerprint": base_fingerprint,
		"session": session.duplicate(true),
		"channels": channels.duplicate(true),
		"guilds": guilds.duplicate(true),
		"users": accounts.duplicate(true),
	}
