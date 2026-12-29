class_name AppContext
extends RefCounted

static var active_instance: AppContext = null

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
var user_pet_man: UserPetMan = null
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
var user_dynamic_info: UserDynamicInfo = null
var profile_mgr: ClientProfileMgr = null
var event_mgr: EventManager = null
var chat_cmd: ChatCommand = null
var mock_accounts: MockAccountStore = null
var manifest_indexer: ManifestAssetIndexer = null
var event_config: EventConfigManager = null

var tile_info_man: MapObjToTileInfo = null
var tile_info_by_name: Dictionary = {}
var shop_catalog: Array[ShopItem] = []
var shop_groups: Array[Dictionary] = []
const SOUND_TABLE_PATH: String = "res://Assets/fx/SoundTable/sound_table.json"
const TILE_INFO_XML_PATH: String = MapObjToTileInfo.DEFAULT_XML_PATH

var shop_catalog_loaded_from_json: bool = false
var item_master_loaded_from_json: bool = false
var sound_table_loaded_from_json: bool = false
var manifest_catalog_hydrated: bool = false
var manifest_audio_registered: bool = false
var manifest_waves_by_name: Dictionary = {}
var manifest_mp3s_by_name: Dictionary = {}
var _shop_item_by_item_id: Dictionary = {}
var _default_shop_item_by_item_id: Dictionary = {}
var _item_id_by_code: Dictionary = {}
var _item_id_by_master_id: Dictionary = {}
var _master_entry_by_id: Dictionary = {}
var _master_entry_by_code: Dictionary = {}
var _master_entry_by_sprite: Dictionary = {}
var _master_entry_by_item_id: Dictionary = {}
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
var ai_battle_season: int = AIBattleUtil.SEASON_GIRL_IDOL # 0..3 (Season 2 Girl Idols default)
var ai_ally_count: int = 1 # 0..3 ally bots on Red team in AI Battle
var ai_enemy_count: int = 2 # 1..4 enemy bots on Blue team in AI Battle
var ai_enemy_slot_enabled: Array[bool] = [true, true, false, false] # per-slot AI opponent flags for Prepare slots 4..7
var ai_enemy_slot_char_ids: Array[int] = [20, 21, 22, 23] # per-slot AI opponent NPC char_id (slots 4..7)
var ai_slot_levels: Array[int] = [2, 5, 5, 5, 2, 2, 2, 2] # slots 1..3 ally bots default to max tier 5; 4..7 enemies default to 2
var practice_dummy_enabled: bool = true
var practice_bot_levels: Array[int] = [1, 1, 1, 1, 1, 1, 1, 1]
var player_name: String = "Player1"
var player2_name: String = "Player2"
var active_account_id: String = ""
var active_account_p2_id: String = ""
var _p1_saved_account_id: String = ""
var _p1_saved_room_state: Dictionary = {}
var active_account_role: String = "GUEST"
var active_guild_name: String = ""
var active_friends: Array[String] = []
const ITEM_BOX_MAX_BLOCKS: int = 4
const ITEM_BOX_BLOCK_COST_LUCCI: int = 5000

var active_starter_belt: Array[Dictionary] = []
var active_starter_belt_p2: Array[Dictionary] = []
# Unlocked 2x2 corner expansion blocks (0..4 => 8, 12, 16, 20, 24 slots in Etc/ItemBox)
var item_box_unlocked_blocks: int = 0
var item_box_unlocked_blocks_p2: int = 0
var active_p2_loadout: Dictionary = {}
var ladder_show_enabled: bool = true
var emote_slots: Array[Dictionary] = [] # 8 slots: {"item_id": int, "text": String}

var _pending_sounds: Array[int] = []
var _pending_sound_paths: Array[String] = []
var _active_bgm_path: String = ""
var _pending_bgm_path: String = ""


func _init() -> void:
	active_instance = self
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
	user_pet_man = UserPetMan.new()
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
	quest_log.sync_to_quest_man(user_quest_man)
	guild_msg_mgr = GuildMessageManager.new(100)
	guild_msg_mgr.set_notice("Welcome to Crazy Arcade Guild!")
	guild_msg_mgr.push_message("GuildMaster", "Good luck in Arena matches!", 0)
	couple_mgr = CoupleManager.new()
	user_dynamic_info = UserDynamicInfo.new()
	user_dynamic_info.player_nickname = player_name
	profile_mgr = ClientProfileMgr.new(player_name, user_dynamic_info)
	event_mgr = EventManager.new()
	chat_cmd = ChatCommand.new()
	mock_accounts = MockAccountStore.new()
	tile_info_man = MapObjToTileInfo.new()
	tile_info_by_name = tile_info_man.tile_info_by_name
	_pending_sounds = []
	_register_default_character_names()
	_register_default_bomb_decos()
	_register_default_shop_catalog()
	register_default_sound_table()
	load_sound_table_file()
	ensure_emote_slots_size()


func _register_default_bomb_decos() -> void:
	if bomb_deco_man == null:
		return
	for deco_id in range(1, 40):
		bomb_deco_man.register_bomb_deco(deco_id)
	for exp_id in range(1, 5):
		bomb_deco_man.register_bomb_explosion(exp_id)


func _register_default_character_names() -> void:
	for cid: int in CharacterCatalog.get_all_char_ids():
		if cid >= 0 and cid <= 18:
			character_name_man.set_character_name(cid, CharacterCatalog.get_char_name_vn(cid))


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
		ShopItem.new(130, 6103, "Cờ Kèn Chào Mừng", 700, UserItem.CATEGORY_DECO, ShopItem.CURRENCY_LUCCI, CosmeticRegistry.SLOT_FLAG, -1, 1),
		# Slot Backgrounds (emote/Slot/*) & ID Frame Decorations (emote/IDDeco/*)
		ShopItem.new(126, 6201, "Hình Nền Bầu Trời Xanh", 900, UserItem.CATEGORY_DECO, ShopItem.CURRENCY_LUCCI, CosmeticRegistry.SLOT_SLOT_BG, -1, 1),
		ShopItem.new(127, 6202, "Hình Nền Lâu Đài Phép Thuật", 1150, UserItem.CATEGORY_DECO, ShopItem.CURRENCY_LUCCI, CosmeticRegistry.SLOT_SLOT_BG, -1, 1),
		ShopItem.new(128, 6301, "Trang Trí Tên Sao Xanh", 750, UserItem.CATEGORY_DECO, ShopItem.CURRENCY_LUCCI, CosmeticRegistry.SLOT_ID_DECO, -1, 1),
		ShopItem.new(129, 6302, "Trang Trí Tên Kim Cương", 950, UserItem.CATEGORY_DECO, ShopItem.CURRENCY_LUCCI, CosmeticRegistry.SLOT_ID_DECO, -1, 1),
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
	_default_shop_item_by_item_id.clear()
	for si_def: ShopItem in shop_catalog:
		if si_def != null:
			_default_shop_item_by_item_id[si_def.item_id] = si_def
			if not _shop_item_by_item_id.has(si_def.item_id):
				_shop_item_by_item_id[si_def.item_id] = si_def


func ensure_item_master_loaded() -> int:
	if item_master_loaded_from_json and not _master_entry_by_code.is_empty():
		return _master_entry_by_id.size()
	var group_path: String = "res://data/shop_group_item.json"
	var master_path: String = "res://data/item_master_table.json"
	if not FileAccess.file_exists(master_path):
		return _master_entry_by_id.size()
	var parsed_master: Variant = JSON.parse_string(FileAccess.get_file_as_string(master_path))
	if not (parsed_master is Dictionary):
		return _master_entry_by_id.size()
	if FileAccess.file_exists(group_path):
		var parsed_groups: Variant = JSON.parse_string(FileAccess.get_file_as_string(group_path))
		if parsed_groups is Dictionary:
			load_shop_data_dicts(parsed_groups as Dictionary, parsed_master as Dictionary)
			return _master_entry_by_id.size()
	_index_item_master_dict(parsed_master as Dictionary)
	return _master_entry_by_id.size()


func ensure_shop_catalog_loaded() -> int:
	if shop_catalog_loaded_from_json and item_master_loaded_from_json and not shop_groups.is_empty():
		return shop_catalog.size()
	var group_path: String = "res://data/shop_group_item.json"
	var master_path: String = "res://data/item_master_table.json"
	if not FileAccess.file_exists(group_path) or not FileAccess.file_exists(master_path):
		if FileAccess.file_exists(master_path):
			ensure_item_master_loaded()
		return shop_catalog.size()
	var parsed_groups: Variant = JSON.parse_string(FileAccess.get_file_as_string(group_path))
	var parsed_master: Variant = JSON.parse_string(FileAccess.get_file_as_string(master_path))
	if parsed_groups is Dictionary and parsed_master is Dictionary:
		return load_shop_data_dicts(parsed_groups as Dictionary, parsed_master as Dictionary)
	return shop_catalog.size()


