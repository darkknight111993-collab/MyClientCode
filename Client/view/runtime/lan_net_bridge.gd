class_name LanNetBridge
extends Node

const MODE_OFFLINE: int = 0
const MODE_HOST: int = 1
const MODE_CLIENT: int = 2
const DEFAULT_PORT: int = 27015

var ctx: AppContext = null
var net_mode: int = MODE_OFFLINE
var status_text: String = "Offline (Single Player / Bots)"
var assigned_client_slot: int = 0

var _udp: PacketPeerUDP = PacketPeerUDP.new()
var _host_ip: String = "127.0.0.1"
var _port: int = DEFAULT_PORT
var _peer_endpoints: Dictionary = {} # peer_id -> {ip, port, slot, name}
var _next_peer_id: int = 2
var _sync_tick_counter: int = 0
var _last_ping_ms: int = 0


func bind_context(p_ctx: AppContext) -> void:
	ctx = p_ctx


func start_host(port: int = DEFAULT_PORT) -> bool:
	stop_network()
	_port = port
	var err: Error = _udp.bind(port)
	if err != OK:
		status_text = "Host bind failed on UDP :%d (err %d)" % [port, int(err)]
		return false
	net_mode = MODE_HOST
	_peer_endpoints.clear()
	_next_peer_id = 2
	if ctx != null and ctx.udp_peer_man != null:
		ctx.udp_peer_man.dispose()
		ctx.udp_peer_man.local_peer_id = 1
	status_text = "Hosting LAN on UDP :%d (waiting for peers)" % port
	return true


func join_host(ip: String, port: int = DEFAULT_PORT) -> bool:
	stop_network()
	_host_ip = ip.strip_edges()
	if _host_ip.is_empty():
		_host_ip = "127.0.0.1"
	_port = port
	var err: Error = _udp.connect_to_host(_host_ip, _port)
	if err != OK:
		status_text = "Connect failed to %s:%d (err %d)" % [_host_ip, _port, int(err)]
		return false
	net_mode = MODE_CLIENT
	assigned_client_slot = 1
	if ctx != null and ctx.udp_peer_man != null:
		ctx.udp_peer_man.dispose()
		ctx.udp_peer_man.register_peer(1, _host_ip, _port)
	_send_dict_to_connected({
		"type": "hello",
		"name": ctx.player_name if ctx != null else "Client",
		"sent_ms": Time.get_ticks_msec(),
	})
	status_text = "Connected to LAN Host %s:%d" % [_host_ip, _port]
	return true


func stop_network() -> void:
	if _udp != null:
		_udp.close()
	net_mode = MODE_OFFLINE
	_peer_endpoints.clear()
	assigned_client_slot = 0
	if ctx != null and ctx.udp_peer_man != null:
		ctx.udp_peer_man.dispose()
	if ctx != null and ctx.net_sync_man != null:
		ctx.net_sync_man.dispose()
	status_text = "Offline (Single Player / Bots)"


func step_network(match_ctrl: MatchController, elapsed_ms: int) -> void:
	if net_mode == MODE_OFFLINE or _udp == null:
		return
	_poll_incoming(match_ctrl, elapsed_ms)
	_sync_tick_counter += 1
	if match_ctrl == null:
		return

	if net_mode == MODE_HOST:
		if _sync_tick_counter % 3 == 0 and not _peer_endpoints.is_empty():
			var snap: Dictionary = match_ctrl.export_net_snapshot()
			var pkt: Dictionary = {
				"type": "snap",
				"server_tick": match_ctrl.sim_tick_index,
				"sent_ms": elapsed_ms,
				"data": snap,
			}
			for pid_key in _peer_endpoints.keys():
				var ep: Dictionary = _peer_endpoints[pid_key] as Dictionary
				_send_dict_to_endpoint(str(ep["ip"]), int(ep["port"]), pkt)
	elif net_mode == MODE_CLIENT:
		if _sync_tick_counter % 2 == 0 and ctx != null and ctx.input_man != null:
			var im: InputMan = ctx.input_man
			var dir: int = -1
			if im.is_key_down(MatchController.VK_LEFT) or im.is_key_down(MatchController.VK_A):
				dir = GOBomberBase.DIR_LEFT
			elif im.is_key_down(MatchController.VK_RIGHT) or im.is_key_down(MatchController.VK_D):
				dir = GOBomberBase.DIR_RIGHT
			elif im.is_key_down(MatchController.VK_UP) or im.is_key_down(MatchController.VK_W):
				dir = GOBomberBase.DIR_UP
			elif im.is_key_down(MatchController.VK_DOWN) or im.is_key_down(MatchController.VK_S):
				dir = GOBomberBase.DIR_DOWN
			_last_ping_ms = elapsed_ms
			_send_dict_to_connected({
				"type": "input",
				"slot": assigned_client_slot,
				"dir": dir,
				"bomb": im.is_key_down(MatchController.VK_SPACE),
				"needle": im.is_key_down(MatchController.VK_E) or im.is_key_down(MatchController.VK_SHIFT),
				"sent_ms": elapsed_ms,
			})


