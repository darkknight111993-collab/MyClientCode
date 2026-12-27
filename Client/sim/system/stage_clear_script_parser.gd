# @orig_class: CStageClearScriptParser (free functions sub_4A1EEF..sub_4A21DD)
# @c_ref: ca_part1.c:sub_497A42 (L124313), sub_499702 (L125627), sub_49A760 (L126195), sub_49C1BC (L127055), sub_49C43B (L127194), sub_49C687 (L127316), sub_49F230 (L129277), sub_4A01B7 (L129890), sub_4A052B (L130035), sub_4A15F7 (L130914), sub_4A18E8 (L131060), sub_4A1A6A (L131131), sub_4A1EEF (L131330), sub_4A217F (L131486)
# @status: done
class_name StageClearScriptParser
extends RefCounted

# Exact 29 built-in trigger names -> enum IDs from ca_part1.c:sub_497A42 (L124313-124467).
# Custom triggers from <CustomTriggerTable> map to eventCode + 29 (eventCode in 0..14).
const BUILTIN_TRIGGER_IDS: Dictionary = {
	"default": 0,
	"selflocked": 1,
	"locked": 2,
	"bomberlocked": 3,
	"selfdie": 4,
	"die": 5,
	"bomberdie": 6,
	"bosslocked": 7,
	"bossdamaged": 8,
	"bossanger": 9,
	"monhpchanged": 10,
	"failaction": 11,
	"selfreleased": 12,
	"released": 13,
	"bomberreleased": 14,
	"selfdamaged": 15,
	"damaged": 16,
	"bomberdamaged": 17,
	"firstmondie": 18,
	"lastmonleft": 19,
	"createdefault": 20,
	"combine": 21,
	"transform": 22,
	"bossin": 23,
	"approach": 24,
	"appear": 25,
	"classalldie": 26,
	"puzzlebox": 27,
	"itemmeetthecondition": 28,
}

const CUSTOM_TRIGGER_BASE_ID: int = 29
const CUSTOM_TRIGGER_MAX_EVENT_CODE: int = 14

# Template XML root prefix matching fx/MapScriptTemplate/<name>/data.xml
const MAP_SCRIPT_TEMPLATE_PREFIX: String = "fx/MapScriptTemplate"

# Optional override loader Callable(path: String) -> String for tests or pack readers (sub_492236 -> sub_A37110).
var file_reader: Callable = Callable()
# In-memory template caches matching v18 in sub_4A1A6A / sub_4A15F7.
var _mon_info_xml_cache: Dictionary = {}
var _mon_action_xml_cache: Dictionary = {}
# Registered custom triggers for current parse pass (name_lower -> eventCode + 29).
var _custom_trigger_map: Dictionary = {}


func clear_caches() -> void:
	_mon_info_xml_cache.clear()
	_mon_action_xml_cache.clear()
	_custom_trigger_map.clear()


# @c_ref: ca_part1.c:sub_497A42 (L124313-124467)
func resolve_trigger_type_id(trigger_name: String) -> int:
	var key: String = trigger_name.strip_edges().to_lower()
	if BUILTIN_TRIGGER_IDS.has(key):
		return int(BUILTIN_TRIGGER_IDS[key])
	if _custom_trigger_map.has(key):
		return int(_custom_trigger_map[key])
	return -1


