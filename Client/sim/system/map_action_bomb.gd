# @orig_class: CMapActionBomb
# @status: done
class_name MapActionBomb
extends MapAction

const PACKET_ID_MAP_ACTION_BOMB: int = 143

# @c_ref: ca_part1.c:693285..693311 (sub_752A97) & XML loader ca_part1.c:692035..692112
var owner_id: int = -1      # this[7]  (a2; XML loader passes -1)
var pos_x: int = 0          # this[8]  (a3; XML "x")
var pos_y: int = 0          # this[9]  (a4; XML "y")
var target_row: int = -1    # this[10] (a5; XML "TargetRow")
var target_col: int = -1    # this[11] (a6; XML "TargetCol")
var extend_scope: int = -1  # this[12] (a7; XML "ExtendScope")
var power: int = 0          # this[13] (a8; XML "Power")
var damage: int = 0         # this[14] (a9; XML "Damage")
var count: int = 0          # this[15] (a10; XML "Count")
var bomb_state: int = 0     # this[16] (a11; XML "State")

var is_host: bool = true
var select_cells_cb: Callable = Callable() # sub_6ED146(count, target_row, target_col, extend_scope, extend_scope, random_mode, 0) -> Array[Vector2i]
var send_packet_cb: Callable = Callable()  # sub_88849F(143) / sub_888609
var last_emitted_packet: Dictionary = {}


# @orig_method: 0x00752A97 CMapActionBomb::CMapActionBomb (ca_part1.c:693285-693311)
func _init(
	p_action_id: int = -1,
	p_owner_id: int = -1,
	p_pos_x: int = 0,
	p_pos_y: int = 0,
	p_target_row: int = -1,
	p_target_col: int = -1,
	p_extend_scope: int = -1,
	p_power: int = 0,
	p_damage: int = 0,
	p_count: int = 0,
	p_bomb_state: int = 0
) -> void:
	super._init(p_action_id)
	configure_c_params(
		p_owner_id,
		p_pos_x,
		p_pos_y,
		p_target_row,
		p_target_col,
		p_extend_scope,
		p_power,
		p_damage,
		p_count,
		p_bomb_state
	)


func configure_c_params(
	p_owner_id: int,
	p_pos_x: int,
	p_pos_y: int,
	p_target_row: int,
	p_target_col: int,
	p_extend_scope: int,
	p_power: int,
	p_damage: int,
	p_count: int,
	p_bomb_state: int
) -> void:
	owner_id = GameObject.s32(p_owner_id)
	pos_x = GameObject.s32(p_pos_x)
	pos_y = GameObject.s32(p_pos_y)
	target_row = GameObject.s32(p_target_row)
	target_col = GameObject.s32(p_target_col)
	extend_scope = GameObject.s32(p_extend_scope)
	power = GameObject.s32(p_power)
	damage = GameObject.s32(p_damage)
	count = GameObject.s32(p_count)
	bomb_state = GameObject.s32(p_bomb_state)
	last_emitted_packet.clear()


# @orig_method: 0x00752B01 CMapActionBomb::~CMapActionBomb
func dispose() -> void:
	is_bound_state = 0
	last_emitted_packet.clear()


# @orig_method: 0x00752B44 CMapActionBomb::Execute -> 0x0071751A (ca_part1.c:693330-693346, 642039-642114)
func execute(_delta_ms: int = 0) -> bool:
	last_emitted_packet.clear()
	if is_host:
		var use_random_mode: int = 0 if (target_col >= 0 or target_row >= 0 or extend_scope >= 0) else 1
		var selected_cells: Array[Vector2i] = []
		if select_cells_cb.is_valid():
			var raw: Variant = select_cells_cb.call(count, target_row, target_col, extend_scope, extend_scope, use_random_mode, 0)
			if raw is Array:
				for item: Variant in (raw as Array):
					if item is Vector2i:
						selected_cells.append(item as Vector2i)
		if not selected_cells.is_empty():
			# @c_ref: ca_part1.c:642086..642105 (sub_71751A) — packet 143 field order:
			# owner_id (a2), cell_count (v17), pos_y (a7), pos_x (a6), power (a3), damage (a4), bomb_state (a11), [(col, row)...]
			last_emitted_packet = {
				"packet_id": PACKET_ID_MAP_ACTION_BOMB,
				"owner_id": owner_id,
				"cell_count": selected_cells.size(),
				"pos_y": pos_y,
				"pos_x": pos_x,
				"power": power,
				"damage": damage,
				"bomb_state": bomb_state,
				"use_random_mode": use_random_mode,
				"cells": selected_cells,
			}
			if send_packet_cb.is_valid():
				send_packet_cb.call(last_emitted_packet)
	is_bound_state = 2
	return true
