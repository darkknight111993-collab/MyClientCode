# @orig_class: CGONpcBasicMon
# @c_ref: ca_part1.c:sub_75F186 (L705034 ctor: this[48]=0 default trigger, sub_953D7A collision checker, sub_4A3C82(33)), sub_75ED92 (L704920 dtor), sub_75EF83 (L704979 init from SStageClearScriptObjectInfo), sub_75E5E5 (L704497 Update), sub_75E814 (all 21 sub-codes v3), sub_75D1DE/sub_75D2B8 (freeze 5000ms), vtable+480..+500
# @status: done
class_name GONpcBasicMon
extends GONpcObject

const FREEZE_DURATION_MS: int = 5000
const PACKET_OP_MON_FREEZE: int = 125
const PACKET_SUBOP_FREEZE: int = 24
const SFX_KICKED_EFFECT: int = 232
const SFX_SPECIAL_SUBCODE_35: int = 286
const SFX_FREEZE: int = 290
const HIT_FLASH_TICKS: int = 16
const DEFAULT_DAMAGE_INTERVAL_TICKS: int = 33 # sub_75F186 L705049: sub_4A3C82(this + 173, 33)
const BASIC_GAGE_BAR_WIDTH: int = 38          # sub_75EF83 L705008
const BASIC_GAGE_BAR_SPRITE: String = "Monster/mon_gagebar" # aMonsterMonGage (L705010)

# Resolved game_unknown_13: CGONpcBasicMon vtable slots
const VTABLE_368_FREEZE_ON_NOOP: String = "nullsub_2016"
const VTABLE_372_UNFREEZE_OFF: String = "sub_75C92A"
const ATTACK_ANIM_VTABLE_OFFSETS: Dictionary = {
	480: 11, # dir + 11
	484: 15, # dir + 15
	488: 19, # dir + 19
	492: 27, # dir + 27
	496: 23, # dir + 23
	500: 31, # fixed state 31
}

var is_frozen: bool = false
var freeze_remaining_ms: int = 0
var hit_flash_ticks: int = 0
var chat_text: String = ""
var chat_timer_ticks: int = 0
var hidden_flag: bool = false
var pass_box: int = 1
var pass_static: int = 1
var pass_bomb: int = 1
var movable_force: bool = false
var movable_absolute_pos: bool = false
var movable_area: Vector4i = Vector4i.ZERO
# Resolved tile bounds [L, T, R, B] matching CGONpcBasicMon::this[315..318] (sub_75CC11 L703108-703148)
var movable_area_bounds: Vector4i = Vector4i(0, 0, 0x7FFFFFFF, 0x7FFFFFFF)
var spawn_origin_px: Vector2i = Vector2i.ZERO
var last_freeze_sfx: int = -1
var last_subcode_v3: int = -1
var emitted_freeze_packets: Array[Dictionary] = []


# @orig_method: 0x0075F186 CGONpcBasicMon::CGONpcBasicMon
# @c_ref: ca_part1.c:sub_75F186 (L705034-705104); dtor is sub_75ED92 (L704920).
# L705048: sub_953D7A(this) (CNpcCollisionChecker)
# L705100: this[48] = 0 -> CScriptObject::default_trigger_id = 0 ("default")
func _init(p_id: int = 0) -> void:
	super._init(p_id, "BasicMon", 0, DEFAULT_NPC_SPEED, false)
	npc_type_id = NpcObjectFactory.TYPE_NPC_BASIC_MON
	# L705100: CScriptObject offset +8 (this[48]) = 0 ("default"), createDefault = 20
	if script_obj != null:
		script_obj.default_trigger_id = 0
		script_obj.create_default_trigger_id = 20
	damage_interval_ticks = DEFAULT_DAMAGE_INTERVAL_TICKS
	is_frozen = false
	freeze_remaining_ms = 0
	hit_flash_ticks = 0
	hidden_flag = false
	pass_box = 1
	pass_static = 1
	pass_bomb = 1
	movable_force = false
	movable_absolute_pos = false
	movable_area = Vector4i.ZERO
	movable_area_bounds = Vector4i(0, 0, 0x7FFFFFFF, 0x7FFFFFFF)
	spawn_origin_px = Vector2i.ZERO
	last_freeze_sfx = -1
	last_subcode_v3 = -1
	emitted_freeze_packets = []