func _index_item_master_dict(master_data: Dictionary) -> int:
	var raw_items: Variant = master_data.get("items", [])
	if not (raw_items is Array):
		return 0
	var by_id: Dictionary = {}
	var by_code: Dictionary = {}
	var by_sprite: Dictionary = {}
	var by_item_id: Dictionary = {}
	var count: int = 0
	for raw_entry in (raw_items as Array):
		if not (raw_entry is Dictionary):
			continue
		var entry: Dictionary = raw_entry as Dictionary
		var id_low: String = str(entry.get("id", "")).strip_edges().to_lower()
		var code_low: String = str(entry.get("item_code", "")).strip_edges().to_lower()
		var spr_low: String = str(entry.get("sprite", "")).strip_edges().to_lower()
		var in_shop: bool = (entry.get("in_shop_catalog", false) == true)
		var explicit_iid: int = int(entry.get("item_id", 0))
		if explicit_iid > 0 and not by_item_id.has(explicit_iid):
			by_item_id[explicit_iid] = entry
		if not id_low.is_empty():
			by_id[id_low] = entry
		if not code_low.is_empty():
			if not by_code.has(code_low):
				by_code[code_low] = entry
			else:
				var prev_c: Dictionary = by_code[code_low] as Dictionary
				if in_shop and prev_c.get("in_shop_catalog", false) != true:
					by_code[code_low] = entry
		if not spr_low.is_empty():
			if not by_sprite.has(spr_low):
				by_sprite[spr_low] = entry
			else:
				var prev_s: Dictionary = by_sprite[spr_low] as Dictionary
				var exact_code: bool = (code_low == spr_low)
				var prev_exact: bool = (str(prev_s.get("item_code", "")).strip_edges().to_lower() == spr_low)
				if exact_code and not prev_exact:
					by_sprite[spr_low] = entry
				elif exact_code == prev_exact and in_shop and prev_s.get("in_shop_catalog", false) != true:
					by_sprite[spr_low] = entry
		count += 1
	if count > 0:
		_master_entry_by_id = by_id
		_master_entry_by_code = by_code
		_master_entry_by_sprite = by_sprite
		if not by_item_id.is_empty():
			_master_entry_by_item_id = by_item_id
		item_master_loaded_from_json = true
	return count


func load_shop_data_dicts(group_data: Dictionary, master_data: Dictionary) -> int:
	shop_groups.clear()
	var raw_tabs: Variant = group_data.get("main_tabs", [])
	if raw_tabs is Array:
		for raw_t in (raw_tabs as Array):
			if raw_t is Dictionary:
				shop_groups.append((raw_t as Dictionary).duplicate(true))

	_index_item_master_dict(master_data)

	var raw_items: Variant = master_data.get("items", [])
	if not (raw_items is Array):
		return shop_catalog.size()

	var loaded: Array[ShopItem] = []
	var by_iid: Dictionary = {}
	var by_code: Dictionary = {}
	var by_mid: Dictionary = {}
	var master_by_iid: Dictionary = {}
	var next_shop_id: int = 1001
	var next_item_id: int = 10000

	for raw_entry in (raw_items as Array):
		if not (raw_entry is Dictionary):
			continue
		var entry: Dictionary = raw_entry as Dictionary
		if entry.get("in_shop_catalog", false) != true:
			continue

		var slot_type_str: String = str(entry.get("slot_type", ""))
		var item_code_str: String = str(entry.get("item_code", ""))
		var name_vn_str: String = str(entry.get("name_vn", item_code_str))
		var cur_str: String = str(entry.get("currency", "lucci")).to_lower()
		var currency_type: int = ShopItem.CURRENCY_CASH if cur_str == "cash" else ShopItem.CURRENCY_LUCCI
		var price_val: int = maxi(int(entry.get("price", 200)), 0)
		var charges_val: int = maxi(int(entry.get("charges", 1)), 1)
		var mapped: Array[int] = _map_master_slot_type(slot_type_str, item_code_str, entry)
		var cat: int = mapped[0]
		var eq_slot: int = mapped[1]

		var explicit_iid: int = int(entry.get("item_id", 0))
		var resolved_id: int = explicit_iid
		if resolved_id <= 0 or by_iid.has(resolved_id):
			while by_iid.has(next_item_id):
				next_item_id += 1
			resolved_id = next_item_id
			next_item_id += 1

		var si := ShopItem.new(next_shop_id, resolved_id, name_vn_str, price_val, cat, currency_type, eq_slot, -1, charges_val)
		next_shop_id += 1
		si.master_id = str(entry.get("id", ""))
		si.item_code = item_code_str
		si.tab_key = str(entry.get("tab", ""))
		si.sub_tab_key = str(entry.get("sub_tab", ""))
		si.slot_type = slot_type_str
		si.badge = str(entry.get("badge", "")).to_lower()
		si.is_new = (si.badge == "new")
		si.is_hot = (si.badge == "hot")
		si.sale_percent = clampi(int(entry.get("sale_percent", 0)), 0, 90)
		si.sprite_path = str(entry.get("sprite", ""))
		si.icon_png_path = str(entry.get("icon_png_path", ""))

		var attach: Variant = entry.get("attach_target", {})
		if attach is Dictionary:
			si.attach_position = str((attach as Dictionary).get("position", ""))

		var compat: Variant = entry.get("character_compatible", {})
		if compat is Dictionary:
			var cd: Dictionary = compat as Dictionary
			si.is_char_restricted = (cd.get("is_restricted", false) == true)
			var req_code: Variant = cd.get("required_char_code", null)
			si.required_char_code = str(req_code) if req_code != null else ""
			si.compat_rule = str(cd.get("rule", ""))
			var raw_cc: Variant = cd.get("compatible_chars", "ALL")
			if raw_cc is Array:
				for ch_code in (raw_cc as Array):
					si.compatible_chars.append(str(ch_code))

		# Card (The) items are passive privileges, not avatar cosmetics: registering a spec would draw them as a grade badge.
		if eq_slot >= 0 and eq_slot != CosmeticRegistry.SLOT_ADV_MOTION_BLUR and eq_slot != CosmeticRegistry.SLOT_CARD_PRIVILEGE:
			var bomb_deco_id: int = _parse_bomb_deco_id(item_code_str) if eq_slot == CosmeticRegistry.SLOT_BOMB else 0
			var blur_id: int = int(entry.get("blur_type", GOMotionBlur.get_blur_id_from_code(item_code_str))) if eq_slot == CosmeticRegistry.SLOT_MOTION_BLUR else GOMotionBlur.BLUR_NONE
			CosmeticRegistry.register_dynamic_spec(
				resolved_id,
				name_vn_str,
				cat,
				eq_slot,
				si.get_required_body_group(),
				si.sprite_path,
				bomb_deco_id,
				blur_id
			)

		by_iid[resolved_id] = si
		master_by_iid[resolved_id] = entry
		if not item_code_str.is_empty():
			by_code[item_code_str.to_lower()] = resolved_id
		if not si.master_id.is_empty():
			by_mid[si.master_id.to_lower()] = resolved_id
		loaded.append(si)

	if not loaded.is_empty():
		shop_catalog = loaded
		_shop_item_by_item_id = by_iid
		_item_id_by_code = by_code
		_item_id_by_master_id = by_mid
		for k_iid in master_by_iid.keys():
			_master_entry_by_item_id[k_iid] = master_by_iid[k_iid]
		shop_catalog_loaded_from_json = true
	sync_privileges_from_inventory()
	return shop_catalog.size()


func ensure_manifest_and_events_loaded() -> Dictionary:
	if manifest_indexer == null:
		manifest_indexer = ManifestAssetIndexer.new()
	if not manifest_indexer.loaded:
		manifest_indexer.load_all_manifests()
	if event_config == null:
		event_config = EventConfigManager.new()
	if not event_config.loaded:
		event_config.load_config()
	if not sound_table_loaded_from_json:
		load_sound_table_file()
	if not manifest_audio_registered:
		register_manifest_audio_catalog()
	return manifest_indexer.get_coverage_summary()


func get_manifest_coverage_summary() -> Dictionary:
	if manifest_indexer == null:
		return {}
	return manifest_indexer.get_coverage_summary()


func hydrate_manifest_catalog() -> int:
	if manifest_catalog_hydrated:
		return shop_catalog.size()
	ensure_manifest_and_events_loaded()
	if manifest_indexer == null or not manifest_indexer.loaded:
		return shop_catalog.size()
	var hydrated: Array[Dictionary] = CosmeticRegistry.hydrate_from_manifest(manifest_indexer)
	var next_shop_id: int = 50000
	for si_existing: ShopItem in shop_catalog:
		if si_existing != null and si_existing.shop_id >= next_shop_id:
			next_shop_id = si_existing.shop_id + 1
	var added: int = 0
	for rec: Dictionary in hydrated:
		var code_s: String = str(rec.get("item_code", ""))
		var code_low: String = code_s.to_lower()
		var code_stripped: String = code_low
		for arch_pfx: String in ["emote/", "charte/", "fx/", "fxasset/"]:
			if code_stripped.begins_with(arch_pfx):
				code_stripped = code_stripped.substr(arch_pfx.length())
				break
		if not code_low.is_empty() and (_item_id_by_code.has(code_low) or _item_id_by_code.has(code_stripped)):
			continue
		var iid: int = int(rec.get("item_id", 0))
		if iid <= 0 or _shop_item_by_item_id.has(iid):
			continue
		var cat: int = int(rec.get("category", UserItem.CATEGORY_DECO))
		var eq_slot: int = int(rec.get("equip_slot", UserItem.SLOT_NONE))
		var name_vn: String = str(rec.get("name", code_s))
		var price_val: int = maxi(100, int(rec.get("price", 400)))
		var si := ShopItem.new(next_shop_id, iid, name_vn, price_val, cat, ShopItem.CURRENCY_LUCCI, eq_slot, -1, 1)
		next_shop_id += 1
		si.master_id = "manifest_%d" % iid
		si.item_code = code_s
		si.tab_key = str(rec.get("tab_key", "deco"))
		si.sub_tab_key = str(rec.get("sub_tab_key", "manifest"))
		si.slot_type = str(rec.get("slot_type", "deco"))
		si.sprite_path = str(rec.get("sprite_path", ""))
		si.icon_png_path = str(rec.get("icon_png_path", ""))
		shop_catalog.append(si)
		_shop_item_by_item_id[iid] = si
		if not code_low.is_empty():
			_item_id_by_code[code_low] = iid
		added += 1
	manifest_catalog_hydrated = true
	return added


