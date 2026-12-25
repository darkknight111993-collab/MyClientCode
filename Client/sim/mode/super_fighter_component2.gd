# @orig_class: CSuperFighterComponent2
# @c_ref: ca_part1.c:sub_7D3282 (0x007D3282, L809065-809087 ctor, code_0399.c), sub_7D32EF (0x007D32EF, L809090-809093 dtor -> sub_7B90FE), factory case 21 (L674766)
# @status: partial
class_name SuperFighterComponent2
extends SuperFighterComponent

# Verified from ca_part1.c:L674766 (factory case 21) and sub_7D3282 (L809076: calls sub_7B91ED CSuperFighterComponent; L809082: sub_7B96F0(v4, 2))
const MODE_ID_V2: int = 21
const MODE_SUB_FLAG: int = 2

var mode_sub_flag: int = MODE_SUB_FLAG
# TODO_VERIFY: SuperFighter2ResourceLoader is not constructed in sub_7D3282; kept separately to avoid shadowing parent resource_loader.
var resource_loader_v2: SuperFighter2ResourceLoader = null


# @orig_method: 0x007D3282 CSuperFighterComponent2::CSuperFighterComponent2
# @c_ref: ca_part1.c:sub_7D3282 (L809065-809087)
func _init() -> void:
	super._init(MODE_ID_V2, "CSuperFighterComponent2")
	mode_sub_flag = MODE_SUB_FLAG
	resource_loader_v2 = SuperFighter2ResourceLoader.new()


# @orig_method: 0x007D32EF CSuperFighterComponent2::~CSuperFighterComponent2
# @c_ref: ca_part1.c:sub_7D32EF (L809090-809093): delegates to sub_7B90FE(this)
func dispose() -> void:
	resource_loader_v2 = null
	super.dispose()
