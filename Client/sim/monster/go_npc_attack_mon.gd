# @orig_class: CGONpcAttackMon
# @c_ref: ca_part1.c:sub_75AD93 (L701109 ctor -> calls CGONpcBasicMon::sub_75F186), sub_75BD63 (L702147 init from SStageClearScriptObjectInfo)
# @status: done
class_name GONpcAttackMon
extends GONpcBasicMon

const ATTACK_GAGE_BAR_WIDTH: int = 82                    # sub_75BD63 L702160
const ATTACK_GAGE_BAR_SPRITE: String = "Monster/BM00_gagebar" # aMonsterBm00Gag (L702162)
const BIG_MONSTER_IMAGE: String = "Game/BigMonster"      # aGameBigmonster (L702171)
const RPG_BIG_MONSTER_IMAGE: String = "Game/RPG_BigMonster" # aGameRpgBigmons (L702175)

# Fields from CGONpcAttackMon::sub_75AD93 & sub_75BD63:
# this[365..368]: firePos (Left, Top, Right, Bottom)
var fire_pos: Vector4i = Vector4i.ZERO
# this[375]: 1 if image matches Game/BigMonster or Game/RPG_BigMonster else 0
var is_big_monster_image: bool = false


# @orig_method: 0x0075AD93 CGONpcAttackMon::CGONpcAttackMon
func _init(p_id: int = 0) -> void:
	super._init(p_id)
	npc_type_id = NpcObjectFactory.TYPE_NPC_ATTACK_MON
	monster_name = "AttackMon"
	register_collide_strategy(NpcCollideStrategyFactory.create_for_attack_mon(self))
	fire_pos = Vector4i.ZERO
	is_big_monster_image = false


# @orig_method: 0x0075BD63 CGONpcAttackMon::InitFromScriptInfo
# @c_ref: ca_part1.c:sub_75BD63 (L702147-702185)
func init_from_script_info(game_context: Variant, info: StageClearScriptObjectInfo, current_tick: int = 0) -> void:
	super.init_from_script_info(game_context, info, current_tick)
	if info == null:
		return
	# L702153-702157: is_boss (this[359] = a3[59]) and firePos (this[365..368] = a3[66..69])
	is_boss = info.is_boss
	fire_pos = info.fire_pos
	# L702158-702163: if gageBar -> width 82, sprite aMonsterBm00Gag
	if gage_bar:
		gage_bar_width = ATTACK_GAGE_BAR_WIDTH
		gage_bar_sprite = ATTACK_GAGE_BAR_SPRITE
	# L702166-702177: check Game/BigMonster / Game/RPG_BigMonster
	var img_low: String = info.image.to_lower()
	is_big_monster_image = (
		img_low == BIG_MONSTER_IMAGE.to_lower()
		or img_low == RPG_BIG_MONSTER_IMAGE.to_lower()
	)
	set_state(0)
