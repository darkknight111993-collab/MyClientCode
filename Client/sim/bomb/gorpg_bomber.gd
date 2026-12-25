# @orig_class: CGORPGBomber
# @c_ref: ca_part1.c:sub_7B1966, sub_7B164F, sub_7B1578, sub_7B159E, sub_7B1636, sub_7B1848, sub_7B18A3
# @status: done
class_name GORPGBomber
extends GOMonGameBomber

## CGORPGBomber inherits CGOMonGameBomber (sub_7B5887) + CSkillCharacter (this+3154).
## Owns per-skill remaining use count map at this+3177 (sub_7B159E / sub_7B1848 / sub_7B18A3)
## and RPG title string at this+3281 (sub_7B1636).

var skill_uses_remaining: Dictionary = {}  # this+3177: map<int skill_id, int uses>
var rpg_title: String = ""                 # this+3281: std::string set in sub_7B1636
var skill_cooldowns_ms: Dictionary = {}    # Runtime adapter for game_stage_view.gd


# @orig_method: 0x007B1966 CGORPGBomber::CGORPGBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	game_mode = GameplayEnums.EGameMode.MODE_RPG
	skill_uses_remaining = {}
	rpg_title = ""
	skill_cooldowns_ms = {}


# @orig_method: 0x007B164F CGORPGBomber::~CGORPGBomber
func dispose() -> void:
	skill_uses_remaining.clear()
	skill_cooldowns_ms.clear()
	rpg_title = ""
	super.dispose()


# @orig_method: 0x007B1636 CGORPGBomber::SetRpgTitle
func set_rpg_title(p_title: String) -> void:
	rpg_title = p_title


# @orig_method: 0x007B159E CGORPGBomber::InitSkillUses
## Populates skill_uses_remaining[skill_id] = min(owned_count, max(1, cfg_limit)).
func init_skill_uses(skill_slots: Array[Dictionary]) -> void:
	skill_uses_remaining.clear()
	for slot: Dictionary in skill_slots:
		var skill_id: int = int(slot.get("skill_id", 0))
		var cfg_limit: int = int(slot.get("cfg_limit", 1))
		if cfg_limit <= 0:
			cfg_limit = 1
		var owned_count: int = int(slot.get("owned_count", cfg_limit))
		var effective: int = mini(owned_count, cfg_limit)
		skill_uses_remaining[skill_id] = effective


# @orig_method: 0x007B1848 CGORPGBomber::GetSkillUsesRemaining
func get_skill_uses_remaining(skill_id: int) -> int:
	return int(skill_uses_remaining.get(skill_id, 0))


# @orig_method: 0x007B18A3 CGORPGBomber::ConsumeSkillUse
## Decrements skill_uses_remaining[skill_id] by 1 when > 0.
func consume_skill_use(skill_id: int) -> bool:
	var cur: int = get_skill_uses_remaining(skill_id)
	if cur <= 0:
		return false
	skill_uses_remaining[skill_id] = cur - 1
	return true


# Runtime adapter for Client/view/runtime/game_stage_view.gd:2388
func use_rpg_skill(skill_id: int, _mp_cost: int = 0, cooldown_ms: int = 3000) -> bool:
	if int(skill_cooldowns_ms.get(skill_id, 0)) > 0:
		return false
	if skill_uses_remaining.has(skill_id):
		if not consume_skill_use(skill_id):
			return false
	skill_cooldowns_ms[skill_id] = maxi(cooldown_ms, 0)
	return true


func step_anim() -> int:
	for sid: Variant in skill_cooldowns_ms.keys():
		var rem: int = int(skill_cooldowns_ms[sid])
		if rem > 0:
			skill_cooldowns_ms[sid] = maxi(rem - GameObject.TICK_MS, 0)
	return super.step_anim()
