# @orig_class: CRPGSkillChargeDash
# @status: done
class_name RPGSkillChargeDash
extends RpgSkill

var dash_cells: int = 3


# @orig_method: 0x007ED7C0 CRPGSkillChargeDash::CRPGSkillChargeDash
func _init() -> void:
	super._init(101, "ChargeDash", 90, 15)
	dash_cells = 3


# @orig_method: 0x007EDBDF CRPGSkillChargeDash::ExecuteDash
func _on_cast(caster: GOBomber, _target: Variant) -> void:
	var dir: int = clampi(caster.get_mount_dir(), 0, 3)
	var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[dir]
	caster.set_pos(caster.pos_x + delta.x * dash_cells * 12, caster.pos_y + delta.y * dash_cells * 12)
	caster.buff_timers["charge_dash"] = duration_ticks