# @c_ref: ca_part1.c:sub_4A1EEF (L131330-131483)
# Parses a full <MapScript> or <StageClearScript> XML string and returns:
# {
#   "custom_triggers": Array[{"trigger_type": String, "event_code": int, "trigger_id": int}],
#   "object_infos": Array[StageClearScriptObjectInfo],
# }
func parse_stage_clear_xml(
	xml_text: String,
	mon_level: int = 0,
	difficulty: int = 0,
	assets_root: String = ""
) -> Dictionary:
	_custom_trigger_map.clear()
	var custom_triggers: Array[Dictionary] = []
	var object_infos: Array[StageClearScriptObjectInfo] = []
	var game_end_wait_ms: int = 0
	var clear_bonuses: Array[Dictionary] = []
	var bgm_name: String = ""
	var bgm_schedule: Array[Dictionary] = []

	var root_nodes: Array[Dictionary] = parse_xml_nodes(xml_text)
	var stage_clear_nodes: Array[Dictionary] = []
	for node: Dictionary in root_nodes:
		var tag_low: String = str(node.get("tag", "")).to_lower()
		if tag_low == "stageclearscript":
			stage_clear_nodes.append(node)
		elif tag_low == "mapscript":
			for child: Dictionary in node.get("children", []):
				var ctag: String = str(child.get("tag", "")).to_lower()
				if ctag == "stageclearscript":
					stage_clear_nodes.append(child)
				elif ctag == "mapscriptoption":
					var opts: Dictionary = child.get("attrs", {})
					game_end_wait_ms = int(_attr_ci(opts, "gameendwaittime", "0"))
					bgm_name = _attr_ci(opts, "bgm", "").strip_edges()
					# sub_49C851 (0x0049C851): parse bgmext01..bgmext98 as "name,delay_ms" (stop at first empty)
					for ei: int in range(1, 99):
						var raw_ext: String = _attr_ci(opts, "bgmext%02d" % ei, "").strip_edges()
						if raw_ext.is_empty():
							break
						var comma: int = raw_ext.find(",")
						if comma < 0:
							bgm_schedule.append({"name": raw_ext, "delay_ms": 0})
						else:
							bgm_schedule.append({
								"name": raw_ext.substr(0, comma).strip_edges(),
								"delay_ms": int(raw_ext.substr(comma + 1).strip_edges()),
							})
					for bi: int in range(1, 5):
						var raw_b: String = _attr_ci(opts, "clearbonus0%d" % bi, "").strip_edges().to_lower()
						if "x" in raw_b:
							var parts: PackedStringArray = raw_b.split("x", false, 1)
							if parts.size() == 2:
								var bval: int = int(parts[0])
								var bcnt: int = int(parts[1])
								if bval > 0 and bcnt > 0:
									clear_bonuses.append({"value": bval, "count": bcnt})

	for sc_node: Dictionary in stage_clear_nodes:
		var matched_template_block: bool = false
		for child: Dictionary in sc_node.get("children", []):
			var child_tag: String = str(child.get("tag", "")).to_lower()
			if child_tag == "customtriggertable":
				# sub_49C687 (L127316)
				_parse_custom_trigger_table(child, custom_triggers)
			elif child_tag == "scriptobjects":
				# sub_4A18E8 (L131060)
				_parse_inline_script_objects(child, object_infos)
			elif child_tag == "scriptobjecttemplates":
				# sub_4A1A6A (L131131-131327): stops after first matching difficulty block (v24 = 1)
				if not matched_template_block:
					matched_template_block = _parse_script_object_templates(child, mon_level, difficulty, assets_root, object_infos)

	return {
		"custom_triggers": custom_triggers,
		"object_infos": object_infos,
		"game_end_wait_ms": game_end_wait_ms,
		"clear_bonuses": clear_bonuses,
		"bgm_name": bgm_name,
		"bgm_schedule": bgm_schedule,
	}


# @c_ref: ca_part1.c:sub_49C687 (L127316)
func _parse_custom_trigger_table(node: Dictionary, out_triggers: Array[Dictionary]) -> void:
	for child: Dictionary in node.get("children", []):
		if str(child.get("tag", "")).to_lower() != "customtrigger":
			continue
		var attrs: Dictionary = child.get("attrs", {})
		var trig_type: String = _attr_ci(attrs, "triggertype", "")
		var event_code: int = int(_attr_ci(attrs, "eventcode", "-1"))
		if trig_type.is_empty() or event_code < 0 or event_code > CUSTOM_TRIGGER_MAX_EVENT_CODE:
			continue
		var trig_id: int = CUSTOM_TRIGGER_BASE_ID + event_code
		_custom_trigger_map[trig_type.to_lower()] = trig_id
		out_triggers.append({
			"trigger_type": trig_type,
			"event_code": event_code,
			"trigger_id": trig_id,
		})


# @c_ref: ca_part1.c:sub_4A18E8 (L131060)
func _parse_inline_script_objects(node: Dictionary, out_infos: Array[StageClearScriptObjectInfo]) -> void:
	for child: Dictionary in node.get("children", []):
		if str(child.get("tag", "")).to_lower() != "scriptobject":
			continue
		var info := StageClearScriptObjectInfo.new()
		_apply_script_object_node(child, info, false)
		out_infos.append(info)


# @c_ref: ca_part1.c:sub_4A1A6A (L131131-131327)
func _parse_script_object_templates(
	node: Dictionary,
	mon_level: int,
	difficulty: int,
	assets_root: String,
	out_infos: Array[StageClearScriptObjectInfo]
) -> bool:
	var attrs: Dictionary = node.get("attrs", {})
	var diff_attr: String = _attr_ci(attrs, "difficulty", "")
	if not diff_attr.is_empty():
		var matched: bool = false
		for tok: String in diff_attr.split(",", false):
			if int(tok.strip_edges()) == difficulty:
				matched = true
				break
		if not matched:
			return false

	for child: Dictionary in node.get("children", []):
		var child_attrs: Dictionary = child.get("attrs", {})
		# sub_491F70 (aMoninfo) & sub_491FDF (aMonaction)
		var mon_info_name: String = _attr_ci(child_attrs, "moninfo", "")
		var mon_action_name: String = _attr_ci(child_attrs, "monaction", "")
		if mon_info_name.is_empty() and mon_action_name.is_empty():
			continue
		# sub_4A15F7 (L130914-130974): load & merge cached MonInfo + MonAction templates
		var info: StageClearScriptObjectInfo = _load_template_pair(
			mon_info_name, mon_action_name, mon_level, difficulty, assets_root
		)
		if info == null:
			continue
		# Apply inline overrides from template reference element (override = true):
		# sub_49C1BC(..., 1), sub_49F230(..., 1), sub_4A01B7(..., 1)
		_apply_script_object_node(child, info, true)
		out_infos.append(info)
	return true


