# @orig_class: CGOMonGameBomber
# @status: done
class_name GOMonGameBomber
extends GOGameBomber

var game_mode: int = GameplayEnums.EGameMode.MODE_MONSTER

var monster_mode_hp: int = 100
var monster_mode_max_hp: int = 100
var monster_mode_score: int = 0
var monster_invincible_ms: int = 0


# @orig_method: 0x007B5887 CGOMonGameBomber::CGOMonGameBomber
func _init() -> void:
	super._init()
	monster_mode_hp = 100
	monster_mode_max_hp = 100
	monster_mode_score = 0
	monster_invincible_ms = 0


# @orig_method: 0x007B5910 CGOMonGameBomber::~CGOMonGameBomber
func dispose() -> void:
	monster_invincible_ms = 0


func take_monster_damage(amount: int) -> bool:
	if amount <= 0 or monster_invincible_ms > 0:
		return false
	monster_mode_hp = maxi(monster_mode_hp - amount, 0)
	return monster_mode_hp == 0


func heal_monster_hp(amount: int) -> void:
	if amount > 0:
		monster_mode_hp = mini(monster_mode_hp + amount, monster_mode_max_hp)


func update_monster_state(delta_ms: int) -> void:
	if delta_ms > 0 and monster_invincible_ms > 0:
		monster_invincible_ms = maxi(monster_invincible_ms - delta_ms, 0)
