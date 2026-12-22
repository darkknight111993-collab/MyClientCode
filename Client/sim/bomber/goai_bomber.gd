# @orig_class: CGOAIBattleBomber (legacy Godot alias; binary RTTI has no separate CGOAIBomber)
# @status: done
class_name GOAIBomber
extends GOAIBattleBomber


func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(0, p_stage, p_ctx)
