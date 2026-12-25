# @orig_class: CMapActionSquareInit
# @c_ref: ca_part2.c:sub_8770BD (L36031-36065 ctor), sub_87714C (L36068-36075 dtor), sub_877280 (L36135-36297 XML AI battle & balloon), sub_877575 (L36300+ XML map objects)
# @status: partial
class_name MapActionSquareInit
extends MapAction

# Exact C layout (sub_8770BD, ca_part2.c:L36037-36064)
var init_state: int = 0         # this[7] = 0
var balloon_npc_index: int = -1 # this[8] = -1 (aBalloonnpcinde in sub_877280)
var balloon_bt_x: int = -1      # this[9] = -1 (aBalloonbtx in sub_877280)
var balloon_bt_y: int = -1      # this[10] = -1 (aBalloonbty in sub_877280)
var balloon_y: int = -1         # this[11] = -1 (aBalloony in sub_877280)
var ai_battle_entries: Array = []    # this[12..14] (16B entries, freed via sub_876E6A)
var field_16: int = 0                # this[16] = 0
var map_object_entries: Array = []   # this[17..19] (16B entries, freed via sub_876E87)
var field_21: int = 0                # this[21] = 0
var vector_26: Array = []            # this[26..28] (freed via sub_4127DD)
var field_30: int = 0                # this[30] = 0
var field_31: int = 0                # this[31] = 0
var pair_slots: Array[Vector2i] = [Vector2i.ZERO, Vector2i.ZERO, Vector2i.ZERO] # this[32..37] (3 x 2 dwords)


# @orig_method: 0x008770BD CMapActionSquareInit::CMapActionSquareInit
# @c_ref: ca_part2.c:sub_8770BD (L36031-36065)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	init_state = 0
	balloon_npc_index = -1
	balloon_bt_x = -1
	balloon_bt_y = -1
	balloon_y = -1
	ai_battle_entries = []
	field_16 = 0
	map_object_entries = []
	field_21 = 0
	vector_26 = []
	field_30 = 0
	field_31 = 0
	pair_slots = [Vector2i.ZERO, Vector2i.ZERO, Vector2i.ZERO]


# @orig_method: 0x0087714C CMapActionSquareInit::~CMapActionSquareInit
# @c_ref: ca_part2.c:sub_87714C (L36068-36075)
func dispose() -> void:
	vector_26.clear()
	map_object_entries.clear()
	ai_battle_entries.clear()
	is_bound_state = 0


# @c_ref: ca_part2.c:sub_877DD9 (vtable+16): RTTI CSquareGameContext -> sub_877B61 (AI battle), sub_876BDE (balloon), sub_876C70 (map objects)
# @c_ref: ca_part2.c:sub_877280 ("CountAIBattle") & sub_877575 ("CountMapObject")
const XML_KEY_COUNT_AI_BATTLE: String = "CountAIBattle"
const XML_KEY_COUNT_MAP_OBJECT: String = "CountMapObject"

var init_phases_executed: int = 0
var on_square_init_cb: Callable = Callable() # TODO_VERIFY: CSquareGameContext spawn wiring (sub_877B61/sub_876BDE/sub_876C70)


# @orig_method: 0x00877DD9 CMapActionSquareInit::Execute (+16)
func execute(delta_ms: int, square_context: Variant = null) -> bool:
	var _dt: int = delta_ms
	init_phases_executed = 3
	if on_square_init_cb.is_valid():
		on_square_init_cb.call(square_context, ai_battle_entries, map_object_entries)
	is_bound_state = 2
	return true

