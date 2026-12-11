class_name AppContext
extends RefCounted

var input_man: InputMan = null
var sound_man: SoundManRenew = null
var window_man: WindowMan = null
var grid_man: GridMan = null
var game_item_man: GameItemMan = null
var effect_man: EffectMan = null
var dynamic_map_man: DynamicMapMan = null
var bomb_deco_man: BombDecoMan = null
var avatar_man: AvatarMan = null
var character_name_man: CharacterNameMan = null
var user_inventory_man: UserInventoryMan = null
var user_quest_man: UserQuestMan = null
var replay_man: ReplayMan = null
var net_sync_man: NetSyncMan = null
var udp_peer_man: UDPPeerMan = null
var permission_man: PermissionMan = null
var map_group: MapGroup = null
var item_inventory: ItemInventoryNew = null
var gachapon: GachaponSingleton = null
var avatar_context: AvatarContextGame = null
var lucci_display: LucciDisplay = null
var channel_cache: ChannelCache = null
var ladder_man: LadderManager = null
var map_select_dlg: MapSelectDialog = null
var lobby_strategy: LobbyStrategy = null
var quest_log: UserQuestLog = null
var guild_msg_mgr: GuildMessageManager = null
var couple_mgr: CoupleManager = null
var profile_mgr: ClientProfileMgr = null
var event_mgr: EventManager = null
var chat_cmd: ChatCommand = null
var mock_accounts: MockAccountStore = null

var tile_info_by_name: Dictionary = {}
var shop_catalog: Array[ShopItem] = []
var selected_map_name: String = "Patrit01"
var selected_game_mode: int = GameplayEnums.EGameMode.MODE_NORMAL
var selected_character_id: int = GameplayEnums.ECharacterId.CHAR_C00
var selected_character_id_p2: int = GameplayEnums.ECharacterId.CHAR_C01
var local_player_count: int = 1 # 1 = 1P (Single Player), 2 = 2P (Two Local Players on same keyboard)
var room_bot_count: int = 1
var room_slot_teams: Array[int] = [
	GameplayEnums.ETeamColor.TEAM_RED,
	GameplayEnums.ETeamColor.TEAM_BLUE,
	GameplayEnums.ETeamColor.TEAM_BLUE,
	GameplayEnums.ETeamColor.TEAM_BLUE,
	GameplayEnums.ETeamColor.TEAM_BLUE,
	GameplayEnums.ETeamColor.TEAM_BLUE,
	GameplayEnums.ETeamColor.TEAM_BLUE,
	GameplayEnums.ETeamColor.TEAM_BLUE,
]
var pve_difficulty: int = 1 # 1=Easy, 2=Normal, 3=Hard
var ai_battle_tier: int = 2 # 1..5
var ai_ally_count: int = 1 # 0..3 ally bots on Red team in AI Battle
var ai_enemy_count: int = 2 # 1..4 enemy bots on Blue team in AI Battle
var practice_dummy_enabled: bool = true
var player_name: String = "Player1"
var player2_name: String = "Player2"
var active_account_id: String = ""
var active_account_p2_id: String = ""
var active_account_role: String = "GUEST"
var active_guild_name: String = ""
var active_friends: Array[String] = []
var active_starter_belt: Array[Dictionary] = []
var active_starter_belt_p2: Array[Dictionary] = []
var active_p2_loadout: Dictionary = {}

var _pending_sounds: Array[int] = []


