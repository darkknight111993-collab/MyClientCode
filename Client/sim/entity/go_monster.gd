# Internal Godot base shim (no CGOMonster RTTI exists in ca.exe; CGONpcObject derives from CGOSyncObject).
# @status: shim
class_name GOMonster
extends GameObject

var hp: int = 0
var max_hp: int = 0
var ai_state: int = 0
var move_speed: float = 0.0
