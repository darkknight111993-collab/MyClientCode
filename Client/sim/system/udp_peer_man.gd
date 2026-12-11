# @orig_class: CUDPPeerMan
# @status: done
class_name UDPPeerMan
extends RefCounted

var peers: Dictionary = {}
var local_peer_id: int = -1


# @orig_method: 0x00889597 CUDPPeerMan::CUDPPeerMan
func _init() -> void:
	peers = {}
	local_peer_id = -1


# @orig_method: 0x008895F9 CUDPPeerMan::~CUDPPeerMan
func dispose() -> void:
	peers.clear()


func register_peer(peer_id: int, endpoint: String, port: int) -> void:
	peers[peer_id] = {"endpoint": endpoint, "port": port, "connected": true}


func remove_peer(peer_id: int) -> void:
	peers.erase(peer_id)


func get_peer_count() -> int:
	return peers.size()
