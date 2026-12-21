# @orig_class: IAIAbleObject
# @c_ref: game_screen_matrix.md (game_unknown_11: CAIBattleComponent vtable+196 sub_785BB2, vtable+20 sub_784954->7860CC->7929E9, action bitmask)
# @status: done
class_name IAIAbleObject
extends RefCounted

# Resolved game_unknown_11: CAIBattleComponent AI vtable slots & tick call chain
const VTABLE_196_BIND_AI_PLAYERS_ADDR: int = 0x00785BB2
const VTABLE_20_TICK_UPDATE_ADDR: int = 0x00784954
const AI_TICK_CHAIN: Array[String] = ["sub_784954", "sub_7860CC", "sub_7929E9"]

# Resolved AI action bitmask flags
const ACTION_MASK_DIR: int = 0x000F         # direction nibble
const ACTION_FLAG_BOMB: int = 0x0010        # place bomb
const ACTION_FLAG_VTABLE_116: int = 0x0020  # special item / vtable+116
const ACTION_FLAG_VTABLE_16: int = 0x1000   # vtable+16 trigger
const ACTION_FLAG_LOCK: int = 0x2000        # action lock bit


# @c_ref: sub_7929E9 (decode CAIBattleComponent action bitmask)
static func decode_ai_action_bits(action_mask: int) -> Dictionary:
	return {
		"dir_bits": action_mask & ACTION_MASK_DIR,
		"place_bomb": (action_mask & ACTION_FLAG_BOMB) != 0,
		"trigger_vtable_116": (action_mask & ACTION_FLAG_VTABLE_116) != 0,
		"trigger_vtable_16": (action_mask & ACTION_FLAG_VTABLE_16) != 0,
		"locked": (action_mask & ACTION_FLAG_LOCK) != 0,
	}


func get_ai_tile() -> Vector2i:
	return Vector2i.ZERO


func is_ai_targetable() -> bool:
	return true