func _init() -> void:
	input_man = InputMan.new()
	sound_man = SoundManRenew.new()
	window_man = WindowMan.new()
	grid_man = GridMan.new(15, 13, TileGrid.TILE_SIZE)
	game_item_man = GameItemMan.new()
	effect_man = EffectMan.new()
	dynamic_map_man = DynamicMapMan.new()
	bomb_deco_man = BombDecoMan.new()
	avatar_man = AvatarMan.new()
	character_name_man = CharacterNameMan.new()
	user_inventory_man = UserInventoryMan.new()
	user_quest_man = UserQuestMan.new()
	replay_man = ReplayMan.new()
	net_sync_man = NetSyncMan.new()
	udp_peer_man = UDPPeerMan.new()
	permission_man = PermissionMan.new()
	map_group = MapGroup.new()
	item_inventory = ItemInventoryNew.new()
	gachapon = GachaponSingleton.new()
	avatar_context = AvatarContextGame.new(0, selected_character_id)
	lucci_display = LucciDisplay.new()
	lucci_display.set_lucci(item_inventory.lucci_balance, true)
	channel_cache = ChannelCache.new()
	channel_cache.upsert_channel(ChannelInfo.new(1, "Free Channel 1", ChannelInfo.TYPE_FREE, 12, 200))
	channel_cache.upsert_channel(ChannelInfo.new(2, "Ladder Channel 1", ChannelInfo.TYPE_LADDER, 8, 200))
	channel_cache.upsert_channel(ChannelInfo.new(3, "RPG Channel 1", ChannelInfo.TYPE_RPG, 5, 200))
	channel_cache.selected_channel_id = 1
	ladder_man = LadderManager.new()
	map_select_dlg = MapSelectDialog.new(MapSelectNormalStrategy.new())
	lobby_strategy = NormalLobbyStrategy.new()
	quest_log = UserQuestLog.new()
	quest_log.accept_quest(1, "Win 1 Match", 1, 250, true)
	quest_log.accept_quest(2, "Play 3 Matches", 3, 400, true)
	guild_msg_mgr = GuildMessageManager.new(100)
	guild_msg_mgr.set_notice("Welcome to Crazy Arcade Guild!")
	guild_msg_mgr.push_message("GuildMaster", "Good luck in Arena matches!", 0)
	couple_mgr = CoupleManager.new()
	profile_mgr = ClientProfileMgr.new(player_name)
	event_mgr = EventManager.new()
	chat_cmd = ChatCommand.new()
	mock_accounts = MockAccountStore.new()
	tile_info_by_name = {}
	_pending_sounds = []
	_register_default_character_names()
	_register_default_bomb_decos()
	_register_default_shop_catalog()


func _register_default_bomb_decos() -> void:
	if bomb_deco_man == null:
		return
	for deco_id in range(1, 40):
		bomb_deco_man.register_bomb_deco(deco_id)
	for exp_id in range(1, 5):
		bomb_deco_man.register_bomb_explosion(exp_id)


func _register_default_character_names() -> void:
	character_name_man.set_character_name(GameplayEnums.ECharacterId.CHAR_C00, "Dao")
	character_name_man.set_character_name(GameplayEnums.ECharacterId.CHAR_C01, "Bazzi")
	character_name_man.set_character_name(GameplayEnums.ECharacterId.CHAR_C02, "Dizni")
	character_name_man.set_character_name(GameplayEnums.ECharacterId.CHAR_C03, "Marid")
	character_name_man.set_character_name(GameplayEnums.ECharacterId.CHAR_C04, "Uni")
	character_name_man.set_character_name(GameplayEnums.ECharacterId.CHAR_C05, "Kephi")
	character_name_man.set_character_name(GameplayEnums.ECharacterId.CHAR_C06, "Ethi")
	character_name_man.set_character_name(GameplayEnums.ECharacterId.CHAR_C07, "Mos")