# @c_ref: ca_part1.c:sub_4A15F7 (L130914-130974)
func _load_template_pair(
	mon_info_name: String,
	mon_action_name: String,
	mon_level: int,
	difficulty: int,
	assets_root: String
) -> StageClearScriptObjectInfo:
	var info := StageClearScriptObjectInfo.new()
	info.mon_info_path = mon_info_name
	info.mon_action_path = mon_action_name

	if not mon_info_name.is_empty():
		var mon_info_xml: String = _read_template_xml(mon_info_name, assets_root, _mon_info_xml_cache)
		if not mon_info_xml.is_empty():
			# sub_49C43B (L127194)
			_apply_mon_info_xml(mon_info_xml, mon_level, difficulty, info)

	if not mon_action_name.is_empty():
		var mon_action_xml: String = _read_template_xml(mon_action_name, assets_root, _mon_action_xml_cache)
		if not mon_action_xml.is_empty():
			# sub_4A052B (L130035)
			_apply_mon_action_xml(mon_action_xml, info)

	return info


# @c_ref: ca_part1.c:sub_49C43B (L127194): base InitInfo -> matching <MonLevel value> -> matching <Difficulty value>
func _apply_mon_info_xml(
	xml_text: String,
	mon_level: int,
	difficulty: int,
	info: StageClearScriptObjectInfo
) -> void:
	var roots: Array[Dictionary] = parse_xml_nodes(xml_text)
	for root: Dictionary in roots:
		# Base <InitInfo> (override = false)
		_apply_init_info_children(root, info, false)
		# <MonLevel value="..."> -> <Difficulty value="..."> overrides (override = true)
		for child: Dictionary in root.get("children", []):
			var tag_low: String = str(child.get("tag", "")).to_lower()
			if tag_low == "monlevel":
				var lv_val: String = _attr_ci(child.get("attrs", {}), "value", "")
				if lv_val.is_empty() or int(lv_val) == mon_level:
					_apply_init_info_children(child, info, true)
					for diff_node: Dictionary in child.get("children", []):
						if str(diff_node.get("tag", "")).to_lower() == "difficulty":
							var d_val: String = _attr_ci(diff_node.get("attrs", {}), "value", "")
							if d_val.is_empty() or int(d_val) == difficulty:
								_apply_init_info_children(diff_node, info, true)
			elif tag_low == "difficulty":
				var d_val: String = _attr_ci(child.get("attrs", {}), "value", "")
				if d_val.is_empty() or int(d_val) == difficulty:
					_apply_init_info_children(child, info, true)


# @c_ref: ca_part1.c:sub_4A052B (L130035): parses Triggers (sub_49F230) and ActionLists (sub_4A01B7)
func _apply_mon_action_xml(xml_text: String, info: StageClearScriptObjectInfo) -> void:
	var roots: Array[Dictionary] = parse_xml_nodes(xml_text)
	for root: Dictionary in roots:
		_apply_script_object_node(root, info, false)


static func _is_init_info_tag(tag_low: String) -> bool:
	return tag_low == "initinfo" or tag_low == "overrideinitinfo" or tag_low == "initinfooverride"


static func _is_trigger_block_tag(tag_low: String) -> bool:
	return tag_low == "triggers" or tag_low == "triggertable" or tag_low == "overridetriggers" or tag_low == "overridetriggertable"


static func _is_action_lists_block_tag(tag_low: String) -> bool:
	return tag_low == "actionlists" or tag_low == "overrideactionlists"


static func _is_single_action_list_tag(tag_low: String) -> bool:
	return tag_low == "actionlist" or tag_low == "overrideactionlist"


func _apply_init_info_children(parent_node: Dictionary, info: StageClearScriptObjectInfo, is_override: bool) -> void:
	if _is_init_info_tag(str(parent_node.get("tag", "")).to_lower()):
		_parse_init_info(parent_node, info, is_override)
		return
	for child: Dictionary in parent_node.get("children", []):
		if _is_init_info_tag(str(child.get("tag", "")).to_lower()):
			_parse_init_info(child, info, is_override)


# @c_ref: ca_part1.c:sub_49C1BC (L127055, off_E25B60/off_E25B80), sub_49F230 (L129277, off_E25B64/off_E25B84), sub_4A01B7 (L129890, off_E25B68/off_E25B88)
func _apply_script_object_node(node: Dictionary, info: StageClearScriptObjectInfo, is_override: bool) -> void:
	var cleared_override_actions: bool = false
	for child: Dictionary in node.get("children", []):
		var tag_low: String = str(child.get("tag", "")).to_lower()
		if _is_init_info_tag(tag_low):
			_parse_init_info(child, info, is_override)
		elif _is_trigger_block_tag(tag_low):
			_parse_triggers_block(child, info, is_override)
		elif _is_action_lists_block_tag(tag_low):
			_parse_action_lists_block(child, info, is_override)
		elif _is_single_action_list_tag(tag_low):
			# sub_4A01B7 (L129942): when override block has action lists, clear existing before inserting
			if is_override and not cleared_override_actions:
				info.action_lists.clear()
				cleared_override_actions = true
			_parse_single_action_list(child, info)


