# @orig_class: CFriendSearchDlg
# @status: done
class_name FriendSearchDlg
extends UIDialog

var search_query: String = ""
var results: Array[String] = []


# @orig_method: 0x008715F9 CFriendSearchDlg::CFriendSearchDlg
func _init() -> void:
	super._init()
	search_query = ""
	results = []


func search(directory: Array[String], query: String) -> Array[String]:
	search_query = query.strip_edges().to_lower()
	results.clear()
	for name_str: String in directory:
		if search_query.is_empty() or search_query in name_str.to_lower():
			results.append(name_str)
	return results
