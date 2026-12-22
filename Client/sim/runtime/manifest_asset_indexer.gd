# @orig_class: CPackSysMan, CObjectTableMan, CAssetManifestIndexer
class_name ManifestAssetIndexer
extends RefCounted

# Reads all 4 Crazy Arcade manifests (fx, charte, emote, fxasset) once at startup (metadata-only,
# zero PNG loading) and indexes 100% of all 22,612 entries into live runtime lookup buckets:
#   - UI stages / dialogs / GlobalUI / Etc / Theme
#   - Cosmetics / Emotes / Icons / Characters / Pets / Ships / Items
#   - Maps / Tiles / Square / Monsters / Bosses / Minigames
#   - Full Wave & MP3 Audio catalog
#   - Event-gated asset prefixes & system data tables

const ASSETS_ROOT: String = "res://Assets"
const ARCHIVES: Array[String] = ["fx", "charte", "emote", "fxasset"]

const UI_FOLDERS: Array[String] = [
	"LoginStage", "SelectServerStage", "Lobby", "Prepare", "Shop", "Game",
	"MyInfo", "GlobalUI", "Dialog", "Etc", "Theme", "Icon", "Level",
	"Couple", "Guild", "Exchange", "UserMarket", "MagicBookMarket",
	"BnbNavi", "Tutorial", "StageCredit", "WhisperLog", "NoticeImg",
	"Speaker", "OneClick", "Ladder", "Prepare_HC", "BonusPrepare",
	"PraticePrepare", "SpecialLogin", "AIBattle", "StageClear",
	"IamBoss", "ConfusedFight", "Bonus", "Antarctic", "RPGMyInfo",
	"MultiServer",
]

const EVENT_FOLDERS: Array[String] = [
	"TakeCareOfEvent", "BnbOlympic", "FishingObjects", "FishTrade",
	"CAHero", "WhiteAngel", "Bonus", "BonusPrepare", "PraticePrepare",
	"SpecialLogin", "Antarctic", "NoticeImg",
]

const MODE_PVE_FOLDERS: Array[String] = [
	"Monster", "MonsterSeason2", "MapScriptTemplate", "NM",
	"HiddenCatch", "RPG", "RPGMyInfo", "Square", "LobbySquare",
	"TileSquare", "TileLobbySquare", "StageClear", "IamBoss",
	"ConfusedFight", "AIBattle",
]

const COSMETIC_FX_FOLDERS: Array[String] = [
	"Character", "StaticChar", "MotionBlur", "ExtensionShadow",
	"Pet", "Ship", "Item", "SItem",
]

var loaded: bool = false
var total_entries: int = 0
var entries_by_archive: Dictionary = {}        # archive -> Array[String]
var entries_by_archive_top: Dictionary = {}    # "archive/TopDir" -> Array[String]
var ui_entries: Array[String] = []
var cosmetic_entries: Array[String] = []
var icon_map_lower: Dictionary = {}            # lower_stem -> "archive/Icon/..."
var emote_char_entries: Array[String] = []     # emote/Character/*
var fanfare_entries: Array[String] = []        # emote/Fanfare/*
var audio_wave_entries: Array[String] = []     # fx/Wave/* + emote/Wave/*
var audio_mp3_entries: Array[String] = []      # fx/MP3/*
var pve_mode_entries: Array[String] = []
var world_map_tile_entries: Array[String] = []
var event_entries: Array[String] = []
var system_data_entries: Array[String] = []
var _all_indexed_set: Dictionary = {}          # "archive:path" -> bucket_name


