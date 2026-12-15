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
	"prepare": ["Prepare/CAStage1", "Prepare/CAStage", "Prepare/CAStage_1"],
	"prepare_guild": ["Prepare/CAStageSquare1", "Prepare/CAStageGuild", "Prepare/CAStage1"],
	"prepare_ladder": ["Prepare/CAStageLadder1", "Prepare/CAStageLadder", "Prepare/CAStageLadder_1", "Prepare/CAStage1"],
	"prepare_monster": ["Prepare/CAStageMonster", "Prepare/CAStageMonster_1", "Prepare/CAStage1"],
	"prepare_rpg": ["RPG/CAStagePrepare", "Prepare/CAStageMonster", "Prepare/CAStage1"],
	"prepare_ai_battle": ["Prepare/CAStageMonster", "Prepare/CAStage1", "Prepare/CAStage"],
	"prepare_hc": ["Prepare_HC/CAStageHiddenCatch", "Prepare/CAStageHiddenCatch", "Prepare/CAStage1"],
	"prepare_bonus": ["Bonus/BonusStage", "BonusPrepare/CAStage", "Prepare/CAStage1"],
	"prepare_practice": ["Prepare/CAStageSquare1", "PraticePrepare/CAStage", "Prepare/CAStage1"],
	"shop": ["Shop/StageMagicBox", "Shop/Stage", "Shop/Stage_LGU"],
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
	"lobby_create": ["Lobby/LB_Bt_T_CreateRenew", "Lobby/LB_Bt_T_Create-NM", "Lobby/LB_Bt_T_Create-MM"],
	"lobby_quick": ["Lobby/LB_Bt_T_QuickJoinRenew", "Lobby/LB_Bt_T_QuickJoin01", "Lobby/LB_Bt_T_QuickJoin-MM"],
	"lobby_gametype": ["Lobby/LB_Bt_T_GameTypeRenew", "Lobby/LB_Bt_T_GameType"],
	"lobby_waitroom": ["Lobby/LB_Bt_T_WaitRoomRenew", "Lobby/LB_Bt_T_ShowAllRenew"],
	"lobby_showall": ["Lobby/LB_Bt_T_ShowAllRenew", "Lobby/LB_Bt_T_WaitRoomRenew"],
	"lobby_practice": ["Lobby/LB_Bt_T_PracticeRenew", "Lobby/LB_Bt_T_Practice-MM"],
	"lobby_hc_single": ["Lobby/HC_LB_SingleMode_Bt", "Lobby/LB_Bt_T_PracticeRenew"],
	"lobby_session_slot": ["Lobby/LB_Bt_SessionSlot"],
	"lobby_room_info": ["Lobby/LB_Bt_RoomInfo", "Lobby/LB_Bt_RoomInfo-NM", "Lobby/LB_Bt_RoomInfo-MM"],
	"lobby_left": ["Lobby/LB_Bt_Left01"],
	"lobby_right": ["Lobby/LB_Bt_Right01"],
	"lobby_left_user": ["Lobby/LB_Bt_Left02"],
	"lobby_right_user": ["Lobby/LB_Bt_Right02"],
	"lobby_user_all": ["Lobby/LB_Bt_All"],
	"lobby_user_guild": ["Lobby/LB_Bt_Guild"],
	"lobby_ignore": ["Lobby/LB_Bt_Ignore"],
	"lobby_speaker": ["Etc/BtSpeaker_Speaker"],
	"lobby_chat_tab_l": ["Lobby/LB_CT_Tab-L"],
	"lobby_chat_tab_c": ["Lobby/LB_CT_Tab-C"],
	"lobby_chat_tab_r": ["Lobby/LB_CT_Tab-R"],
	"lobby_quick_chat": ["Lobby/LB_CT_Bt_QuickChat"],
	"lobby_pcroom": ["Dialog/LB_Bt_PCRoom", "Lobby/LB_Bt_PCRoom"],
	"lobby_square": ["GlobalUI/BtSquare"],
	"lobby_shop": ["GlobalUI/BtShop", "GlobalUI/BtBasket"],
	"lobby_inven": ["GlobalUI/BtMyInfo", "GlobalUI/BtMyitem"],
	"lobby_back": ["GlobalUI/BtBack", "GlobalUI/BtExit"],
	"lobby_event": ["GlobalUI/BtEvent", "Lobby/attendking_GlobalBar_bt", "Lobby/BigEventGlobalBar_bt"],
	"lobby_bingo": ["GlobalUI/BingGoGlobalBar", "GlobalUI/BtEvent"],
	"lobby_luckbox": ["GlobalUI/BtBigLuckBox", "GlobalUI/BtEvent"],
	"lobby_quiz": ["GlobalUI/BtCAQuiz", "GlobalUI/BtEvent"],
	"lobby_marble": ["GlobalUI/BtMarbleCoin", "Shop/MarbleCoin_Bt_Bonus"],
	# Common Dialog Buttons (verified verbatim in Client/Assets/fx/manifest.json)
	"common_ok": ["Etc/BtOk", "Couple/CC_BtOk1", "Shop/MarbleCoin_Bt_Ok"],
	"common_cancel": ["Etc/BtCancel", "Shop/BtCancel", "Couple/CC_BtCancel"],
	"common_yes": ["Etc/BtYes", "Dialog/2PW_BtYES", "Etc/BtOk"],
	"common_no": ["Etc/BtNo", "Dialog/2PW_BtNO", "Etc/BtCancel"],
	"common_close": ["Etc/BtClose", "Couple/BtClose", "GlobalUI/BtBack"],
	"common_complete": ["Etc/BtComplete", "Etc/BtOk"],
	"common_help": ["Etc/BtAdvice", "GlobalUI/Bt_IconHelp"],
	"common_messenger": ["GlobalUI/BtMessenger", "Game/BtMessenger"],
	"nav_prev": ["Shop/MarbleCoin_Bt_Left", "HiddenCatch/HC_Bt_Left", "Etc/BtCharacterLeft"],
	"nav_next": ["Shop/MarbleCoin_Bt_Right", "HiddenCatch/HC_Bt_Right", "Etc/BtCharacterRight"],
	# Login Dialogs
	"login_ok": ["LoginStage/LO_BtLogOk", "Etc/BtOk"],
	"login_cancel": ["LoginStage/LO_BtLogExit", "Etc/BtCancel"],
	"login_check": ["LoginStage/LO_Bt_IDCheck", "Etc/BtOk"],
	"security_unlock": ["Dialog/2PW_BtUnlock", "Dialog/2PW_BtYES", "Etc/BtOk"],
	"security_cancel": ["Dialog/2PW_BtNO", "Etc/BtCancel"],
	# PrepareStage & Map Select & Create Room (Prepare/, Prepare_HC/, PraticePrepare/, RPG/)
	"prepare_start": ["Prepare/PRE_Bt_Start", "Prepare/PRE_Bt_Ready"],
	"prepare_ready": ["Prepare/PRE_Bt_Ready", "Prepare/PRE_Bt_Start"],
	"prepare_rpg_start": ["RPG/RPG_Pre_Bt_Start", "Prepare/PRE_Bt_Start"],
	"prepare_rpg_ready": ["RPG/RPG_Pre_Bt_Ready", "Prepare/PRE_Bt_Ready"],
	"prepare_hc_start": ["Prepare_HC/PRE_Bt_Start", "Prepare/PRE_Bt_Start"],
	"prepare_hc_ready": ["Prepare_HC/PRE_Bt_Ready", "Prepare/PRE_Bt_Ready"],
	"prepare_leave": ["GlobalUI/BtBack", "GlobalUI/BtExit"],
	"prepare_map": ["Prepare/PRE_Bt_Selectmap"],
	"prepare_rpg_map": ["RPG/RPG_Pre_Bt_Selectmap", "Prepare/PRE_Bt_Selectmap"],
	"prepare_roominfo": ["Prepare/PRE_Bt_Roominfo", "Prepare_HC/PRE_Bt_Roominfo"],
	"prepare_rpg_roominfo": ["RPG/RPG_Pre_Bt_Roominfo", "Prepare/PRE_Bt_Roominfo"],
	"prepare_autoready": ["Prepare/PRE_Bt_CheckBox", "Etc/BtCheckBox"],
	"prepare_rpg_autoready": ["RPG/RPG_Pre_Bt_CheckBox", "Prepare/PRE_Bt_CheckBox"],
	"prepare_slot_open": ["Prepare/PRE_Bt_Slot-Open", "Prepare/PRE_Bt_Slot-AlBattle_Open"],
	"prepare_slot_close": ["Prepare/PRE_Bt_Slot-Close", "Prepare/PRE_Bt_Slot-AlBattle_Close"],
	"prepare_slot_ai_open": ["Prepare/PRE_Bt_Slot-AlBattle_Open", "Prepare/PRE_Bt_Slot-Open"],
	"prepare_slot_ai_close": ["Prepare/PRE_Bt_Slot-AlBattle_Close", "Prepare/PRE_Bt_Slot-Close"],
	"prepare_slot_rpg_open": ["RPG/RPG_Pre_Bt_Slot-Open", "RPG/RPG_Pre_Bt_SlotOpen", "Prepare/PRE_Bt_Slot-Open"],
	"prepare_slot_rpg_close": ["RPG/RPG_Pre_Bt_Slot-Close", "RPG/RPG_Pre_Bt_SlotClose", "Prepare/PRE_Bt_Slot-Close"],
	"prepare_img": ["Prepare/PRE_Img"],
	"prepare_rpg_img": ["RPG/RPG_Pre_Img", "Prepare/PRE_Img"],
	"prepare_room_num": ["Etc/Room_Num"],
	"prepare_ai_stage_overlay": ["Prepare/CAStage"],
	"prepare_map_random": ["Prepare/PRE_Map_Random", "Map/RandomMap"],
	"prepare_chainfo_random": ["Etc/ChaInfo_Random", "Etc/ChaInfo_RandomSF"],
	"prepare_chainfo_random_sf": ["Etc/ChaInfo_RandomSF", "Etc/ChaInfo_Random"],
	"prepare_practice_level_up": ["PraticePrepare/LevelUp", "PraticePrepare/Bt_LevelUp"],
	"prepare_practice_level_down": ["PraticePrepare/LevelDown", "PraticePrepare/Bt_LevelDown"],
	"prepare_practice_banner": ["PraticePrepare/PraticePrepare", "PraticePrepare/Banner", "PraticePrepare/Pratice_Title"],
	"prepare_hc_level": ["Prepare_HC/PreLevel", "Prepare_HC/HC_PreLevel"],
	"prepare_char_rand": ["Prepare/S_SelRand", "Prepare/PRE_SelCharRand"],
	"prepare_char_rand_sf": ["Prepare/PRE_SelCharRand", "Prepare/S_SelRand"],
	"prepare_char_lock": ["Etc/SelCharLock", "Prepare/Etc_SelCharLock"],
	"prepare_sf_logo": ["Lobby/SuperFighter_Logo", "Prepare/SuperFighter_Logo"],
	"prepare_sf_chara": ["Prepare/SF_Chara_Img"],
	"prepare_event_go": ["Prepare/EventGo"],
	"prepare_heart": ["Prepare/HeartPoint", "Prepare/KidBtGiveHeart"],
	"prepare_ai_lv_1": ["Prepare/AIBattle_Bt_Lv01", "Prepare/AIBattle_SelChara00"],
	"prepare_ai_lv_2": ["Prepare/AIBattle_Bt_Lv02", "Prepare/AIBattle_SelChara01"],
	"prepare_ai_lv_3": ["Prepare/AIBattle_Bt_Lv03", "Prepare/AIBattle_SelChara02"],
	"prepare_ai_lv_4": ["Prepare/AIBattle_Bt_Lv04", "Prepare/AIBattle_SelChara03"],
	"prepare_ai_lv_5": ["Prepare/AIBattle_Bt_Lv05", "Prepare/AIBattle_SelChara03"],
	"prepare_tab_l": ["Prepare/PRE_Tab-L"],
	"prepare_tab_r": ["Prepare/PRE_Tab-R"],
	"prepare_char_prev": ["Etc/BtCharacterLeft", "Prepare/PRE_Tab-L"],
	"prepare_char_next": ["Etc/BtCharacterRight", "Prepare/PRE_Tab-R"],
	"prepare_map_list_all": ["Prepare/Dlg_PRE-SelMapBt_ListAll"],
	"prepare_map_list_avail": ["Prepare/Dlg_PRE-SelMapBt_ListAvailable"],
	"prepare_map_bookmark": ["Prepare/Dlg_PRE-SelMapBt_BookMark", "Theme/BookMarkRandom"],
	"prepare_team_0": ["Prepare/PRE_SelTeam-Basic00"],
	"prepare_team_1": ["Prepare/PRE_SelTeam-Basic01"],
	"prepare_team_2": ["Prepare/PRE_SelTeam-Basic02"],
	"prepare_team_3": ["Prepare/PRE_SelTeam-Basic03"],
	"prepare_team_4": ["Prepare/PRE_SelTeam-Basic04"],
	"prepare_team_5": ["Prepare/PRE_SelTeam-Basic05"],
	"prepare_team_6": ["Prepare/PRE_SelTeam-Basic06"],
	"prepare_team_7": ["Prepare/PRE_SelTeam-Basic07"],
	"prepare_hc_team_6": ["Prepare_HC/Pre_SelTeam-Basic06", "Prepare/PRE_SelTeam-Basic06"],
	"prepare_hc_team_7": ["Prepare_HC/Pre_SelTeam-Basic07", "Prepare/PRE_SelTeam-Basic07"],
	"prepare_team4_0": ["Prepare/PRE_SelTeam-4_00"],
	"prepare_team4_1": ["Prepare/PRE_SelTeam-4_01"],
	"prepare_team4_2": ["Prepare/PRE_SelTeam-4_02"],
	"prepare_team4_3": ["Prepare/PRE_SelTeam-4_03"],
	"prepare_hc_team4_1": ["Prepare_HC/HC_SelTeam-4_01", "Prepare/PRE_SelTeam-4_01"],
	"create_checkbox": ["Etc/BtCheckBox", "Etc/Dlg_Create_Check"],
	"create_ok": ["Etc/BtOk", "Lobby/Dlg_LB-Create_Mission"],
	"create_cancel": ["Etc/BtCancel", "Etc/BtCloseSmall"],
	"create_mode_normal": ["Lobby/Normal_bt01"],
	"create_mode_monster": ["Lobby/Monster_bt01"],
	"create_mode_monster2": ["Lobby/Monster2_bt01", "Lobby/Monster_bt01"],
	"create_mode_battle": ["Lobby/Battle_bt01"],
	"create_mode_snowball": ["Lobby/SnowBallFight_bt", "Lobby/SnowballFight_bt01", "Lobby/SnowBallFight_bt01"],
	"create_mode_zzolman": ["Lobby/Zzolman_bt", "Lobby/Zzolman_bt01"],
	"create_mode_iamboss": ["IamBoss/GiantBt", "Lobby/GiantBt"],
	"create_mode_superf": ["Lobby/SuperFighter_bt", "Lobby/SuperFighter2_bt", "Lobby/SuperFighter_bt01"],
	"create_mode_goldflag": ["Lobby/Gametype_bt_GoldFlag", "Lobby/Gametype_bt01"],
	"create_mode_gametype_hdr": ["Lobby/Gametype_bt01", "Lobby/Monster_bt01"],
	"create_gametype_btn": ["Lobby/Gametype_bt02", "Lobby/Gametype_bt01"],
	"create_icon_survival": ["Lobby/Gametype_bt_Survival"],
	"create_icon_captain": ["Lobby/Gametype_bt_Captain"],
	"create_icon_hedgehog": ["Lobby/Gametype_bt_Hedgehog"],
	"create_icon_timebomb": ["Lobby/Gametype_bt_TimeBomb"],
	# Lobby Utility Dialogs (Part 1)
	"ignore_ok": ["Etc/Dlg_IgnoreList_Ok", "Etc/BtOk"],
	"select_user_enter": ["Etc/Dlg_SelectUser_Enter", "Etc/BtOk"],
	"hc_mode_multi": ["Lobby/HC_Mode_bt01", "Lobby/Gametype_bt01"],
	"hc_mode_single": ["Lobby/HC_Mode_bt02", "Lobby/HC_LB_SingleMode_Bt"],
	"practice_advice": ["Lobby/LB_Bt_Advice", "Lobby/LB_Bt_T_PracticeRenew", "Etc/BtOk"],
	"present_reward": ["Lobby/LB_Bt_PresentReward", "Lobby/LB_Bt_Present01", "Etc/BtOk"],
	"present_close": ["Lobby/LB_Bt_PresentClose", "Lobby/LB_Bt_Present02", "Etc/BtClose"],
	# ShopStage & Shop Dialogs
	"shop_buy": ["Shop/S_BtBuy", "Shop/btApply", "Shop/MarbleCoin_Bt_Ok"],
	"shop_get": ["Shop/S_BtGet", "Shop/S_BtBuy"],
	"shop_gift": ["Shop/S_BtPSendGift", "GlobalUI/BtBasket", "Shop/btApply"],
	"shop_rent": ["Shop/S_BtRent", "Shop/S_BtRent01", "GlobalUI/BtCouponShop"],
	"shop_reset": ["Shop/btReset", "Shop/S_BtUndo", "Shop/BtCancel"],
	"shop_undo": ["Shop/S_BtUndo", "Shop/btReset"],
	"shop_hide": ["Shop/S_BtHide"],
	"shop_search": ["Shop/S_BtSearch", "Shop/S_BtPSearch"],
	"shop_recharge": ["MagicBookMarket/MagicBookMarket_BtRechaCash", "Shop/S_BtRechaCash", "Shop/S_BtCash"],
	"shop_lucky": ["Shop/S_BtLucky", "Shop/S_BtBigLuckbox", "Shop/S_BtBbokki"],
	"shop_lucky_basket": ["Shop/S_BtLuckyBasket", "Shop/S_BtLucky"],
	"shop_coupon_off": ["Shop/S_BtOffCp", "Shop/S_BtOffCp_LGU"],
	"shop_coupon_on": ["Shop/S_BtOnCp", "Shop/S_BtOffCp"],
	"shop_char_down": ["Shop/S_BtSelecCharDown"],
	"shop_char_up": ["Shop/S_BtSelecCharUp"],
	"shop_cash_filter": ["Shop/S_BtCash"],
	"shop_lucci_filter": ["Shop/S_BtLucci"],
	"shop_scr_left": ["Shop/S_BtScrLeft"],
	"shop_scr_right": ["Shop/S_BtScrRight"],
	"shop_inven": ["GlobalUI/BtMyInfo", "GlobalUI/BtMyitem"],
	"shop_special": ["GlobalUI/BtGachapon", "GlobalUI/BtUserMarket"],
	"shop_pet": ["GlobalUI/BtMixItem", "GlobalUI/BtMagic"],
	"shop_back": ["GlobalUI/BtBack", "Shop/BtCancel"],
	"shop_magic_open": ["Dialog/Mix_BtMagicBox_00", "Shop/S_DlgBigLuckBox_BtBuy", "Etc/BtOk"],
	"pet_feed": ["MyInfo/MP_Pet_feed", "MyInfo/MP_Pet_Feed_Short", "Etc/BtOk"],
	"pet_upgrade": ["MyInfo/MP_Pet_Bt_Upgrade", "Shop/btApply"],
	# Inventory / MyInfo
	"inven_equip": ["Shop/btApply", "RPGMyInfo/RPG_MP_IcoEquip"],
	"inven_unequip": ["Shop/btReset", "Shop/BtCancel"],
	"inven_lock": ["Dialog/2PW_BtUnlock", "GlobalUI/BtMyitem"],
	"inven_close": ["Etc/BtClose", "Couple/BtClose", "GlobalUI/BtBack"],
	# Game HUD & Result & HiddenCatch & RPG
	"game_exit": ["Game/BtExit", "GlobalUI/BtExit"],
	"game_minimap": ["Game/Minimap_backGround", "Game/Bt_StunClear"],
	"result_replay": ["Game/BT_RewChallenge", "Game/BT_RewChallenge_1P", "Etc/BtOk"],
	"result_finish": ["Game/BT_RewFinish_1P", "Etc/BtClose", "GlobalUI/BtBack"],
	"hc_start": ["HiddenCatch/HC_Bt_start", "HiddenCatch/Bt_Newstart", "Etc/BtOk"],
	"hc_close": ["HiddenCatch/HC_Bt_Close", "HiddenCatch/Bt_close", "Etc/BtClose"],
	"hc_map": ["HiddenCatch/Bt_map", "Prepare/PRE_Bt_Selectmap"],
	"rpg_accept": ["RPG/RPG_BtQuest-Accept", "RPG/RPG_BtQuest-OK", "Etc/BtOk"],
	"rpg_reward": ["RPG/RPG_BtQuest-Reward", "BnbNavi/SurpriseEvent_Bt_Reward", "Etc/BtComplete"],
	"rpg_close": ["RPG/RPG_BtClose_Quest", "RPG/RPG_BtBack", "Etc/BtClose"],
	# Social & Community Dialogs
	"couple_close": ["Couple/BtClose", "Couple/CC_BtCancel"],
	"couple_ok": ["Couple/CC_BtOk1", "Couple/CC_BtRequest"],
	"couple_propose": ["Couple/CC_BtRequest", "Couple/CC_BtRequestCouple", "Couple/CC_BtOk1"],
	"couple_breakup": ["Couple/CC_BtBreakUp", "Couple/CC_BtCancel"],
	"couple_chat": ["Couple/CC_BtChat", "GlobalUI/BtMessenger"],
	"guild_change": ["Guild/G_BtChange", "Guild/G_BtItemSlot"],
	"guild_notice": ["MyInfo/MP_Btnoticewrit", "Guild/G_BtChange", "Etc/BtOk"],
	"ranking_tab": ["BnbOlympic/Olympic_Bt_Ranking01", "BnbOlympic/Olympic_Bt_Ranking02"],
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
	"exchange": ["Exchange/Ex_DlgExchange", "Exchange/CAStage", "MyInfo/Dlg_MI-Dialog"],
	"user_market": ["UserMarket/Stage", "Shop/Stage"],
	"magic_book_market": ["MagicBookMarket/Stage", "Shop/Stage"],
	"bnb_navi": ["BnbNavi/MainWnd_Img_BG", "BnbNavi/DailyQuest_Img_Bg"],
	"tutorial": ["LobbySquare/GuideDlg_Img_BG", "MyInfo/Dlg_MI-Dialog"],
	"security_2pw": ["Dialog/2PW_Bgimg01", "Dialog/2PW_BgimgLock"],
	"plant_tree": ["TakeCareOfEvent/TakeCareOf_RewardPopup_LobbyBg_Cat", "MyInfo/Event_Back"],
	"cahero": ["CAHero/Dlg_BG_Back01", "CAHero/Dlg_BG_Sky03"],
	"olympic": ["BnbOlympic/Olympic_Back_01", "BnbOlympic/bnbOlympicStart"],
	"notice": ["NoticeImg/Notice2PW", "MyInfo/Event_Back"],
	"option": ["Etc/Dlg_Option", "MyInfo/Dlg_MI-Dialog"],
	"pet": ["Dialog/Dlg_Petcarrier", "MyInfo/Dlg_MI-Dialog"],
	"shop_buy": ["Shop/S_DlgBuy", "UserMarket/UM_DlgBuy", "MyInfo/Dlg_MI-Dialog"],
	"shop_gift_dlg": ["Shop/S_DlgSendGift", "Shop/S_DlgBuy", "MyInfo/Dlg_MI-Dialog"],
	"shop_rent_dlg": ["Shop/S_DlgRent", "Shop/S_DlgBuy", "MyInfo/Dlg_MI-Dialog"],
	"result": ["AIBattle/Dlg_Result_Back", "MyInfo/Dlg_MI-Dialog"],
	"map_select": ["Prepare/Dlg_PRE-SelMap_Renew", "Prepare/Dlg_PRE-SelMap"],
	"ranking": ["FishingObjects/FishingRankingDlg", "MyInfo/Dlg_MI-Dialog"],
	"quest": ["MyInfo/MP_Back_Event_Quest", "BnbNavi/DailyQuest_Img_Bg"],
	"social": ["MyInfo/Dlg_MI-Dialog"],
	"magic_box": ["Dialog/Mix_DlgMixItem", "Shop/StageMagicBox", "MyInfo/Event_Back"],
	"rpg": ["RPG/RPG_DlgPcRoomNew", "RPG/CAStage"],
	"create_room": ["Lobby/Dlg_Creat_Mode_0", "Lobby/Dlg_LB-NMCreate", "Lobby/Dlg_LB-MMCreate"],
	"create_room_monster": ["Lobby/Dlg_Creat_Mode", "Lobby/Dlg_LB-MMCreate", "Lobby/Dlg_Creat_Mode_0"],
	"create_password": ["Lobby/Dlg_Password", "Lobby/Dlg_Password_Mode"],
	"create_password_mode": ["Lobby/Dlg_Password_Mode", "Lobby/Dlg_Password"],
	"create_gametype_on": ["Lobby/Gametype_On"],
	"create_lb_img": ["Lobby/LB_Img"],
	"create_small_shadow": ["Lobby/New_SmallG"],
	"create_preview_small_normal": ["Lobby/New_Small"],
	"create_preview_big_normal": ["Lobby/New_Big"],
	"create_preview_small_monster": ["Lobby/New_SmallMonster"],
	"create_preview_big_monster": ["Lobby/New_BigMonster"],
	"create_preview_small_monster2": ["Lobby/New_SmallMonS2", "Lobby/New_SmallMonster2", "Lobby/New_SmallMonster"],
	"create_preview_big_monster2": ["Lobby/New_BigMonS2", "Lobby/New_BigMonster2", "Lobby/New_BigMonster"],
	"create_preview_small_battle": ["Lobby/New_SmallAIBattle", "Lobby/New_SmallAI", "Lobby/New_Small"],
	"create_preview_big_battle": ["Lobby/New_BigAIBattle", "Lobby/New_BigAI", "Lobby/New_Big"],
	"create_preview_small_snowball": ["Lobby/New_SmallSnow", "Lobby/New_SmallSFS", "Lobby/New_Small"],
	"create_preview_big_snowball": ["Lobby/New_BigSnow", "Lobby/New_BigSFS", "Lobby/New_Big"],
	"create_preview_small_zzolman": ["Lobby/New_SmallZombie", "Lobby/New_Small"],
	"create_preview_big_zzolman": ["Lobby/New_BigZombie", "Lobby/New_Big"],
	"create_preview_small_iamboss": ["IamBoss/New_SmallGiant", "Lobby/New_SmallGiant", "Lobby/New_Small"],
	"create_preview_big_iamboss": ["IamBoss/New_BigGiant", "Lobby/New_BigGiant", "Lobby/New_Big"],
	"create_preview_small_superf": ["Lobby/New_SF_Small", "Lobby/New_SmallConfused", "Lobby/New_Small"],
	"create_preview_big_superf": ["Lobby/New_SF_Big", "Lobby/New_BigConfused", "Lobby/New_Big"],
	"create_preview_small_goldflag": ["Lobby/New_SmallGoldFlag", "Lobby/New_Small"],
	"create_preview_big_goldflag": ["Lobby/New_BigGoldFlag", "Lobby/New_Big"],
	"create_preview_small_rpg": ["Lobby/New_SmallRPG", "RPG/New_SmallRPG", "Lobby/New_SmallMonster"],
	"create_preview_big_rpg": ["Lobby/New_BigRPG", "RPG/New_BigRPG", "Lobby/New_BigMonster"],
	"create_preview_small_survival": ["Lobby/New_SmallSurvival", "Lobby/New_SmallWar", "Lobby/New_Small"],
	"create_preview_big_survival": ["Lobby/New_BigSurvival", "Lobby/New_BigWar", "Lobby/New_Big"],
	"create_preview_small_captain": ["Lobby/New_SmallCaptain", "Lobby/New_SmallSea", "Lobby/New_Small"],
	"create_preview_big_captain": ["Lobby/New_BigCaptain", "Lobby/New_BigSea", "Lobby/New_Big"],
	"create_preview_small_hedgehog": ["Lobby/New_SmallHedgehog", "Lobby/New_SmallAqua", "Lobby/New_Small"],
	"create_preview_big_hedgehog": ["Lobby/New_BigHedgehog", "Lobby/New_BigAqua", "Lobby/New_Big"],
	"create_preview_small_timebomb": ["Lobby/New_SmallTimeBomb", "Lobby/New_Small"],
	"create_preview_big_timebomb": ["Lobby/New_BigTimeBomb", "Lobby/New_Big"],
	"room_detail_normal": ["Lobby/Dlg_LB-RoomInfo_Normal", "Lobby/Dlg_LB-RoomInfo", "Lobby/Dlg_LB-RoomInfo01"],
	"room_detail_large": ["Lobby/Dlg_LB-RoomInfo_Large", "Lobby/Dlg_LB-RoomInfo_Big", "Lobby/Dlg_LB-RoomInfo_Normal"],
	"room_detail_img": ["Lobby/LB_RoomInfo_Img", "Lobby/LB_Img"],
	"lobby_ignore": ["Lobby/Dlg_LB-Ignore"],
	"lobby_select_user": ["Lobby/Dlg_LB-SelectUser", "Etc/Dlg_SelectUser"],
	"lobby_create_hc": ["Lobby/HC_MakeRoom"],
	"lobby_practice": ["Lobby/Dlg_LB-Practice"],
	"lobby_present_exp": ["Lobby/LB_DlgPresent_Exp", "Lobby/Dlg_LB-Present"],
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


