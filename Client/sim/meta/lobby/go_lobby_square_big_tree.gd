# @orig_class: CGOLobbySquareBigTree
# @status: done
class_name GOLobbySquareBigTree
extends GOSquareObject

var growth_stage: int = 1
var wish_count: int = 0


# @orig_method: 0x00451D2C CGOLobbySquareBigTree::CGOLobbySquareBigTree
func _init() -> void:
	super._init(100, "Plaza Big Tree")
	growth_stage = 1
	wish_count = 0


func add_wish(delta: int = 1) -> int:
	wish_count += maxi(delta, 1)
	growth_stage = 1 + mini(int(wish_count / 10), 4)
	return growth_stage
