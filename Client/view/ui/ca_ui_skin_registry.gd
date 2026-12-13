# @orig_class: CUISkinRegistry, CGlobalUI, CStageSkinMan
class_name CAUISkinRegistry
extends RefCounted

# Centralized, manifest-verified UI sprite skin registry for Phase 1 (Original 800x600 UI).
# Every path below is verified verbatim against Client/Assets/fx/manifest.json.
# Buttons and panels automatically apply original Crazy Arcade sprites when unpacked on disk
# and degrade gracefully to styled controls otherwise.

const STAGE_BACKGROUNDS: Dictionary = {
	"login": ["LoginStage/CAStage"],
	"server": ["SelectServerStage/CAStage_Renew", "SelectServerStage/CAStage"],
	"lobby": ["Lobby/CAStageRenew", "Lobby/CAStage", "Lobby/CAStage_LadderRenew", "Lobby/CAStage_Ladder"],
	"lobby_square": ["LobbySquare/CAStage", "Lobby/CAStageWithSquareUI", "Square/CAStage"],
	"prepare": ["Prepare/CAStage", "Prepare/CAStage_1"],
	"prepare_guild": ["Prepare/CAStageGuild", "Prepare/CAStageGuild_1", "Prepare/CAStage"],
	"prepare_ladder": ["Prepare/CAStageLadder", "Prepare/CAStageLadder_1", "Prepare/CAStage"],
	"prepare_monster": ["Prepare/CAStageMonster", "Prepare/CAStageMonster_1", "Prepare/CAStage"],
	"prepare_hc": ["Prepare_HC/CAStageHiddenCatch", "Prepare/CAStage"],
	"prepare_bonus": ["Bonus/BonusStage", "Prepare/CAStage"],
	"prepare_practice": ["Prepare/CAStage", "Prepare/CAStage_1"],
	"shop": ["Shop/Stage", "Shop/Stage_LGU"],
	"game": ["Game/CAStage", "Game/CAStage_M2", "Game/CAStage_SuperFighter"],
	"exchange": ["Exchange/CAStage"],
	"user_market": ["UserMarket/Stage"],
	"magic_book_market": ["MagicBookMarket/Stage"],
	"rpg": ["RPG/CAStage", "RPG/CAStagePrepare"],
	"rpg_myinfo": ["RPGMyInfo/RPG_MP_Stage"],
	"hidden_catch": ["HiddenCatch/HC_Stage", "HiddenCatch/HC_Bg"],
	"credit": ["StageCredit/CAStage"],
}

const BUTTON_SKINS: Dictionary = {
	# SelectServerStage
	"server_enter": ["SelectServerStage/CH_Bt_Channel", "SelectServerStage/CH_Bt_BaNum01"],
	"server_exit": ["GlobalUI/BtExit", "GlobalUI/BtBack"],
	"server_option": ["GlobalUI/BtMenu", "GlobalUI/MenuIcon"],
	"server_guide": ["GlobalUI/Bt_IconHelp", "GlobalUI/BtMenu"],
	# LobbyStage
	"lobby_create": ["Lobby/Battle_bt01", "Lobby/Gametype_bt01"],
	"lobby_quick": ["Lobby/Battle_bt02", "Lobby/Bt_SimpleGameUser_TransJoin"],
	"lobby_shop": ["GlobalUI/BtShop", "GlobalUI/BtBasket"],
	"lobby_inven": ["GlobalUI/BtMyInfo", "GlobalUI/BtMyitem"],
	"lobby_back": ["GlobalUI/BtBack", "GlobalUI/BtExit"],
	"lobby_event": ["GlobalUI/BtEvent", "Lobby/BigEventGlobalBar_bt"],
	"lobby_bingo": ["GlobalUI/BingGoGlobalBar", "GlobalUI/BtEvent"],
	"lobby_luckbox": ["GlobalUI/BtBigLuckBox", "GlobalUI/BtEvent"],
	"lobby_quiz": ["GlobalUI/BtCAQuiz", "GlobalUI/BtEvent"],
	"lobby_marble": ["GlobalUI/BtMarbleCoin", "Shop/MarbleCoin_Bt_Bonus"],
	# PrepareStage
	"prepare_start": ["Prepare/PRE_Bt_Start", "Prepare/PRE_Bt_Ready"],
	"prepare_leave": ["GlobalUI/BtBack", "GlobalUI/BtExit"],
	"prepare_map": ["Prepare/PRE_Bt_Selectmap", "Prepare/Dlg_PRE-SelMap"],
	# ShopStage
	"shop_buy": ["Shop/btApply", "Shop/MarbleCoin_Bt_Ok"],
	"shop_gift": ["GlobalUI/BtBasket", "Shop/btApply"],
	"shop_rent": ["GlobalUI/BtCouponShop", "Shop/btApply"],
	"shop_reset": ["Shop/btReset", "Shop/BtCancel"],
	"shop_inven": ["GlobalUI/BtMyInfo", "GlobalUI/BtMyitem"],
	"shop_special": ["GlobalUI/BtGachapon", "GlobalUI/BtUserMarket"],
	"shop_pet": ["GlobalUI/BtMixItem", "GlobalUI/BtMagic"],
	"shop_back": ["GlobalUI/BtBack", "Shop/BtCancel"],
	# Inventory / MyInfo
	"inven_equip": ["Shop/btApply", "RPGMyInfo/RPG_MP_IcoEquip"],
	"inven_unequip": ["Shop/btReset", "Shop/BtCancel"],
	"inven_lock": ["Dialog/2PW_BtUnlock", "GlobalUI/BtMyitem"],
	"inven_close": ["Couple/BtClose", "GlobalUI/BtBack"],
	"common_close": ["Couple/BtClose", "GlobalUI/BtBack"],
	# Game HUD
	"game_exit": ["Game/BtExit", "GlobalUI/BtExit"],
	"game_minimap": ["Game/Minimap_backGround", "Game/Bt_StunClear"],
	# Social & Community Dialogs
	"couple_close": ["Couple/BtClose", "Couple/CC_BtCancel"],
	"couple_ok": ["Couple/CC_BtOk1", "Couple/CC_BtRequest"],
	"guild_change": ["Guild/G_BtChange", "Guild/G_BtItemSlot"],
	"exchange_ok": ["Exchange/Ex_BtConfirm", "Exchange/Ex_BtExchange"],
	"exchange_cancel": ["Exchange/Ex_BtCancel", "Exchange/Ex_BtExchangeReject"],
	"market_buy": ["UserMarket/UM_BtBuy", "MagicBookMarket/MagicBookMarket_BtPBuy"],
	"market_back": ["UserMarket/UM_BtBack", "MagicBookMarket/MagicBookMarket_BtCancel"],
	"navi_reward": ["BnbNavi/SurpriseEvent_Bt_Reward", "BnbNavi/DailyQuest_Bt_Ok"],
	"navi_close": ["BnbNavi/DailyQuest_Bt_Cancel", "BnbNavi/MainWnd_Bt_Hide"],
	"square_play": ["Square/SquareStaticBtGamePlayBt", "LobbySquare/ChatUI_Bt_QuickJoin"],
	"square_friend": ["Square/SquareStaticBtFriendSearchBt", "GlobalUI/BtMessenger"],
	"square_back": ["GlobalUI/BtLobby", "GlobalUI/BtBack"],
}

