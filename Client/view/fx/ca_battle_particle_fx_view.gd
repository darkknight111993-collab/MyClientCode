# @orig_class: CBigLuckBoxEffect, CEffectArea, CEffectEntryList, CEffectMan, CFlakeEffect, CFlakeEffectSnow, CFxApp, CFxBase, CFxMessage, CGinsengBodyEffect, CGradeIconEffector, CLucciPocketEffect, CMapActionCreateEffectArea, CMapActionShowEffect, CMissionTimerEffect, CMotionBlurFloorEffect, CPetSaveEffectOnOwner, CPetSaveEffectOnPet, CPetShieldEffect, CPetTrailEffect, CPetTrailEffectSP, CRPGArrowEffect, IBodyEffect, IEffectRegister
# @port_phase: P5_FX
class_name CABattleParticleFxView
extends Control

# Authentic Crazy Arcade Battle Particle, Ambient Snow, Pet Shield/Trail & Floor Effect Renderer mirroring:
#   - CEffectMan / CEffectEntryList / CEffectArea / IEffectRegister / CFxApp / CFxBase / CFxMessage
#   - CFlakeEffect / CFlakeEffectSnow (ambient drifting snow / petals)
#   - CPetShieldEffect / CPetTrailEffect / CPetTrailEffectSP / CPetSaveEffectOnOwner / CPetSaveEffectOnPet
#   - CMotionBlurFloorEffect / CGinsengBodyEffect / CBigLuckBoxEffect / CLucciPocketEffect / CRPGArrowEffect

var snow_enabled: bool = false
var _flakes: Array[Dictionary] = []
var _particles: Array[Dictionary] = []
var _floor_areas: Array[Dictionary] = []
var _pet_shields: Array[Dictionary] = []