func _register_default_shop_catalog() -> void:
	shop_catalog = [
		# Pets (slot 10)
		ShopItem.new(101, 4001, "Rescue Puppy Pet", 1200, UserItem.CATEGORY_PET, ShopItem.CURRENCY_LUCCI, CosmeticRegistry.SLOT_PET, -1, 1),
		ShopItem.new(102, 4002, "Baby Dragon Pet", 1800, UserItem.CATEGORY_PET, ShopItem.CURRENCY_LUCCI, CosmeticRegistry.SLOT_PET, -1, 1),
		# AvatarDeco: Hats / Outfits / Glasses by character group (slots 1, 3, 4)
		ShopItem.new(103, 2001, "Mũ Thuyền Trưởng (Nhóm A02)", 700, UserItem.CATEGORY_AVATAR, ShopItem.CURRENCY_LUCCI, CosmeticRegistry.SLOT_HEAD, -1, 1),
		ShopItem.new(108, 2003, "Mũ Tốc Độ Tia Chớp (Nhóm A06)", 750, UserItem.CATEGORY_AVATAR, ShopItem.CURRENCY_LUCCI, CosmeticRegistry.SLOT_HEAD, -1, 1),
		ShopItem.new(109, 2005, "Mũ Giáp Đấu Sĩ (Nhóm A10)", 800, UserItem.CATEGORY_AVATAR, ShopItem.CURRENCY_LUCCI, CosmeticRegistry.SLOT_HEAD, -1, 1),
		ShopItem.new(110, 2007, "Vương Miện Hoàng Gia (Mọi NV)", 1100, UserItem.CATEGORY_AVATAR, ShopItem.CURRENCY_LUCCI, CosmeticRegistry.SLOT_HEAD, -1, 1),
		ShopItem.new(111, 2101, "Áo Choàng Hải Tặc (Nhóm A02)", 900, UserItem.CATEGORY_AVATAR, ShopItem.CURRENCY_LUCCI, CosmeticRegistry.SLOT_CLOTH, -1, 1),
		ShopItem.new(112, 2102, "Áo Đua Siêu Tốc (Nhóm A06)", 900, UserItem.CATEGORY_AVATAR, ShopItem.CURRENCY_LUCCI, CosmeticRegistry.SLOT_CLOTH, -1, 1),
		ShopItem.new(113, 2103, "Áo Giáp Săn Boss (Nhóm A10)", 950, UserItem.CATEGORY_AVATAR, ShopItem.CURRENCY_LUCCI, CosmeticRegistry.SLOT_CLOTH, -1, 1),
		ShopItem.new(114, 2201, "Kính Râm Ngôi Sao (Mọi NV)", 550, UserItem.CATEGORY_AVATAR, ShopItem.CURRENCY_LUCCI, CosmeticRegistry.SLOT_FACE, -1, 1),
		# CharDeco: Shared Wings & Auras (slots 2, 6)
		ShopItem.new(104, 2002, "Cánh Thiên Thần (Dùng chung)", 950, UserItem.CATEGORY_DECO, ShopItem.CURRENCY_LUCCI, CosmeticRegistry.SLOT_ACCESSORY, -1, 1),
		ShopItem.new(115, 5002, "Cánh Lửa Phượng Hoàng (Dùng chung)", 1350, UserItem.CATEGORY_DECO, ShopItem.CURRENCY_LUCCI, CosmeticRegistry.SLOT_ACCESSORY, -1, 1),
		ShopItem.new(105, 5001, "Hào Quang Ngôi Sao (Dùng chung)", 800, UserItem.CATEGORY_DECO, ShopItem.CURRENCY_LUCCI, CosmeticRegistry.SLOT_EFFECT, -1, 1),
		ShopItem.new(116, 5003, "Vòng Cầu Vồng Sắc Màu (Dùng chung)", 850, UserItem.CATEGORY_DECO, ShopItem.CURRENCY_LUCCI, CosmeticRegistry.SLOT_EFFECT, -1, 1),
		# GradeDeco & LadderDeco: Character Frames & Rank Flags (slots 7, 9)
		ShopItem.new(117, 6001, "Khung Hoàng Kim VIP", 1200, UserItem.CATEGORY_DECO, ShopItem.CURRENCY_LUCCI, CosmeticRegistry.SLOT_FRAME, -1, 1),
		ShopItem.new(118, 6002, "Khung Ngọc Bích Hải Dương", 1000, UserItem.CATEGORY_DECO, ShopItem.CURRENCY_LUCCI, CosmeticRegistry.SLOT_FRAME, -1, 1),
		ShopItem.new(119, 6003, "Khung Huyền Thoại Rực Lửa", 1400, UserItem.CATEGORY_DECO, ShopItem.CURRENCY_LUCCI, CosmeticRegistry.SLOT_FRAME, -1, 1),
		ShopItem.new(120, 6101, "Cờ Đấu Hạng Cao Thủ", 650, UserItem.CATEGORY_DECO, ShopItem.CURRENCY_LUCCI, CosmeticRegistry.SLOT_FLAG, -1, 1),
		# BombDeco: Water Balloon Skins (slot 8)
		ShopItem.new(121, 7001, "Bóng Nước Sao Vàng", 850, UserItem.CATEGORY_DECO, ShopItem.CURRENCY_LUCCI, CosmeticRegistry.SLOT_BOMB, -1, 1),
		ShopItem.new(122, 7002, "Bóng Nước Trái Tim Hồng", 900, UserItem.CATEGORY_DECO, ShopItem.CURRENCY_LUCCI, CosmeticRegistry.SLOT_BOMB, -1, 1),
		ShopItem.new(123, 7003, "Bóng Nước Đầu Lâu Hải Tặc", 950, UserItem.CATEGORY_DECO, ShopItem.CURRENCY_LUCCI, CosmeticRegistry.SLOT_BOMB, -1, 1),
		ShopItem.new(124, 7004, "Bóng Nước Rồng Lửa", 1250, UserItem.CATEGORY_DECO, ShopItem.CURRENCY_LUCCI, CosmeticRegistry.SLOT_BOMB, -1, 1),
		ShopItem.new(125, 7005, "Bóng Nước Pha Lê Băng", 1100, UserItem.CATEGORY_DECO, ShopItem.CURRENCY_LUCCI, CosmeticRegistry.SLOT_BOMB, -1, 1),
		# Consumables
		ShopItem.new(106, 1001, "Needle Pack (x5)", 300, UserItem.CATEGORY_CONSUME, ShopItem.CURRENCY_LUCCI, UserItem.SLOT_NONE, -1, 5),
		ShopItem.new(107, 1002, "Shield Pack (x3)", 450, UserItem.CATEGORY_CONSUME, ShopItem.CURRENCY_LUCCI, UserItem.SLOT_NONE, -1, 3),
	]
	shop_catalog[0].is_hot = true
	shop_catalog[1].is_new = true
	shop_catalog[18].is_hot = true
	shop_catalog[21].is_new = true
	shop_catalog[12].sale_percent = 20