const DIALOG_BACKGROUNDS: Dictionary = {
	"inventory": ["RPGMyInfo/RPG_MP_Stage", "MyInfo/Dlg_MI-Dialog", "Shop/Stage"],
	"couple": ["Couple/CC_DlgPropose", "Couple/CC_DlgCoupleMessage", "MyInfo/Dlg_MI-Dialog"],
	"guild": ["MyInfo/MP_Back_Guild", "MyInfo/Dlg_MI-Dialog"],
	"exchange": ["Exchange/CAStage", "MyInfo/Dlg_MI-Dialog"],
	"user_market": ["UserMarket/Stage", "Shop/Stage"],
	"magic_book_market": ["MagicBookMarket/Stage", "Shop/Stage"],
	"bnb_navi": ["BnbNavi/MainWnd_Img_BG", "BnbNavi/DailyQuest_Img_Bg"],
	"tutorial": ["LobbySquare/GuideDlg_Img_BG", "MyInfo/Dlg_MI-Dialog"],
	"security_2pw": ["Dialog/2PW_Bgimg01", "Dialog/2PW_BgimgLock"],
	"plant_tree": ["TakeCareOfEvent/TakeCareOf_RewardPopup_LobbyBg_Cat", "MyInfo/Event_Back"],
	"cahero": ["CAHero/Dlg_BG_Back01", "CAHero/Dlg_BG_Sky03"],
	"olympic": ["BnbOlympic/Olympic_Back_01", "BnbOlympic/bnbOlympicStart"],
	"notice": ["NoticeImg/Notice2PW", "MyInfo/Event_Back"],
}


static func get_stage_backgrounds(stage_key: String) -> Array:
	return STAGE_BACKGROUNDS.get(stage_key, []) as Array


static func get_button_candidates(skin_key: String) -> Array:
	return BUTTON_SKINS.get(skin_key, []) as Array


static func get_dialog_backgrounds(dialog_key: String) -> Array:
	return DIALOG_BACKGROUNDS.get(dialog_key, []) as Array


static func bind_button(
	btn: CACtrlButton,
	img_lib: CAImageLib,
	skin_key: String,
	fallback_text: String,
	fallback_size: Vector2 = Vector2(98.0, 30.0),
	fallback_variant: String = "blue",
	apply_pos: bool = false
) -> bool:
	if btn == null:
		return false
	var cands: Array = get_button_candidates(skin_key)
	return btn.bind_sprite(img_lib, cands, btn.orig_pos, fallback_text, fallback_size, fallback_variant, apply_pos)


static func resolve_theme_preview(img_lib: CAImageLib, map_name: String) -> CAImageResource:
	if img_lib == null or map_name.is_empty():
		return null
	var prefix: String = ""
	for i in range(map_name.length()):
		var ch: String = map_name.substr(i, 1)
		if ch.is_valid_int():
			break
		prefix += ch
	var cands: Array[String] = []
	if not prefix.is_empty():
		cands.append("Theme/%s" % prefix)
		cands.append("Theme/%s" % prefix.capitalize())
	cands.append("Theme/Newmap")
	cands.append("Theme/BookMarkRandom")
	return img_lib.load_sprite_candidates(cands)