# @c_ref: ca_part1.c:sub_49A760 (L126195-127052) & sub_499702 (L125627)
func _parse_init_info(node: Dictionary, info: StageClearScriptObjectInfo, is_override: bool) -> void:
	var attrs: Dictionary = node.get("attrs", {})
	if _has_attr_ci(attrs, "type"):
		info.object_type_name = _attr_ci(attrs, "type", "")
		info.object_type = NpcObjectFactory.resolve_type_id(info.object_type_name)
	if _has_attr_ci(attrs, "image"):
		info.image = _attr_ci(attrs, "image", "")
	if _has_attr_ci(attrs, "chatpos"):
		info.chat_pos = _parse_vec2i(_attr_ci(attrs, "chatpos", ""))
	if _has_attr_ci(attrs, "collisionattr"):
		var kv: Dictionary = _parse_kv_pairs(_attr_ci(attrs, "collisionattr", ""))
		if kv.has("user"):
			info.collision_user = int(kv["user"])
		if kv.has("bomb"):
			info.collision_bomb = int(kv["bomb"])
		if kv.has("flames"):
			info.collision_flames = int(kv["flames"])
	if _has_attr_ci(attrs, "collisionsolid"):
		info.collision_solid = int(_attr_ci(attrs, "collisionsolid", "0"))
	if _has_attr_ci(attrs, "lucci"):
		var lucci_raw: String = _attr_ci(attrs, "lucci", "0").strip_edges().to_lower()
		match lucci_raw:
			"none":
				info.lucci = 0
			"one":
				info.lucci = 1
			"many":
				info.lucci = 2
			_:
				info.lucci = int(lucci_raw)
	if _has_attr_ci(attrs, "class"):
		info.object_class = int(_attr_ci(attrs, "class", "-1"))
	if _has_attr_ci(attrs, "fromstart"):
		info.from_start = _parse_bool(_attr_ci(attrs, "fromstart", "1"))
	if _has_attr_ci(attrs, "collisionsize"):
		info.collision_size = _parse_vec2i(_attr_ci(attrs, "collisionsize", ""))
	if _has_attr_ci(attrs, "collisionbase"):
		info.collision_base = _parse_vec2i(_attr_ci(attrs, "collisionbase", ""))
	if _has_attr_ci(attrs, "centerbase"):
		info.center_base = _parse_vec2i(_attr_ci(attrs, "centerbase", ""))
	if _has_attr_ci(attrs, "pos"):
		info.tile_pos = _parse_vec2i(_attr_ci(attrs, "pos", ""))
		info.recompute_pixel_pos_from_tile()
	if _has_attr_ci(attrs, "hide"):
		info.hide = _parse_bool(_attr_ci(attrs, "hide", "0"))
	if _has_attr_ci(attrs, "passtype"):
		var kv_pass: Dictionary = _parse_kv_pairs(_attr_ci(attrs, "passtype", ""))
		if kv_pass.has("box"):
			info.pass_box = int(kv_pass["box"])
		if kv_pass.has("static"):
			info.pass_static = int(kv_pass["static"])
		if kv_pass.has("bomb"):
			info.pass_bomb = int(kv_pass["bomb"])
	if _has_attr_ci(attrs, "boss"):
		info.is_boss = _parse_bool(_attr_ci(attrs, "boss", "0"))
	if _has_attr_ci(attrs, "combined"):
		info.combined = _parse_bool(_attr_ci(attrs, "combined", "0"))
	if _has_attr_ci(attrs, "gagebarpos"):
		info.gage_bar_pos = _parse_vec2i(_attr_ci(attrs, "gagebarpos", ""))
	if _has_attr_ci(attrs, "life"):
		var kv_life: Dictionary = _parse_kv_pairs(_attr_ci(attrs, "life", ""))
		if kv_life.has("max"):
			info.life_max = int(kv_life["max"])
		if kv_life.has("anger"):
			info.life_anger = int(kv_life["anger"])
		if kv_life.has("gagebar"):
			info.life_gage_bar = _parse_bool(str(kv_life["gagebar"]))
	if _has_attr_ci(attrs, "firepos"):
		var kv_fp: Dictionary = _parse_kv_pairs(_attr_ci(attrs, "firepos", ""))
		info.fire_pos = Vector4i(
			int(kv_fp.get("left", info.fire_pos.x)),
			int(kv_fp.get("top", info.fire_pos.y)),
			int(kv_fp.get("right", info.fire_pos.z)),
			int(kv_fp.get("bottom", info.fire_pos.w))
		)
	if _has_attr_ci(attrs, "movablearea"):
		var kv_mv: Dictionary = _parse_kv_pairs(_attr_ci(attrs, "movablearea", ""))
		if kv_mv.has("force"):
			info.movable_force = _parse_bool(str(kv_mv["force"]))
		if kv_mv.has("absolutepos"):
			info.movable_absolute_pos = _parse_bool(str(kv_mv["absolutepos"]))
		info.movable_area = Vector4i(
			int(kv_mv.get("left", info.movable_area.x)),
			int(kv_mv.get("top", info.movable_area.y)),
			int(kv_mv.get("right", info.movable_area.z)),
			int(kv_mv.get("bottom", info.movable_area.w))
		)
	if _has_attr_ci(attrs, "lockedattr"):
		var kv_lk: Dictionary = _parse_kv_pairs(_attr_ci(attrs, "lockedattr", ""))
		if kv_lk.has("lockdie"):
			info.lock_die = int(kv_lk["lockdie"])
		if kv_lk.has("waittime"):
			info.lock_wait_time = int(kv_lk["waittime"])
		if kv_lk.has("hurryuptime"):
			info.lock_hurryup_time = int(kv_lk["hurryuptime"])
		if kv_lk.has("locked"):
			info.lock_flag = int(kv_lk["locked"])
	if _has_attr_ci(attrs, "noinfluencegameend"):
		info.no_influence_game = _parse_bool(_attr_ci(attrs, "noinfluencegameend", "0"))
	elif _has_attr_ci(attrs, "noinfluencegame"):
		info.no_influence_game = _parse_bool(_attr_ci(attrs, "noinfluencegame", "0"))
	if _has_attr_ci(attrs, "damage"):
		info.damage = int(_attr_ci(attrs, "damage", "1"))
	if _has_attr_ci(attrs, "damageshow"):
		info.damage_show = 1 if _parse_bool(_attr_ci(attrs, "damageshow", "0")) else 0
	if _has_attr_ci(attrs, "nodamagedelay"):
		info.no_damage_delay = int(_attr_ci(attrs, "nodamagedelay", "0"))
	if _has_attr_ci(attrs, "dierewarditemprob"):
		info.die_reward_item_prob = int(_attr_ci(attrs, "dierewarditemprob", "0"))
	if _has_attr_ci(attrs, "dierewardlucciprob"):
		info.die_reward_lucci = int(_attr_ci(attrs, "dierewardlucciprob", "0"))
	elif _has_attr_ci(attrs, "dierewardlucci"):
		info.die_reward_lucci = int(_attr_ci(attrs, "dierewardlucci", "0"))
	elif _has_attr_ci(attrs, "lucci"):
		var lucci_val: String = _attr_ci(attrs, "lucci", "").strip_edges().to_lower()
		info.die_reward_lucci = 0 if (lucci_val.is_empty() or lucci_val == "none") else 1
	if _has_attr_ci(attrs, "damageinterval"):
		info.damage_interval_ms = int(_attr_ci(attrs, "damageinterval", "0"))
	if _has_attr_ci(attrs, "defaultspeed"):
		info.default_speed = int(_attr_ci(attrs, "defaultspeed", "-1"))
	if _has_attr_ci(attrs, "diedropitemtable"):
		info.die_drop_item_table = int(_attr_ci(attrs, "diedropitemtable", "0"))
	if _has_attr_ci(attrs, "listenpuzzle"):
		info.listen_puzzle = _parse_int_list(_attr_ci(attrs, "listenpuzzle", ""))
	if _has_attr_ci(attrs, "listentriggerid"):
		info.listen_trigger_id = _parse_int_list(_attr_ci(attrs, "listentriggerid", ""))
	if _has_attr_ci(attrs, "listenclass"):
		info.listen_class = _parse_int_list(_attr_ci(attrs, "listenclass", ""))

	# sub_49A760 L127049: clamp damage >= 1 when <= 0
	if not is_override and info.damage <= 0:
		info.damage = 1
	elif info.damage <= 0:
		info.damage = 1


