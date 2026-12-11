# @orig_class: CFindGuildDlg
# @status: done
class_name FindGuildDlg
extends UIDialog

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
