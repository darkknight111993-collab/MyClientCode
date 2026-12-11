# @orig_class: CSkillTableMan
# @status: done
class_name SkillTableMan
extends RefCounted

var tables: Dictionary = {}


# @orig_method: 0x009C84F8 CSkillTableMan::CSkillTableMan
func _init() -> void:
	tables = {}


# @orig_method: 0x009C8135 CSkillTableMan::~CSkillTableMan
func dispose() -> void:
	tables.clear()


func register_table(table_name: String, table: SkillTable) -> void:
	if table != null:
		tables[table_name] = table


func get_table(table_name: String) -> SkillTable:
	return tables.get(table_name, null)