func _init() -> void:
	position = Vector2.ZERO
	size = Vector2(800.0, 600.0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_ambient_snow(enabled: bool, flake_count: int = 36) -> void:
	snow_enabled = enabled
	_flakes.clear()
	if snow_enabled:
		for _i in range(maxi(1, flake_count)):
			_flakes.append({
				"x": randf_range(0.0, 800.0),
				"y": randf_range(0.0, 600.0),
				"vy": randf_range(28.0, 66.0),
				"vx": randf_range(-16.0, 16.0),
				"r": randf_range(1.8, 3.8),
			})
	queue_redraw()


func spawn_pet_trail(pos: Vector2, color: Color = Color(0.54, 0.90, 1.0)) -> void:
	_particles.append({
		"pos": pos,
		"vel": Vector2(randf_range(-12.0, 12.0), randf_range(-18.0, -4.0)),
		"color": color,
		"radius": 5.0,
		"age": 0.0,
		"ttl": 0.45,
	})
	queue_redraw()


func spawn_pet_shield(pos: Vector2, duration: float = 1.5) -> void:
	_pet_shields.append({
		"pos": pos,
		"radius": 26.0,
		"age": 0.0,
		"ttl": maxf(0.2, duration),
	})
	queue_redraw()


func spawn_effect_area(rect: Rect2, color: Color = Color(0.22, 0.78, 1.0, 0.35), duration: float = 2.0) -> void:
	_floor_areas.append({
		"rect": rect,
		"color": color,
		"age": 0.0,
		"ttl": maxf(0.2, duration),
	})
	queue_redraw()


func spawn_lucci_burst(pos: Vector2, count: int = 12) -> void:
	for _i in range(maxi(1, count)):
		var ang: float = randf_range(0.0, TAU)
		var spd: float = randf_range(40.0, 115.0)
		_particles.append({
			"pos": pos,
			"vel": Vector2(cos(ang) * spd, sin(ang) * spd - 30.0),
			"color": Color(1.0, 0.86, 0.18),
			"radius": 4.2,
			"age": 0.0,
			"ttl": 0.65,
		})
	queue_redraw()


func clear_all() -> void:
	_flakes.clear()
	_particles.clear()
	_floor_areas.clear()
	_pet_shields.clear()
	queue_redraw()


func _process(delta: float) -> void:
	var dirty: bool = false
	if snow_enabled and not _flakes.is_empty():
		dirty = true
		for fl: Dictionary in _flakes:
			var nx: float = float(fl.get("x", 0.0)) + float(fl.get("vx", 0.0)) * delta
			var ny: float = float(fl.get("y", 0.0)) + float(fl.get("vy", 40.0)) * delta
			if ny > 604.0:
				ny = -4.0
				nx = randf_range(0.0, 800.0)
			if nx < -6.0:
				nx = 804.0
			elif nx > 806.0:
				nx = -4.0
			fl["x"] = nx
			fl["y"] = ny

	var pi: int = _particles.size() - 1
	while pi >= 0:
		dirty = true
		var pt: Dictionary = _particles[pi]
		var age: float = float(pt.get("age", 0.0)) + delta
		if age >= float(pt.get("ttl", 0.5)):
			_particles.remove_at(pi)
		else:
			pt["age"] = age
			var pos: Vector2 = pt.get("pos", Vector2.ZERO) as Vector2
			var vel: Vector2 = pt.get("vel", Vector2.ZERO) as Vector2
			pt["pos"] = pos + vel * delta
		pi -= 1

	var ai: int = _floor_areas.size() - 1
	while ai >= 0:
		dirty = true
		var ar: Dictionary = _floor_areas[ai]
		var age2: float = float(ar.get("age", 0.0)) + delta
		if age2 >= float(ar.get("ttl", 1.0)):
			_floor_areas.remove_at(ai)
		else:
			ar["age"] = age2
		ai -= 1

	var si: int = _pet_shields.size() - 1
	while si >= 0:
		dirty = true
		var sh: Dictionary = _pet_shields[si]
		var age3: float = float(sh.get("age", 0.0)) + delta
		if age3 >= float(sh.get("ttl", 1.0)):
			_pet_shields.remove_at(si)
		else:
			sh["age"] = age3
		si -= 1

	if dirty:
		queue_redraw()


func _draw() -> void:
	for ar: Dictionary in _floor_areas:
		var r: Rect2 = ar.get("rect", Rect2()) as Rect2
		var col: Color = ar.get("color", Color(0.22, 0.78, 1.0, 0.35)) as Color
		var fade: float = 1.0 - clampf(float(ar.get("age", 0.0)) / maxf(0.05, float(ar.get("ttl", 1.0))), 0.0, 1.0)
		col.a *= fade
		draw_rect(r, col, true)
		draw_rect(r, Color(col.r, col.g, col.b, minf(1.0, fade)), false, 2.0)

	for sh: Dictionary in _pet_shields:
		var p: Vector2 = sh.get("pos", Vector2.ZERO) as Vector2
		var rad: float = float(sh.get("radius", 26.0))
		var fade2: float = 1.0 - clampf(float(sh.get("age", 0.0)) / maxf(0.05, float(sh.get("ttl", 1.0))), 0.0, 1.0)
		draw_circle(p, rad, Color(0.32, 0.86, 1.0, 0.22 * fade2))
		draw_arc(p, rad, 0.0, TAU, 24, Color(0.76, 0.96, 1.0, 0.92 * fade2), 2.5)

	for pt: Dictionary in _particles:
		var p2: Vector2 = pt.get("pos", Vector2.ZERO) as Vector2
		var col2: Color = pt.get("color", Color.WHITE) as Color
		var fade3: float = 1.0 - clampf(float(pt.get("age", 0.0)) / maxf(0.05, float(pt.get("ttl", 0.5))), 0.0, 1.0)
		col2.a *= fade3
		draw_circle(p2, float(pt.get("radius", 4.0)) * (0.4 + 0.6 * fade3), col2)

	if snow_enabled:
		for fl: Dictionary in _flakes:
			draw_circle(Vector2(float(fl.get("x", 0.0)), float(fl.get("y", 0.0))), float(fl.get("r", 2.5)), Color(0.95, 0.98, 1.0, 0.82))
