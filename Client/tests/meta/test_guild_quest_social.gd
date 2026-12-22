# @orig_class: CGuildMessageManager
# @orig_class: CGuildMarkDrawer
# @orig_class: CGuildInfoDlg
# @orig_class: CGuildInfoWnd
# @orig_class: CGuildUserListWnd
# @orig_class: CGuildAdminWnd
# @orig_class: CGuildBBSWnd
# @orig_class: CGuildNoticeDlg
# @orig_class: CGuildWnd
# @orig_class: CMyGuildWnd
# @orig_class: CMakeGuildDlg
# @orig_class: CGuildNameChange
# @orig_class: CGamePartyWnd
# @orig_class: CUserQuestLog
# @orig_class: CQuestWidget
# @orig_class: CQuestNoticeDlg
# @orig_class: CQuestBasicWnd
# @orig_class: CQuestExtensiveWnd
# @orig_class: CQuestDialog
# @orig_class: CQuestWnd
# @orig_class: CDailyQuestDlg
# @orig_class: CDailyQuestNaviWnd
# @orig_class: CGameQuestWnd
# @orig_class: CRPGQuestDlg
# @orig_class: CGODailyQuestButton
# @orig_class: CGOMissionGlyph
# @orig_class: CMissionTimerEffect
# @orig_class: CEventManager
# @orig_class: CGORoulette
# @orig_class: CChatCommand
# @orig_class: CChatIgnoreDlg
# @orig_class: CGOChatBalloon
# @orig_class: CDenyWhisperListDlg
# @orig_class: CFriendSearchDlg
# @orig_class: CCoupleManager
# @orig_class: CCoupleHelper
# @orig_class: CCoupleWnd
# @orig_class: CCoupleProposeDlg
# @orig_class: CGOCoupleNeedleEffect
# @orig_class: CProfileMgr
# @orig_class: CClientProfileMgr
# @orig_class: CLevelUpDlg
# @orig_class: CGORPGLevelUp
# @orig_class: CLevelIconDrawer
# @orig_class: CGradeIconDrawer
# @orig_class: CTitleMissionView
# @orig_class: CTitleWnd
# @orig_class: CUserTitleDoneNotifier
class_name TestGuildQuestSocial
extends RefCounted


func _check(cond: bool, msg: String, failures: Array[String]) -> void:
	if not cond:
		failures.append(msg)


func _test_guild_and_party(failures: Array[String]) -> void:
	var inv: ItemInventoryNew = ItemInventoryNew.new()
	var mk: MakeGuildDlg = MakeGuildDlg.new()
	_check(mk.confirm_create("CrazyBombers", inv) and inv.lucci_balance == 3000, "MakeGuildDlg should deduct 2000 Lucci", failures)

	var my_g: MyGuildWnd = MyGuildWnd.new()
	my_g.local_member_grade = GuildUserListWnd.GRADE_MASTER
	my_g.select_tab(2)
	_check(my_g.can_access_admin() and my_g.active_tab == 2, "MyGuildWnd master should access admin tab", failures)
	my_g.info_wnd.update_info(1001, "CrazyBombers", 500, 3, "Welcome")
	my_g.user_list_wnd.upsert_member("Player1", GuildUserListWnd.GRADE_MASTER, true)
	my_g.admin_wnd.add_applicant("Bazzi")
	_check(my_g.admin_wnd.approve_applicant("Bazzi", my_g.user_list_wnd) and my_g.user_list_wnd.count_online() == 2, "Approving applicant should add member to roster", failures)

	var pid: int = my_g.bbs_wnd.create_post("Player1", "Rules", "Have fun!")
	_check(my_g.bbs_wnd.posts.size() == 1 and my_g.bbs_wnd.delete_post(pid), "GuildBBSWnd post create and delete", failures)

	var msg_mgr: GuildMessageManager = GuildMessageManager.new(50)
	msg_mgr.push_message("Player1", "Hi guild!", 1)
	var notice_dlg: GuildNoticeDlg = GuildNoticeDlg.new()
	notice_dlg.save_notice("Raid at 8PM", msg_mgr)
	_check(msg_mgr.notice_text == "Raid at 8PM" and msg_mgr.messages.size() == 1, "GuildNoticeDlg and message log should sync", failures)

	var rename_dlg: GuildNameChange = GuildNameChange.new()
	_check(rename_dlg.rename_guild(my_g.info_wnd, "HyperBombers") and my_g.info_wnd.guild_name == "HyperBombers", "GuildNameChange should update guild name", failures)

	var info_dlg: GuildInfoDlg = GuildInfoDlg.new()
	info_dlg.inspect_guild(1001, "HyperBombers", "Player1", 2, 3)
	var mark_drawer: GuildMarkDrawer = GuildMarkDrawer.new()
	mark_drawer.register_mark(1001, "Guild/Mark_01")
	_check(info_dlg.is_open and mark_drawer.get_mark_key(1001) == "Guild/Mark_01", "GuildInfoDlg and GuildMarkDrawer should store guild metadata", failures)

	var g_base: GuildWnd = GuildWnd.new()
	_check(g_base.info_wnd != null, "GuildWnd base should initialize child tabs", failures)

	var party: GamePartyWnd = GamePartyWnd.new()
	party.create_party("Player1")
	_check(party.add_member("Dizni") and party.party_members.size() == 2, "GamePartyWnd should add member", failures)
	_check(party.remove_member("Player1") and party.leader_name == "Dizni", "Removing leader should promote next member", failures)


