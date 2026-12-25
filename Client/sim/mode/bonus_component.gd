# @orig_class: CBonusComponent
# @c_ref: ca_part1.c:sub_742B2A (0x00742B2A, L679528-679534 ctor, code_0339.c), sub_742B5F (0x00742B5F, L679537-679542 dtor)
# @status: partial
class_name BonusComponent
extends GameComponent

# Verified from ca_part1.c:sub_742B2A (L679530): sub_73D1FF(this, 0)
const MODE_ID: int = 0

# TODO_VERIFY: bonus_type is not initialized in sub_742B2A; kept for existing caller compatibility.
var bonus_type: int = 0


# @orig_method: 0x00742B2A CBonusComponent::CBonusComponent
# @c_ref: ca_part1.c:sub_742B2A (L679528-679534)
func _init(p_bonus_type: int = 0) -> void:
	super._init(MODE_ID, "CBonusComponent")
	bonus_type = p_bonus_type


# @c_ref: Drive vtables.txt 0xC57B24 (CBonusComponent): inherits base CComponent (+20=sub_73C764, +64=sub_73C6B2, +100=sub_73B7A8)


# @orig_method: 0x00742B5F CBonusComponent::~CBonusComponent
# @c_ref: ca_part1.c:sub_742B5F (L679537-679542): restores vtables, calls sub_73D26E(this)
func dispose() -> void:
	active = false
	addons.clear()

