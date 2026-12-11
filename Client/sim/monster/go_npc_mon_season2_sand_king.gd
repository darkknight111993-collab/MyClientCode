# @orig_class: CGONpcMonSeason2SandKing
# @status: done
class_name GONpcMonSeason2SandKing
extends GONpcObject

var boss_phase: int = 1
var nuclear_casts: int = 0


# @orig_method: 0x007D9CBD CGONpcMonSeason2SandKing::CGONpcMonSeason2SandKing
func _init(p_id: int = 30) -> void:
	super._init(p_id, "SandKingBoss", 20, 1.8, true)
	boss_phase = 1
	nuclear_casts = 0
	collide_strategy = AttackMonCollider.new()
	addon.enrage_hp_ratio = 0.5
	bind_template("MonsterSeason2/SandKing", -1, [])


# @orig_method: 0x007DA070 CGONpcMonSeason2SandKing::CastSandNuclear
func cast_sand_nuclear(target_col: int, target_row: int) -> GOMonS2SkillThrowNuclearEffect:
	if skill_cooldown_ticks > 0:
		return null
	skill_cooldown_ticks = 45 if boss_phase >= 2 else 75
	nuclear_casts += 1
	if float(hp) / float(maxi(max_hp, 1)) <= 0.5:
		boss_phase = 2
	var fx: GOMonS2SkillThrowNuclearEffect = GOMonS2SkillThrowNuclearEffect.new()
	fx.cast_at(target_col, target_row, 2, 30)
	return fx
