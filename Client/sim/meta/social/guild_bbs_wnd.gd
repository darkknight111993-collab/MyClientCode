# @orig_class: CGuildBBSWnd
# @status: done
class_name GuildBBSWnd
extends UIDialog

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
