# @orig_class: CGuildBBSWnd
# @c_ref: myinfo_dialog_matrix.md §2.7 (sub_835CD5)
# @status: done
class_name GuildBBSWnd
extends UIDialog

const BTN_ID_ENTER: int = 9200
const SPRITE_BACK: String = "MyInfo/MP_Back_Guildboard"
const SPRITE_BT_ENTER: String = "MyInfo/MP_Btboardenter"
const SPRITE_BT_DELETE: String = "MyInfo/MP_Btboarddelet"
const SPRITE_BT_SCR_LEFT: String = "MyInfo/MP_BtScrLeft"
const SPRITE_BT_SCR_RIGHT: String = "MyInfo/MP_BtScrRight"
const SPRITE_BT_SCR_NUM_BACK: String = "MyInfo/MP_BtguildScrNumBack"
const SPRITE_SCR_NUM: String = "MyInfo/MP_GuildScrNum"

var posts: Array[Dictionary] = []
var _next_post_id: int = 1


# @orig_method: 0x00836356 CGuildBBSWnd::CGuildBBSWnd
func _init() -> void:
	super._init()
	posts = []
	_next_post_id = 1


func create_post(author: String, title: String, content: String) -> int:
	var pid: int = _next_post_id
	_next_post_id += 1
	posts.append({"id": pid, "author": author, "title": title, "content": content})
	return pid


func delete_post(post_id: int) -> bool:
	for i in range(posts.size() - 1, -1, -1):
		if int(posts[i]["id"]) == post_id:
			posts.remove_at(i)
			return true
	return false
