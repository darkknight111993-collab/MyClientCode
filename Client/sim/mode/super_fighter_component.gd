# @orig_class: CSuperFighterComponent
# @c_ref: ca_part1.c:sub_7B91ED (0x007B91ED, L785109-785137 ctor, code_0387.c), sub_7B90FE (0x007B90FE, L785064-785073 dtor), factory case 18 (L674715)
# @status: partial
class_name SuperFighterComponent
extends GameComponent

# Verified from ca_part1.c:sub_7B91ED (L785117): sub_73D1FF(this, 18)
const MODE_ID: int = 18

# Exact fields initialized in sub_7B91ED (L785120-785132)
var c_field_14: int = 0
var c_field_15: int = 0
var c_field_16: int = 0
var c_field_17: int = 0
var c_field_18: int = 0
var resource_loader: SuperFighterResourceLoader = null


# @orig_method: 0x007B91ED CSuperFighterComponent::CSuperFighterComponent
# @c_ref: ca_part1.c:sub_7B91ED (L785109-785137): constructs CSuperFighterResourceLoader via sub_7BBDED
func _init(p_mode_id: int = MODE_ID, p_name: String = "CSuperFighterComponent") -> void:
	super._init(p_mode_id, p_name)
	c_field_14 = 0
	c_field_15 = 0
	c_field_16 = 0
	c_field_17 = 0
	c_field_18 = 0
	resource_loader = SuperFighterResourceLoader.new()


var pending_stage_notify_cb: Callable = Callable() # sub_7B9363: dword_E60924 vtable+620(0) + sub_7B9301


# @orig_method: 0x007B9363 CSuperFighterComponent::Step (vtable+20, shared with CSuperFighterComponent2)
# @c_ref: ca_part1.c:sub_7B9363: when this[17] (c_field_17) active, invokes stage notify (+620(0)) and clears via sub_7B9301
func step(delta_ms: int) -> void:
	if c_field_17 != 0:
		if pending_stage_notify_cb.is_valid():
			pending_stage_notify_cb.call(0)
		c_field_17 = 0
	super.step(delta_ms)


# @orig_method: 0x007B90FE CSuperFighterComponent::~CSuperFighterComponent
# @c_ref: ca_part1.c:sub_7B90FE (L785064-785073): releases this[21], this[18] (sub_401BFB), calls sub_73D26E(this)
func dispose() -> void:
	resource_loader = null
	active = false
	addons.clear()