func register_manifest_audio_catalog() -> int:
	if manifest_audio_registered or manifest_indexer == null or not manifest_indexer.loaded:
		return manifest_waves_by_name.size() + manifest_mp3s_by_name.size()
	var count: int = 0
	var next_wave_id: int = 2000
	for w_path: String in manifest_indexer.audio_wave_entries:
		var stem: String = w_path.get_file().get_basename().to_lower()
		if not stem.is_empty() and not manifest_waves_by_name.has(stem):
			manifest_waves_by_name[stem] = w_path
		if sound_man != null:
			var reg_path: String = w_path.substr(3) if w_path.begins_with("fx/") else w_path
			sound_man.register_wave(next_wave_id, reg_path)
			next_wave_id += 1
		count += 1
	var next_mp3_id: int = 200
	for m_path: String in manifest_indexer.audio_mp3_entries:
		var m_stem: String = m_path.get_file().get_basename().to_lower()
		if not m_stem.is_empty() and not manifest_mp3s_by_name.has(m_stem):
			manifest_mp3s_by_name[m_stem] = m_path
		if sound_man != null:
			var reg_m: String = m_path.substr(3) if m_path.begins_with("fx/") else m_path
			sound_man.register_mp3(next_mp3_id, reg_m)
			next_mp3_id += 1
		count += 1
	manifest_audio_registered = true
	return count


func play_manifest_wave(name_or_path: String) -> bool:
	var clean: String = name_or_path.replace("\\", "/").strip_edges()
	if clean.is_empty():
		return false
	var stem: String = clean.get_file().get_basename().to_lower()
	if manifest_waves_by_name.has(stem):
		emit_sound_path(str(manifest_waves_by_name[stem]))
		return true
	emit_ui_sound(clean)
	return true


func play_manifest_bgm(name_or_path: String) -> bool:
	var clean: String = name_or_path.replace("\\", "/").strip_edges()
	if clean.is_empty():
		return false
	var stem: String = clean.get_file().get_basename().to_lower()
	if manifest_mp3s_by_name.has(stem):
		var resolved: String = str(manifest_mp3s_by_name[stem])
		var reg_m: String = resolved.substr(3) if resolved.begins_with("fx/") else resolved
		request_stage_bgm(reg_m)
		return true
	request_stage_bgm(clean)
	return true


static func _parse_bomb_deco_id(item_code_str: String) -> int:
	if item_code_str.begins_with("BombDeco/Bomb"):
		var num_str: String = item_code_str.substr(13)
		if num_str.is_valid_int():
			return int(num_str)
	return 0


static func _map_master_slot_type(slot_type_str: String, item_code_str: String, master_entry: Dictionary = {}) -> Array[int]:
	if item_code_str.to_lower() == "item/advmotionblur":
		return [UserItem.CATEGORY_CARD, CosmeticRegistry.SLOT_ADV_MOTION_BLUR]
	# Prefer canonical IDA GroupID + GroupSlot from item_master_table.json (0xE46040 / 0xE46340 / sub_8C0D40)
	if not master_entry.is_empty():
		var gid_v: Variant = master_entry.get("GroupID", null)
		var gslot_v: Variant = master_entry.get("GroupSlot", null)
		if gid_v != null and gslot_v != null:
			var gid: int = int(gid_v)
			var gslot: int = int(gslot_v)
			if gid == 5:
				match gslot:
					1: return [UserItem.CATEGORY_AVATAR, CosmeticRegistry.SLOT_EXPRESSION]
					2, 10, 12: return [UserItem.CATEGORY_AVATAR, CosmeticRegistry.SLOT_CLOTH]
					3: return [UserItem.CATEGORY_AVATAR, CosmeticRegistry.SLOT_BAG]
					4, 11: return [UserItem.CATEGORY_AVATAR, CosmeticRegistry.SLOT_WIG]
					5: return [UserItem.CATEGORY_AVATAR, CosmeticRegistry.SLOT_FACE]
					6: return [UserItem.CATEGORY_AVATAR, CosmeticRegistry.SLOT_HEAD]
			elif gid == 10:
				match gslot:
					0, 1: return [UserItem.CATEGORY_DECO, CosmeticRegistry.SLOT_HEAD]
					3: return [UserItem.CATEGORY_DECO, CosmeticRegistry.SLOT_BAG]
					4: return [UserItem.CATEGORY_DECO, CosmeticRegistry.SLOT_ACCESSORY]
					6: return [UserItem.CATEGORY_DECO, CosmeticRegistry.SLOT_EFFECT]
					8: return [UserItem.CATEGORY_DECO, CosmeticRegistry.SLOT_MOTION_BLUR]
					9: return [UserItem.CATEGORY_DECO, CosmeticRegistry.SLOT_BOMB]
					10: return [UserItem.CATEGORY_DECO, CosmeticRegistry.SLOT_POWERUP_1]
					11: return [UserItem.CATEGORY_DECO, CosmeticRegistry.SLOT_POWERUP_2]
			elif gid == 4:
				return [UserItem.CATEGORY_DECO, CosmeticRegistry.SLOT_EMOTE]
			elif gid == 9:
				match gslot:
					0, 4, 7, 9, 10: return [UserItem.CATEGORY_DECO, CosmeticRegistry.SLOT_SLOT_BG]
					15: return [UserItem.CATEGORY_DECO, CosmeticRegistry.SLOT_ID_DECO]
					16: return [UserItem.CATEGORY_DECO, CosmeticRegistry.SLOT_FRAME]
					17: return [UserItem.CATEGORY_DECO, CosmeticRegistry.SLOT_FLAG]
		elif gid_v != null:
			var gid_only: int = int(gid_v)
			if gid_only == 3:
				return [UserItem.CATEGORY_PET, CosmeticRegistry.SLOT_PET]
			elif gid_only == 7:
				return [UserItem.CATEGORY_CARD, CosmeticRegistry.SLOT_CARD_PRIVILEGE]
			elif gid_only == 8:
				return [UserItem.CATEGORY_CONSUME, UserItem.SLOT_NONE]
	if item_code_str.contains("ItemPet") or item_code_str.begins_with("Pet/"):
		return [UserItem.CATEGORY_PET, CosmeticRegistry.SLOT_PET]
	match slot_type_str:
		"bomb_skin":
			return [UserItem.CATEGORY_DECO, CosmeticRegistry.SLOT_BOMB]
		"face":
			return [UserItem.CATEGORY_AVATAR, CosmeticRegistry.SLOT_EXPRESSION]
		"hair", "hair_hat":
			return [UserItem.CATEGORY_AVATAR, CosmeticRegistry.SLOT_WIG]
		"hat":
			return [UserItem.CATEGORY_AVATAR, CosmeticRegistry.SLOT_HEAD]
		"glasses":
			return [UserItem.CATEGORY_AVATAR, CosmeticRegistry.SLOT_FACE]
		"upper", "set_21", "full_set":
			return [UserItem.CATEGORY_AVATAR, CosmeticRegistry.SLOT_CLOTH]
		"body_acc":
			return [UserItem.CATEGORY_AVATAR, CosmeticRegistry.SLOT_BAG]
		"wings":
			return [UserItem.CATEGORY_DECO, CosmeticRegistry.SLOT_ACCESSORY]
		"char_deco":
			return [UserItem.CATEGORY_DECO, CosmeticRegistry.SLOT_EFFECT]
		"slot_bg", "slot_deco", "slot_border", "fanfare", "slot_horn":
			return [UserItem.CATEGORY_DECO, CosmeticRegistry.SLOT_SLOT_BG]
		"slot_frame", "grade_deco":
			return [UserItem.CATEGORY_DECO, CosmeticRegistry.SLOT_FRAME]
		"id_deco":
			return [UserItem.CATEGORY_DECO, CosmeticRegistry.SLOT_ID_DECO]
		"slot_flag", "flag", "ladder_deco":
			return [UserItem.CATEGORY_DECO, CosmeticRegistry.SLOT_FLAG]
		"motion_blur":
			return [UserItem.CATEGORY_DECO, CosmeticRegistry.SLOT_MOTION_BLUR]
		"emotion", "emote":
			return [UserItem.CATEGORY_DECO, CosmeticRegistry.SLOT_EMOTE]
		"pet":
			return [UserItem.CATEGORY_PET, CosmeticRegistry.SLOT_PET]
		"privilege":
			return [UserItem.CATEGORY_CARD, CosmeticRegistry.SLOT_CARD_PRIVILEGE]
		"misc", "gacha_box", "event_box", "couple_ring":
			return [UserItem.CATEGORY_CARD, UserItem.SLOT_NONE]
		_:
			return [UserItem.CATEGORY_CONSUME, UserItem.SLOT_NONE]


func filter_shop_items(
	main_tab_key: String,
	sub_tab_def: Dictionary,
	query: String = "",
	char_id: int = -1,
	strict_body_group: bool = false
) -> Array[ShopItem]:
	var out: Array[ShopItem] = []
	var q: String = query.strip_edges().to_lower()
	var filter_mode: String = str(sub_tab_def.get("filter_mode", "sub_tabs"))
	var code_prefix: String = str(sub_tab_def.get("code_prefix", ""))
	var source_subs: Array[String] = []
	var raw_subs: Variant = sub_tab_def.get("source_sub_tabs", [])
	if raw_subs is Array:
		for s in (raw_subs as Array):
			source_subs.append(str(s))
	if source_subs.is_empty():
		var single_gid: String = str(sub_tab_def.get("shop_group_id", ""))
		if not single_gid.is_empty():
			source_subs.append(single_gid)

	for si: ShopItem in shop_catalog:
		if si == null:
			continue
		if not _matches_shop_tab(si, main_tab_key, filter_mode, source_subs, code_prefix):
			continue
		if char_id >= 0 and not si.is_compatible_with_char(char_id, strict_body_group):
			continue
		if not q.is_empty():
			var hay_name: String = si.item_name.to_lower()
			var hay_code: String = si.item_code.to_lower()
			var hay_id: String = si.master_id.to_lower()
			if not (q in hay_name or q in hay_code or q in hay_id):
				continue
		out.append(si)
	return out