func get_active_cosmetic_loadout(char_id_override: int = -1) -> Dictionary:
	var cid: int = char_id_override if char_id_override >= 0 else selected_character_id
	if avatar_context != null:
		if avatar_context.avatar_data != null:
			avatar_context.avatar_data.char_id = cid
		avatar_context.apply_from_inventory(item_inventory)
		return avatar_context.active_loadout
	return CosmeticRegistry.build_bomber_loadout(item_inventory, cid)


func get_p2_cosmetic_loadout() -> Dictionary:
	if not active_p2_loadout.is_empty():
		return active_p2_loadout
	return CosmeticRegistry.build_loadout_from_account_dict({}, selected_character_id_p2)


func set_player_name(p_name: String) -> void:
	var clean: String = p_name.strip_edges()
	if clean.is_empty():
		clean = "Player1"
	player_name = clean
	if profile_mgr != null:
		profile_mgr.player_nickname = clean


func set_player2_name(p_name: String) -> void:
	var clean: String = p_name.strip_edges()
	if clean.is_empty():
		clean = "Player2"
	player2_name = clean


func set_local_player_count(count: int) -> void:
	local_player_count = clampi(count, 1, 2)
	if local_player_count == 2 and room_bot_count == 1:
		# Default 2P PvP starts clean 1v1 (P1 vs P2, 0 bots) unless user adds more bots.
		room_bot_count = 0
	elif local_player_count == 1 and room_bot_count < 1:
		room_bot_count = 1


func is_two_player_mode() -> bool:
	return local_player_count == 2


func on_match_completed(result: int, exp_override: int = -1, lucci_override: int = -1) -> void:
	if profile_mgr != null:
		profile_mgr.record_match_result(result)
		var exp_gain: int = exp_override if exp_override >= 0 else (120 if result == GameplayEnums.EGameResult.RESULT_WIN else (45 if result == GameplayEnums.EGameResult.RESULT_DRAW else 40))
		profile_mgr.add_exp(exp_gain)
	var mult: float = event_mgr.get_total_lucci_multiplier() if event_mgr != null else 1.0
	var lucci_gain: int = lucci_override if lucci_override >= 0 else int(float(100 if result == GameplayEnums.EGameResult.RESULT_WIN else (50 if result == GameplayEnums.EGameResult.RESULT_DRAW else 30)) * mult)
	if item_inventory != null:
		item_inventory.lucci_balance += maxi(lucci_gain, 0)
		if lucci_display != null:
			lucci_display.set_lucci(item_inventory.lucci_balance, false)
	if quest_log != null:
		quest_log.advance_quest(2, 1)
		if result == GameplayEnums.EGameResult.RESULT_WIN:
			quest_log.advance_quest(1, 1)
	sync_active_account_snapshot()


func load_mock_accounts_dict(raw: Dictionary) -> int:
	if mock_accounts == null:
		mock_accounts = MockAccountStore.new()
	var count: int = mock_accounts.load_from_dict(raw)
	if count > 0:
		mock_accounts.seed_world_to_context(self)
	return count


func login_mock_account(id_or_nick: String, password: String = "", allow_empty_password: bool = false) -> Dictionary:
	sync_active_account_snapshot()
	var clean: String = id_or_nick.strip_edges()
	if mock_accounts != null and mock_accounts.find_account_index(clean) >= 0:
		var res: Dictionary = mock_accounts.authenticate(clean, password, allow_empty_password)
		if bool(res.get("ok", false)):
			mock_accounts.apply_account_to_context(self, res.get("account", {}) as Dictionary, false)
		return res
	active_account_id = ""
	active_account_role = "GUEST"
	active_starter_belt.clear()
	set_player_name(clean)
	return {"ok": true, "code": "guest", "error": "", "account": {}}


