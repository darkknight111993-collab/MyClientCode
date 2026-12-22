#ifndef GAME_STAGE_ORCHESTRATION_TYPES_H
#define GAME_STAGE_ORCHESTRATION_TYPES_H

// ===== CGameStage field layout (ctor 0x0070CBAF, vtable+588=0x00718AC8, vtable+620=0x0070EEF3) =====
//   this[5342] (+0x5378): CGameClock* cached from active CGameContext (sub_6E204D)
//   this[5343] (+0x537C): bool exit_flag (set 1 in sub_708FFE, breaks sub_71BF9A loop early)
//   this[5394] (+0x5448): CGameResultDocument* (58040 B, sub_6F987B, recreated in sub_718AC8)
//   this[5395] (+0x544C): CGameResultRewardDlg* (8396 B, sub_6FEB99)
//   this[5396] (+0x5450): CMonSeason2ResultDlg* / CRPGGameResultDlg*
//   this[5402] (+0x5468): int bonus_swap_state (0..3, sub_70C5DC)
//   this[5403] (+0x546C): int saved_context_index (default -1, sub_70C5DC)
//   this[5404] (+0x5470): std::list<CComponent*> backup_components
//   this[5407] (+0x547C): CGameContext* active_context (getter sub_6FFFDB)
//   this[5408] (+0x5480): int active_context_index (sub_704E16)
//   this[5409] (+0x5484): CGameContext** game_contexts_begin
//   this[5410] (+0x5488): CGameContext** game_contexts_end
//   this[5413] (+0x5494): std::list<CComponent*> active_components (ticked by sub_708BF6 via vt+20)
//   this[5417] (+0x54A4): CGameStrategy* (factory sub_700F05)
//   this[5418] (+0x54A8): CGameQuestWnd*   (3380 B, sub_7E54F0, RPG mode 17 only)
//   this[5419] (+0x54AC): CGameMiniMapWnd* (1344 B, sub_7E36D6, RPG mode 17 only)
//   this[5420] (+0x54B0): CGamePartyWnd*   (16236 B, sub_7E3A0E, RPG mode 17 only)
//   this[5473] (+0x5584): RPG/RPG_ChatBg sprite handle (sub_700F05)
//   this[5498] (+0x55E8): int shake_ticks (sub_70151D)
//   this[5499] (+0x55EC): int shake_amplitude (sub_70151D)
//   this[5561] (+0x56E4): CLuckyCardSelectDlg* (4144 B, sub_5E905B)
//   +22280     (+0x5708): bool stage_advancing_a (sub_71AD24)
//   +22281     (+0x5709): bool stage_advancing_b (sub_71AD24)
//   +19700     (+0x4CF4): int stage_ready_flag (reset to 0 in sub_71AD24)

// ===== CGameContext field offsets (ctor 0x006EE9C9) =====
//   +0x1DF040: CPlayMap* play_map (sub_6E206E)
//   +0x1DF05C: CGameClock match_clock (sub_6E204D / sub_6E1F1C)
//   +0x1DF0D8: int is_bonus_context (sub_6E1FF9)
//   sub_6E1F05: std::vector<CGOBomber*>*
//   sub_6E2007: bool match_finished

// ===== Countdown SFX & Strategy constants =====
//   COUNTDOWN_SFX_ID = 165
//   COUNTDOWN_MIN_MS = 1001
//   COUNTDOWN_MAX_OFFSET = 0x2326 (9999 - 1001 = 8998)
//   sub_988CCC(map_theme_id): returns (map_theme_id == 113 || map_theme_id == 115)
//   sub_700F05 strategy factory priority:
//     1. cpp_game_type == 17            -> CRPGGameStrategy (sub_7E6E28)
//     2. is_bonus_stage != 0            -> CNormalGameStrategy(0) (sub_7E6DBD)
//     3. cpp_game_type in {18, 21, 25}  -> CNormalGameStrategy(1) (sub_7E6DF2)
//     4. sub_988CCC(map_theme_id)       -> CMonSeason2GameStrategy (sub_7E6E5C)
//     5. map_theme_id == 114            -> CConfusedFightGameStrategy (sub_7E6E90)
//     6. default                        -> CNormalGameStrategy(0) (sub_7E6DBD)

// ===== Relevant globals (referenced in sub_700F05 / sub_70C5DC / sub_708FFE / sub_70151D) =====
//   dword_E60884: Room / session info (sub_8E78DB game_type, sub_8E7E3F bonus_flag, sub_8E9977 map_id)
//   dword_E60930: CDynamicMapMan (sub_6DC025 cur_idx, sub_6DC339 map_theme_id)
//   dword_E60880: Local player manager (sub_99AEE3 local_player_count)
//   dword_E6092C: Stage manager (sub_8F391D target cpp_stage_id: 20 lobby, 11 prepare)
//   dword_E6083C: Sound manager (sub_6734D5 SFX, sub_67371F BGM)
//   dword_EA4F70..dword_EA4FAC: 8-dir shake offset table { (+a,+a),(+a,-a),(-a,+a),(0,-a),(-a,-a),(+a,0),(0,+a),(-a,0) }

#endif
