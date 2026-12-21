class_name MockAccountStore
extends RefCounted

var schema_version: int = 2
var session: Dictionary = {}
var accounts: Array[Dictionary] = []
var guilds: Dictionary = {}
var channels: Array[Dictionary] = []
var _accounts_by_id: Dictionary = {} # lower(account_id/user_id) -> index
var _accounts_by_nick: Dictionary = {} # lower(nickname) -> index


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

	var raw_accounts: Variant = raw.get("accounts", raw.get("users", []))
	if raw_accounts is Array:
		for raw_acc in (raw_accounts as Array):
			if not (raw_acc is Dictionary):
				continue
			var acc: Dictionary = (raw_acc as Dictionary).duplicate(true)
			var aid: String = str(acc.get("account_id", acc.get("user_id", ""))).strip_edges()
			var nick: String = str(acc.get("nickname", aid)).strip_edges()
			if aid.is_empty():
				continue
			acc["account_id"] = aid
			acc["user_id"] = aid
			acc["nickname"] = nick if not nick.is_empty() else aid
			var idx: int = accounts.size()
			accounts.append(acc)
			_accounts_by_id[aid.to_lower()] = idx
			_accounts_by_nick[str(acc["nickname"]).to_lower()] = idx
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
			var aid_str: String = str(acc.get("account_id", acc.get("user_id", "")))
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
			var nick: String = str(acc.get("nickname", acc.get("account_id", acc.get("user_id", "Player"))))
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


func _infer_category_from_slot(ctx: AppContext, item_id: int, eq_slot: int) -> int:
	if eq_slot == CosmeticRegistry.SLOT_PET or item_id == 4001 or item_id == 4002:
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
	if ole_date >= 73050.0 or rem_dur < 0:
		return -1
	if ole_date <= 0.0 or rem_dur == 0:
		return 0
	return maxi(1, int(ceil(float(rem_dur) / 24.0)))