func select_mock_p2_account(id_or_nick: String) -> bool:
	var clean: String = id_or_nick.strip_edges()
	if mock_accounts != null:
		var acc: Dictionary = mock_accounts.find_account(clean)
		if not acc.is_empty() and not bool(acc.get("banned", false)):
			return mock_accounts.apply_account_to_context(self, acc, true)
	active_account_p2_id = ""
	active_starter_belt_p2.clear()
	set_player2_name(clean)
	return false


func sync_active_account_snapshot() -> void:
	if mock_accounts != null and not active_account_id.is_empty():
		mock_accounts.sync_context_back_to_account(self)


func emit_sound(sound_id: int) -> void:
	if sound_id < 0:
		return
	_pending_sounds.append(sound_id)
	sound_man.play_wave_id(sound_id)


func drain_sounds() -> Array[int]:
	var out: Array[int] = _pending_sounds.duplicate()
	_pending_sounds.clear()
	return out


func load_sound_table_dict(raw_table: Dictionary) -> int:
	var count: int = 0
	var has_sections: bool = raw_table.has("wave") or raw_table.has("mp3")
	if has_sections:
		var raw_wave: Variant = raw_table.get("wave", {})
		if raw_wave is Dictionary:
			for k in (raw_wave as Dictionary).keys():
				var val: Variant = (raw_wave as Dictionary)[k]
				if val is Dictionary:
					var path: String = str((val as Dictionary).get("path", ""))
					if not path.is_empty():
						sound_man.register_wave(int(str(k)), path)
						count += 1
		var raw_mp3: Variant = raw_table.get("mp3", {})
		if raw_mp3 is Dictionary:
			for k in (raw_mp3 as Dictionary).keys():
				var val: Variant = (raw_mp3 as Dictionary)[k]
				if val is Dictionary:
					var path: String = str((val as Dictionary).get("path", ""))
					if not path.is_empty():
						sound_man.register_mp3(int(str(k)), path)
						count += 1
		return count

	for k in raw_table.keys():
		var val: Variant = raw_table[k]
		if not (val is Dictionary):
			continue
		var entry: Dictionary = val as Dictionary
		var sid: int = int(str(k))
		var path: String = str(entry.get("path", ""))
		if not path.is_empty():
			sound_man.register_wave(sid, path)
			count += 1
	return count


func load_tile_info_xml(xml_text: String) -> int:
	tile_info_by_name.clear()
	var count: int = 0
	var regex := RegEx.new()
	regex.compile("Name=\"([^\"]+)\"\\s+Data=\"([0-9a-fA-F]+)\"")
	var matches: Array[RegExMatch] = regex.search_all(xml_text)
	for m: RegExMatch in matches:
		var tname: String = m.get_string(1)
		var hex_data: String = m.get_string(2)
		var decoded: Dictionary = TileGrid.decode_tile_info_hex(hex_data)
		if not decoded.is_empty():
			decoded["tile_name"] = tname
			tile_info_by_name[tname] = decoded
			count += 1
	return count


static func infer_tile_info_from_name(obj_name: String) -> Dictionary:
	var lower: String = obj_name.to_lower()
	if "_box/" in lower or "/box" in lower or "/block" in lower:
		return {
			"tile_name": obj_name,
			"tile_type": MapEnums.ETileType.TILE_BOX,
			"movable": false,
		}
	if "_passable" in lower or "_passble" in lower:
		return {
			"tile_name": obj_name,
			"tile_type": MapEnums.ETileType.TILE_PASSABLE,
			"movable": false,
		}
	if "_static/" in lower or "_event/" in lower:
		return {
			"tile_name": obj_name,
			"tile_type": MapEnums.ETileType.TILE_STATIC,
			"movable": false,
		}
	return {
		"tile_name": obj_name,
		"tile_type": MapEnums.ETileType.TILE_GROUND,
		"movable": false,
	}


func build_tile_info_by_id(id_to_name: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for raw_id in id_to_name.keys():
		var oid: int = int(raw_id)
		var obj_name: String = str(id_to_name[raw_id])
		if tile_info_by_name.has(obj_name):
			var info: Dictionary = (tile_info_by_name[obj_name] as Dictionary).duplicate()
			info["tile_name"] = obj_name
			out[oid] = info
		else:
			out[oid] = infer_tile_info_from_name(obj_name)
	return out


func dispose() -> void:
	if input_man != null:
		input_man.dispose()
	if sound_man != null:
		sound_man.stop_all()
	if window_man != null:
		window_man.dispose()
	if dynamic_map_man != null:
		dynamic_map_man.dispose()
	if effect_man != null:
		effect_man.dispose()
	if net_sync_man != null:
		net_sync_man.dispose()
	if udp_peer_man != null:
		udp_peer_man.dispose()
	_pending_sounds.clear()
