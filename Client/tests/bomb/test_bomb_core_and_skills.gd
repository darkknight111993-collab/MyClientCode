# @orig_class: CAIGoalBomb
# @orig_class: CBombDecoMan
# @orig_class: CBombMissileCollider
# @orig_class: CBombOwner
# @orig_class: CBombOwnerDomino
# @orig_class: CBombOwnerMonster
# @orig_class: CBombOwnerNotBomber
# @orig_class: CBombUseAble
# @orig_class: CGOBomb
# @orig_class: CGOBombDomino
# @orig_class: CGOBombSprinkler
# @orig_class: CGOGameBomb
# @orig_class: CGOSealBomb
# @orig_class: CGOSnowBomb
# @orig_class: CGOSpecialThrowBomb
# @orig_class: CRPGBombDecoItem
# @orig_class: IGridBaseBombUseAbleObject
# @orig_class: CGOEffectBombExplosion
# @orig_class: CGOBombExplosionEffect
# @orig_class: CGOShipEffectSharkEatBomb
# @orig_class: CGOFallingNuclearBomb
# @orig_class: CGONpcBombMissile
# @orig_class: CGOSkillBombMissile
# @orig_class: CGORPGSkillCrossBomb
# @orig_class: CRpgSkillDirBomb
# @orig_class: CRpgSkillCrossBomb
# @orig_class: CRPGSkillBombMissile
# @orig_class: CRPGSkillNuclearBomb
# @orig_class: CRPGSkillFallingNuclearBomb
# @orig_class: CRPGSkillThrowNuclearBomb
# @orig_class: CRPGSkillRectNuclearBombBoss
# @orig_class: CPresentBombBox
# @orig_class: CHiddenCatchBomb
# @orig_class: CHiddenCatchBombOperator
class_name TestBombCoreAndSkills
extends RefCounted


func _check(cond: bool, msg: String, failures: Array[String]) -> void:
	if not cond:
		failures.append(msg)


func run() -> Array[String]:
	var failures: Array[String] = []

	var owner_base: BombOwner = BombOwner.new()
	var owner_domino: BombOwnerDomino = BombOwnerDomino.new()
	var owner_monster: BombOwnerMonster = BombOwnerMonster.new()
	var owner_other: BombOwnerNotBomber = BombOwnerNotBomber.new()
	_check(owner_base != null and owner_domino != null and owner_monster != null and owner_other != null, "BombOwner hierarchy instantiation", failures)

	var deco_man: BombDecoMan = BombDecoMan.new()
	var ai_goal: AIGoalBomb = AIGoalBomb.new()
	var collider: BombMissileCollider = BombMissileCollider.new()
	var usable: BombUseAble = BombUseAble.new()
	var grid_usable: IGridBaseBombUseAbleObject = IGridBaseBombUseAbleObject.new()
	var deco_item: RPGBombDecoItem = RPGBombDecoItem.new()
	_check(deco_man != null and ai_goal != null and collider != null and usable != null and grid_usable != null and deco_item != null, "Bomb helpers instantiation", failures)

	var bomb: GOBomb = GOBomb.new()
	var game_bomb: GOGameBomb = GOGameBomb.new()
	var domino: GOBombDomino = GOBombDomino.new()
	var sprinkler: GOBombSprinkler = GOBombSprinkler.new()
	var seal_bomb: GOSealBomb = GOSealBomb.new()
	var snow_bomb: GOSnowBomb = GOSnowBomb.new()
	var throw_bomb: GOSpecialThrowBomb = GOSpecialThrowBomb.new()
	_check(bomb != null and game_bomb != null and domino != null and sprinkler != null, "Core bomb subclasses instantiation", failures)
	_check(seal_bomb != null and snow_bomb != null and throw_bomb != null, "Special bomb subclasses instantiation", failures)

	var fx_exp: GOEffectBombExplosion = GOEffectBombExplosion.new()
	var bomb_fx: GOBombExplosionEffect = GOBombExplosionEffect.new(4)
	_check(bomb_fx.template_name == "BombExplosion/BombExplosion004" and bomb_fx.activate_at(80, 119) and bomb_fx.is_valid, "GOBombExplosionEffect binds BombExplosion004 and activates", failures)
	var finished_fx: bool = false
	for _bf in range(20):
		if bomb_fx.step_anim() == 3:
			finished_fx = true
			break
	_check(finished_fx and not bomb_fx.is_valid, "GOBombExplosionEffect auto-invalidates on step_anim return 3", failures)
	var shark_fx: GOShipEffectSharkEatBomb = GOShipEffectSharkEatBomb.new()
	var nuclear: GOFallingNuclearBomb = GOFallingNuclearBomb.new()
	var npc_missile: GONpcBombMissile = GONpcBombMissile.new()
	var skill_missile: GOSkillBombMissile = GOSkillBombMissile.new()
	var cross_bomb: GORPGSkillCrossBomb = GORPGSkillCrossBomb.new()
	_check(fx_exp != null and bomb_fx != null and shark_fx != null and nuclear != null, "M5 explosion effects instantiation", failures)
	_check(npc_missile != null and skill_missile != null and cross_bomb != null, "M5 missile and cross bomb instantiation", failures)

	var dir_skill: RpgSkillDirBomb = RpgSkillDirBomb.new()
	var cross_skill: RpgSkillCrossBomb = RpgSkillCrossBomb.new()
	var missile_skill: RPGSkillBombMissile = RPGSkillBombMissile.new()
	var nuc_skill: RPGSkillNuclearBomb = RPGSkillNuclearBomb.new()
	var fall_nuc_skill: RPGSkillFallingNuclearBomb = RPGSkillFallingNuclearBomb.new()
	var throw_nuc_skill: RPGSkillThrowNuclearBomb = RPGSkillThrowNuclearBomb.new()
	var rect_nuc_boss: RPGSkillRectNuclearBombBoss = RPGSkillRectNuclearBombBoss.new()
	_check(dir_skill != null and cross_skill != null and missile_skill != null, "M5 directional/missile RPG skills", failures)
	_check(nuc_skill != null and fall_nuc_skill != null and throw_nuc_skill != null and rect_nuc_boss != null, "M5 nuclear RPG skills", failures)

	var present_box: PresentBombBox = PresentBombBox.new()
	var hc_bomb: HiddenCatchBomb = HiddenCatchBomb.new()
	var hc_op: HiddenCatchBombOperator = HiddenCatchBombOperator.new()
	_check(present_box != null and hc_bomb != null and hc_op != null, "M5 present box & hidden catch bomb", failures)

	return failures
