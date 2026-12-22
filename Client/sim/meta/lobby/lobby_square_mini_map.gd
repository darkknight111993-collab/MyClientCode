# @orig_class: CLobbySquareMiniMap
# @status: done
class_name LobbySquareMiniMap
extends UIDialog

var markers: Array[Dictionary] = []


# @orig_method: 0x004C0D0C CLobbySquareMiniMap::CLobbySquareMiniMap
func _init() -> void:
	super._init()
	markers = []


func sync_from_context(sq_ctx: SquareGameContext) -> void:
	markers.clear()
	if sq_ctx == null:
		return
	for name_key in sq_ctx.visitors.keys():
		var cell: Vector2i = sq_ctx.visitors[name_key] as Vector2i
		markers.append({"kind": "player", "name": str(name_key), "cell": cell})
	for obj: GOSquareObject in sq_ctx.play_map.objects:
		markers.append({"kind": "npc", "name": obj.display_title, "cell": TileGrid.pixel_to_grid(obj.pos_x, obj.pos_y)})
	if sq_ctx is LobbySquareGameContext:
		var qnpc: GOLobbySquareQuestNpc = (sq_ctx as LobbySquareGameContext).quest_npc
		if qnpc != null:
			markers.append({"kind": "npc", "name": qnpc.title, "cell": TileGrid.pixel_to_grid(qnpc.pos_x, qnpc.pos_y)})
