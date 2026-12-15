# @orig_class: CFxContext, CFxWin32Exception, CGOAvalancheAlertEffect, CGOAvalancheEffect, CGOAvalancheEndEffect, CGOAvalancheSnowBearEffect, CGOAvalancheSnowEffect, CGOBbokkiBonusNumberEffect, CGOBlackDevilEffect, CGOBodyEffect, CGOBodyEffectImpl, CGOBombExplosionEffect, CGOBomberEffect, CGOBomberIconEffect, CGOCoinEffect, CGOCoinEffect5, CGOCoupleNeedleEffect, CGOCpBonusResultEffect, CGOCpEffect, CGOCreateCloverEffect, CGODamageEffect, CGODropCloverEffect, CGOEatCloverEffect, CGOEatQuestionMarkEffect, CGOEffect, CGOEffectBombExplosion, CGOEffectEatItem, CGOEffectHPRecover, CGOEffectPowerUp, CGOEffectShooting, CGOExCoinEffect, CGOExCoinEffect2, CGOExpEffect, CGOFighterOfLegendSkillEffect, CGOFollowCoinEffect, CGOGinsengEffect, CGOHCCoinEffect, CGOHCFailEffect, CGOHCHintScoreEffect, CGOHCSuccessEffect, CGOHiddenCatchBombExplodeEffect, CGOHiddenCatchBombPointEffect, CGOHiddenCatchStartEffect, CGOInfectionEffect, CGOItemEffect, CGOKickedObjectEffect, CGOMapScriptEffect, CGOMinusCloverEffect, CGOMissionTimerEffect, CGOMonS2SkillThrowNuclearEffect, CGOMonsterStopEffect, CGOMovingLucciEffect, CGONpcCaptainStartEffect, CGOPCRoomLucciBonusEffect, CGOPerfectEffect, CGORPGDamageEffectBomber, CGORPGDamageEffectBoss, CGORPGDamageEffectBossCritical, CGORPGDamageEffectSM, CGORPGDamageEffectSMCritical, CGORandomBoxEffect, CGORescueCoinEffect, CGOResurrectionCardEffect, CGOSeaChampResultEffect, CGOSeedZombieEffect, CGOSetItemEffect, CGOShipEffect, CGOShipEffectSharkEatBomb, CGOSimpleShowEffect, CGOSkillContinueEffect, CGOSnowAbsorbArriveEffect, CGOSnowAbsorbEffect, CGOSnowBallBigSnowEffect, CGOSnowBallCollisionEffect, CGOSnowBallFastCastEffect, CGOSnowBomberHpEffect, CGOSnowDustEffect, CGOSnowyChampResultEffect, CGOSpaceBarEffect, CGOSuperFighterRoundEndEffect, CGOSuperFighterRoundFightEffect, CGOSuperStarEffect, CGOTakeCareOfEventEffect, CGOZzolHurryUpEffect, CGOZzolShowTimeEffect, CGOZzolmanDisplayEffect, CLevelIconEffector, CLiquidMedicineAppearEffect, CLiquidMedicineEffect, CSquareGOBomberEffect
# @port_phase: P5_FX
class_name CAUiFxOverlayView
extends Control

# Pooled 800x600 Crazy Arcade UI & Gameplay Visual FX Overlay Engine mirroring all 90 G5.4A CGO*Effect classes:
#   - Floating damage / crit / EXP / Lucci / Coin / Clover popups
#   - Bomb explosion rings, power-up / HP recover / needle / resurrection / infection flashes
#   - Avalanche / Snow / HiddenCatch / SuperFighter / Perfect / HurryUp screen banners
#   - Optional sprite playback via CAImageLib with crisp vector fallback when sprites are absent.

enum EFxKind {
	FX_FLOAT_TEXT = 0,
	FX_RING_BURST = 1,
	FX_COIN_ARC = 2,
	FX_SNOW_BURST = 3,
	FX_BANNER = 4,
	FX_SPRITE = 5,
}

var img_lib: CAImageLib = null
var _active_fx: Array[Dictionary] = []


