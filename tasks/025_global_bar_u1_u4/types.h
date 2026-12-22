// Verified offsets & constants from AnalizeVNClient/ca_unpacked.exe.i64
#pragma once

// --- U1: return value of sub_5E1C29 (0x005E1C29) ---
enum {
    GLOBAL_BAR_V5_VN     = 43, // 0x2B when sub_40176C(7) == 0 or sub_8DAF28() != 0
    GLOBAL_BAR_V5_GLOBAL = 0,  // when sub_40176C(7) != 0 && sub_8DAF28() == 0
};

// --- CGlobalButtonDlg button IDs ---
enum {
    ID_BT_MENU          = 6000, // 0x1770
    ID_BT_BACK          = 6001, // 0x1771
    ID_BT_SHOP          = 6002, // 0x1772
    ID_BT_SQUARE        = 6003, // 0x1773 (dead code in VN)
    ID_BT_LOBBY         = 6004, // 0x1774 (dead code in VN)
    ID_BT_USER_MARKET   = 6005, // 0x1775
    ID_BT_COUPON_SHOP   = 6006, // 0x1776  x = v5 + 219, y = 6
    ID_BT_BASKET        = 6007, // 0x1777
    ID_BT_MMARBLE       = 6008, // 0x1778
    ID_BT_MARBLE_COIN   = 6009, // 0x1779
    ID_BT_GACHAPON      = 6010, // 0x177A
    ID_BT_QUEST         = 6011, // 0x177B
    ID_BT_MYITEM        = 6012, // 0x177C
    ID_BT_MESSENGER     = 6013, // 0x177D
    ID_BT_EXIT          = 6014, // 0x177E
    ID_BT_TOURNAMENT    = 6016, // 0x1780
    ID_BT_MAGIC         = 6017, // 0x1781  x = v5 + 216, y = 6
    ID_BT_MAGIC_MARKET  = 6018, // 0x1782  x = v5 + 280, y = 6
    ID_BT_PLANT_TREE    = 6019, // 0x1783  x = v5 + 212, y = 4
    ID_BT_CONFUSED      = 6020, // 0x1784  (367, 7)
    ID_BT_CONFUSED_ALT  = 6021, // 0x1785  (U3: no creator in VN binary)
    ID_BT_SNOWY_CHAMP   = 6022, // 0x1786
    ID_BT_IAM_BOSS      = 6023, // 0x1787  x = v5 + 212, y = 0
    ID_BT_BIG_LUCK_BOX  = 6024, // 0x1788
    ID_BT_TL_SHOP       = 6025, // 0x1789
    ID_BT_SEA_CHAMP     = 6026, // 0x178A  (U3: no creator in VN binary)
    ID_BT_SPECIAL_LOGIN = 6027, // 0x178B  (426, 5)
    ID_BT_ATTEND_KING   = 6028, // 0x178C
    ID_BT_BIG_EVENT     = 6029, // 0x178D  x = v5 + 212, y = 3
    ID_BT_BNB_OLYMPIC   = 6030, // 0x178E  (U3: no creator in VN binary)
    ID_BT_QUEST_MARBLE  = 6031, // 0x178F  x = this[10542] + 212, y = 4
    ID_BT_CA_HERO       = 6032, // 0x1790  (380, 3)
    ID_BT_LEVEL_BAR     = 6033, // 0x1791  x = v5 + 212, y = 3
    ID_BT_CAPOINT_BAR   = 6034, // 0x1792  x = v5 + 212, y = 3
    ID_BT_TOGGLE_UI     = 6035, // 0x1793  (2, 4)
    ID_BT_FUNFUN_BINGGO = 6042, // 0x179A  (U3: no creator in VN binary)
};

