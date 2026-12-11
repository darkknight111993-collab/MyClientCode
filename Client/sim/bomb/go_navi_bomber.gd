# @orig_class: CGONaviBomber
# @status: done
class_name GONaviBomber
extends GameObject

var avatar_character_id: int = GameplayEnums.ECharacterId.CHAR_C00
var decorator_ids: Array[int] = []
var navi_state: int = 0
var target_tile: Vector2i = Vector2i.ZERO
var anim_elapsed_ms: int = 0


# @orig_method: 0x00451FCE CGONaviBomber::CGONaviBomber
func _init() -> void:
	super._init()
	decorator_ids = []
	navi_state = 0


# @orig_method: 0x0045201E CGONaviBomber::~CGONaviBomber
func dispose() -> void:
	decorator_ids.clear()
	navi_state = 0


func set_navi_target(tile: Vector2i, state_code: int = 1) -> void:
	target_tile = tile
	navi_state = state_code


func update(delta_ms: int) -> void:
	if delta_ms > 0:
		anim_elapsed_ms += delta_ms
