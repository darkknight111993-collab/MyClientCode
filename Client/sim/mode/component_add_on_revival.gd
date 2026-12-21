# @orig_class: CComponentAddOnRevival
# @c_ref: sub_7C0D17 (game_screen_matrix.md: 3500 ms revival delay, 4 flags across 6 modes)
# @status: done
class_name ComponentAddOnRevival
extends IComponentAddOn

const REVIVAL_DELAY_MS: int = 3500

# 4 revival policy flags from sub_7C0D17
var allow_auto_revive: bool = false
var consume_life_on_revive: bool = false
var grant_invulnerable_on_revive: bool = true
var reset_items_on_revive: bool = false

var pending_contexts: Dictionary = {} # player_slot -> AutoReviveContext


# @c_ref: sub_7C0D17 (configure 4 flags for 6 modes: SnowBear, StageClear, AIBattle, RPG, Monster, MonSeason2)
func _init(p_auto: bool = false, p_consume_life: bool = false, p_invuln: bool = true, p_reset_items: bool = false) -> void:
	super._init("CComponentAddOnRevival")
	allow_auto_revive = p_auto
	consume_life_on_revive = p_consume_life
	grant_invulnerable_on_revive = p_invuln
	reset_items_on_revive = p_reset_items
	pending_contexts = {}


static func configure_for_mode(mode_name: String) -> ComponentAddOnRevival:
	match mode_name.to_lower():
		"snowbear":
			return ComponentAddOnRevival.new(true, false, true, false)
		"stageclear":
			return ComponentAddOnRevival.new(true, true, true, false)
		"aibattle":
			return ComponentAddOnRevival.new(true, false, true, true)
		"rpg":
			return ComponentAddOnRevival.new(true, true, true, false)
		"monster":
			return ComponentAddOnRevival.new(true, true, true, false)
		"monseason2":
			return ComponentAddOnRevival.new(true, true, true, false)
		_:
			return ComponentAddOnRevival.new(false, false, true, false)


func schedule_revive(player_slot: int) -> AutoReviveContext:
	if not allow_auto_revive:
		return null
	var ctx: AutoReviveContext = AutoReviveContext.new(player_slot, REVIVAL_DELAY_MS)
	pending_contexts[player_slot] = ctx
	return ctx


func step_addon(delta_ms: int) -> void:
	var revived_slots: Array[int] = []
	for slot: int in pending_contexts.keys():
		var ctx: AutoReviveContext = pending_contexts[slot]
		if ctx != null and ctx.tick(delta_ms):
			revived_slots.append(slot)
	for s: int in revived_slots:
		pending_contexts.erase(s)