# @c_ref: ca_part1.c:sub_49F230 (L129277-129405)
func _parse_triggers_block(node: Dictionary, info: StageClearScriptObjectInfo, is_override: bool) -> void:
	var attrs: Dictionary = node.get("attrs", {})
	if _has_attr_ci(attrs, "timerelative"):
		info.time_relative = _parse_bool(_attr_ci(attrs, "timerelative", "0"))
	if is_override and not node.get("children", []).is_empty():
		info.trigger_time_blocks.clear()

	for child: Dictionary in node.get("children", []):
		var tag_low: String = str(child.get("tag", "")).to_lower()
		if tag_low == "time":
			var until_str: String = _attr_ci(child.get("attrs", {}), "until", "-1")
			var until_ms: int = -1 if until_str.is_empty() else int(until_str)
			var trig_entries: Array[Dictionary] = []
			for tnode: Dictionary in child.get("children", []):
				if str(tnode.get("tag", "")).to_lower() != "trigger":
					continue
				var t_attrs: Dictionary = tnode.get("attrs", {})
				var t_name: String = _attr_ci(t_attrs, "type", "")
				var a_list: String = _attr_ci(t_attrs, "actionlist", "")
				var t_id: int = resolve_trigger_type_id(t_name)
				if t_id == 20:
					info.use_create_default = true
				trig_entries.append({
					"type_name": t_name,
					"type_id": t_id,
					"action_list": a_list,
				})
			info.trigger_time_blocks.append({
				"until_ms": until_ms,
				"triggers": trig_entries,
			})
		elif tag_low == "trigger":
			# Flat <Triggers><Trigger .../></Triggers> shorthand -> single unbounded block
			var t_attrs: Dictionary = child.get("attrs", {})
			var t_name: String = _attr_ci(t_attrs, "type", "")
			var a_list: String = _attr_ci(t_attrs, "actionlist", "")
			var t_id: int = resolve_trigger_type_id(t_name)
			if t_id == 20:
				info.use_create_default = true
			if info.trigger_time_blocks.is_empty():
				info.trigger_time_blocks.append({"until_ms": -1, "triggers": []})
			var last_blk: Dictionary = info.trigger_time_blocks[info.trigger_time_blocks.size() - 1]
			var arr: Array = last_blk["triggers"]
			arr.append({"type_name": t_name, "type_id": t_id, "action_list": a_list})