static func _matches_shop_tab(
	si: ShopItem,
	main_tab_key: String,
	filter_mode: String,
	source_subs: Array[String],
	code_prefix: String
) -> bool:
	match filter_mode:
		"featured":
			return si.tab_key == "special" or not si.badge.is_empty()
		"newhot":
			return si.badge == "new" or si.badge == "hot"
		"event":
			return si.sub_tab_key == "special_event" or si.badge == "event"
		"tab_all":
			return si.tab_key == main_tab_key
		"code_prefix":
			return si.tab_key == main_tab_key and (code_prefix.is_empty() or si.item_code.begins_with(code_prefix))
		_:
			return si.tab_key == main_tab_key and (source_subs.is_empty() or source_subs.has(si.sub_tab_key))


func _legacy_item_code_candidates(item_id: int, category: int = -1, equip_slot: int = UserItem.SLOT_NONE, char_id_override: int = -1) -> Array[String]:
	var out: Array[String] = []
	if item_id == 1001:
		out.append("Item/Niddle")
		out.append("Item/ItemNiddle")
		return out
	if item_id == 1002:
		out.append("Item/Shield")
		out.append("Item/ItemShield")
		return out
	if item_id >= 4001 and item_id <= 4027:
		out.append("Item/ItemPet%03d" % (item_id - 4000))
		return out
	if item_id >= 6401 and item_id <= 6408:
		var cid_em: int = char_id_override if char_id_override >= 0 else selected_character_id
		var ccode_em: String = CharacterCatalog.get_char_code(cid_em)
		var em_idx: int = clampi(item_id - 6401, 0, 7)
		out.append("Icon/Emotion_%s%03dIcon" % [ccode_em, em_idx + 1])
		out.append("Character/%s_Emot%02d" % [ccode_em, em_idx])
		out.append("emote/Character/%s_Emot%02d" % [ccode_em, em_idx])
		return out
	# Guard 5001..5003 collision between Gachapon consumables (CATEGORY_CONSUME, SLOT_NONE)
	# and CosmeticRegistry CharDeco items (CATEGORY_DECO, SLOT_EFFECT/SLOT_ACCESSORY).
	if item_id >= 5001 and item_id <= 5003 and category == UserItem.CATEGORY_CONSUME and equip_slot < 0:
		return out
	var spec: Dictionary = CosmeticRegistry.get_spec(item_id)
	if not spec.is_empty():
		var cid: int = char_id_override if char_id_override >= 0 else selected_character_id
		var resolved_tpl: String = CosmeticRegistry.resolve_template_for_char(spec, cid)
		if not resolved_tpl.is_empty():
			out.append(resolved_tpl)
		var raw_tpl: String = str(spec.get("template", ""))
		if "{GROUP}" in raw_tpl:
			for grp: String in [CosmeticRegistry.GROUP_A02, CosmeticRegistry.GROUP_A06, CosmeticRegistry.GROUP_A10]:
				var cand_grp: String = raw_tpl.replace("{GROUP}", grp)
				if not out.has(cand_grp):
					out.append(cand_grp)
	return out


func _find_master_by_code_or_sprite(code_or_sprite: String) -> Dictionary:
	var key: String = code_or_sprite.replace("\\", "/").strip_edges().to_lower()
	if key.is_empty():
		return {}
	if _master_entry_by_code.has(key):
		return _master_entry_by_code[key] as Dictionary
	if _master_entry_by_sprite.has(key):
		return _master_entry_by_sprite[key] as Dictionary
	if _master_entry_by_id.has(key):
		return _master_entry_by_id[key] as Dictionary
	return {}


func get_master_item_entry(item_id: int, category: int = -1, equip_slot: int = UserItem.SLOT_NONE, hint_name: String = "") -> Dictionary:
	if not item_master_loaded_from_json:
		ensure_item_master_loaded()
	if item_id >= 5001 and item_id <= 5003 and category == UserItem.CATEGORY_CONSUME and equip_slot < 0:
		return {}
	if _master_entry_by_item_id.has(item_id):
		return _master_entry_by_item_id[item_id] as Dictionary
	var si: ShopItem = _shop_item_by_item_id.get(item_id, null) as ShopItem
	if si != null:
		if not si.master_id.is_empty():
			var hit_mid: Dictionary = _find_master_by_code_or_sprite(si.master_id)
			if not hit_mid.is_empty():
				return hit_mid
		if not si.item_code.is_empty():
			var hit_code: Dictionary = _find_master_by_code_or_sprite(si.item_code)
			if not hit_code.is_empty():
				return hit_code
		if not si.sprite_path.is_empty():
			var hit_spr: Dictionary = _find_master_by_code_or_sprite(si.sprite_path)
			if not hit_spr.is_empty():
				return hit_spr
	for cand_code: String in _legacy_item_code_candidates(item_id, category, equip_slot):
		var hit_leg: Dictionary = _find_master_by_code_or_sprite(cand_code)
		if not hit_leg.is_empty():
			return hit_leg
	if not hint_name.is_empty():
		var hit_hint: Dictionary = _find_master_by_code_or_sprite(hint_name)
		if not hit_hint.is_empty():
			return hit_hint
	if item_id > 0 and item_id < 1000 and (category == UserItem.CATEGORY_CONSUME or (category < 0 and equip_slot < 0)):
		var pickup_tpl: String = ActiveItemMan.get_item_pickup_template(item_id)
		if not pickup_tpl.is_empty():
			var hit_pickup: Dictionary = _find_master_by_code_or_sprite(pickup_tpl)
			if not hit_pickup.is_empty():
				return hit_pickup
	return {}


func get_master_item_for_user_item(ui: UserItem) -> Dictionary:
	if ui == null:
		return {}
	return get_master_item_entry(ui.item_id, ui.category, ui.equip_slot, ui.item_name)


func resolve_item_name_by_id(item_id: int, fallback_name: String = "", category: int = -1, equip_slot: int = UserItem.SLOT_NONE) -> String:
	var master: Dictionary = get_master_item_entry(item_id, category, equip_slot, fallback_name)
	if not master.is_empty():
		var vn: String = str(master.get("name_vn", "")).strip_edges()
		if not vn.is_empty():
			return vn
	var si: ShopItem = get_shop_item_for_inventory_id(item_id)
	if si != null and not si.item_name.is_empty():
		if not (item_id >= 5001 and item_id <= 5003 and category == UserItem.CATEGORY_CONSUME and equip_slot < 0):
			return si.item_name
	if not fallback_name.is_empty():
		return fallback_name
	var spec: Dictionary = CosmeticRegistry.get_spec(item_id)
	if not spec.is_empty():
		var spec_vn: String = str(spec.get("name_vn", "")).strip_edges()
		if not spec_vn.is_empty():
			return spec_vn
	return "Vật phẩm #%d" % item_id


func resolve_item_display_name(ui: UserItem) -> String:
	if ui == null:
		return ""
	return resolve_item_name_by_id(ui.item_id, ui.item_name, ui.category, ui.equip_slot)


func _prefer_manifest_icon(raw_path: String) -> String:
	if raw_path.is_empty() or "/Icon/" in raw_path or raw_path.begins_with("Icon/"):
		return raw_path
	if manifest_indexer == null or not manifest_indexer.loaded:
		ensure_manifest_and_events_loaded()
	if manifest_indexer != null and manifest_indexer.loaded:
		var icon_hit: String = manifest_indexer.find_icon_for_stem(raw_path)
		if not icon_hit.is_empty():
			return icon_hit
	return raw_path


func resolve_item_icon_path_by_id(item_id: int, category: int = -1, equip_slot: int = UserItem.SLOT_NONE, hint_name: String = "") -> String:
	var master: Dictionary = get_master_item_entry(item_id, category, equip_slot, hint_name)
	if not master.is_empty():
		var ip: String = str(master.get("icon_png_path", "")).strip_edges()
		if not ip.is_empty():
			return _prefer_manifest_icon(ip)
		var ic: String = str(master.get("icon", "")).strip_edges()
		if not ic.is_empty():
			return _prefer_manifest_icon(ic)
		var sp: String = str(master.get("sprite", "")).strip_edges()
		if not sp.is_empty():
			return _prefer_manifest_icon(sp)
	var si: ShopItem = get_shop_item_for_inventory_id(item_id)
	if si != null:
		if not si.icon_png_path.is_empty():
			return _prefer_manifest_icon(si.icon_png_path)
		if not si.sprite_path.is_empty():
			return _prefer_manifest_icon(si.sprite_path)
	var spec: Dictionary = CosmeticRegistry.get_spec(item_id)
	if not spec.is_empty():
		return _prefer_manifest_icon(CosmeticRegistry.resolve_template_for_char(spec, selected_character_id))
	return ""


func resolve_item_icon_path(ui: UserItem) -> String:
	if ui == null:
		return ""
	return resolve_item_icon_path_by_id(ui.item_id, ui.category, ui.equip_slot, ui.item_name)


func resolve_item_description_text(ui: UserItem) -> String:
	if ui == null:
		return ""
	var master: Dictionary = get_master_item_for_user_item(ui)
	if not master.is_empty():
		for k: String in ["desc_vn", "description_vn", "description", "desc", "tooltip"]:
			var d: String = str(master.get(k, "")).strip_edges()
			if not d.is_empty():
				return d
	var slot_lbl: String = CosmeticRegistry.get_slot_vn_label(ui.equip_slot) if ui.equip_slot >= 0 else "Tiêu hao"
	var spec: Dictionary = CosmeticRegistry.get_spec(ui.item_id)
	if not spec.is_empty():
		var bg: String = str(spec.get("body_group", ""))
		if bg == CosmeticRegistry.GROUP_A02 or bg == CosmeticRegistry.GROUP_A06 or bg == CosmeticRegistry.GROUP_A10:
			return "Trang bị %s (%s)." % [slot_lbl, CosmeticRegistry.get_group_vn_label(bg)]
		var p_txt: String = str(spec.get("preset_text", ""))
		if not p_txt.is_empty():
			return "Biểu cảm nhân vật • Câu nhanh: \"%s\"" % p_txt
	return "Loại: %s" % slot_lbl


