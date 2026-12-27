# @orig_class: CComponentAddOnSkill (boss/monster wiring parity test)
extends SceneTree

var _passed: int = 0
var _failed: int = 0


func _check(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		printerr("FAIL: " + msg)


func _init() -> void:
	var addon := ComponentAddOnSkill.new(0, 4)
	_check(addon.skill_registry.size() == 13, "skill_registry must contain 13 skills (0..12)")
	for i: int in range(13):
		_check(addon.get_skill_by_type(i) != null, "skill slot %d must be registered" % i)
	_check(addon.get_skill_by_type(12) is RPGSkillRectNuclearBombBoss, "slot 12 must be RPGSkillRectNuclearBombBoss")
	_check(addon.get_skill_by_type(11) is RPGSkillThrowNuclearBomb, "slot 11 must be RPGSkillThrowNuclearBomb")
	_check(addon.get_skill_by_type(0) is RpgSkillDirBomb, "slot 0 must be RpgSkillDirBomb")

	# Slot formula check: slot[i] = i + count * (rand % 20)
	var slots4: Array[int] = addon.init_skill_slots(4, 1234)
	_check(slots4.size() == 4, "init_skill_slots(4) size == 4")
	for i: int in range(4):
		_check(slots4[i] % 4 == i and slots4[i] >= 0 and slots4[i] < 80, "slots4[%d] in valid band" % i)

	var slots12: Array[int] = addon.init_skill_slots(12, 1234)
	_check(slots12.size() == 12, "init_skill_slots(12) size == 12")
	for i: int in range(12):
		_check(slots12[i] % 12 == i and slots12[i] >= 0 and slots12[i] < 240, "slots12[%d] in valid band" % i)

	# Packet dispatch check (sub_7C6E46: 541, 542, 543)
	var got_541: Array[int] = [0]
	var got_542: Array[int] = [-1]
	var got_543: Array[int] = [0]
	addon.packet_541_cb = func(_p: Dictionary) -> void: got_541[0] += 1
	addon.packet_542_cb = func(st: int, _sk: Variant, _p: Dictionary) -> void: got_542[0] = st
	addon.packet_543_cb = func(_p: Dictionary) -> void: got_543[0] += 1

	_check(not addon.handle_skill_packet(540, {}), "opcode 540 must return false")
	_check(addon.handle_skill_packet(541, {"slot": 0}) and got_541[0] == 1, "opcode 541 dispatches sub_7C2091")
	_check(addon.handle_skill_packet(542, {"skill_type": 12}) and got_542[0] == 12, "opcode 542 dispatches slot 12 boss skill")
	_check(addon.handle_skill_packet(543, {"sub_op": 5}) and got_543[0] == 1, "opcode 543 sub_op 5 dispatches sub_7C44B2")
	_check(addon.handle_skill_packet(543, {"sub_op": 4}) and got_543[0] == 1, "opcode 543 sub_op != 5 does not fire cb")

	# Boss/monster component wiring checks
	var sc := StageClearComponent.new()
	_check(sc.skill_addon != null, "StageClearComponent has skill_addon")
	sc.init_stage_clear(100)
	_check(sc.skill_slots.size() == 4, "StageClearComponent initializes 4 skill slots")
	_check(sc.handle_monster_packet(542, {"skill_type": 12}), "StageClearComponent routes pkt 542 to skill_addon")

	var s2 := MonSeason2Component.new()
	_check(s2.skill_addon != null and s2.skill_provider != null, "MonSeason2Component has skill_addon + skill_provider")
	_check(s2.skill_slots.size() == 4, "MonSeason2Component initializes 4 skill slots from skill_provider")
	_check(s2.handle_monster_packet(541, {}), "MonSeason2Component routes pkt 541 to skill_addon")

	var ib := IamBossComponent.new()
	_check(ib.skill_addon != null, "IamBossComponent has skill_addon")
	var empty_bombers: Array[GOBomber] = []
	ib.init_mode(empty_bombers, 0, 10)
	_check(ib.c_slot_buf_100.size() == 12, "IamBossComponent fills 12 skill slots in c_slot_buf_100")
	_check(ib.on_packet(542, {"skill_type": 12}), "IamBossComponent routes pkt 542 to skill_addon")

	var rpg := RPGComponent.new()
	_check(rpg.skill_addon != null, "RPGComponent inherits skill_addon")
	_check(rpg.addons.count(rpg.skill_addon) == 1, "RPGComponent registers skill_addon exactly once")
	_check(rpg.on_packet(543, {"sub_op": 5}), "RPGComponent routes pkt 543 to skill_addon")

	print("test_boss_skill_addon: passed=%d failed=%d" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)
