# @orig_class: CGOCloneBomber
# @status: done
class_name GOCloneBomber
extends GOGameBomber

# Note: .?AVCGOCloneBomber@@ does not exist in ca_unpacked.exe.i64; only sound asset
# "Wave/Item_CloneBomber" (0x00C4C3F0) is registered in 0x00BF8CAF. Kept as a minimal
# pass-through extending GOGameBomber for port_manifest.json parity.
const SFX_CLONE_BOMBER_PATH: String = "Wave/Item_CloneBomber"


# @orig_method: 0x00BF8CAF RegisterSoundTable
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
