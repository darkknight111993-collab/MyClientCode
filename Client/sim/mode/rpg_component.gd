# @orig_class: CRPGComponent
# @c_ref: ca_part1.c:sub_7B3248 (0x007B3248 ctor, L779744-779800), sub_7B24DC (0x007B24DC dtor, L778982-778992)
# @status: partial
class_name RPGComponent
extends MonsterComponent

# @c_ref: ca_part1.c:sub_7B3248 (0x007B3248) — calls CMonsterComponent(17) (sub_7B6510) and embeds CComponentAddOnSkill (sub_7C83DB)
const MODE_ID: int = 17
const SUB_COUNT_107: int = 4
const SUB_STRIDE_107: int = 144
const SUB_COUNT_252: int = 3
const SUB_STRIDE_252: int = 36

# Note: revival_addon is inherited from MonsterComponent (do NOT re-declare).
var skill_addon: ComponentAddOnSkill = null
var dungeon_level: int = 1 # TODO_VERIFY: sim field not present in ctor sub_7B3248

# @c_ref: ca_part1.c:sub_7B3248 (0x007B3248) — raw ctor scalar initializations
var c_field_47: int = 0
var c_field_100: int = -1
var c_field_101: int = -1
var c_field_103: int = -1


# @orig_method: 0x007B3248 CRPGComponent::CRPGComponent
# @c_ref: ca_part1.c:sub_7B3248 (L779744-779800)
func _init() -> void:
	super._init(MODE_ID, "CRPGComponent")
	if revival_addon != null:
		addons.erase(revival_addon)
	revival_addon = ComponentAddOnRevival.configure_for_mode("rpg")
	add_addon(revival_addon)
	skill_addon = ComponentAddOnSkill.new()
	add_addon(skill_addon)
	dungeon_level = 1
	c_field_47 = 0
	c_field_100 = -1
	c_field_101 = -1
	c_field_103 = -1


# @orig_method: 0x007B2ED4 CRPGComponent::Step (vtable+20)
# @c_ref: ca_part1.c:sub_7B2ED4: steps RPG component state & attached addons (revival + skill)
func step(delta_ms: int) -> void:
	super.step(delta_ms)


func on_packet(opcode: int, payload: Variant = null) -> bool:
	if payload is Dictionary:
		var data: Dictionary = payload as Dictionary
		if skill_addon != null and skill_addon.handle_skill_packet(opcode, data):
			return true
		if revival_addon != null and revival_addon.handle_packet_c(opcode, data):
			return true
	return super.on_packet(opcode, payload)


# @orig_method: 0x007B24DC CRPGComponent::~CRPGComponent
# @c_ref: ca_part1.c:sub_7B24DC (L778982-778992)
func dispose() -> void:
	if skill_addon != null:
		addons.erase(skill_addon)
		skill_addon = null
	if revival_addon != null:
		addons.erase(revival_addon)
		revival_addon = null
	addons.clear()

