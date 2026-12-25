# @orig_class: CRPGSkillBigSnowBall
# @status: done
class_name RPGSkillBigSnowBall
extends RpgSkill

var snow_damage: int = 3
var last_missile: GOMonSeason2PlayerMissile = null


# @orig_method: 0x007ED93B CRPGSkillBigSnowBall::CRPGSkillBigSnowBall
func _init() -> void:
	super._init(106, "BigSnowBall", 100, 30)
	snow_damage = 3
	last_missile = null


# @orig_method: 0x007EDE3B CRPGSkillBigSnowBall::LaunchSnowBall
func _on_cast(caster: GOBomber, _target: Variant) -> void:
	var c: Vector2i = caster.get_grid_cell()
	var dir: int = clampi(caster.get_mount_dir(), 0, 3)
	last_missile = GOMonSeason2PlayerMissile.new()
	last_missile.launch(caster.player_slot, c.x, c.y, dir, snow_damage, 9)