func apply_account_to_context(ctx: AppContext, acc: Dictionary, is_p2: bool = false) -> bool:
	if ctx == null or acc.is_empty():
		return false
	var aid: String = str(acc.get("account_id", acc.get("user_id", "")))
	var nick: String = str(acc.get("nickname", aid))
	var char_id: int = clampi(int(acc.get("selected_character_id", acc.get("preferred_character_id", 0))), 0, 7)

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

	# Profile stats (supports account_schema.json top-level level + stats.* and legacy profile.*)
	var prof: Dictionary = acc.get("profile", {}) as Dictionary
	var stats_d: Dictionary = acc.get("stats", {}) as Dictionary
	if ctx.profile_mgr != null:
		ctx.profile_mgr.player_nickname = nick
		ctx.profile_mgr.level = maxi(int(prof.get("level", acc.get("level", 1))), 1)
		ctx.profile_mgr.exp = maxi(int(prof.get("exp", 0)), 0)
		var ch_wins: int = int(stats_d.get("channel72_73_win_count", 0)) + int(stats_d.get("channel74_win_count", 0))
		ctx.profile_mgr.wins = maxi(int(prof.get("wins", stats_d.get("wins", ch_wins))), 0)
		ctx.profile_mgr.losses = maxi(int(prof.get("losses", stats_d.get("losses", 0))), 0)
		ctx.profile_mgr.draws = maxi(int(prof.get("draws", stats_d.get("draws", 0))), 0)
		ctx.profile_mgr.equipped_title_id = int(prof.get("equipped_title_id", -1))
		ctx.profile_mgr.status_message = str(prof.get("status_message", ""))
		ctx.profile_mgr.preferred_character_id = char_id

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
		var raw_lucci: int = maxi(int(cur.get("lucci", acc.get("lucci", 5000))), 0)
		var lucci_mult: int = maxi(int(acc.get("lucci_limit_multiplier", 1)), 1)
		ctx.item_inventory.lucci_balance = mini(raw_lucci, 3000000 * lucci_mult)
		ctx.item_inventory.cash_balance = maxi(int(cur.get("cash", acc.get("cash", 0))), 0)

		var raw_inv: Variant = acc.get("inventory", [])
		if raw_inv is Array:
			for raw_it in (raw_inv as Array):
				if not (raw_it is Dictionary):
					continue
				var it_d: Dictionary = raw_it as Dictionary
				var raw_id: int = int(it_d.get("item_id", 0))
				var slot_wire: int = int(it_d.get("slot_index", 255))
				var eq_slot: int = int(it_d.get("equip_slot", slot_wire if (slot_wire >= 0 and slot_wire != 255) else UserItem.SLOT_NONE))
				var cat: int = int(it_d.get("category", _infer_category_from_slot(ctx, raw_id, eq_slot)))
				var raw_name: String = str(it_d.get("item_name", "Item"))
				var qty: int = maxi(int(it_d.get("quantity", it_d.get("item_count", 1))), 1)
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
					if is_equipped:
						ctx.item_inventory.equip_by_sn(created.item_sn)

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

		if ctx.lucci_display != null:
			ctx.lucci_display.set_lucci(ctx.item_inventory.lucci_balance, true)
		if ctx.avatar_context != null:
			if ctx.avatar_context.avatar_data != null:
				ctx.avatar_context.avatar_data.char_id = char_id
			ctx.avatar_context.apply_from_inventory(ctx.item_inventory)
		if ctx.user_inventory_man != null:
			ctx.item_inventory.sync_to_legacy_manager(ctx.user_inventory_man)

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
		ctx.quest_log.quests.clear()
		var raw_q_container: Variant = acc.get("quests", [])
		var raw_q_list: Array = []
		var is_schema_q: bool = false
		if raw_q_container is Dictionary:
			is_schema_q = true
			var recs: Variant = (raw_q_container as Dictionary).get("records", [])
			if recs is Array:
				raw_q_list = recs as Array
		elif raw_q_container is Array:
			raw_q_list = raw_q_container as Array

		for rq in raw_q_list:
			if not (rq is Dictionary):
				continue
			var qd: Dictionary = rq as Dictionary
			var qid: int = int(qd.get("quest_id", qd.get("id", 0)))
			var qtype: int = int(qd.get("quest_type", 0))
			var is_daily: bool = bool(qd.get("is_daily", qtype == 0))
			var logs_arr: Variant = qd.get("log_1_to_6", [])
			var prog: int = int((logs_arr as Array)[0]) if (logs_arr is Array and not (logs_arr as Array).is_empty()) else int(qd.get("progress", 0))
			var goal_v: int = maxi(int(qd.get("goal", 1)), 1)
			var reward_v: int = maxi(int(qd.get("reward_lucci", 200)), 0)
			var title_v: String = str(qd.get("title", "Nhiệm vụ #%d" % qid))
			ctx.quest_log.accept_quest(qid, title_v, goal_v, reward_v, is_daily)
			if ctx.quest_log.quests.has(qid):
				var qref: Dictionary = ctx.quest_log.quests[qid]
				qref["progress"] = clampi(prog, 0, int(qref["goal"]))
				if is_schema_q or qd.has("quest_state"):
					var wire_state: int = int(qd.get("quest_state", 1))
					if bool(qd.get("claimed", false)) or wire_state >= 3:
						qref["state"] = UserQuestLog.STATE_CLAIMED
					elif wire_state == 2:
						qref["state"] = UserQuestLog.STATE_COMPLETED
					else:
						qref["state"] = UserQuestLog.STATE_ACTIVE
				else:
					qref["state"] = clampi(int(qd.get("state", UserQuestLog.STATE_ACTIVE)), UserQuestLog.STATE_ACTIVE, UserQuestLog.STATE_CLAIMED)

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
	acc["preferred_character_id"] = ctx.selected_character_id
	acc["preferred_map"] = ctx.selected_map_name
	acc["preferred_mode"] = ctx.selected_game_mode
	acc["ai_battle_tier"] = ctx.ai_battle_tier
	acc["pve_difficulty"] = ctx.pve_difficulty
	if ctx.profile_mgr != null:
		acc["level"] = ctx.profile_mgr.level
		acc["medal_tier"] = int(ctx.profile_mgr.level / 24)
		acc["profile"] = {
			"level": ctx.profile_mgr.level,
			"exp": ctx.profile_mgr.exp,
			"wins": ctx.profile_mgr.wins,
			"losses": ctx.profile_mgr.losses,
			"draws": ctx.profile_mgr.draws,
			"equipped_title_id": ctx.profile_mgr.equipped_title_id,
			"status_message": ctx.profile_mgr.status_message,
		}
		var stats_d: Dictionary = (acc.get("stats", {}) as Dictionary).duplicate(true)
		stats_d["wins"] = ctx.profile_mgr.wins
		stats_d["losses"] = ctx.profile_mgr.losses
		stats_d["draws"] = ctx.profile_mgr.draws
		acc["stats"] = stats_d
	if ctx.item_inventory != null:
		acc["lucci"] = ctx.item_inventory.lucci_balance
		acc["currency"] = {
			"lucci": ctx.item_inventory.lucci_balance,
			"cash": ctx.item_inventory.cash_balance,
		}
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
				"item_name": ui.item_name,
				"category": ui.category,
				"quantity": ui.quantity,
				"equip_slot": ui.equip_slot,
				"remaining_days": ui.remaining_days,
				"equipped": ui.equipped,
				"locked": ui.locked,
			})
		acc["inventory"] = inv_out
		var prev_slots: Dictionary = acc.get("slots", {}) as Dictionary
		var extra_rows: int = int(prev_slots.get("extra_slot_rows", 0))
		acc["slots"] = {
			"inventory_slot_pages": maxi(1, int((ctx.item_inventory.max_bag_slots - 4 * extra_rows) / 8)),
			"extra_slot_rows": extra_rows,
		}
		acc["max_bag_slots"] = ctx.item_inventory.max_bag_slots
	if ctx.quest_log != null:
		var q_records: Array = []
		for qv in ctx.quest_log.quests.values():
			if qv is Dictionary:
				var qd: Dictionary = qv as Dictionary
				var st_log: int = int(qd.get("state", UserQuestLog.STATE_ACTIVE))
				var is_daily_q: bool = bool(qd.get("is_daily", true))
				q_records.append({
					"quest_id": int(qd.get("id", 0)),
					"log_1_to_6": [int(qd.get("progress", 0)), 0, 0, 0, 0, 0],
					"quest_type": 0 if is_daily_q else 1,
					"quest_state": 2 if st_log >= UserQuestLog.STATE_COMPLETED else 1,
					"claimed": st_log == UserQuestLog.STATE_CLAIMED,
					"title": str(qd.get("title", "Nhiệm vụ")),
					"goal": int(qd.get("goal", 1)),
					"reward_lucci": int(qd.get("reward_lucci", 200)),
					"is_daily": is_daily_q,
				})
		var prev_q: Variant = acc.get("quests", {})
		var prev_qd: Dictionary = prev_q as Dictionary if prev_q is Dictionary else {}
		acc["quests"] = {
			"records": q_records,
			"hud_quest_tracker_map_1": (prev_qd.get("hud_quest_tracker_map_1", []) as Array).duplicate(true),
			"hud_quest_tracker_map_2": (prev_qd.get("hud_quest_tracker_map_2", []) as Array).duplicate(true),
		}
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
	accounts[idx] = acc
	return true


func export_all_dict() -> Dictionary:
	return {
		"schema_version": schema_version,
		"schema_ref": "account_schema.json#1.0.0",
		"session": session.duplicate(true),
		"channels": channels.duplicate(true),
		"guilds": guilds.duplicate(true),
		"accounts": accounts.duplicate(true),
	}