func ensure_emote_slots_size() -> void:
	while emote_slots.size() < 8:
		emote_slots.append({"item_id": 0, "text": ""})
	if emote_slots.size() > 8:
		emote_slots.resize(8)


func get_emote_slot(slot_idx: int) -> Dictionary:
	ensure_emote_slots_size()
	if slot_idx < 0 or slot_idx >= 8:
		return {"item_id": 0, "text": ""}
	return emote_slots[slot_idx]


func set_emote_slot(slot_idx: int, item_id: int, preset_text: String = "") -> bool:
	ensure_emote_slots_size()
	if slot_idx < 0 or slot_idx >= 8:
		return false
	if slot_idx == 7 and (couple_mgr == null or not couple_mgr.is_coupled()):
		return false
	if item_id <= 0:
		emote_slots[slot_idx] = {"item_id": 0, "text": ""}
		return true
	var txt: String = preset_text.strip_edges()
	if txt.is_empty():
		txt = CosmeticRegistry.get_emote_preset_text(item_id)
	emote_slots[slot_idx] = {"item_id": item_id, "text": txt}
	return true


func get_shop_item_for_inventory_id(item_id: int) -> ShopItem:
	var direct: ShopItem = _shop_item_by_item_id.get(item_id, null) as ShopItem
	if direct != null:
		return direct
	for cand_code: String in _legacy_item_code_candidates(item_id):
		var key_low: String = cand_code.to_lower()
		if _item_id_by_code.has(key_low):
			var mapped_iid: int = int(_item_id_by_code[key_low])
			var mapped_si: ShopItem = _shop_item_by_item_id.get(mapped_iid, null) as ShopItem
			if mapped_si != null:
				return mapped_si
	return _default_shop_item_by_item_id.get(item_id, null) as ShopItem


func get_item_code_for_inventory_id(item_id: int) -> String:
	var master: Dictionary = get_master_item_entry(item_id)
	if not master.is_empty():
		var mc: String = str(master.get("item_code", "")).strip_edges()
		if not mc.is_empty():
			return mc
	var si: ShopItem = get_shop_item_for_inventory_id(item_id)
	return si.item_code if si != null else ""


func has_inventory_item_prefix(code_or_master_prefix: String, require_equipped: bool = false) -> bool:
	if item_inventory == null or code_or_master_prefix.is_empty():
		return false
	var low_pref: String = code_or_master_prefix.to_lower()
	for it: UserItem in item_inventory.items:
		if it == null or it.is_expired() or it.quantity <= 0:
			continue
		if require_equipped and not it.equipped:
			continue
		var master: Dictionary = get_master_item_for_user_item(it)
		if not master.is_empty():
			if str(master.get("item_code", "")).to_lower().begins_with(low_pref) or str(master.get("sprite", "")).to_lower().begins_with(low_pref) or str(master.get("id", "")).to_lower().begins_with(low_pref):
				return true
		var si: ShopItem = get_shop_item_for_inventory_id(it.item_id)
		if si != null:
			if si.item_code.to_lower().begins_with(low_pref) or si.sprite_path.to_lower().begins_with(low_pref) or si.master_id.to_lower().begins_with(low_pref):
				return true
		if low_pref in it.item_name.to_lower():
			return true
	return false


func has_privilege(item_code_or_prefix: String) -> bool:
	return has_inventory_item_prefix(item_code_or_prefix)


func can_buy_purple_item(si: ShopItem) -> bool:
	if si == null:
		return false
	if not (si.badge == "purple" or si.badge == "pink"):
		return true
	sync_privileges_from_inventory()
	return permission_man != null and permission_man.has_flag(PermissionMan.PERM_PINK_TICKET)


func sync_privileges_from_inventory() -> int:
	if permission_man == null:
		return 0
	permission_man.clear_permissions()
	if has_privilege("Item/RoomTicket") or has_privilege("Item/HordeTicket") or has_privilege("Item/ImperialTicketIcon"):
		permission_man.grant_flag(PermissionMan.PERM_ROOM_TICKET)
	if has_privilege("Item/SuperChief"):
		permission_man.grant_flag(PermissionMan.PERM_SUPER_CHIEF)
	if has_privilege("Item/BanReflex"):
		permission_man.grant_flag(PermissionMan.PERM_BAN_REFLEX)
	if has_privilege("Item/DoubleLucci"):
		permission_man.grant_flag(PermissionMan.PERM_DOUBLE_LUCCI)
	if has_privilege("Item/DoubleExp"):
		permission_man.grant_flag(PermissionMan.PERM_DOUBLE_EXP)
	if has_privilege("Item/Premium") or has_privilege("Item/Premiun_item"):
		permission_man.grant_flag(PermissionMan.PERM_PREMIUM)
	if has_inventory_item_prefix("Item/AdvMotionBlur", true):
		permission_man.grant_flag(PermissionMan.PERM_ADV_MOTION_BLUR)
	if has_privilege("Item/NiddlePlus") or has_privilege("Item/ItemNiddleplus"):
		permission_man.grant_flag(PermissionMan.PERM_NIDDLE_PLUS)
	if has_privilege("Item/ResurrectionTicket"):
		permission_man.grant_flag(PermissionMan.PERM_RESURRECTION_TICKET)
	if has_privilege("Item/RescueCoinPlus"):
		permission_man.grant_flag(PermissionMan.PERM_RESCUE_COIN_PLUS)
	if has_privilege("Item/UserTitle"):
		permission_man.grant_flag(PermissionMan.PERM_USER_TITLE)
	if has_privilege("Item/ItemAvatarCoupon"):
		permission_man.grant_flag(PermissionMan.PERM_AVATAR_COUPON)
	if has_privilege("Item/ItemPinkTicket"):
		permission_man.grant_flag(PermissionMan.PERM_PINK_TICKET)
	return permission_man.permission_mask


func get_privilege_summary() -> Dictionary:
	sync_privileges_from_inventory()
	var dbl_lucci: bool = permission_man != null and permission_man.has_flag(PermissionMan.PERM_DOUBLE_LUCCI)
	var dbl_exp: bool = permission_man != null and permission_man.has_flag(PermissionMan.PERM_DOUBLE_EXP)
	var prem: bool = permission_man != null and permission_man.has_flag(PermissionMan.PERM_PREMIUM)
	var clover_lucci: bool = has_privilege("Item/CloverLucci") or has_privilege("Item/ItemClover")
	var adv_mb: bool = permission_man != null and permission_man.has_flag(PermissionMan.PERM_ADV_MOTION_BLUR)
	var niddle_plus: bool = permission_man != null and permission_man.has_flag(PermissionMan.PERM_NIDDLE_PLUS)
	var res_ticket: bool = permission_man != null and permission_man.has_flag(PermissionMan.PERM_RESURRECTION_TICKET)
	var rescue_plus: bool = permission_man != null and permission_man.has_flag(PermissionMan.PERM_RESCUE_COIN_PLUS)
	var room_tkt: bool = permission_man != null and permission_man.has_flag(PermissionMan.PERM_ROOM_TICKET)
	var sup_chief: bool = permission_man != null and permission_man.has_flag(PermissionMan.PERM_SUPER_CHIEF)
	var ban_ref: bool = permission_man != null and permission_man.has_flag(PermissionMan.PERM_BAN_REFLEX)
	var u_title: bool = permission_man != null and permission_man.has_flag(PermissionMan.PERM_USER_TITLE)
	var av_coupon: bool = permission_man != null and permission_man.has_flag(PermissionMan.PERM_AVATAR_COUPON)
	var pink_tkt: bool = permission_man != null and permission_man.has_flag(PermissionMan.PERM_PINK_TICKET)

	var lucci_mult: float = 1.0
	if dbl_lucci:
		lucci_mult *= 2.0
	if prem:
		lucci_mult *= 2.0
	if clover_lucci:
		lucci_mult *= 1.2

	var exp_mult: float = 1.0
	if dbl_exp:
		exp_mult *= 2.0
	if prem:
		exp_mult *= 2.0

	var tags: Array[String] = []
	if permission_man != null:
		tags = permission_man.get_active_labels()
	if clover_lucci and not tags.has("Cỏ may mắn +20%"):
		tags.append("Cỏ may mắn +20%")

	return {
		"double_lucci": dbl_lucci,
		"double_exp": dbl_exp,
		"premium": prem,
		"clover_lucci": clover_lucci,
		"adv_motion_blur": adv_mb,
		"niddle_plus": niddle_plus,
		"resurrection_ticket": res_ticket,
		"rescue_coin_plus": rescue_plus,
		"room_ticket": room_tkt,
		"super_chief": sup_chief,
		"ban_reflex": ban_ref,
		"user_title": u_title,
		"avatar_coupon": av_coupon,
		"pink_ticket": pink_tkt,
		"lucci_mult": lucci_mult,
		"exp_mult": exp_mult,
		"tags": tags,
	}