# @c_ref: ca_part1.c:sub_4A01B7 (L129890-130032)
func _parse_action_lists_block(node: Dictionary, info: StageClearScriptObjectInfo, is_override: bool) -> void:
	if is_override and not node.get("children", []).is_empty():
		pass # sub_4A01B7 merges/replaces matching actionList names
	for child: Dictionary in node.get("children", []):
		if str(child.get("tag", "")).to_lower() == "actionlist":
			_parse_single_action_list(child, info)


func _parse_single_action_list(node: Dictionary, info: StageClearScriptObjectInfo) -> void:
	var attrs: Dictionary = node.get("attrs", {})
	var list_name: String = _attr_ci(attrs, "name", "")
	if list_name.is_empty():
		return
	var next_name: String = _attr_ci(attrs, "next", "")
	var actions: Array[Dictionary] = []
	for child: Dictionary in node.get("children", []):
		if str(child.get("tag", "")).to_lower() != "action":
			continue
		var a_attrs: Dictionary = child.get("attrs", {})
		actions.append({
			"name": _attr_ci(a_attrs, "name", ""),
			"attrs": a_attrs.duplicate(true),
		})
	info.action_lists[list_name] = {
		"name": list_name,
		"next": next_name,
		"actions": actions,
	}


# @c_ref: ca_part1.c:sub_492236 (L118676) & sub_756F14 (UTF-16LE BOM 0xFF 0xFE handling)
func _read_template_xml(template_name: String, assets_root: String, cache: Dictionary) -> String:
	var key: String = template_name.strip_edges()
	if cache.has(key):
		return str(cache[key])

	var candidate_paths: Array[String] = _build_template_candidate_paths(key, assets_root)
	var xml_text: String = ""
	if file_reader.is_valid():
		for p: String in candidate_paths:
			var res: Variant = file_reader.call(p)
			if res is String and not (res as String).is_empty():
				xml_text = res as String
				break
		if xml_text.is_empty():
			var direct: Variant = file_reader.call(key)
			if direct is String and not (direct as String).is_empty():
				xml_text = direct as String
	else:
		for p: String in candidate_paths:
			if FileAccess.file_exists(p):
				xml_text = read_xml_file_with_bom(p)
				if not xml_text.is_empty():
					break

	cache[key] = xml_text
	return xml_text


static func _build_template_candidate_paths(template_name: String, assets_root: String) -> Array[String]:
	var norm: String = template_name.replace("\\", "/").strip_edges()
	while norm.begins_with("/"):
		norm = norm.substr(1)
	var out: Array[String] = []
	var base: String = assets_root.replace("\\", "/").rstrip("/")
	var stem: String = norm
	if stem.to_lower().ends_with(".xml"):
		stem = stem.substr(0, stem.length() - 4)
	# Strip leading fx/ or MapScriptTemplate/ to obtain extracted folder name <MonInfo_*>/<MonAction_*>
	var short_name: String = stem
	if short_name.to_lower().begins_with("fx/"):
		short_name = short_name.substr(3)
	if short_name.to_lower().begins_with("mapscripttemplate/"):
		short_name = short_name.substr(18)

	var rel_data: String = "%s/%s/data.xml" % [MAP_SCRIPT_TEMPLATE_PREFIX, short_name]
	var rel_plain: String = "%s/%s.xml" % [MAP_SCRIPT_TEMPLATE_PREFIX, short_name]
	if not base.is_empty():
		out.append("%s/%s" % [base, rel_data])
		out.append("%s/fx/%s/data.xml" % [base, stem])
		out.append("%s/%s/data.xml" % [base, stem])
		if norm.to_lower().ends_with(".xml"):
			out.append("%s/%s" % [base, norm])
			out.append("%s/fx/%s" % [base, norm])
		out.append("%s/%s" % [base, rel_plain])
	out.append(rel_data)
	if norm.to_lower().ends_with(".xml"):
		out.append(norm)
	out.append("%s/data.xml" % stem)
	out.append(rel_plain)
	return out


