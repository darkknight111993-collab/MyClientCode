# @orig_class: CZzolmanComponent
# @c_ref: ca_part1.c:sub_7BCF8A (0x007BCF8A, L788219-788270 ctor, code_0389.c), sub_7BCCD5 (0x007BCCD5, L788060-788073 dtor), factory case 19 (L674724)
# @status: partial
class_name ZzolmanComponent
extends GameComponent

# Verified from ca_part1.c:sub_7BCF8A (L788235): sub_73D1FF(this, 19)
const MODE_ID: int = 19
# Note: C++ also implements ISkillComponentInfoProvider at this[14] (L788237); GDScript uses single inheritance.

# Exact fields initialized in sub_7BCF8A (L788242-788249)
var c_field_26: int = 0
var c_field_27: int = 0
var c_field_28: int = 0
var c_field_29: int = 0
var c_field_30: int = 0
var c_field_31: int = 0
var c_field_32: int = 0
var c_field_33: int = 0
# 64B CComponentAddOnMonster allocated via sub_7BF16D and attached via sub_73CF68 (L788252-788266)
var monster_addon: ComponentAddOnMonster = null


# @orig_method: 0x007BCF8A CZzolmanComponent::CZzolmanComponent
# @c_ref: ca_part1.c:sub_7BCF8A (L788219-788270)
func _init() -> void:
	super._init(MODE_ID, "CZzolmanComponent")
	c_field_26 = 0
	c_field_27 = 0
	c_field_28 = 0
	c_field_29 = 0
	c_field_30 = 0
	c_field_31 = 0
	c_field_32 = 0
	c_field_33 = 0
	monster_addon = ComponentAddOnMonster.new()
	add_addon(monster_addon)


# @orig_method: 0x007BCC64 CZzolmanComponent::CanHandleBomberDeath
func can_handle_bomber_death(_bomber: Variant = null) -> bool:
	return true


func on_packet(opcode: int, payload: Variant = null) -> bool:
	if monster_addon != null and payload is Dictionary:
		if monster_addon.handle_addon_packet(opcode, payload as Dictionary):
			return true
	return super.on_packet(opcode, payload)


# @orig_method: 0x007BCCD5 CZzolmanComponent::~CZzolmanComponent
# @c_ref: ca_part1.c:sub_7BCCD5 (L788060-788073): deletes this[26], calls sub_7BE847(), restores vtable, calls sub_73D26E
func dispose() -> void:
	monster_addon = null
	active = false
	addons.clear()