func resolve_inventory_consumable_code(ui: UserItem) -> int:
	if ui == null or ui.is_expired() or ui.quantity <= 0:
		return -1
	if ui.item_id == 1001:
		return AssetEnums.EItemCode.ITEM_NIDDLE
	if ui.item_id == 1002:
		return AssetEnums.EItemCode.ITEM_SHIELD
	if ui.category != UserItem.CATEGORY_CONSUME:
		return -1
	var si: ShopItem = get_shop_item_for_inventory_id(ui.item_id)
	var candidates: Array[String] = []
	if si != null:
		if si.slot_type == "privilege" or si.slot_type == "misc" or si.slot_type == "couple_ring":
			return -1
		if not si.item_code.is_empty():
			candidates.append(si.item_code)
		if not si.sprite_path.is_empty():
			candidates.append(si.sprite_path)
	if not ui.item_name.is_empty():
		candidates.append(ui.item_name)
	for cand: String in candidates:
		var resolved: int = ActiveItemMan.resolve_code_from_string(cand)
		if resolved > 0 and ActiveItemMan.is_active_usable_item(resolved):
			return resolved
	return -1


func build_effective_starter_belt_for_slot(slot: int = 0) -> Array[Dictionary]:
	if slot == 1:
		return active_starter_belt_p2.duplicate(true)
	if slot != 0:
		return []
	var merged: Array[Dictionary] = []
	var code_index: Dictionary = {}
	for entry: Dictionary in active_starter_belt:
		var ec: int = int(entry.get("item_code", 0))
		var cnt: int = maxi(int(entry.get("count", 1)), 1)
		if ec > 0:
			code_index[ec] = merged.size()
			merged.append({"item_code": ec, "count": cnt, "source": "starter"})

	var privs: Dictionary = get_privilege_summary()
	if bool(privs.get("niddle_plus", false)):
		var nc: int = AssetEnums.EItemCode.ITEM_ITEM_NIDDLEPLUS
		if code_index.has(nc):
			var idx: int = int(code_index[nc])
			merged[idx]["count"] = mini(int(merged[idx]["count"]) + 2, 99)
		else:
			code_index[nc] = merged.size()
			merged.append({"item_code": nc, "count": 2, "source": "privilege"})
	if bool(privs.get("resurrection_ticket", false)):
		var rc: int = AssetEnums.EItemCode.ITEM_RESURRECTION_ITEM
		if not code_index.has(rc):
			code_index[rc] = merged.size()
			merged.append({"item_code": rc, "count": 1, "source": "privilege"})
	if bool(privs.get("rescue_coin_plus", false)):
		var rcc: int = AssetEnums.EItemCode.ITEM_ITEM_RESCUE_COIN
		if not code_index.has(rcc):
			code_index[rcc] = merged.size()
			merged.append({"item_code": rcc, "count": 1, "source": "privilege"})
	if bool(privs.get("premium", false)):
		var sc: int = AssetEnums.EItemCode.ITEM_SHIELD
		if not code_index.has(sc):
			code_index[sc] = merged.size()
			merged.append({"item_code": sc, "count": 1, "source": "privilege"})

	if item_inventory != null:
		for ui: UserItem in item_inventory.items:
			if ui == null or ui.is_expired() or ui.quantity <= 0 or ui.category != UserItem.CATEGORY_CONSUME:
				continue
			var ec2: int = resolve_inventory_consumable_code(ui)
			if ec2 <= 0:
				continue
			var grant_cnt: int = clampi(ui.quantity, 1, 5)
			if code_index.has(ec2):
				var idx2: int = int(code_index[ec2])
				if str(merged[idx2].get("source", "")) != "inventory":
					merged[idx2]["count"] = mini(int(merged[idx2]["count"]) + grant_cnt, 99)
			elif merged.size() < get_item_box_max_slots(0):
				code_index[ec2] = merged.size()
				merged.append({"item_code": ec2, "count": grant_cnt, "source": "inventory"})
	return merged


func get_item_box_unlocked_blocks(player_slot: int = 0) -> int:
	return clampi(item_box_unlocked_blocks_p2 if player_slot == 1 else item_box_unlocked_blocks, 0, ITEM_BOX_MAX_BLOCKS)


func get_item_box_max_slots(player_slot: int = 0) -> int:
	return 8 + get_item_box_unlocked_blocks(player_slot) * 4


func buy_item_box_block(player_slot: int = 0) -> bool:
	var cur: int = get_item_box_unlocked_blocks(player_slot)
	if cur >= ITEM_BOX_MAX_BLOCKS:
		return false
	if item_inventory == null or item_inventory.lucci_balance < ITEM_BOX_BLOCK_COST_LUCCI:
		return false
	item_inventory.lucci_balance -= ITEM_BOX_BLOCK_COST_LUCCI
	if lucci_display != null:
		lucci_display.set_lucci(item_inventory.lucci_balance, false)
	if player_slot == 1:
		item_box_unlocked_blocks_p2 = cur + 1
	else:
		item_box_unlocked_blocks = cur + 1
	return true


func get_active_cosmetic_loadout(char_id_override: int = -1) -> Dictionary:
	var cid: int = char_id_override if char_id_override >= 0 else selected_character_id
	var out: Dictionary
	if avatar_context != null:
		if avatar_context.avatar_data != null:
			avatar_context.avatar_data.char_id = cid
		avatar_context.apply_from_inventory(item_inventory)
		out = avatar_context.active_loadout
	else:
		out = CosmeticRegistry.build_bomber_loadout(item_inventory, cid)
	if has_inventory_item_prefix("Item/AdvMotionBlur", true):
		out["adv_motion_blur"] = true
	out["ladder_show"] = ladder_show_enabled
	ensure_emote_slots_size()
	out["emote_slots"] = emote_slots.duplicate(true)
	return out


func get_p2_cosmetic_loadout() -> Dictionary:
	if not active_p2_loadout.is_empty():
		return active_p2_loadout
	return CosmeticRegistry.build_loadout_from_account_dict({}, selected_character_id_p2)


func set_player_name(p_name: String) -> void:
	var clean: String = p_name.strip_edges()
	if clean.is_empty():
		clean = "Player1"
	player_name = clean
	if user_dynamic_info != null:
		user_dynamic_info.player_nickname = clean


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


func _ensure_ai_enemy_slot_arrays() -> void:
	while ai_enemy_slot_enabled.size() < 4:
		ai_enemy_slot_enabled.append(false)
	while ai_enemy_slot_char_ids.size() < 4:
		var idx: int = ai_enemy_slot_char_ids.size()
		ai_enemy_slot_char_ids.append(CharacterCatalog.CHAR_N01 + (idx % 4))


func get_active_ai_enemy_indices() -> Array[int]:
	_ensure_ai_enemy_slot_arrays()
	var active: Array[int] = []
	for i: int in range(4):
		if ai_enemy_slot_enabled[i]:
			active.append(i)
	if active.is_empty():
		ai_enemy_slot_enabled[0] = true
		active.append(0)
	return active


func get_active_ai_enemy_count() -> int:
	return get_active_ai_enemy_indices().size()


func sync_ai_enemy_slots_from_count() -> void:
	_ensure_ai_enemy_slot_arrays()
	var target: int = clampi(ai_enemy_count, 1, 4)
	var cur_active: int = 0
	for i: int in range(4):
		if ai_enemy_slot_enabled[i]:
			cur_active += 1
	if cur_active == target:
		return
	if cur_active < target:
		for i: int in range(4):
			if not ai_enemy_slot_enabled[i]:
				ai_enemy_slot_enabled[i] = true
				cur_active += 1
				if cur_active >= target:
					break
	else:
		for i: int in range(3, -1, -1):
			if ai_enemy_slot_enabled[i]:
				ai_enemy_slot_enabled[i] = false
				cur_active -= 1
				if cur_active <= target:
					break
	ai_enemy_count = get_active_ai_enemy_count()


func set_ai_enemy_slot_enabled(enemy_idx: int, enabled: bool) -> bool:
	_ensure_ai_enemy_slot_arrays()
	if enemy_idx < 0 or enemy_idx >= 4:
		return false
	if not enabled:
		var other_active: int = 0
		for i: int in range(4):
			if i != enemy_idx and ai_enemy_slot_enabled[i]:
				other_active += 1
		if other_active <= 0:
			return false
	ai_enemy_slot_enabled[enemy_idx] = enabled
	ai_enemy_count = get_active_ai_enemy_count()
	return true


func get_ai_enemy_char_id(enemy_idx: int) -> int:
	_ensure_ai_enemy_slot_arrays()
	var safe_i: int = clampi(enemy_idx, 0, 3)
	var cid: int = int(ai_enemy_slot_char_ids[safe_i])
	if not AIBattleUtil.is_selectable_ai_battle_npc(cid):
		cid = CharacterCatalog.CHAR_N01 + (safe_i % 4)
		ai_enemy_slot_char_ids[safe_i] = cid
	return cid


func set_ai_enemy_char_id(enemy_idx: int, char_id: int) -> bool:
	_ensure_ai_enemy_slot_arrays()
	if enemy_idx < 0 or enemy_idx >= 4:
		return false
	if not AIBattleUtil.is_selectable_ai_battle_npc(char_id):
		return false
	ai_enemy_slot_char_ids[enemy_idx] = char_id
	return true


func on_match_completed(result: int, exp_override: int = -1, lucci_override: int = -1) -> void:
	var privs: Dictionary = get_privilege_summary()
	if user_dynamic_info != null:
		user_dynamic_info.record_match_result(result)
		var raw_exp: int = 120 if result == GameplayEnums.EGameResult.RESULT_WIN else (45 if result == GameplayEnums.EGameResult.RESULT_DRAW else 40)
		var exp_gain: int = exp_override if exp_override >= 0 else int(round(float(raw_exp) * float(privs.get("exp_mult", 1.0))))
		user_dynamic_info.add_exp(exp_gain)
	var ev_cfg_mult: float = event_config.get_combined_lucci_multiplier() if event_config != null else 1.0
	var mult: float = (event_mgr.get_total_lucci_multiplier() if event_mgr != null else 1.0) * float(privs.get("lucci_mult", 1.0)) * ev_cfg_mult
	var lucci_gain: int = lucci_override if lucci_override >= 0 else int(round(float(100 if result == GameplayEnums.EGameResult.RESULT_WIN else (50 if result == GameplayEnums.EGameResult.RESULT_DRAW else 30)) * mult))
	if item_inventory != null:
		item_inventory.lucci_balance += maxi(lucci_gain, 0)
		if lucci_display != null:
			lucci_display.set_lucci(item_inventory.lucci_balance, false)
	if quest_log != null:
		quest_log.advance_quest(2, 1)
		if result == GameplayEnums.EGameResult.RESULT_WIN:
			quest_log.advance_quest(1, 1)
		quest_log.sync_to_quest_man(user_quest_man)
	sync_active_account_snapshot()


