# @orig_class: CSnowBearComponent
# @c_ref: ca_part1.c:sub_44A063 (0x0044A063, L59791-59895 ctor, code_0028.c), sub_448C29 (0x00448C29, L58620-58635 dtor), factory case 33 (L674821)
# @status: partial
class_name SnowBearComponent
extends GameComponent

# Verified from ca_part1.c:sub_44A063 (L59815): sub_73D1FF(33)
const MODE_ID: int = 33
# Note: C++ also implements ISkillComponentInfoProvider at this+56 (L59817); GDScript uses single inheritance.

# Exact fields initialized in sub_44A063 (L59822-59842)
var c_field_124: int = 0
var c_field_128: int = 0
var c_field_368: int = 0
var c_field_1240: int = 1
var c_field_1244: int = 1
var c_field_1248: int = 0
var c_field_1252: int = 0
var c_field_1444: int = 0

# AddOns attached in sub_44A063 (L59844-59888):
# 1) 144B sub_485A26 -> # TODO_VERIFY: addon class not mapped in GDScript
# 2) 80B  sub_7C0C5D -> ComponentAddOnRevival
# 3) 64B  sub_7BF16D -> ComponentAddOnMonster
var revival_addon: ComponentAddOnRevival = null
var monster_addon: ComponentAddOnMonster = null


# @orig_method: 0x0044A063 CSnowBearComponent::CSnowBearComponent
# @c_ref: ca_part1.c:sub_44A063 (L59791-59895)
func _init() -> void:
	super._init(MODE_ID, "CSnowBearComponent")
	c_field_124 = 0
	c_field_128 = 0
	c_field_368 = 0
	c_field_1240 = 1
	c_field_1244 = 1
	c_field_1248 = 0
	c_field_1252 = 0
	c_field_1444 = 0
	# TODO_VERIFY: sub_485A26 (144B addon) and 2x116B subobjects at this+136 (sub_7D2D7B) not yet ported.
	revival_addon = ComponentAddOnRevival.configure_for_mode("snowbear")
	add_addon(revival_addon)
	monster_addon = ComponentAddOnMonster.new()
	add_addon(monster_addon)


var init_310_executed: bool = false
var step_310_ticks: int = 0
var step_311_ticks: int = 0
var stage_idx: int = 0         # this[312] in sub_44891D / sub_4494D0
var is_final_stage: bool = false # this[313] in sub_44891D / sub_4494D0
var active_stage_glyphs: Array[GameObject] = []


# @orig_method: 0x00448058 CSnowBearComponent::InitComponent (vtable+16)
# @c_ref: ca_part1.c:sub_448058: executes sub_44A734(-1) only when this[310] (c_field_1240) == 1
func init_component(_context: Variant = null) -> void:
	if c_field_1240 == 1:
		init_310_executed = true


# @orig_method: 0x00448DCF CSnowBearComponent::Step (vtable+20)
# @c_ref: ca_part1.c:sub_448DCF: sub_4488D2 + sub_448143 + if(this[311]==1) sub_4487A5 + if(this[310]==1) sub_448288 + base sub_73C764
func step(delta_ms: int) -> void:
	if c_field_1244 == 1:
		step_311_ticks += 1
	if c_field_1240 == 1:
		step_310_ticks += 1
	super.step(delta_ms)


func on_packet(opcode: int, payload: Variant = null) -> bool:
	if payload is Dictionary:
		var data: Dictionary = payload as Dictionary
		if revival_addon != null and revival_addon.handle_packet_c(opcode, data):
			return true
		if monster_addon != null and monster_addon.handle_addon_packet(opcode, data):
			return true
	return super.on_packet(opcode, payload)


# @orig_method: 0x0044891D CSnowBearComponent::SpawnStageStartGlyphs
func spawn_stage_start_glyphs(snow_variant: int = 0) -> Array[GameObject]:
	var spawned: Array[GameObject] = []
	var start_glyph := GOStageStartGlyph.new(stage_idx, 0, 0)
	start_glyph.play_stage_start(stage_idx + 1)
	spawned.append(start_glyph)
	if not is_final_stage:
		spawned.append(StartReadySnowBearImage.new(snow_variant))
	active_stage_glyphs.append_array(spawned)
	return spawned


# @orig_method: 0x004494D0 CSnowBearComponent::SpawnStageClearGlyph
func spawn_stage_clear_glyph() -> GameObject:
	var glyph: GameObject = null
	if is_final_stage:
		var all_clear := GOAllClearGlyph.new()
		all_clear.play_all_clear()
		glyph = all_clear
	else:
		var clear_glyph := GOStageClearGlyph.new(stage_idx)
		clear_glyph.play_stage_clear(stage_idx + 1)
		glyph = clear_glyph
	active_stage_glyphs.append(glyph)
	return glyph


# @orig_method: 0x00448C29 CSnowBearComponent::~CSnowBearComponent
# @c_ref: ca_part1.c:sub_448C29 (L58620-58635): sub_A76032(this+314), sub_7D2434, sub_44A642, delete this[92], sub_73D26E
func dispose() -> void:
	revival_addon = null
	monster_addon = null
	active = false
	addons.clear()