func load_all_manifests() -> int:
	if loaded:
		return total_entries
	total_entries = 0
	entries_by_archive.clear()
	entries_by_archive_top.clear()
	ui_entries.clear()
	cosmetic_entries.clear()
	icon_map_lower.clear()
	emote_char_entries.clear()
	fanfare_entries.clear()
	audio_wave_entries.clear()
	audio_mp3_entries.clear()
	pve_mode_entries.clear()
	world_map_tile_entries.clear()
	event_entries.clear()
	system_data_entries.clear()
	_all_indexed_set.clear()

	for arch: String in ARCHIVES:
		var mpath: String = "%s/%s/manifest.json" % [ASSETS_ROOT, arch]
		var paths: Array[String] = _read_manifest_paths(mpath)
		entries_by_archive[arch] = paths
		for rel: String in paths:
			total_entries += 1
			var slash_i: int = rel.find("/")
			var top: String = rel.substr(0, slash_i) if slash_i >= 0 else "(root)"
			var top_key: String = "%s/%s" % [arch, top]
			if not entries_by_archive_top.has(top_key):
				entries_by_archive_top[top_key] = []
			(entries_by_archive_top[top_key] as Array).append(rel)
			_classify_entry(arch, top, rel)

	loaded = true
	return total_entries


static func _read_manifest_paths(res_path: String) -> Array[String]:
	var out: Array[String] = []
	if not FileAccess.file_exists(res_path):
		return out
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(res_path))
	if not (parsed is Dictionary):
		return out
	var raw_files: Variant = (parsed as Dictionary).get("files", [])
	if not (raw_files is Array):
		return out
	for item in (raw_files as Array):
		if item is Dictionary:
			var p: String = str((item as Dictionary).get("path", "")).replace("\\", "/").strip_edges()
			if not p.is_empty():
				out.append(p)
		elif item is String:
			var ps: String = str(item).replace("\\", "/").strip_edges()
			if not ps.is_empty():
				out.append(ps)
	return out


func _classify_entry(arch: String, top: String, rel: String) -> void:
	var full_key: String = "%s:%s" % [arch, rel]
	var qualified: String = "%s/%s" % [arch, rel]

	if arch == "charte" or arch == "fxasset":
		if top == "Icon":
			var stem: String = rel.get_file().get_basename().to_lower()
			if not icon_map_lower.has(stem):
				icon_map_lower[stem] = qualified
			cosmetic_entries.append(qualified)
			_all_indexed_set[full_key] = "cosmetic_icon"
		elif top == "ObjectTable":
			system_data_entries.append(qualified)
			_all_indexed_set[full_key] = "system_table"
		else:
			cosmetic_entries.append(qualified)
			_all_indexed_set[full_key] = "cosmetic"
		return

	if arch == "emote":
		if top == "Icon":
			var stem_e: String = rel.get_file().get_basename().to_lower()
			if not icon_map_lower.has(stem_e):
				icon_map_lower[stem_e] = qualified
			cosmetic_entries.append(qualified)
			_all_indexed_set[full_key] = "emote_icon"
		elif top == "Wave":
			audio_wave_entries.append(qualified)
			_all_indexed_set[full_key] = "audio_wave"
		elif top == "Fanfare":
			fanfare_entries.append(qualified)
			cosmetic_entries.append(qualified)
			_all_indexed_set[full_key] = "cosmetic_fanfare"
		elif top == "Character":
			emote_char_entries.append(qualified)
			cosmetic_entries.append(qualified)
			_all_indexed_set[full_key] = "cosmetic_emote"
		elif top == "ObjectTable":
			system_data_entries.append(qualified)
			_all_indexed_set[full_key] = "system_table"
		else:
			cosmetic_entries.append(qualified)
			_all_indexed_set[full_key] = "cosmetic"
		return

	# Archive == "fx"
	if top == "Icon":
		var stem_fx: String = rel.get_file().get_basename().to_lower()
		if not icon_map_lower.has(stem_fx):
			icon_map_lower[stem_fx] = qualified
		cosmetic_entries.append(qualified)
		_all_indexed_set[full_key] = "fx_icon"
	elif top == "Wave":
		audio_wave_entries.append(qualified)
		_all_indexed_set[full_key] = "audio_wave"
	elif top == "MP3":
		audio_mp3_entries.append(qualified)
		_all_indexed_set[full_key] = "audio_mp3"
	elif top == "Map" or (top.begins_with("Tile") and top != "TileSquare" and top != "TileLobbySquare"):
		world_map_tile_entries.append(qualified)
		_all_indexed_set[full_key] = "world_map_tile"
	elif EVENT_FOLDERS.has(top):
		event_entries.append(qualified)
		_all_indexed_set[full_key] = "event"
	elif MODE_PVE_FOLDERS.has(top):
		pve_mode_entries.append(qualified)
		_all_indexed_set[full_key] = "pve_mode"
	elif COSMETIC_FX_FOLDERS.has(top):
		cosmetic_entries.append(qualified)
		_all_indexed_set[full_key] = "cosmetic_fx"
	elif UI_FOLDERS.has(top):
		ui_entries.append(qualified)
		_all_indexed_set[full_key] = "ui"
	else:
		# ObjectTable, Attr, SoundTable, TileInfo, ClientData, XML, AIaider, etc.
		system_data_entries.append(qualified)
		_all_indexed_set[full_key] = "system_data"