// --- CGlobalButtonDlg button slot table (base = 0x00D4, stride = 0x02C8 = 712 B) ---
enum {
    SLOT_OFF_BT_BACK          = 0x00D4, // 6001
    SLOT_OFF_BT_SQUARE        = 0x039C, // 6003 (dead in VN)
    SLOT_OFF_BT_LOBBY         = 0x0664, // 6004 (dead in VN)
    SLOT_OFF_BT_SHOP          = 0x092C, // 6002
    SLOT_OFF_BT_PROMO_BOX     = 0x0BF4, // 6007..6009/6024/6025 (this[765])
    SLOT_OFF_BT_GACHAPON      = 0x0EBC, // 6010 (this[943])
    SLOT_OFF_BT_QUEST         = 0x1184, // 6011
    SLOT_OFF_BT_MYITEM        = 0x144C, // 6012
    SLOT_OFF_BT_EXIT          = 0x1714, // 6014
    SLOT_OFF_BT_USER_MARKET   = 0x19DC, // 6005
    SLOT_OFF_BT_COUPON_SHOP   = 0x1CA4, // 6006
    SLOT_OFF_BT_TOURNAMENT    = 0x1F6C, // 6016 (this[2011])
    SLOT_OFF_SLOT12_DEAD      = 0x2234, // this[2189] (stripped: nullsub_1289)
    SLOT_OFF_BT_MAGIC         = 0x24FC, // 6017 (this[2367])
    SLOT_OFF_BT_MAGIC_MARKET  = 0x27C4, // 6018 (this[2545])
    SLOT_OFF_BT_PLANT_TREE    = 0x2A8C, // 6019
    SLOT_OFF_BT_QUEST_MARBLE  = 0x2D54, // 6031
    SLOT_OFF_BT_BIG_EVENT     = 0x301C, // 6029 (this[3079], target of sub_5DF7C6)
    SLOT_OFF_SLOT18_DEAD      = 0x32E4, // this[3257] (stripped: nullsub_1290)
    SLOT_OFF_BT_PTR_SQ_LOBBY  = 0x3B40, // this[3792] -> &BT_SQUARE or &BT_LOBBY
    SLOT_OFF_BT_MENU          = 0x3B44, // 6000
    SLOT_OFF_BT_MESSENGER     = 0x3E0C, // 6013
    SLOT_OFF_BT_SNOWY_CHAMP   = 0x40D4, // 6022 (this[4149])
    SLOT_OFF_BT_ATTEND_KING   = 0x4664, // 6028 (this[4505])
    SLOT_OFF_BT_SPECIAL_LOGIN = 0x492C, // 6027 (this[4683])
    SLOT_OFF_BT_IAM_BOSS      = 0x4BF4, // 6023 (this[4861])
    SLOT_OFF_BT_LEVEL_BAR     = 0x5184, // 6033
    SLOT_OFF_BT_CAPOINT_BAR   = 0x544C, // 6034
    SLOT_OFF_MENU_DLG_PTR     = 0x9D20, // CGlobalButtonMenuDlg*
    SLOT_OFF_ANIM_PROMO       = 0x9D34, // Promo box anim
    SLOT_OFF_ANIM_TOURNAMENT  = 0x9DC4, // Etc/TournamentAni
    SLOT_OFF_ANIM_PLANT_TREE  = 0x9E54, // Etc/PlantTreeAni
    SLOT_OFF_ANIM_SNOWY_CHAMP = 0xA008, // Lobby/ItemSnowyChampAni
    SLOT_OFF_ANIM_IAM_BOSS    = 0xA098, // Lobby/ItemIamBossAni
    SLOT_OFF_ANIM_ATTEND_KING = 0xA1B8, // Lobby/ItemAttanceKing
    SLOT_OFF_ANIM_SPEC_LOGIN  = 0xA248, // Lobby/ItemSpecialLogin
    SLOT_OFF_ANIM_LEVEL_BAR   = 0xA368, // lobby/levelupupup
    SLOT_OFF_ANIM_CAPOINT_BAR = 0xA3F8, // lobby/CAPointGlobalAni
    SLOT_OFF_SAVED_V5         = 0xA4B8, // this[10542] = v5 (43 in VN)
};

// --- CGlobalButtonMenuDlg button table (base = 0x00D8, stride = 0x0390 = 912 B) ---
enum {
    MENU_OFF_SHOP        = 0x00D8, // idx 0 -> sub_4AD1D4
    MENU_OFF_MYITEM      = 0x0468, // idx 1 -> sub_4AD1E3
    MENU_OFF_MYINFO      = 0x07F8, // idx 2 -> sub_4AD1F2
    MENU_OFF_MYGUILD     = 0x0B88, // idx 3 -> sub_4AD21F
    MENU_OFF_MYQUEST     = 0x0F18, // idx 4 -> sub_4AD201
    MENU_OFF_USER_MARKET = 0x12A8, // idx 5 -> sub_4AD455
    MENU_OFF_MESSENGER   = 0x1638, // idx 6 -> sub_4AD210
    MENU_OFF_OPTION      = 0x19C8, // idx 7 -> (no wrapper)
    MENU_OFF_HELP        = 0x1D58, // idx 8 -> sub_4AD22E (disabled on ch200 / HiddenCatch)
    MENU_OFF_BACK        = 0x20E8, // idx 9 -> sub_4AD1C5
    MENU_OFF_EXIT        = 0x2478, // idx 10 -> (no wrapper)
};

// --- Stage IDs ---
enum {
    STAGE_SERVER       = 10,
    STAGE_LOBBY        = 11,
    STAGE_PREPARE      = 12,
    STAGE_SHOP         = 14,
    STAGE_USER_MARKET  = 19,
    STAGE_LOBBY_SQUARE = 20,
    STAGE_MAGIC_MARKET = 21,
    STAGE_SQUARE       = 22,
};