# @c_ref: ca_part1.c:sub_756F14 (L696915: checks UTF-16LE BOM 0xFF 0xFE before XML parse)
static func read_xml_file_with_bom(path: String) -> String:
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var raw: PackedByteArray = f.get_buffer(f.get_length())
	f.close()
	return decode_xml_bytes(raw)


static func decode_xml_bytes(raw: PackedByteArray) -> String:
	if raw.is_empty():
		return ""
	# UTF-16LE BOM (0xFF 0xFE) as explicitly checked in CStageClearComponent::sub_756F14
	if raw.size() >= 2 and raw[0] == 0xFF and raw[1] == 0xFE:
		var end_le: int = raw.size()
		while end_le >= 4 and raw[end_le - 2] == 0 and raw[end_le - 1] == 0:
			end_le -= 2
		return raw.slice(2, end_le).get_string_from_utf16()
	# UTF-16BE BOM (0xFE 0xFF)
	if raw.size() >= 2 and raw[0] == 0xFE and raw[1] == 0xFF:
		var swapped := PackedByteArray()
		var n: int = raw.size() - 2
		swapped.resize(n)
		var idx: int = 0
		while idx + 1 < n:
			swapped[idx] = raw[idx + 3]
			swapped[idx + 1] = raw[idx + 2]
			idx += 2
		var end_be: int = swapped.size()
		while end_be >= 2 and swapped[end_be - 2] == 0 and swapped[end_be - 1] == 0:
			end_be -= 2
		return swapped.slice(0, end_be).get_string_from_utf16()
	# UTF-8 BOM (0xEF 0xBB 0xBF)
	if raw.size() >= 3 and raw[0] == 0xEF and raw[1] == 0xBB and raw[2] == 0xBF:
		return _strip_nul_bytes(raw.slice(3)).get_string_from_utf8()
	# BOM-less UTF-16LE heuristic (odd bytes are 0x00 in ASCII XML header)
	if raw.size() >= 4 and raw[0] != 0 and raw[1] == 0 and raw[3] == 0:
		var end_bl: int = raw.size()
		while end_bl >= 2 and raw[end_bl - 2] == 0 and raw[end_bl - 1] == 0:
			end_bl -= 2
		return raw.slice(0, end_bl).get_string_from_utf16()
	return _strip_nul_bytes(raw).get_string_from_utf8()


static func _strip_nul_bytes(raw: PackedByteArray) -> PackedByteArray:
	if raw.find(0) < 0:
		return raw
	var cleaned := PackedByteArray()
	cleaned.resize(raw.size())
	var w: int = 0
	for b: int in raw:
		if b != 0:
			cleaned[w] = b
			w += 1
	cleaned.resize(w)
	return cleaned


static func _strip_xml_prolog(xml_text: String) -> String:
	var s: String = xml_text.strip_edges()
	if s.begins_with("<?xml"):
		var end_idx: int = s.find("?>")
		if end_idx >= 0:
			return s.substr(end_idx + 2)
	return xml_text


