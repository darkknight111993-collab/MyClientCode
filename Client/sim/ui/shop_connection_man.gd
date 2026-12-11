# @orig_class: CShopConnectionMan
# @status: done
class_name ShopConnectionMan
extends RefCounted

var connected: bool = false
var server_host: String = ""
var server_port: int = 0
var pending_requests: Array[Dictionary] = []


# @orig_method: 0x007EF987 CShopConnectionMan::CShopConnectionMan
func _init() -> void:
	connected = false
	server_host = ""
	server_port = 0
	pending_requests = []


# @orig_method: 0x007EF9E2 CShopConnectionMan::~CShopConnectionMan
func dispose() -> void:
	disconnect_shop()


func connect_shop(host: String, port: int) -> bool:
	if host.is_empty() or port <= 0:
		return false
	server_host = host
	server_port = port
	connected = true
	return true


func disconnect_shop() -> void:
	connected = false
	pending_requests.clear()


func enqueue_request(op_code: int, payload: Dictionary = {}) -> bool:
	if not connected:
		return false
	pending_requests.append({"op": op_code, "payload": payload})
	return true
