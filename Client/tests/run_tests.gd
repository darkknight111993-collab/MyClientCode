extends SceneTree


func _core_suites() -> Array:
	return [
		TestGameObject.new(),
		TestGameClock.new(),
		TestServerSyncTimer.new(),
		TestSensorTrigger.new(),
		TestStage.new(),
		TestGameStage.new(),
		TestTileGrid.new(),
	]


func _system_suites() -> Array:
	return [
		TestMapAction.new(),
		TestSystemManagers.new(),
		TestRuntimeVerticalSlice.new(),
		TestAIGoalsAndBattle.new(),
		TestAICoreFoundation.new(),
		TestAIGridMan.new(),
		TestAIGoalEvaluators.new(),
		TestHudAndBattleFx.new(),
		TestMonstersBossesAndSkills.new(),
		TestSpecialGameModes.new(),
		TestInventoryAvatarPet.new(),
		TestLobbyLadderSquare.new(),
		TestGuildQuestSocial.new(),
		TestThreePhasesE2E.new(),
		TestSpecialTiles.new(),
		TestShipMechanics.new(),
		TestMatrixBatches004To019.new(),
	]


func _bomb_suites() -> Array:
	return [
		TestBombCoreAndSkills.new(),
		TestBombModesAndBombers.new(),
	]


func _stage_suites() -> Array:
	return [
		TestStageScreens.new(),
	]


func _ui_suites() -> Array:
	return [
		TestUIFramework.new(),
		TestGlobalComponents.new(),
	]


func _tile_suites() -> Array:
	return [
		TestGOTile.new(),
		TestGOTileFixed.new(),
		TestGOTileGround.new(),
		TestGOTileLap.new(),
		TestGOTileDecorator.new(),
		TestGOTilePassable.new(),
		TestGOTileStatic.new(),
		TestGOTileStaticLucci.new(),
		TestGOTileStaticReactive.new(),
		TestGOTileStaticButton.new(),
		TestGOTileStaticFishing.new(),
		TestGOTileBox.new(),
		TestGOTileBoxFixed.new(),
		TestGOTileBoxMovable.new(),
		TestGOTileMoveAbleBox.new(),
		TestGOTileEntrance.new(),
		TestGOTileGBB.new(),
		TestComponentAddOnSpecialTile.new(),
		TestMapActionTileControl.new(),
	]


func _entity_suites() -> Array:
	return [
		TestGOItem.new(),
		TestGOItemEffect.new(),
		TestGOPet.new(),
		TestGOShip.new(),
		TestGOShipEffect.new(),
		TestGOMonster.new(),
		TestGOMonsterStopEffect.new(),
		TestGOEffect.new(),
		TestGOEffectShooting.new(),
		TestGOEffectEatItem.new(),
		TestGOEffectHPRecover.new(),
		TestGOEffectPowerUp.new(),
	]


func _bomber_suites() -> Array:
	return [
		TestIBomberExternalContext.new(),
		TestBomberAttr.new(),
		TestBomberAttrEvent.new(),
		TestBomberExternalContextFC.new(),
		TestBomberExternalContextPreview.new(),
		TestGOBomberEffect.new(),
		TestGOBomberIconEffect.new(),
		TestGOMotionBlur.new(),
		TestGOBomberBase.new(),
		TestGOCharacter.new(),
		TestGOBomber.new(),
		TestGOGameBomber.new(),
		TestGOAIBomber.new(),
		TestGOCloneBomber.new(),
		TestGOSquareBomber.new(),
		TestGOAvatarCParity.new(),
		TestGOEmotionActor.new(),
		TestBomberAbsorbedItemDraw.new(),
		TestBomberUIAvatarHierarchy.new(),
		TestBomberManifestWiring.new(),
		TestBomberAllCharactersAssets.new(),
	]


func _init() -> void:
	var suites: Array = []
	suites.append_array(_core_suites())
	suites.append_array(_system_suites())
	suites.append_array(_tile_suites())
	suites.append_array(_entity_suites())
	suites.append_array(_bomber_suites())
	suites.append_array(_bomb_suites())
	suites.append_array(_stage_suites())
	suites.append_array(_ui_suites())
	var total_failures: int = 0
	for suite in suites:
		var failures: Array[String] = suite.run()
		if failures.is_empty():
			print("[PASS] ", suite.get_script().get_global_name())
		else:
			for msg in failures:
				push_error("[FAIL] " + msg)
				print("[FAIL] ", msg)
			total_failures += failures.size()
	quit(1 if total_failures > 0 else 0)