# Tolerant recursive XML DOM parser matching Nexon's C++ XML reader on real MapScript / MapScriptTemplate files:
# handles <!-- comments -->, <?prolog?>, unquoted attribute values (name=setTriggerOption),
# spaces around '=' (exp = "100"), adjacent attributes without whitespace (type="minigolem"defaultspeed="0"),
# non-tag text dividers (# comment, ====), and case-insensitive closing tags.
static func parse_xml_nodes(xml_text: String) -> Array[Dictionary]:
	var roots: Array[Dictionary] = []
	var s: String = _strip_xml_prolog(xml_text)
	var n: int = s.length()
	if n == 0:
		return roots
	var stack: Array[Dictionary] = []
	var i: int = 0
	while i < n:
		var lt: int = s.find("<", i)
		if lt < 0:
			break
		# Comment <!-- ... -->
		if lt + 3 < n and s.substr(lt, 4) == "<!--":
			var ce: int = s.find("-->", lt + 4)
			if ce < 0:
				break
			i = ce + 3
			continue
		# Processing instruction <? ... ?> or declaration <! ... >
		if lt + 1 < n and (s[lt + 1] == "?" or s[lt + 1] == "!"):
			var pe: int = s.find(">", lt + 2)
			if pe < 0:
				break
			i = pe + 1
			continue
		# Closing tag </tag>
		if lt + 1 < n and s[lt + 1] == "/":
			var ge: int = s.find(">", lt + 2)
			if ge < 0:
				break
			var close_name: String = s.substr(lt + 2, ge - (lt + 2)).strip_edges().to_lower()
			if not stack.is_empty():
				var match_idx: int = -1
				for k: int in range(stack.size() - 1, -1, -1):
					if str(stack[k].get("tag", "")).to_lower() == close_name:
						match_idx = k
						break
				if match_idx >= 0:
					stack.resize(match_idx)
				else:
					stack.pop_back()
			i = ge + 1
			continue
		# Opening / self-closing tag <TagName ...>
		var p: int = lt + 1
		while p < n and _is_xml_space(s[p]):
			p += 1
		var name_start: int = p
		while p < n and _is_xml_name_char(s[p]):
			p += 1
		if p == name_start:
			i = lt + 1
			continue
		var tag_name: String = s.substr(name_start, p - name_start)
		var attrs: Dictionary = {}
		var self_closing: bool = false
		while p < n:
			while p < n and _is_xml_space(s[p]):
				p += 1
			if p >= n:
				break
			var ch: String = s[p]
			if ch == ">":
				p += 1
				break
			if ch == "/":
				if p + 1 < n and s[p + 1] == ">":
					self_closing = true
					p += 2
					break
				p += 1
				continue
			# Attribute name
			var k_start: int = p
			while p < n and _is_xml_name_char(s[p]):
				p += 1
			if p == k_start:
				p += 1
				continue
			var attr_key: String = s.substr(k_start, p - k_start)
			while p < n and _is_xml_space(s[p]):
				p += 1
			var attr_val: String = ""
			if p < n and s[p] == "=":
				p += 1
				while p < n and _is_xml_space(s[p]):
					p += 1
				if p < n and (s[p] == "\"" or s[p] == "'"):
					var q: String = s[p]
					p += 1
					var v_start: int = p
					while p < n and s[p] != q:
						p += 1
					attr_val = s.substr(v_start, p - v_start)
					if p < n and s[p] == q:
						p += 1
				else:
					# Unquoted value (e.g. name=setTriggerOption)
					var v_start: int = p
					while p < n and not _is_xml_space(s[p]) and s[p] != ">" and not (s[p] == "/" and p + 1 < n and s[p + 1] == ">"):
						p += 1
					attr_val = s.substr(v_start, p - v_start)
			attrs[attr_key] = attr_val
		var elem: Dictionary = {
			"tag": tag_name,
			"attrs": attrs,
			"children": [] as Array[Dictionary],
		}
		if stack.is_empty():
			roots.append(elem)
		else:
			var parent: Dictionary = stack[stack.size() - 1]
			var pchildren: Array = parent["children"]
			pchildren.append(elem)
		if not self_closing:
			stack.append(elem)
		i = p
	return roots


static func _is_xml_space(ch: String) -> bool:
	return ch == " " or ch == "\t" or ch == "\r" or ch == "\n"


static func _is_xml_name_char(ch: String) -> bool:
	if ch.is_empty():
		return false
	var c: int = ch.unicode_at(0)
	return (
		(c >= 65 and c <= 90)
		or (c >= 97 and c <= 122)
		or (c >= 48 and c <= 57)
		or ch == "_"
		or ch == "-"
		or ch == ":"
		or ch == "."
	)


static func _has_attr_ci(attrs: Dictionary, key_lower: String) -> bool:
	for k: Variant in attrs.keys():
		if str(k).to_lower() == key_lower:
			return true
	return false


static func _attr_ci(attrs: Dictionary, key_lower: String, default_val: String = "") -> String:
	for k: Variant in attrs.keys():
		if str(k).to_lower() == key_lower:
			return str(attrs[k])
	return default_val


static func _parse_bool(s: String) -> bool:
	var low: String = s.strip_edges().to_lower()
	return low == "1" or low == "true" or low == "yes"


static func _parse_vec2i(s: String) -> Vector2i:
	var norm: String = s.strip_edges().replace(";", ",").replace("x", ",").replace("X", ",")
	var parts: PackedStringArray = norm.split(",", false)
	if parts.size() < 2:
		return Vector2i.ZERO
	return Vector2i(int(parts[0].strip_edges()), int(parts[1].strip_edges()))


static func _parse_int_list(s: String) -> Array[int]:
	var out: Array[int] = []
	for tok: String in s.replace(";", ",").split(",", false):
		var t: String = tok.strip_edges()
		if not t.is_empty():
			out.append(int(t))
	return out


# Parses comma-delimited Key=Value strings used in MapScriptTemplate XML attributes,
# e.g. life="Max=2000,Anger=400,gageBar=1" or collisionAttr="User=1,Bomb=1,Flames=1".
static func _parse_kv_pairs(s: String) -> Dictionary:
	var out: Dictionary = {}
	for tok: String in s.replace(";", ",").split(",", false):
		var eq: int = tok.find("=")
		if eq <= 0:
			continue
		var k: String = tok.substr(0, eq).strip_edges().to_lower()
		var v: String = tok.substr(eq + 1).strip_edges()
		out[k] = v
	return out
