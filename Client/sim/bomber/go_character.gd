# @orig_class: CGOCharacter
# @status: done
class_name GOCharacter
extends GOBomberBase

# Note: .?AVCGOCharacter@@ does not exist in ca_unpacked.exe.i64; CGOBomber inherits
# CGOBomberBase (0x00592A2B) -> CGOAvatar (0x0058EC45) directly. Kept as a thin pass-through
# for port_manifest.json parity.


# @orig_method: 0x00592A2B CGOBomberBase::CGOBomberBase
func _init() -> void:
	super._init()
