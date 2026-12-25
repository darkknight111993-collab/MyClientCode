# @orig_class: CGameStrategy
# @c_ref: ca_part1.c:826310-826323 (code_0406.c: sub_7E6CE1 ctor, sub_7E6CEA dtor)
# @status: verified
class_name GameStrategy
extends RefCounted

# Minimal abstract strategy base matching CGameStrategy in ca.exe.
# CGameStrategy holds only its vftable pointer in sub_7E6CE1 / sub_7E6CEA;
# match outcome rules are server-authoritative (no client evaluate_outcome method).


# @orig_method: 0x007E6CE1 CGameStrategy::CGameStrategy
# @c_ref: ca_part1.c:826310-826317 (sub_7E6CE1)
func _init() -> void:
	pass


# @orig_method: 0x007E6CEA CGameStrategy::~CGameStrategy
# @c_ref: ca_part1.c:826320-826323 (sub_7E6CEA)
func dispose() -> void:
	pass