# @orig_method: 0x0075EF83 CGONpcBasicMon::InitFromScriptInfo
# @c_ref: ca_part1.c:sub_75EF83 (L704979-705031) & sub_75CC11 (L703108-703148)
func init_from_script_info(game_context: Variant, info: StageClearScriptObjectInfo, current_tick: int = 0) -> void:
	if info == null:
		return
	# Copy stats/passType/speed/movableArea BEFORE super triggers CScriptObject::InitFromScriptInfo so initial actions see them
	pass_box = info.pass_box
	pass_static = info.pass_static
	pass_bomb = info.pass_bomb
	if info.hide:
		hidden_flag = true
	# L704990-705001: life.Max, life.Anger, life.gageBar, gageBarPos, rewards, damage, noInfluenceGame
	max_hp = maxi(info.life_max, 0)
	hp = max_hp
	anger_hp = maxi(info.life_anger, 0)
	gage_bar = info.life_gage_bar
	gage_bar_pos = info.gage_bar_pos
	die_reward_item_prob = info.die_reward_item_prob
	die_reward_lucci = info.die_reward_lucci
	damage = maxi(info.damage, 1)
	damage_show = info.damage_show
	no_damage_delay = info.no_damage_delay
	no_influence_game = info.no_influence_game
	# L705002-705004: if damageInterval != 0 -> damage_interval_ticks = damageInterval / 30
	if info.damage_interval_ms > 0:
		damage_interval_ticks = int(info.damage_interval_ms / 30)
	# L705005-705011: if gageBar -> width 38, sprite aMonsterMonGage
	if gage_bar:
		gage_bar_width = BASIC_GAGE_BAR_WIDTH
		gage_bar_sprite = BASIC_GAGE_BAR_SPRITE
	# L705012-705014: if defaultSpeed != -1 -> set speed (otherwise keeps sub_5B9646 L365721 default = 5)
	if info.default_speed != -1:
		move_speed = float(info.default_speed)
	# L705020-705024: spawn origin pixel pos, listenClass, dieDropItemTable
	spawn_origin_px = info.pixel_pos
	listen_class = info.listen_class.duplicate()
	die_drop_item_table = info.die_drop_item_table
	# L705029: sub_75CC11 movableArea (L703121-703146)
	movable_absolute_pos = info.movable_absolute_pos
	movable_area = info.movable_area
	if movable_area.x != 0 or movable_area.y != 0 or movable_area.z != 0 or movable_area.w != 0:
		movable_force = info.movable_force
		if movable_absolute_pos:
			movable_area_bounds = movable_area
		else:
			movable_area_bounds = Vector4i(
				movable_area.x + info.tile_pos.x,
				movable_area.y + info.tile_pos.y,
				movable_area.z + info.tile_pos.x,
				movable_area.w + info.tile_pos.y
			)
	else:
		movable_force = false
		movable_area_bounds = Vector4i(0, 0, 0x7FFFFFFF, 0x7FFFFFFF)
	# Bind base CGONpcObject fields + CScriptObject + fire default / createDefault trigger (sub_7E0C26)
	super.init_from_script_info(game_context, info, current_tick)


# @c_ref: vtable+480..+500 (resolved attack animation state calculation)
static func compute_attack_anim_state(vtable_offset: int, dir: int) -> int:
	if vtable_offset == 500:
		return 31
	if ATTACK_ANIM_VTABLE_OFFSETS.has(vtable_offset):
		return dir + int(ATTACK_ANIM_VTABLE_OFFSETS[vtable_offset])
	return dir


# @c_ref: sub_75E814 (all 21 resolved sub-codes v3, game_unknown_13)
func handle_pattern_subcode(subcode: int, payload: Dictionary = {}) -> Dictionary:
	last_subcode_v3 = subcode
	var action: String = PatternHandler.describe_subcode(subcode)
	match subcode:
		PatternHandler.SUBCODE_HP_HIT:
			if payload.has("hp"):
				hp = maxi(0, int(payload["hp"]))
		PatternHandler.SUBCODE_HIT_FLASH:
			hit_flash_ticks = HIT_FLASH_TICKS
		PatternHandler.SUBCODE_STATE_BYTE:
			if payload.has("state"):
				set_state(int(payload["state"]))
		PatternHandler.SUBCODE_SHOW_HIDE:
			hidden_flag = not bool(payload.get("visible", true))
		PatternHandler.SUBCODE_VANISH:
			set_valid(false)
		PatternHandler.SUBCODE_KICKED_EFFECT:
			last_freeze_sfx = SFX_KICKED_EFFECT
		PatternHandler.SUBCODE_POS:
			set_pos(int(payload.get("x", pos_x)), int(payload.get("y", pos_y)))
		PatternHandler.SUBCODE_FREEZE_TOGGLE:
			if bool(payload.get("freeze", true)):
				freeze(int(payload.get("duration_ms", FREEZE_DURATION_MS)))
			else:
				unfreeze()
		PatternHandler.SUBCODE_SFX_286:
			last_freeze_sfx = SFX_SPECIAL_SUBCODE_35
		_:
			pass
	return {
		"subcode": subcode,
		"known": PatternHandler.is_known_subcode(subcode),
		"action": action,
	}


