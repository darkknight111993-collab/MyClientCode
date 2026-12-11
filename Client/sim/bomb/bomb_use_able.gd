# @orig_class: CBombUseAble
# @status: done
class_name BombUseAble
extends IGridBaseBombUseAbleObject

var _host_ref: WeakRef = null
var host: RefCounted:
	get:
		if _host_ref == null:
			return null
		return _host_ref.get_ref() as RefCounted
	set(v):
		_host_ref = weakref(v) if v != null else null


# @orig_method: 0x00758A27 CBombUseAble::CBombUseAble
func _init(p_host: RefCounted = null) -> void:
	host = p_host


# @orig_method: 0x007586AB CBombUseAble::~CBombUseAble
func release_host() -> void:
	host = null


func _get_host_iface() -> IGridBaseBombUseAbleObject:
	var h: RefCounted = host
	if h == null:
		return null
	if h is IGridBaseBombUseAbleObject:
		return h as IGridBaseBombUseAbleObject
	if h.has_method("get_bomb_iface"):
		return h.call("get_bomb_iface") as IGridBaseBombUseAbleObject
	return null


# @orig_method: 0x00758183 CBombUseAble::ResetOrInitBombs
func reset_bombs(bomb_type: int = 0) -> void:
	var iface := _get_host_iface()
	if iface != null:
		iface.reset_bombs(bomb_type)
	elif host != null and host.has_method("reset_bombs"):
		host.call("reset_bombs", bomb_type)


# @orig_method: 0x00758A5E CBombUseAble::SetBombStats
func set_bomb_stats(cur_count: int, max_count: int, cur_power: int, max_power: int) -> void:
	var iface := _get_host_iface()
	if iface != null:
		iface.set_bomb_stats(cur_count, max_count, cur_power, max_power)
	elif host != null and host.has_method("set_bomb_stats"):
		host.call("set_bomb_stats", cur_count, max_count, cur_power, max_power)


# @orig_method: 0x00758192 CBombUseAble::AllocateBombPool
func allocate_bomb_pool(pool_size: int) -> void:
	var iface := _get_host_iface()
	if iface != null:
		iface.allocate_bomb_pool(pool_size)
	elif host != null and host.has_method("allocate_bomb_pool"):
		host.call("allocate_bomb_pool", pool_size)


# @orig_method: 0x00758A6D CBombUseAble::GetBombPoolPtr
func get_bomb_pool() -> Array:
	var iface := _get_host_iface()
	if iface != null:
		return iface.get_bomb_pool()
	if host != null and host.has_method("get_bomb_pool"):
		return host.call("get_bomb_pool") as Array
	return []