static func bind_tree_buttons(root: Node, img_lib: CAImageLib, id_to_skin: Dictionary) -> int:
	if root == null or img_lib == null:
		return 0
	var bound: int = 0
	for child: Node in root.get_children():
		if child is CACtrlButton:
			var btn: CACtrlButton = child as CACtrlButton
			var sk: String = ""
			if id_to_skin.has(btn.control_id):
				sk = str(id_to_skin[btn.control_id])
			elif btn.control_id == 9999:
				sk = "common_close"
			if not sk.is_empty():
				var lbl: String = btn.fallback_label if not btn.fallback_label.is_empty() else btn.text
				if bind_button(btn, img_lib, sk, lbl, btn.custom_minimum_size, btn.fallback_variant, false):
					bound += 1
		bound += bind_tree_buttons(child, img_lib, id_to_skin)
	return bound


static func resolve_theme_preview(img_lib: CAImageLib, map_name: String) -> CAImageResource:
	if img_lib == null or map_name.is_empty():
		return null
	var cands: Array[String] = []
	var m_info: Dictionary = CAOrigUI.get_map_vn_info(map_name)
	var explicit_preview: String = str(m_info.get("preview", "")).strip_edges()
	if not explicit_preview.is_empty():
		cands.append(explicit_preview)
	var tkey: String = str(m_info.get("theme_key", "")).strip_edges()
	if not tkey.is_empty():
		cands.append("Theme/%s" % tkey)
		cands.append("Theme/%s" % tkey.capitalize())
	var prefix: String = ""
	for i in range(map_name.length()):
		var ch: String = map_name.substr(i, 1)
		if ch.is_valid_int():
			break
		prefix += ch
	if not prefix.is_empty():
		var p_low: String = "Theme/%s" % prefix
		var p_cap: String = "Theme/%s" % prefix.capitalize()
		if not cands.has(p_low):
			cands.append(p_low)
		if not cands.has(p_cap):
			cands.append(p_cap)
	cands.append("Theme/BookMarkRandom")
	return img_lib.load_sprite_candidates(cands)