func load_mock_accounts_dict(raw: Dictionary) -> int:
	if mock_accounts == null:
		mock_accounts = MockAccountStore.new()
	var count: int = mock_accounts.load_from_dict(raw)
	if count > 0:
		mock_accounts.seed_world_to_context(self)
	return count


func load_mock_accounts_with_persistence(raw: Dictionary, save_path: String = MockAccountStore.DEFAULT_SAVE_PATH, auto_save: bool = true) -> int:
	if mock_accounts == null:
		mock_accounts = MockAccountStore.new()
	var count: int = mock_accounts.load_with_persistence(raw, save_path, auto_save)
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
			sync_privileges_from_inventory()
		return res
	active_account_id = ""
	active_account_role = "GUEST"
	active_starter_belt.clear()
	set_player_name(clean)
	sync_privileges_from_inventory()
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


func sync_inventory_managers() -> void:
	if item_inventory != null and user_inventory_man != null:
		item_inventory.sync_to_legacy_manager(user_inventory_man, user_dynamic_info, emote_slots)
	if item_inventory != null and user_pet_man != null:
		user_pet_man.sync_from_inventory(item_inventory)


func sync_active_account_snapshot() -> void:
	sync_inventory_managers()
	if quest_log != null and user_quest_man != null:
		quest_log.sync_to_quest_man(user_quest_man)
	if mock_accounts != null and not active_account_id.is_empty():
		mock_accounts.sync_context_back_to_account(self)


func is_p2_account_view_active() -> bool:
	return not _p1_saved_account_id.is_empty()


func begin_p2_account_view() -> bool:
	if mock_accounts == null or active_account_p2_id.is_empty() or not _p1_saved_account_id.is_empty():
		return false
	if active_account_id.is_empty() or active_account_p2_id == active_account_id:
		return false
	var p2_acc: Dictionary = mock_accounts.find_account(active_account_p2_id)
	if p2_acc.is_empty():
		return false
	sync_active_account_snapshot()
	_p1_saved_account_id = active_account_id
	_p1_saved_room_state = {
		"player_name": player_name,
		"selected_character_id": selected_character_id,
		"selected_map_name": selected_map_name,
		"selected_game_mode": selected_game_mode,
		"ai_battle_tier": ai_battle_tier,
		"pve_difficulty": pve_difficulty,
		"ai_slot_levels": ai_slot_levels.duplicate(),
	}
	mock_accounts.apply_account_to_context(self, p2_acc, false)
	# Preserve the current room configuration while viewing/shopping as 2P.
	selected_map_name = str(_p1_saved_room_state["selected_map_name"])
	selected_game_mode = int(_p1_saved_room_state["selected_game_mode"])
	ai_battle_tier = int(_p1_saved_room_state["ai_battle_tier"])
	pve_difficulty = int(_p1_saved_room_state["pve_difficulty"])
	ai_slot_levels = (_p1_saved_room_state["ai_slot_levels"] as Array).duplicate()
	return true


func end_p2_account_view() -> bool:
	if _p1_saved_account_id.is_empty() or mock_accounts == null:
		return false
	sync_active_account_snapshot()
	var p2_acc_after: Dictionary = mock_accounts.find_account(active_account_p2_id)
	if not p2_acc_after.is_empty():
		active_p2_loadout = CosmeticRegistry.build_loadout_from_account_dict(p2_acc_after, selected_character_id_p2)
		active_starter_belt_p2 = active_starter_belt.duplicate(true)
	var p1_acc: Dictionary = mock_accounts.find_account(_p1_saved_account_id)
	var saved_room: Dictionary = _p1_saved_room_state
	_p1_saved_account_id = ""
	_p1_saved_room_state = {}
	if not p1_acc.is_empty():
		mock_accounts.apply_account_to_context(self, p1_acc, false)
	if not saved_room.is_empty():
		selected_map_name = str(saved_room["selected_map_name"])
		selected_game_mode = int(saved_room["selected_game_mode"])
		ai_battle_tier = int(saved_room["ai_battle_tier"])
		pve_difficulty = int(saved_room["pve_difficulty"])
		ai_slot_levels = (saved_room["ai_slot_levels"] as Array).duplicate()
		selected_character_id = int(saved_room["selected_character_id"])
		set_player_name(str(saved_room["player_name"]))
		if avatar_context != null and avatar_context.avatar_data != null:
			avatar_context.avatar_data.char_id = selected_character_id
		if user_dynamic_info != null:
			user_dynamic_info.selected_character_id = selected_character_id
	return true


func emit_sound(sound_id: int) -> void:
	if sound_id < 0 or sound_man == null:
		return
	if sound_man.play_wave_id(sound_id, false, 0):
		var dispatched_id: int = sound_man.last_dispatched_wave_id if sound_man.last_dispatched_wave_id >= 0 else sound_id
		_pending_sounds.append(dispatched_id)


func drain_sounds() -> Array[int]:
	var out: Array[int] = _pending_sounds.duplicate()
	_pending_sounds.clear()
	return out


func emit_sound_path(rel_or_res_path: String) -> void:
	var clean: String = rel_or_res_path.replace("\\", "/").strip_edges()
	if clean.is_empty():
		return
	if sound_man != null:
		sound_man.play_wave_by_name(clean, false, 0)
		if sound_man.last_dispatched_wave_id >= 0:
			_pending_sounds.append(sound_man.last_dispatched_wave_id)
	_pending_sound_paths.append(clean)


func emit_flag_fanfare(flag_spec: Dictionary = {}, char_id_override: int = -1, force_default: bool = false) -> void:
	var spec: Dictionary = flag_spec
	if spec.is_empty():
		var ld: Dictionary = get_active_cosmetic_loadout(char_id_override)
		spec = ld.get("flag", {}) as Dictionary
	if spec.is_empty() and not force_default:
		return
	var cands: Array[String] = CosmeticRegistry.resolve_flag_sound_candidates(spec)
	if not cands.is_empty():
		emit_sound_path(cands[0])


func emit_ui_sound(wave_name: String) -> void:
	var clean: String = wave_name.replace("\\", "/").strip_edges()
	if clean.is_empty():
		return
	if clean.begins_with("fx/") or clean.begins_with("emote/") or clean.begins_with("res://"):
		emit_sound_path(clean)
	elif clean.begins_with("Wave/"):
		emit_sound_path("fx/" + clean)
	else:
		emit_sound_path("fx/Wave/" + clean)


func request_stage_bgm(bgm_name: String) -> void:
	var clean: String = bgm_name.replace("\\", "/").strip_edges()
	if clean.is_empty():
		return
	var norm: String = clean
	var low: String = norm.to_lower()
	if not low.begins_with("fx/") and not low.begins_with("mp3/") and not low.begins_with("res://"):
		norm = "MP3/" + norm
	if norm == _active_bgm_path and sound_man != null and sound_man.bgm_track == norm:
		return
	if sound_man != null:
		sound_man.play_bgm(norm)
		_active_bgm_path = sound_man.bgm_track
		_pending_bgm_path = sound_man.bgm_track
	else:
		_active_bgm_path = norm
		_pending_bgm_path = norm


func consume_pending_bgm() -> String:
	var out: String = _pending_bgm_path
	_pending_bgm_path = ""
	return out


