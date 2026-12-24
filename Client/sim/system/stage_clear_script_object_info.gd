# @orig_class: SStageClearScriptObjectInfo
# @c_ref: ca_part1.c:sub_49A760 (L126195-127052), sub_499702 (L125627), sub_49C1BC (L127055), sub_49F230 (L129277), sub_4A01B7 (L129890), sub_4A15F7 (L130914)
# @status: done
class_name StageClearScriptObjectInfo
extends RefCounted

# Exact 372-byte (93 DWORD) layout parsed by sub_49A760 / sub_499702 / sub_49F230 / sub_4A01B7.
# Offset +0 (a2[0]): type id resolved via sub_48F258 -> CSyncGameObjectType::sub_980990
var object_type: int = 0
var object_type_name: String = ""
# Offset +4..+28 (a2[1..7]): image template path
var image: String = ""
# Offset +32..+36 (a2[8..9]): chatPos (x, y)
var chat_pos: Vector2i = Vector2i.ZERO
# Offset +40..+52 (a2[10..13]): collisionAttr (User, Bomb, Flames, extra default=1)
var collision_user: int = 0
var collision_bomb: int = 0
var collision_flames: int = 0
var collision_extra: int = 1
# Offset +56 (a2[14]): collisionSolid
var collision_solid: int = 0
# Offset +60 (a2[15]): lucci
var lucci: int = 0
# Offset +64 (a2[16]): class id
var object_class: int = -1
# Offset +68 (a2[17]): fromStart
var from_start: bool = true
# Offset +72 (a2[18]): createDefault flag read in CScriptObject::sub_7E0C26 (v5[18])
var use_create_default: bool = false
# Offset +76 (a2[19]): timeRelative (copied in sub_4A15F7 from MonAction)
var time_relative: bool = false

# Offset +96 (a2[24..27]): Trigger time-blocks parsed by sub_49F230
# Each entry: {"until_ms": int, "triggers": Array[{"type_name": String, "type_id": int, "action_list": String}]}
var trigger_time_blocks: Array[Dictionary] = []
# Offset +112 (a2[28..31]): ActionList definitions parsed by sub_4A01B7
# Keyed by ActionList name -> {"name": String, "next": String, "actions": Array[Dictionary]}
var action_lists: Dictionary = {}

# Offset +128..+156 (a2[32..39]): listenPuzzle & listenTriggerId
var listen_puzzle: Array[int] = []
var listen_trigger_id: Array[int] = []
# Offset +160..+164 (a2[40..41]): copied to CScriptObject::this[12..13] in sub_7E0C26
var script_param_0: int = 0
var script_param_1: int = 0

# Offset +168..+172 (a2[42..43]): pixel pos computed from tile pos in sub_49A760:
# a2[42] = 40 * a2[51], a2[43] = 40 * a2[52] + 39
var pixel_pos: Vector2i = Vector2i(0, 39)
# Offset +180..+200 (a2[45..50]): collisionSize, collisionBase, centerBase
var collision_size: Vector2i = Vector2i.ZERO
var collision_base: Vector2i = Vector2i.ZERO
var center_base: Vector2i = Vector2i.ZERO
# Offset +204..+208 (a2[51..52]): tile pos (col, row)
var tile_pos: Vector2i = Vector2i.ZERO
# Offset +216 (a2[54]): hide
var hide: bool = false
# Offset +220..+232 (a2[55..58]): passType (Box, Static, Bomb, extra default=1; 1 = blocked, 0 = pass through per sub_72C0DF)
var pass_box: int = 1
var pass_static: int = 1
var pass_bomb: int = 1
var pass_extra: int = 1
# Offset +236 (a2[59]): boss flag
var is_boss: bool = false
# Offset +240 (a2[60]): combined flag
var combined: bool = false
# Offset +244..+248 (a2[61..62]): gageBarPos
var gage_bar_pos: Vector2i = Vector2i.ZERO
# Offset +252..+260 (a2[63..65]): life.Max, life.Anger, life.gageBar
var life_max: int = 0
var life_anger: int = 0
var life_gage_bar: bool = false
# Offset +264..+276 (a2[66..69]): firePos (Left, Top, Right, Bottom)
var fire_pos: Vector4i = Vector4i.ZERO
# Offset +280..+300 (a2[70..75]): movableArea (Force, AbsolutePos, Left, Top, Right, Bottom)
var movable_force: bool = false
var movable_absolute_pos: bool = false
var movable_area: Vector4i = Vector4i.ZERO
# Offset +304..+316 (a2[76..79]): lockedAttr / missileTime (lockDie, waitTime, hurryupTime, locked/flash)
var lock_die: int = 0
var lock_wait_time: int = 0
var lock_hurryup_time: int = 0
var lock_flag: int = 0
# Offset +320 (a2[80]): noInfluenceGame
var no_influence_game: bool = false
# Offset +324..+332 (a2[81..83]): damage (clamped >= 1 in sub_49A760 L127049), damageShow, noDamageDelay
var damage: int = 1
var damage_show: int = 0
var no_damage_delay: int = 0
# Offset +336..+340 (a2[84..85]): dieRewardItemProb, dieRewardLucci
var die_reward_item_prob: int = 0
var die_reward_lucci: int = 0
# Offset +344 (a2[86]): damageInterval (ms; divided by 30 in CGONpcBasicMon::sub_75EF83 L705004)
var damage_interval_ms: int = 0
# Offset +348 (a2[87]): defaultSpeed (-1 = unset)
var default_speed: int = -1
# Offset +352..+364 (a2[88..91]): listenClass
var listen_class: Array[int] = []
# Offset +368 (a2[92]): dieDropItemTable
var die_drop_item_table: int = 0