func _poll_incoming(match_ctrl: MatchController, elapsed_ms: int) -> void:
	var guard: int = 0
	while _udp.get_available_packet_count() > 0 and guard < 32:
		guard += 1
		var raw: PackedByteArray = _udp.get_packet()
		var sender_ip: String = _udp.get_packet_ip()
		var sender_port: int = _udp.get_packet_port()
		var parsed: Variant = JSON.parse_string(raw.get_string_from_utf8())
		if not (parsed is Dictionary):
			continue
		var msg: Dictionary = parsed as Dictionary
		var mtype: String = str(msg.get("type", ""))
		if net_mode == MODE_HOST:
			_handle_host_packet(mtype, msg, sender_ip, sender_port, match_ctrl)
		elif net_mode == MODE_CLIENT:
			_handle_client_packet(mtype, msg, match_ctrl, elapsed_ms)


func _handle_host_packet(mtype: String, msg: Dictionary, sender_ip: String, sender_port: int, match_ctrl: MatchController) -> void:
	if mtype == "hello":
		var pid: int = _next_peer_id
		_next_peer_id += 1
		var assigned_slot: int = mini(_peer_endpoints.size() + 1, 7)
		_peer_endpoints[pid] = {
			"ip": sender_ip,
			"port": sender_port,
			"slot": assigned_slot,
			"name": str(msg.get("name", "Peer%d" % pid)),
		}
		if ctx != null and ctx.udp_peer_man != null:
			ctx.udp_peer_man.register_peer(pid, sender_ip, sender_port)
		if match_ctrl != null:
			match_ctrl.set_slot_remote_controlled(assigned_slot, true)
		_send_dict_to_endpoint(sender_ip, sender_port, {
			"type": "welcome",
			"peer_id": pid,
			"slot": assigned_slot,
			"map": ctx.selected_map_name if ctx != null else "Patrit01",
			"mode": ctx.selected_game_mode if ctx != null else 0,
		})
		status_text = "Hosting UDP :%d (%d peer(s) connected)" % [_port, _peer_endpoints.size()]
	elif mtype == "input" and match_ctrl != null:
		var slot: int = int(msg.get("slot", 1))
		match_ctrl.set_slot_remote_controlled(slot, true)
		match_ctrl.apply_remote_input(
			slot,
			int(msg.get("dir", -1)),
			bool(msg.get("bomb", false)),
			bool(msg.get("needle", false))
		)


func _handle_client_packet(mtype: String, msg: Dictionary, match_ctrl: MatchController, elapsed_ms: int) -> void:
	if mtype == "welcome":
		assigned_client_slot = int(msg.get("slot", 1))
		if ctx != null and ctx.udp_peer_man != null:
			ctx.udp_peer_man.local_peer_id = int(msg.get("peer_id", 2))
		status_text = "Joined Host %s:%d as Slot %d" % [_host_ip, _port, assigned_client_slot + 1]
	elif mtype == "snap":
		var srv_tick: int = int(msg.get("server_tick", 0))
		var rtt: int = maxi(elapsed_ms - _last_ping_ms, 1)
		if ctx != null and ctx.net_sync_man != null:
			ctx.net_sync_man.local_tick = match_ctrl.sim_tick_index if match_ctrl != null else 0
			ctx.net_sync_man.apply_sync_sample(srv_tick, rtt)
		var data: Variant = msg.get("data", null)
		if match_ctrl != null and data is Dictionary:
			match_ctrl.apply_net_snapshot(data as Dictionary)


func _send_dict_to_connected(payload: Dictionary) -> void:
	if _udp == null:
		return
	_udp.put_packet(JSON.stringify(payload).to_utf8_buffer())


func _send_dict_to_endpoint(ip: String, port: int, payload: Dictionary) -> void:
	if _udp == null or ip.is_empty() or port <= 0:
		return
	_udp.set_dest_address(ip, port)
	_udp.put_packet(JSON.stringify(payload).to_utf8_buffer())


func _exit_tree() -> void:
	stop_network()