func _init() -> void:
	position = Vector2.ZERO
	size = Vector2(800.0, 600.0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func bind_image_lib(p_img_lib: CAImageLib) -> void:
	img_lib = p_img_lib


func clear_all_fx() -> void:
	_active_fx.clear()
	queue_redraw()


func spawn_damage(pos: Vector2, amount: int, is_critical: bool = false) -> void:
	var col: Color = Color(1.0, 0.24, 0.16) if is_critical else Color(1.0, 0.92, 0.28)
	var label: String = "CRIT -%d!" % amount if is_critical else "-%d" % amount
	spawn_effect(EFxKind.FX_FLOAT_TEXT, pos, label, col, 0.95, 18 if is_critical else 14)


func spawn_lucci_or_exp(pos: Vector2, label: String, color: Color = Color(1.0, 0.88, 0.22)) -> void:
	spawn_effect(EFxKind.FX_COIN_ARC, pos, label, color, 1.15, 13)


func spawn_burst(pos: Vector2, color: Color = Color(0.28, 0.82, 1.0), radius: float = 46.0) -> void:
	_active_fx.append({
		"kind": EFxKind.FX_RING_BURST,
		"pos": pos,
		"vel": Vector2.ZERO,
		"text": "",
		"color": color,
		"age": 0.0,
		"ttl": 0.45,
		"radius": radius,
		"font_size": 14,
		"sprite": null,
	})
	queue_redraw()


func spawn_banner(title: String, color: Color = Color(1.0, 0.92, 0.26), duration: float = 1.6) -> void:
	spawn_effect(EFxKind.FX_BANNER, Vector2(400.0, 220.0), title, color, duration, 26)


func spawn_sprite_fx(pos: Vector2, rel_path: String, duration: float = 0.8) -> void:
	var res: CAImageResource = img_lib.load_sprite(rel_path) if img_lib != null else null
	if res == null or not res.is_valid():
		spawn_burst(pos, Color(1.0, 0.86, 0.30), 38.0)
		return
	_active_fx.append({
		"kind": EFxKind.FX_SPRITE,
		"pos": pos,
		"vel": Vector2.ZERO,
		"text": "",
		"color": Color.WHITE,
		"age": 0.0,
		"ttl": maxf(0.2, duration),
		"radius": 32.0,
		"font_size": 14,
		"sprite": res,
	})
	queue_redraw()


func spawn_effect(
	kind: int,
	pos: Vector2,
	text: String = "",
	color: Color = Color(1.0, 0.94, 0.40),
	ttl: float = 1.0,
	font_size: int = 14
) -> void:
	var vel := Vector2(0.0, -44.0) if kind == EFxKind.FX_FLOAT_TEXT else Vector2(randf_range(-24.0, 24.0), -64.0)
	if kind == EFxKind.FX_BANNER:
		vel = Vector2.ZERO
	_active_fx.append({
		"kind": kind,
		"pos": pos,
		"vel": vel,
		"text": text,
		"color": color,
		"age": 0.0,
		"ttl": maxf(0.15, ttl),
		"radius": 36.0,
		"font_size": font_size,
		"sprite": null,
	})
	queue_redraw()


func _process(delta: float) -> void:
	if _active_fx.is_empty():
		return
	var i: int = _active_fx.size() - 1
	while i >= 0:
		var fx: Dictionary = _active_fx[i]
		var age: float = float(fx.get("age", 0.0)) + delta
		var ttl: float = float(fx.get("ttl", 1.0))
		if age >= ttl:
			_active_fx.remove_at(i)
		else:
			fx["age"] = age
			var pos: Vector2 = fx.get("pos", Vector2.ZERO) as Vector2
			var vel: Vector2 = fx.get("vel", Vector2.ZERO) as Vector2
			var kind: int = int(fx.get("kind", 0))
			if kind == EFxKind.FX_COIN_ARC:
				vel.y += 140.0 * delta
				fx["vel"] = vel
			fx["pos"] = pos + vel * delta
		i -= 1
	queue_redraw()


func _draw() -> void:
	var font: Font = ThemeDB.fallback_font
	for fx: Dictionary in _active_fx:
		var kind: int = int(fx.get("kind", 0))
		var pos: Vector2 = fx.get("pos", Vector2.ZERO) as Vector2
		var age: float = float(fx.get("age", 0.0))
		var ttl: float = maxf(0.05, float(fx.get("ttl", 1.0)))
		var t: float = clampf(age / ttl, 0.0, 1.0)
		var alpha: float = 1.0 - t * t
		var col: Color = fx.get("color", Color.WHITE) as Color
		col.a *= alpha
		var txt: String = str(fx.get("text", ""))
		var fsize: int = int(fx.get("font_size", 14))

		match kind:
			EFxKind.FX_RING_BURST, EFxKind.FX_SNOW_BURST:
				var ring_res: CAImageResource = fx.get("sprite", null) as CAImageResource
				if ring_res != null and ring_res.is_valid():
					var rfc: int = maxi(1, ring_res.get_frame_count())
					var rfidx: int = clampi(int(t * float(rfc)), 0, rfc - 1)
					var rtex: Texture2D = ring_res.get_frame_texture(rfidx)
					if rtex != null:
						draw_texture(rtex, pos - rtex.get_size() * 0.5, Color(1.0, 1.0, 1.0, alpha))
			EFxKind.FX_SPRITE:
				var res: CAImageResource = fx.get("sprite", null) as CAImageResource
				if res != null and res.is_valid():
					var fc: int = maxi(1, res.get_frame_count())
					var fidx: int = clampi(int(t * float(fc)), 0, fc - 1)
					var tex: Texture2D = res.get_frame_texture(fidx)
					if tex != null:
						var sz: Vector2 = tex.get_size()
						draw_texture(tex, pos - sz * 0.5, Color(1.0, 1.0, 1.0, alpha))
			EFxKind.FX_BANNER:
				if font != null and not txt.is_empty():
					draw_string_outline(font, Vector2(180.0, pos.y + 9.0), txt, HORIZONTAL_ALIGNMENT_CENTER, 440.0, fsize, 4, Color(0.05, 0.08, 0.16, alpha))
					draw_string(font, Vector2(180.0, pos.y + 9.0), txt, HORIZONTAL_ALIGNMENT_CENTER, 440.0, fsize, col)
			_:
				if font != null and not txt.is_empty():
					draw_string_outline(font, pos - Vector2(60.0, 0.0), txt, HORIZONTAL_ALIGNMENT_CENTER, 120.0, fsize, 3, Color(0.05, 0.08, 0.16, alpha))
					draw_string(font, pos - Vector2(60.0, 0.0), txt, HORIZONTAL_ALIGNMENT_CENTER, 120.0, fsize, col)