# Template provenance (from <ScriptObjectTemplates> monInfo / monAction attributes)
var mon_info_path: String = ""
var mon_action_path: String = ""


# @c_ref: ca_part1.c:sub_49A760 (L126195-127052)
func recompute_pixel_pos_from_tile() -> void:
	pixel_pos = Vector2i(40 * tile_pos.x, 40 * tile_pos.y + 39)


# @c_ref: ca_part1.c:sub_4A15F7 (L130914-130974)
func duplicate_info() -> StageClearScriptObjectInfo:
	var copy := StageClearScriptObjectInfo.new()
	copy.object_type = object_type
	copy.object_type_name = object_type_name
	copy.image = image
	copy.chat_pos = chat_pos
	copy.collision_user = collision_user
	copy.collision_bomb = collision_bomb
	copy.collision_flames = collision_flames
	copy.collision_extra = collision_extra
	copy.collision_solid = collision_solid
	copy.lucci = lucci
	copy.object_class = object_class
	copy.from_start = from_start
	copy.use_create_default = use_create_default
	copy.time_relative = time_relative
	for blk: Dictionary in trigger_time_blocks:
		copy.trigger_time_blocks.append(blk.duplicate(true))
	copy.action_lists = action_lists.duplicate(true)
	copy.listen_puzzle = listen_puzzle.duplicate()
	copy.listen_trigger_id = listen_trigger_id.duplicate()
	copy.script_param_0 = script_param_0
	copy.script_param_1 = script_param_1
	copy.pixel_pos = pixel_pos
	copy.collision_size = collision_size
	copy.collision_base = collision_base
	copy.center_base = center_base
	copy.tile_pos = tile_pos
	copy.hide = hide
	copy.pass_box = pass_box
	copy.pass_static = pass_static
	copy.pass_bomb = pass_bomb
	copy.pass_extra = pass_extra
	copy.is_boss = is_boss
	copy.combined = combined
	copy.gage_bar_pos = gage_bar_pos
	copy.life_max = life_max
	copy.life_anger = life_anger
	copy.life_gage_bar = life_gage_bar
	copy.fire_pos = fire_pos
	copy.movable_force = movable_force
	copy.movable_absolute_pos = movable_absolute_pos
	copy.movable_area = movable_area
	copy.lock_die = lock_die
	copy.lock_wait_time = lock_wait_time
	copy.lock_hurryup_time = lock_hurryup_time
	copy.lock_flag = lock_flag
	copy.no_influence_game = no_influence_game
	copy.damage = damage
	copy.damage_show = damage_show
	copy.no_damage_delay = no_damage_delay
	copy.die_reward_item_prob = die_reward_item_prob
	copy.die_reward_lucci = die_reward_lucci
	copy.damage_interval_ms = damage_interval_ms
	copy.default_speed = default_speed
	copy.listen_class = listen_class.duplicate()
	copy.die_drop_item_table = die_drop_item_table
	copy.mon_info_path = mon_info_path
	copy.mon_action_path = mon_action_path
	return copy
