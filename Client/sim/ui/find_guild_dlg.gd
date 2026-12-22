# @orig_class: CFindGuildDlg
# @c_ref: myinfo_dialog_matrix.md §2.7 (sub_82D30B, sub_82C50F)
# @status: done
class_name FindGuildDlg
extends UIDialog

const BTN_ID_SEARCH: int = 8000
const BTN_ID_RELOAD: int = 8001
const BTN_ID_EXIT: int = 8002
const SPRITE_DLG: String = "MyInfo/MP_DlgGuildSearch"
const SPRITE_BT_SCR_LEFT: String = "MyInfo/MP_BtScrLeft"
const SPRITE_BT_SCR_RIGHT: String = "MyInfo/MP_BtScrRight"
const SPRITE_BT_SEARCH: String = "MyInfo/MP_BtMemberSearch"
const SPRITE_BT_RELOAD: String = "MyInfo/MP_BtMemberReload"
const SPRITE_BT_EXIT: String = "MyInfo/MP_BtGuildEXIT"
const SPRITE_BT_SCR_NUM_BACK: String = "MyInfo/MP_BtguildMBListScrNumBack"
const SPRITE_SCR_NUM: String = "MyInfo/MP_GuildScrNum"
const SPRITE_FRAME_LIST: String = "MyInfo/MP_MyguildF"
const SPRITE_BAR_SEARCH: String = "MyInfo/MP_BarGuildSearch"

var search_query: String = ""
var search_results: Array[Dictionary] = []
var selected_guild_id: int = -1


# @orig_method: 0x0082D30B CFindGuildDlg::CFindGuildDlg
func _init() -> void:
	super._init()
	search_query = ""
	search_results = []
	selected_guild_id = -1


# @orig_method: 0x0082D59C CFindGuildDlg::~CFindGuildDlg
func close() -> void:
	search_results.clear()
	selected_guild_id = -1
	super.close()


func submit_search(query: String, candidates: Array[Dictionary]) -> Array[Dictionary]:
	search_query = query.strip_edges()
	search_results.clear()
	var lower_q: String = search_query.to_lower()
	for entry: Dictionary in candidates:
		if lower_q.is_empty() or String(entry.get("name", "")).to_lower().contains(lower_q):
			search_results.append(entry)
	return search_results
