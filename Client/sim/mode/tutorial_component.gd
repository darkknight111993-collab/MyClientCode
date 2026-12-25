# @orig_class: CTutorialComponent
# @c_ref: ca_part1.c:sub_79CC1D (0x0079CC1D, L760004-760029 ctor, code_0376.c), sub_79CB00 (0x0079CB00, L759937-759969 dtor), factory case 15 (L674680)
# @status: partial
class_name TutorialComponent
extends GameComponent

# Verified from ca_part1.c:sub_79CC1D (L760010): sub_73D1FF(this, 15)
const MODE_ID: int = 15

# Exact fields initialized in sub_79CC1D (L760013-760025)
var c_field_14: int = 0
var c_field_15: int = 0
var c_field_16: int = 0
var c_field_17: int = 0
var c_field_18: int = 0
var c_field_20: int = 0
var c_field_21: int = 0
# 76B CGridMan allocated via sub_799BB2 and assigned to this+14 (sub_78369E)
# TODO_VERIFY: verify exact constructor parameters of sub_799BB2 vs GridMan._init(15, 13, 40).
var grid_man: GridMan = null
# TODO_VERIFY: current_step is not initialized in sub_79CC1D; kept for existing caller compatibility.
var current_step: int = 0


# @orig_method: 0x0079CC1D CTutorialComponent::CTutorialComponent
# @c_ref: ca_part1.c:sub_79CC1D (L760004-760029)
func _init() -> void:
	super._init(MODE_ID, "CTutorialComponent")
	c_field_14 = 0
	c_field_15 = 0
	c_field_16 = 0
	c_field_17 = 0
	c_field_18 = 0
	c_field_20 = 0
	c_field_21 = 0
	grid_man = GridMan.new()
	current_step = 0


# @c_ref: ca_part1.c:sub_79CEDA (vtable+20): if !this[21] && ++this[20] >= 0x4C (76) -> ticks tutorial steps & triggers sub_79C58B
const STEP_TRIGGER_TICKS: int = 76 # 0x4C in sub_79CEDA

var tutorial_triggered_count: int = 0


# @orig_method: 0x0079CEDA CTutorialComponent::Step (vtable+20)
func step(delta_ms: int) -> void:
	if c_field_21 == 0:
		c_field_20 += 1
		if c_field_20 >= STEP_TRIGGER_TICKS:
			tutorial_triggered_count += 1
	super.step(delta_ms)


# @orig_method: 0x0079CB00 CTutorialComponent::~CTutorialComponent
# @c_ref: ca_part1.c:sub_79CB00 (L759937-759969): clears vector this+64..68, releases this+60, calls sub_73D26E
func dispose() -> void:
	grid_man = null
	active = false
	addons.clear()