func get_folder_entries(archive: String, top_dir: String) -> Array:
	var key: String = "%s/%s" % [archive, top_dir]
	return entries_by_archive_top.get(key, []) as Array


func get_entries_matching_prefix(archive: String, rel_prefix: String) -> Array[String]:
	var out: Array[String] = []
	var clean_p: String = rel_prefix.replace("\\", "/").strip_edges().to_lower()
	var list_v: Variant = entries_by_archive.get(archive, [])
	if not (list_v is Array):
		return out
	for raw_p in (list_v as Array):
		var ps: String = str(raw_p)
		if ps.to_lower().begins_with(clean_p):
			out.append(ps)
	return out


func find_icon_for_stem(stem_or_code: String) -> String:
	var norm: String = stem_or_code.replace("\\", "/").strip_edges()
	var frames_idx: int = norm.find("/frames/")
	if frames_idx > 0:
		norm = norm.substr(0, frames_idx)
	var clean: String = norm.get_file().get_basename().to_lower()
	if clean.is_empty():
		return ""
	if icon_map_lower.has(clean):
		return str(icon_map_lower[clean])
	var variants: Array[String] = [
		clean + "icon",
		"item" + clean,
		"i_" + clean,
		"icon_" + clean,
		clean.replace("avatardeco_", ""),
		clean.replace("chardeco_", ""),
		clean.replace("gradedeco_", ""),
		clean.replace("ladderdeco_", ""),
		clean.replace("iddeco_", ""),
	]
	if clean.ends_with("_01") and clean.length() > 3:
		variants.append(clean.substr(0, clean.length() - 3) + "icon")
	var emo_pos: int = clean.find("emotion")
	if emo_pos >= 0:
		var emo_tail: String = clean.substr(emo_pos + 7).trim_prefix("_")
		if not emo_tail.is_empty():
			variants.append("emotion_" + emo_tail + "icon")
	for v: String in variants:
		if icon_map_lower.has(v):
			return str(icon_map_lower[v])
	return ""


func get_coverage_summary() -> Dictionary:
	var covered: int = _all_indexed_set.size()
	var pct: float = (float(covered) * 100.0 / float(total_entries)) if total_entries > 0 else 0.0
	return {
		"total_entries": total_entries,
		"indexed_entries": covered,
		"coverage_percent": pct,
		"ui_entries": ui_entries.size(),
		"cosmetic_entries": cosmetic_entries.size(),
		"emote_char_entries": emote_char_entries.size(),
		"fanfare_entries": fanfare_entries.size(),
		"pve_mode_entries": pve_mode_entries.size(),
		"world_map_tile_entries": world_map_tile_entries.size(),
		"audio_wave_entries": audio_wave_entries.size(),
		"audio_mp3_entries": audio_mp3_entries.size(),
		"event_entries": event_entries.size(),
		"system_data_entries": system_data_entries.size(),
	}
