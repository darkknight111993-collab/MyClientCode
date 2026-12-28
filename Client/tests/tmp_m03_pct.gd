extends SceneTree
func _init():
	var ctx = AppContext.new()
	ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_MONSTER
	ctx.selected_map_name = "Monster03"
	var mc = MatchController.new(ctx)
	var f = FileAccess.open("res://Assets/fx/Map/Monster03/map.json", FileAccess.READ)
	var d = JSON.parse_string(f.get_as_text())
	f.close()
	mc.start_match(d, 0)
	print("THEME=", mc.match_map_theme_id, " TOTAL=", mc.weighted_drops_total, " PCT=", snappedf(mc.weighted_drops_total * 100.0 / 32768.0, 0.01))
	for wd in mc.weighted_drops:
		print("  ", wd["code"], " ", wd["name"], ": ", wd["weight"], " (", snappedf(int(wd["weight"]) * 100.0 / 32768.0, 0.01), "%)")
	quit(0)

