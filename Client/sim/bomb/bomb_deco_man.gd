# @orig_class: CBombDecoMan
# @status: done
class_name BombDecoMan
extends RefCounted

var registered_deco_tables: Dictionary = {}
var registered_explosion_tables: Dictionary = {}
var missing_reported_keys: Dictionary = {}
var missing_reports: Array[String] = []


# @orig_method: 0x0058F7B6 CBombDecoMan::CBombDecoMan
func _init() -> void:
	registered_deco_tables.clear()
	registered_explosion_tables.clear()
	missing_reported_keys.clear()
	missing_reports.clear()


func register_bomb_deco(deco_id: int) -> void:
	registered_deco_tables[format_bomb_deco_path(deco_id)] = true


func register_bomb_explosion(deco_id: int) -> void:
	registered_explosion_tables[format_bomb_explosion_path(deco_id)] = true


# @orig_method: 0x00591EEF CBombDecoMan::FormatBombKey
static func format_bomb_key(deco_id: int) -> String:
	return "Bomb%03d" % deco_id


# @orig_method: 0x00591F35 CBombDecoMan::FormatBombDecoPath
static func format_bomb_deco_path(deco_id: int) -> String:
	return "BombDeco/%s" % format_bomb_key(deco_id)


# @orig_method: 0x005921A9 CBombDecoMan::FormatBombExplosionKey
static func format_bomb_explosion_key(deco_id: int) -> String:
	return "BombExplosion%03d" % deco_id


# @orig_method: 0x005921EF CBombDecoMan::FormatBombExplosionPath
static func format_bomb_explosion_path(deco_id: int) -> String:
	return "BombExplosion/%s" % format_bomb_explosion_key(deco_id)


static func format_bomb_icon_path(deco_id: int) -> String:
	return "Icon/Bomb%03dicon" % deco_id


# @orig_method: 0x0059200F CBombDecoMan::CheckBombDecoTable
func check_bomb_deco_table(deco_id: int, allow_report: bool = true) -> bool:
	var path: String = format_bomb_deco_path(deco_id)
	if registered_deco_tables.has(path):
		return true
	if missing_reported_keys.has(path):
		return false
	if allow_report:
		var key: String = format_bomb_key(deco_id)
		missing_reported_keys[path] = true
		missing_reports.append("CBombDecoMan::HasBombDecoObjTbl:" + key)
	return false


# @orig_method: 0x005922C9 CBombDecoMan::CheckExplosionTable
func check_explosion_table(deco_id: int, allow_report: bool = true) -> bool:
	var path: String = format_bomb_explosion_path(deco_id)
	if registered_explosion_tables.has(path):
		return true
	var exp_cache_key: String = "EXP:" + path
	if missing_reported_keys.has(exp_cache_key):
		return false
	if allow_report:
		var key: String = format_bomb_explosion_key(deco_id)
		missing_reported_keys[exp_cache_key] = true
		missing_reports.append("CBombDecoMan::HasBombExplosionObjTbl:" + key)
	return false