# @c_ref: sub_75D1DE (freeze NPC via pkt 125/24, 5000 ms timer, SFX 290)
func freeze(duration_ms: int = FREEZE_DURATION_MS) -> Dictionary:
	is_frozen = true
	freeze_remaining_ms = maxi(0, duration_ms)
	last_freeze_sfx = SFX_FREEZE
	var pkt: Dictionary = {
		"opcode": PACKET_OP_MON_FREEZE,
		"subop": PACKET_SUBOP_FREEZE,
		"frozen": true,
		"duration_ms": freeze_remaining_ms,
		"sfx_id": SFX_FREEZE,
	}
	emitted_freeze_packets.append(pkt)
	return pkt


# @c_ref: sub_75D2B8 (unfreeze NPC)
func unfreeze() -> Dictionary:
	is_frozen = false
	freeze_remaining_ms = 0
	var pkt: Dictionary = {
		"opcode": PACKET_OP_MON_FREEZE,
		"subop": PACKET_SUBOP_FREEZE,
		"frozen": false,
		"duration_ms": 0,
	}
	emitted_freeze_packets.append(pkt)
	return pkt


func step_freeze_timer(delta_ms: int) -> bool:
	if not is_frozen:
		return false
	freeze_remaining_ms = maxi(0, freeze_remaining_ms - maxi(0, delta_ms))
	if freeze_remaining_ms == 0:
		unfreeze()
		return true
	return false


# @orig_method: 0x0075E5E5 CGONpcBasicMon::Update
func step_monster(
	grid: TileGrid,
	bombers: Array[GOBomber],
	bomb_cells: Dictionary = {},
	passable_tiles: Dictionary = {}
) -> Array[Dictionary]:
	if hit_flash_ticks > 0:
		hit_flash_ticks -= 1
	if chat_timer_ticks > 0:
		chat_timer_ticks -= 1
		if chat_timer_ticks <= 0:
			chat_text = ""
	if is_frozen:
		step_freeze_timer(GameObject.TICK_MS)
		return []
	return super.step_monster(grid, bombers, bomb_cells, passable_tiles)


func step_basic(grid: TileGrid, bombers: Array[GOBomber]) -> Array[Dictionary]:
	return step_monster(grid, bombers)


func set_chat(msg: String, duration_ticks: int = 90) -> void:
	chat_text = msg
	chat_timer_ticks = maxi(duration_ticks, 1) if not msg.is_empty() else 0


# @orig_method: 0x0075B1F3..0x0075B332 CGONpcAttackMon vtable+480..+500 (CMapActionObjAnim)
func on_script_anim_event(event_id: int, _count: int = 1) -> void:
	var dir: int = clampi(get_facing_dir(), 0, 3)
	match event_id:
		15:
			set_state_and_reset(dir + 11) # BeforeAttack
		16:
			set_state_and_reset(dir + 15) # Attack
		17:
			set_state_and_reset(dir + 19) # BeforeAttack2
		19:
			set_state_and_reset(dir + 23) # Attack2
		18:
			set_state_and_reset(dir + 27) # Damage
		20:
			set_state_and_reset(31)       # Anger


# @orig_method: 0x0075E08A CGONpcBasicMon::ShouldDrawGageBar (vtable+380)
func should_draw_gage_bar() -> bool:
	return state != 1 and gage_bar and not gage_bar_sprite.is_empty() and hp > 0


# @orig_method: 0x0075DD0D CGONpcBasicMon::DrawGageBar (non-RPG branch 0x75DE4F..0x75DF36)
func get_gage_bar_draw_spec() -> Dictionary:
	if not should_draw_gage_bar() or max_hp <= 0 or gage_bar_width <= 0:
		return {}
	var bg_x: int = pos_x - gage_bar_pos.x
	var bg_y: int = pos_y - gage_bar_pos.y
	var fill_px: int = int((float(hp) / float(max_hp)) * float(gage_bar_width))
	if fill_px > gage_bar_width or hp == max_hp:
		fill_px = gage_bar_width
	var fill_frame: int = 2 if hp > anger_hp else 1 # 0x75DEFF..0x75DF09: setnle cl; inc ecx
	return {
		"sprite": gage_bar_sprite,
		"bg_x": bg_x,
		"bg_y": bg_y,
		"fill_x": bg_x + 2, # 0x75DEE4
		"fill_y": bg_y + 2, # 0x75DEE7
		"fill_px": maxi(fill_px, 0),
		"fill_frame": fill_frame,
	}