func register_default_sound_table() -> int:
	if sound_man == null:
		return 0
	var default_waves: Dictionary = {
		AssetEnums.ESoundId.SOUND_BANANA: "Wave/Itm_UseBanana",
		AssetEnums.ESoundId.SOUND_BLOCK_DOWN: "Wave/Obj_BulaTookHouse",
		AssetEnums.ESoundId.SOUND_BOMB_EXPLODE: "Wave/Cha_BombExplode",
		AssetEnums.ESoundId.SOUND_BOMB_IGNITE: "Wave/Cha_BombIgnite",
		AssetEnums.ESoundId.SOUND_DIE: "Wave/Cha_Die",
		AssetEnums.ESoundId.SOUND_DRAW: "Wave/Ntc_Draw",
		AssetEnums.ESoundId.SOUND_DRILL: "Wave/Itm_Drill",
		AssetEnums.ESoundId.SOUND_FLASH: "Wave/Itm_ShieldFlash",
		AssetEnums.ESoundId.SOUND_GAME_START_0: "Wave/Ntc_GameStart",
		AssetEnums.ESoundId.SOUND_GREEN_DEVIL: "Wave/Itm_GreenDevil",
		63: "Wave/Obj_Herb",
		AssetEnums.ESoundId.SOUND_ITEM_EATEN: "Wave/Itm_ItemEaten",
		AssetEnums.ESoundId.SOUND_ITEM_POP: "Wave/Itm_ItemPop",
		AssetEnums.ESoundId.SOUND_ITEM_SHIP00: "Wave/Obj_ItemShip00",
		AssetEnums.ESoundId.SOUND_ITEM_SHIP01: "Wave/Obj_ItemShip01",
		AssetEnums.ESoundId.SOUND_KART_NITRO: "Wave/Itm_KartNitro",
		AssetEnums.ESoundId.SOUND_LOCKED_IN: "Wave/Cha_LockedIn",
		AssetEnums.ESoundId.SOUND_LOSE: "Wave/Ntc_Lose",
		AssetEnums.ESoundId.SOUND_MINE_SET: "Wave/Itm_PutTrap",
		AssetEnums.ESoundId.SOUND_REFUEL: "Wave/Ntc_KartRefuel",
		AssetEnums.ESoundId.SOUND_RELEASE: "Wave/Cha_Release",
		AssetEnums.ESoundId.SOUND_RESCUE_COIN_USE: "Wave/Itm_RescueCoinUse",
		AssetEnums.ESoundId.SOUND_RESURRECTION: "Wave/Itm_Resurrection",
		AssetEnums.ESoundId.SOUND_SHIELD_FLASH: "Wave/Itm_ShieldFlash",
		AssetEnums.ESoundId.SOUND_SHIELD_ON: "Wave/Itm_ShieldOn",
		AssetEnums.ESoundId.SOUND_SJNEEDLE1: "Wave/Itm_ShieldFlash",
		137: "Wave/Itm_SJNeedle1",
		AssetEnums.ESoundId.SOUND_SPIT_OUT_LUCCI: "Wave/Obj_SpitOutLucci",
		AssetEnums.ESoundId.SOUND_SPRING: "Wave/Itm_Spring",
		AssetEnums.ESoundId.SOUND_SUPER_MAN: "Wave/Itm_Superman_Start",
		AssetEnums.ESoundId.SOUND_USE_MOTOR: "Wave/Itm_UseMotor",
		AssetEnums.ESoundId.SOUND_WIN: "Wave/Ntc_Win",
	}
	var count: int = 0
	for sid_k in default_waves.keys():
		sound_man.register_wave(int(sid_k), str(default_waves[sid_k]))
		count += 1
	var extra_numeric_waves: Dictionary = {
		7: "Wave/Cha_BombExplode",
		8: "Wave/Cha_BombExplodeMulti",
		9: "Wave/Cha_BombIgnite",
		39: "Wave/Itm_Devil_End",
		40: "Wave/Itm_Devil_Start",
		42: "Wave/Cha_Die",
		44: "Wave/Itm_Drill",
		48: "Wave/Obj_FlowStart",
		49: "Wave/Obj_FlowStart",
		60: "Wave/Itm_GreenDevil",
		62: "Wave/Cha_HedgehogStruggle",
		64: "Wave/Ntc_HurryUp",
		68: "Wave/Itm_ItemEaten",
		69: "Wave/Itm_ItemPop",
		70: "Wave/Obj_ItemShip00",
		71: "Wave/Obj_ItemShip01",
		74: "Wave/Itm_KartNitro",
		76: "Wave/Cha_KickBomb",
		77: "Wave/Cha_LockedIn",
		78: "Wave/Ntc_Lose",
		101: "Wave/Itm_Niddle",
		112: "Wave/Itm_PutBanana",
		113: "Wave/Itm_PutBond",
		114: "Wave/Itm_PutTrap",
		128: "Wave/Cha_Release",
		129: "Wave/Itm_RescueCoinUse",
		130: "Wave/Itm_Resurrection",
		131: "Wave/Cha_Revive",
		133: "Wave/Itm_ShieldFlash",
		134: "Wave/Itm_ShieldOn",
		135: "Wave/Itm_TeamShieldOn",
		146: "Wave/Obj_SpitOutLucci",
		147: "Wave/Itm_Spring",
		149: "Wave/Itm_SuperMan_End",
		150: "Wave/Itm_SuperMan_Start",
		151: "Wave/Itm_TakeCoin",
		154: "Wave/Itm_TankRide",
		155: "Wave/Itm_SharkFire",
		156: "Wave/Itm_SharkEatBomb",
		157: "Wave/Itm_SharkThrowBomb",
		158: "Wave/Obj_Tent",
		159: "Wave/Cha_ThrowBomb",
		160: "Wave/Itm_ThrowDart",
		166: "Wave/Itm_UseBanana",
		167: "Wave/Itm_UseBond",
		168: "Wave/Itm_UseCan",
		169: "Wave/Itm_UseMotor",
		170: "Wave/Itm_UseSpanner",
		172: "Wave/Itm_UseTrap",
		173: "Wave/Ntc_Win",
		223: "Wave/Itm_Ginseng_End",
		224: "Wave/Itm_Ginseng_Start",
		225: "Wave/Itm_Ginseng_End",
		247: "Wave/Itm_EatMedicine",
		248: "Wave/Itm_UseMedicine",
		267: "Wave/Itm_EatClover",
		388: "Wave/Item_CloneBomber",
		413: "Wave/Ntc_Draw1",
		414: "Wave/Ntc_Draw2",
		425: "Wave/Ntc_GameStart1",
		426: "Wave/Ntc_GameStart2",
		427: "Wave/Ntc_GameStart3",
		428: "Wave/Ntc_GameStart4",
		432: "Wave/Ntc_Lose1",
		433: "Wave/Ntc_Lose2",
		434: "Wave/Ntc_Lose3",
		435: "Wave/Ntc_Lose4",
		436: "Wave/Ntc_Lose5",
		437: "Wave/Ntc_Lose6",
		438: "Wave/Ntc_Win1",
		439: "Wave/Ntc_Win2",
		440: "Wave/Ntc_Win3",
		441: "Wave/Ntc_Win4",
		442: "Wave/Ntc_Win5",
		444: "Wave/Item_SuperStarPowerUp",
		445: "Wave/Item_SuperStarPowerDown",
		448: "Wave/Item_BlackDevil",
	}
	for extra_id in extra_numeric_waves.keys():
		sound_man.register_wave(int(extra_id), str(extra_numeric_waves[extra_id]), 100)
		count += 1
	var default_mp3s: Array[String] = [
		"MP3/StageLogin",
		"MP3/StageChannel",
		"MP3/LobbySquare",
		"MP3/StageSquare",
		"MP3/Prepare",
		"MP3/BreakTime",
		"MP3/Village",
		"MP3/Patrit",
		"MP3/Aqua",
		"MP3/Camp",
		"MP3/Forest",
		"MP3/Boss",
		"MP3/IamBoss",
		"MP3/Zombie",
		"MP3/SnowBallFight",
		"MP3/M2_Sand_Normal",
		"MP3/ConfusedFight_Normal",
		"MP3/hiddencatch_prepare",
		"MP3/hiddencatch_Normalmode",
	]
	for mi in range(default_mp3s.size()):
		sound_man.register_mp3(mi, default_mp3s[mi])
		count += 1
	return count


func drain_sound_paths() -> Array[String]:
	var out: Array[String] = _pending_sound_paths.duplicate()
	_pending_sound_paths.clear()
	return out


func load_sound_table_file(path: String = SOUND_TABLE_PATH) -> int:
	if not FileAccess.file_exists(path):
		return 0
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary:
		var loaded: int = load_sound_table_dict(parsed as Dictionary)
		if loaded > 0:
			sound_table_loaded_from_json = true
		return loaded
	return 0


static func _resolve_entry_volume(entry: Dictionary, volume_table: Array) -> int:
	var raw_vol: Variant = entry.get("volume", null)
	if raw_vol != null:
		return clampi(int(raw_vol), 0, 100)
	var raw_level: Variant = entry.get("vol_level", null)
	if raw_level != null and not volume_table.is_empty():
		var idx: int = clampi(int(raw_level), 0, volume_table.size() - 1)
		return clampi(int(volume_table[idx]), 0, 100)
	return 100


func load_sound_table_dict(raw_table: Dictionary) -> int:
	var count: int = 0
	var volume_table: Array = []
	var vt_v: Variant = raw_table.get("volume_table", [])
	if vt_v is Array:
		volume_table = vt_v as Array
	var has_sections: bool = raw_table.has("wave") or raw_table.has("mp3")
	if has_sections:
		var raw_wave: Variant = raw_table.get("wave", {})
		if raw_wave is Dictionary:
			for k in (raw_wave as Dictionary).keys():
				var val: Variant = (raw_wave as Dictionary)[k]
				if val is Dictionary:
					var entry: Dictionary = val as Dictionary
					var path: String = str(entry.get("path", ""))
					if not path.is_empty():
						var vol: int = _resolve_entry_volume(entry, volume_table)
						sound_man.register_wave(int(str(k)), path, vol)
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
			var vol: int = _resolve_entry_volume(entry, volume_table)
			sound_man.register_wave(sid, path, vol)
			count += 1
	return count


# @c_ref: sub_977FFB / sub_977786 (delegated to CMapObjToTileInfo)
func load_tile_info_xml(xml_text: String) -> int:
	if tile_info_man == null:
		tile_info_man = MapObjToTileInfo.new()
	var count: int = tile_info_man.load_xml_text(xml_text)
	tile_info_by_name = tile_info_man.tile_info_by_name
	return count


static func infer_tile_info_from_name(obj_name: String) -> Dictionary:
	return MapObjToTileInfo.infer_tile_info_from_name(obj_name)


func ensure_tile_info_loaded() -> int:
	if tile_info_man == null:
		tile_info_man = MapObjToTileInfo.new()
	var count: int = tile_info_man.ensure_loaded(TILE_INFO_XML_PATH)
	tile_info_by_name = tile_info_man.tile_info_by_name
	return count


func build_tile_info_by_id(id_to_name: Dictionary) -> Dictionary:
	if tile_info_man == null:
		tile_info_man = MapObjToTileInfo.new()
	if tile_info_by_name != tile_info_man.tile_info_by_name:
		tile_info_man.tile_info_by_name = tile_info_by_name
		tile_info_man.rebuild_lower_index()
	else:
		tile_info_man.rebuild_lower_index()
	var out: Dictionary = tile_info_man.build_tile_info_by_id(id_to_name)
	tile_info_by_name = tile_info_man.tile_info_by_name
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
	_pending_sound_paths.clear()
	_active_bgm_path = ""
	_pending_bgm_path = ""