func _test_quests_missions_events(failures: Array[String]) -> void:
	var inv: ItemInventoryNew = ItemInventoryNew.new()
	var log: UserQuestLog = UserQuestLog.new()
	var qdlg: QuestDialog = QuestDialog.new()
	qdlg.offer_quest(10, "Pop 2 Bots")
	_check(qdlg.confirm_accept(log, 2, 350), "QuestDialog should add quest 10 to log", failures)
	log.accept_quest(11, "Daily Play", 1, 150, true)

	var rpg_q: RPGQuestDlg = RPGQuestDlg.new(3)
	_check(rpg_q.required_stage_level == 3, "RPGQuestDlg should preserve stage requirement", failures)

	var qwnd: QuestWnd = QuestWnd.new()
	qwnd.sync_all(log)
	_check(qwnd.basic_wnd.listed_quests.size() == 2, "QuestWnd should list 2 active quests", failures)

	var widget: QuestWidget = QuestWidget.new()
	var daily_dlg: DailyQuestDlg = DailyQuestDlg.new()
	var daily_navi: DailyQuestNaviWnd = DailyQuestNaviWnd.new()
	var game_q: GameQuestWnd = GameQuestWnd.new()
	var daily_btn: GODailyQuestButton = GODailyQuestButton.new()

	log.advance_quest(10, 2)
	widget.sync_from_log(log)
	daily_dlg.refresh_daily(log)
	daily_navi.update_badge(log)
	game_q.sync_objectives(log)
	daily_btn.set_alert(daily_navi.pending_daily_count > 0)
	_check(widget.has_claimable and daily_dlg.daily_quests.size() == 1 and daily_btn.alert_active, "Quest HUD widgets should reflect claimable + daily states", failures)

	var reward: int = log.claim_reward(10, inv)
	var notice: QuestNoticeDlg = QuestNoticeDlg.new()
	notice.show_quest_complete("Pop 2 Bots", reward)
	_check(reward == 350 and inv.lucci_balance == 5350 and notice.is_open, "Claiming quest should grant 350 Lucci", failures)

	var glyph: GOMissionGlyph = GOMissionGlyph.new()
	glyph.show_mission_result(true, 10)
	var timer: MissionTimerEffect = MissionTimerEffect.new()
	timer.start_timer(5000)
	_check(glyph.mission_cleared and timer.urgent_mode and not timer.step_ms(5000), "Mission glyph and timer should run cleanly", failures)

	var ev_mgr: EventManager = EventManager.new()
	ev_mgr.register_event(1, "2x Lucci Weekend", 2.0, true)
	_check(ev_mgr.get_total_lucci_multiplier() == 2.0, "EventManager should apply 2x multiplier", failures)

	var roul: GORoulette = GORoulette.new()
	roul.start_spin(2)
	_check(roul.step_spin() == 0 and roul.step_spin() > 0, "GORoulette should award prize on final tick", failures)


