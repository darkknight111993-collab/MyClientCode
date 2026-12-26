# @orig_class: CElecDisplayColorMgr
# @c_ref: sub_42659E (TSingleton ctor), sub_4265BA (TSingleton dtor), sub_427870 (ctor), sub_4276D3 (dtor), sub_427930 (GetColors)
# @status: done
class_name ElecDisplayColorMgr
extends RefCounted

const DEFAULT_TEXT_COLOR: Color = Color(1.0, 1.0, 0.2, 1.0)    # dword_EEEBD8
const DEFAULT_OUTLINE_COLOR: Color = Color(0.0, 0.0, 0.0, 1.0) # dword_EEEBDC

static var _instance: ElecDisplayColorMgr = null # dword_E608B8

# display_id -> Array[Dictionary] of {"text": Color, "outline": Color}
var color_map: Dictionary = {} # this + 1 (std::multimap<int, pair<DWORD, DWORD>>)


# @orig_method: 0x00427870 CElecDisplayColorMgr::CElecDisplayColorMgr
func _init() -> void:
	color_map = {}
	_instance = self


# @orig_method: 0x004276D3 CElecDisplayColorMgr::~CElecDisplayColorMgr
func dispose() -> void:
	color_map.clear()
	if _instance == self:
		_instance = null


static func get_instance() -> ElecDisplayColorMgr:
	if _instance == null:
		_instance = ElecDisplayColorMgr.new()
	return _instance


func add_color_pair(display_id: int, text_color: Color, outline_color: Color) -> void:
	if not color_map.has(display_id):
		color_map[display_id] = []
	var entries: Array = color_map[display_id]
	entries.append({"text": text_color, "outline": outline_color})


# @orig_method: 0x00427930 CElecDisplayColorMgr::GetColors
## Clears and fills out_colors for display_id; falls back to (dword_EEEBD8, dword_EEEBDC) if none registered.
func get_colors(display_id: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if color_map.has(display_id) and (color_map[display_id] as Array).size() > 0:
		for entry in color_map[display_id]:
			result.append({
				"text": entry.get("text", DEFAULT_TEXT_COLOR),
				"outline": entry.get("outline", DEFAULT_OUTLINE_COLOR),
			})
	else:
		result.append({
			"text": DEFAULT_TEXT_COLOR,
			"outline": DEFAULT_OUTLINE_COLOR,
		})
	return result
