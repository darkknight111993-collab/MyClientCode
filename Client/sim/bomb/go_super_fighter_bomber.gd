# @orig_class: CGOSuperFighterBomber
# @c_ref: ca_part1.c:sub_7B6F1D, sub_7B6F9B (code_0387.c)
# @status: done
class_name GOSuperFighterBomber
extends GOGameBomber

## Verified from sub_7B6F1D / sub_7B6F9B:
## Thin subclass of CGOGameBomber (sub_5B231F / sub_5AF829) with no extra member fields.


# @orig_method: 0x007B6F1D CGOSuperFighterBomber::CGOSuperFighterBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)


# @orig_method: 0x007B6F9B CGOSuperFighterBomber::~CGOSuperFighterBomber
func dispose() -> void:
	pass