func _test_social_chat_progression_and_runtime(failures: Array[String]) -> void:
	var cmd: ChatCommand = ChatCommand.new()
	var parsed: Dictionary = cmd.parse("/w Dizni hello there")
	_check(int(parsed["cmd"]) == ChatCommand.CMD_WHISPER and str(parsed["target"]) == "Dizni", "ChatCommand should parse whisper target", failures)

	var ign: ChatIgnoreDlg = ChatIgnoreDlg.new()
	_check(ign.add_ignore("Spammer") and ign.is_ignored("Spammer"), "ChatIgnoreDlg should mute user", failures)

	var deny: DenyWhisperListDlg = DenyWhisperListDlg.new()
	deny.block_sender("Spammer")
	_check(not deny.can_receive_whisper("Spammer") and deny.can_receive_whisper("Friend"), "DenyWhisperListDlg should filter blocked whispers", failures)

	var fsearch: FriendSearchDlg = FriendSearchDlg.new()
	_check(fsearch.search(["Dao", "Dizni", "Bazzi"], "di").size() == 1, "FriendSearchDlg should find Dizni", failures)

	var balloon: GOChatBalloon = GOChatBalloon.new()
	balloon.show_message(0, "GG!", 100, 120, 2)
	_check(balloon.step_balloon(104, 120) and not balloon.step_balloon(108, 120), "GOChatBalloon should expire in 2 ticks", failures)

	var cmgr: CoupleManager = CoupleManager.new()
	var prop: CoupleProposeDlg = CoupleProposeDlg.new()
	_check(prop.send_proposal("Dizni", "Be my partner!", cmgr) and cmgr.is_coupled(), "CoupleProposeDlg should establish couple", failures)
	cmgr.add_love_points(500)
	var cwnd: CoupleWnd = CoupleWnd.new()
	cwnd.sync_from_manager(cmgr)
	_check(cwnd.couple_level == 2 and cwnd.bonus_exp_pct == 10, "CoupleWnd should show Lv2 and 10% EXP bonus", failures)
	var cfx: GOCoupleNeedleEffect = GOCoupleNeedleEffect.new()
	cfx.trigger_at(50, 50, 2)
	_check(cfx.step_effect() and not cfx.step_effect(), "GOCoupleNeedleEffect should finish in 2 ticks", failures)

	var base_prof: ProfileMgr = ProfileMgr.new()
	_check(base_prof.add_exp(200) == 1 and base_prof.level == 2, "ProfileMgr should level up at 200 EXP", failures)
	var lvl_dlg: LevelUpDlg = LevelUpDlg.new()
	lvl_dlg.open_for_level(2, 300)
	var lvl_fx: GORPGLevelUp = GORPGLevelUp.new()
	lvl_fx.trigger_at(80, 80, 2, 2)
	_check(lvl_dlg.is_open and lvl_fx.step_effect() and not lvl_fx.step_effect(), "LevelUpDlg and GORPGLevelUp should activate", failures)
	_check(LevelIconDrawer.get_icon_key(11) == "UI/LevelIcon_02" and GradeIconDrawer.get_grade_key(4) == "UI/GradeTier_4", "Level & grade icon keys should match", failures)

	var twnd: TitleWnd = TitleWnd.new()
	var tview: TitleMissionView = TitleMissionView.new(7, "Bomb Master", 2)
	var tnot: UserTitleDoneNotifier = UserTitleDoneNotifier.new()
	twnd.register_title(tview)
	if tview.advance(2):
		tnot.notify_unlocked(tview.title_id, tview.title_name)
	_check(twnd.equip_title(7, base_prof) and base_prof.equipped_title_id == 7 and not tnot.pop_next().is_empty(), "TitleWnd + Notifier should unlock and equip title", failures)

	# Full runtime integration: AppContext + MatchController reward flow
	var ctx: AppContext = AppContext.new()
	ctx.event_mgr.register_event(99, "Double Lucci", 2.0, true)
	var mc: MatchController = MatchController.new(ctx)
	mc.load_map({"cols": 11, "rows": 9, "tiles": [], "spawns": [[1, 1], [9, 7]]}, {}, "Patrit01", 1, 123)
	mc.bombers[1].is_dead = true
	mc.step_tick()
	var summary: Dictionary = ctx.user_dynamic_info.export_summary()
	_check(int(summary["wins"]) == 1 and int(summary["exp"]) == 100, "Winning match should award profile win + 100 EXP", failures)
	_check(ctx.item_inventory.lucci_balance == 5240, "2x event should award 240 Lucci on win", failures)
	_check(ctx.quest_log.claim_reward(1, ctx.item_inventory) == 250, "Daily win quest should become claimable after match win", failures)
	_check(ctx.user_quest_man.completed_quest_ids.has(1), "Winning match syncs completed quest #1 to UserQuestMan", failures)


func run() -> Array[String]:
	var failures: Array[String] = []
	_test_guild_and_party(failures)
	_test_quests_missions_events(failures)
	_test_social_chat_progression_and_runtime(failures)
	return failures
