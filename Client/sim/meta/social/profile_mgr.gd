# @orig_class: CUserDynamicInfo (compatibility wrapper; consolidated in UserDynamicInfo)
# @status: deprecated_alias
class_name ProfileMgr
extends RefCounted

var _dyn: UserDynamicInfo = null

var level: int:
	get:
		return _dyn.level if _dyn != null else _local_level
	set(v):
		if _dyn != null:
			_dyn.level = v
			_dyn.medal_tier = int(maxi(v, 0) / 24)
		else:
			_local_level = v

var exp: int:
	get:
		return _dyn.exp if _dyn != null else _local_exp
	set(v):
		if _dyn != null:
			_dyn.exp = v
		else:
			_local_exp = v

var wins: int:
	get:
		return _dyn.wins if _dyn != null else _local_wins
	set(v):
		if _dyn != null:
			_dyn.wins = v
		else:
			_local_wins = v

var losses: int:
	get:
		return _dyn.losses if _dyn != null else _local_losses
	set(v):
		if _dyn != null:
			_dyn.losses = v
		else:
			_local_losses = v

var draws: int:
	get:
		return _dyn.draws if _dyn != null else _local_draws
	set(v):
		if _dyn != null:
			_dyn.draws = v
		else:
			_local_draws = v

var equipped_title_id: int:
	get:
		return _dyn.equipped_title_id if _dyn != null else _local_title_id
	set(v):
		if _dyn != null:
			_dyn.equipped_title_id = v
		else:
			_local_title_id = v

var _local_level: int = 1
var _local_exp: int = 0
var _local_wins: int = 0
var _local_losses: int = 0
var _local_draws: int = 0
var _local_title_id: int = -1


func _init(p_dyn: UserDynamicInfo = null) -> void:
	_dyn = p_dyn
	if _dyn == null:
		_local_level = 1
		_local_exp = 0
		_local_wins = 0
		_local_losses = 0
		_local_draws = 0
		_local_title_id = -1


func add_exp(amount: int) -> int:
	if _dyn != null:
		return _dyn.add_exp(amount)
	_local_exp += maxi(amount, 0)
	var levels_gained: int = 0
	while _local_exp >= get_required_exp_for_next_level():
		_local_exp -= get_required_exp_for_next_level()
		_local_level += 1
		levels_gained += 1
	return levels_gained


# Server-authoritative in original client (unknown formula); offline fallback matches UserDynamicInfo
func get_required_exp_for_next_level() -> int:
	return _dyn.get_required_exp_for_next_level() if _dyn != null else maxi(1, _local_level) * 200


func record_match_result(result: int) -> void:
	if _dyn != null:
		_dyn.record_match_result(result)
		return
	if result == GameplayEnums.EGameResult.RESULT_WIN:
		_local_wins += 1
	elif result == GameplayEnums.EGameResult.RESULT_LOSE:
		_local_losses += 1
	else:
		_local_draws += 1
