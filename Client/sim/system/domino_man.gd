# @orig_class: CDominoMan
# @status: done
class_name DominoMan
extends RefCounted

var domino_chains: Dictionary = {}
var triggered_count: int = 0


# @orig_method: 0x00875E27 CDominoMan::CDominoMan
func _init() -> void:
	domino_chains = {}
	triggered_count = 0


func register_chain(chain_id: int, tiles: Array[Vector2i]) -> void:
	domino_chains[chain_id] = tiles.duplicate()


func trigger_chain(chain_id: int) -> Array[Vector2i]:
	if not domino_chains.has(chain_id):
		return []
	triggered_count += 1
	var tiles: Array[Vector2i] = domino_chains[chain_id]
	domino_chains.erase(chain_id)
	return tiles
