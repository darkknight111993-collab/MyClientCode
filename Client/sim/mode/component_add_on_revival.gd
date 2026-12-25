# @orig_class: CComponentAddOnRevival
# @c_ref: ca_part1.c:sub_7C0C5D (L791876, 80B ctor: addon_type=6, this[9]=-1, notice_text cap=15)
# @c_ref: ca_part1.c:sub_7C0CCB (L791895, dtor)
# @c_ref: ca_part1.c:sub_7C0D17 (L791905, init 4 mode flags, delay=3500ms, aGameKillRevive, themes 131/134/244/247)
# @c_ref: ca_part1.c:sub_7C0A9B (L791765, 800x600 fade alpha: <154 -> delta/2, else 77)
# @c_ref: ca_part1.c:sub_7C0B52 (L791805, kill-revive FX frame = (now_ms / 60) & 7)
# @c_ref: ca_part1.c:sub_7C0C00 (L791852, slot range check: slot <= 15)
# @c_ref: ca_part1.c:sub_7C0EA6 (L791995, complete revive & packet 154)
# @c_ref: ca_part1.c:sub_7C1168 (L792161, item attr 47 ally-rescue / 49 self-revive + packet 155)
# @c_ref: ca_part1.c:sub_7C152D (L792324, 30ms/tick step, strict > 3500ms timeout, modes 1..5, wave 130)
# @c_ref: ca_part1.c:sub_7C1923 (L792579) / sub_7C1B08 (L792682) / sub_7C1C50 (L792752, wave 129)
# @status: partial
class_name ComponentAddOnRevival
extends IComponentAddOn

# @c_ref: ca_part1.c:sub_7C0C5D (L791878), sub_7C0D17 (L791921-1926), sub_7C0A9B (L791774-1780)
const ADDON_TYPE_ID: int = 6
const OBJECT_SIZE_BYTES: int = 80
const REVIVAL_DELAY_MS: int = 3500
const TICK_MS: int = 30
const MAX_PLAYER_SLOT: int = 15
const FADE_EDGE_MS: int = 154
const FADE_MAX_ALPHA: int = 77
const FX_FRAME_PERIOD_MS: int = 60
const FX_FRAME_MASK: int = 7

# @c_ref: ca_part1.c:sub_7C0D17 (L791925-1926): themes 131, 134, 244, 247 set alive bombers state=2
const SPECIAL_REVIVE_THEMES: Array[int] = [131, 134, 244, 247]

# @c_ref: ca_part1.c:sub_7C0EA6 (L792020), sub_7C1168 (L792198, L792236), sub_7C152D (L792534), sub_7C1C50 (L792808)
const ITEM_ATTR_ALLY_RESCUE: int = 47
const ITEM_ATTR_SELF_REVIVE: int = 49
const PKT_REVIVE_COMPLETE: int = 154
const PKT_REVIVE_ITEM_USE: int = 155
const SOUND_WAVE_REVIVE_START: int = 129
const SOUND_WAVE_REVIVE_DONE: int = 130

# Verified via Drive strings.txt (0xC541AC aGameKillRevive) & assets_compact.txt (fx/Game/Kill_RevivePoint/ [FIMST])
const C_LITERAL_KILL_REVIVE_FX: String = "Game/Kill_RevivePoint"

# Exact C++ fields from sub_7C0C5D / sub_7C0D17:
#   this[6] (+24): flag_a2 (RPG direct item consume path in sub_7C1C50:L792820)
#   this[7] (+28): flag_a3 (check revive item usage limit in sub_7C1168:L792230)
#   this[8] (+32): flag_a4 (allow ally rescue item attr 47 in sub_7C1168:L792250)
#   this[9] (+36): flag_a5 (required subcode at item+184 for attr 49 in sub_7C1168:L792223; ctor default -1)
#   this[10] (+40): revival_delay_ms (3500)
#   this[11] (+44): local_revive_start_ms (0)
var flag_a2: int = 0
var flag_a3: int = 0
var flag_a4: int = 0
var flag_a5: int = -1
var revival_delay_ms: int = REVIVAL_DELAY_MS
var local_revive_start_ms: int = 0
var notice_text: String = ""

# Preserved Godot sim compatibility fields
var allow_auto_revive: bool = false
var consume_life_on_revive: bool = false
var grant_invulnerable_on_revive: bool = true
var reset_items_on_revive: bool = false
var pending_contexts: Dictionary = {} # player_slot -> AutoReviveContext


# @c_ref: ca_part1.c:sub_7C0C5D (L791876) & sub_7C0D17 (L791905)
func _init(p_auto: bool = false, p_consume_life: bool = false, p_invuln: bool = true, p_reset_items: bool = false) -> void:
	super._init("CComponentAddOnRevival")
	flag_a2 = 0
	flag_a3 = 0
	flag_a4 = 0
	flag_a5 = -1
	revival_delay_ms = REVIVAL_DELAY_MS
	local_revive_start_ms = 0
	notice_text = ""
	allow_auto_revive = p_auto
	consume_life_on_revive = p_consume_life
	grant_invulnerable_on_revive = p_invuln
	reset_items_on_revive = p_reset_items
	pending_contexts = {}


# @c_ref: ca_part1.c:sub_7C0D17 (L791905-1939): sets this[6..9] = (a2..a5), this[10] = 3500
func init_revival_addon(p_a2: int, p_a3: int, p_a4: int, p_a5: int) -> void:
	flag_a2 = p_a2
	flag_a3 = p_a3
	flag_a4 = p_a4
	flag_a5 = p_a5
	revival_delay_ms = REVIVAL_DELAY_MS


# @c_ref: ca_part1.c:sub_7C0D17 callers verified across all 5 call sites:
#   - CSnowBearComponent::sub_4499FD (L59442):       (0, 1, 1, 0)
#   - CStageClearComponent::sub_7563FC (L696359):    (0, 1, 1, 0)
#   - CAIBattleComponent::sub_785BB2 (L737773):      (0, 0, 0, 1)
#   - CRPGComponent::sub_7B33D8 (L779958):           (1, 0, 1, 0)
#   - CMonSeason2Component::sub_7DB601 (L816545):    (0, 1, 1, 0)
#   - CMonsterComponent constructs via sub_7C0C5D (L782613)
static func get_mode_c_flags(mode_name: String) -> Array[int]:
	match mode_name.to_lower():
		"snowbear", "stageclear", "monster", "monseason2":
			return [0, 1, 1, 0]
		"aibattle":
			return [0, 0, 0, 1]
		"rpg":
			return [1, 0, 1, 0]
		_:
			return [0, 0, 0, -1]


static func configure_for_mode(mode_name: String) -> ComponentAddOnRevival:
	var c_flags: Array[int] = get_mode_c_flags(mode_name)
	var addon: ComponentAddOnRevival
	match mode_name.to_lower():
		"snowbear":
			addon = ComponentAddOnRevival.new(true, false, true, false)
		"stageclear":
			addon = ComponentAddOnRevival.new(true, true, true, false)
		"aibattle":
			addon = ComponentAddOnRevival.new(true, false, true, true)
		"rpg":
			addon = ComponentAddOnRevival.new(true, true, true, false)
		"monster":
			addon = ComponentAddOnRevival.new(true, true, true, false)
		"monseason2":
			addon = ComponentAddOnRevival.new(true, true, true, false)
		_:
			addon = ComponentAddOnRevival.new(false, false, true, false)
	if c_flags[3] >= 0:
		addon.init_revival_addon(c_flags[0], c_flags[1], c_flags[2], c_flags[3])
	return addon


# @c_ref: ca_part1.c:sub_7C0D17 (L791925-1926): themes 131, 134, 244, 247
static func is_special_revive_theme(theme_id: int) -> bool:
	return SPECIAL_REVIVE_THEMES.has(theme_id)


# @c_ref: ca_part1.c:sub_7C0C00 (L791858): slot <= 15 (a1 > 0xF returns 0)
static func is_valid_slot(player_slot: int) -> bool:
	return player_slot >= 0 and player_slot <= MAX_PLAYER_SLOT


# @c_ref: ca_part1.c:sub_7C0A9B (L791773-1780): edge ramp <154ms -> v/2, plateau = 77
func compute_fade_alpha(now_ms: int) -> int:
	var d_start: int = local_revive_start_ms - now_ms
	if d_start < FADE_EDGE_MS:
		return int(d_start / 2)
	var d_end: int = now_ms + revival_delay_ms - local_revive_start_ms
	if d_end < FADE_EDGE_MS:
		return int(d_end / 2)
	return FADE_MAX_ALPHA


# @c_ref: ca_part1.c:sub_7C0B52 (L791840): (now_ms / 0x3C) & 7
static func compute_fx_frame(now_ms: int) -> int:
	return int(maxi(now_ms, 0) / FX_FRAME_PERIOD_MS) & FX_FRAME_MASK


# @c_ref: ca_part1.c:sub_7C152D (L792398, L792464): 30*tick > start_ms && (30*tick - start_ms) > delay_ms
func is_revive_elapsed_at_tick(now_tick: int, revive_start_ms: int) -> bool:
	var now_ms: int = TICK_MS * now_tick
	return now_ms > revive_start_ms and (now_ms - revive_start_ms) > revival_delay_ms


# @c_ref: ca_part1.c:sub_7C1168 (L792198-792251): validates item attr 47 (ally rescue) or 49 (self revive)
func can_use_revive_item(item_attr_code: int, item_subcode: int, is_dead: bool, has_revive_mode: bool) -> bool:
	if item_attr_code == ITEM_ATTR_SELF_REVIVE:
		return flag_a5 == item_subcode and is_dead and not has_revive_mode
	if item_attr_code == ITEM_ATTR_ALLY_RESCUE:
		return flag_a4 != 0
	return false


# @c_ref: ca_part1.c:sub_7C0CCB (L791895): clears notice string & runtime state
func dispose() -> void:
	notice_text = ""
	local_revive_start_ms = 0
	pending_contexts.clear()


# @c_ref: ca_part1.c:sub_7C2020 (vtable+20): dispatches opcodes 180 (sub_7C1C50), 181 (sub_7C1B08), 182 (sub_7C1923), 183 (sub_7C1E77)
const PKT_OP_REVIVE_START: int = 180
const PKT_OP_REVIVE_SYNC: int = 181
const PKT_OP_REVIVE_DONE: int = 182
const PKT_OP_LIFE_RESTORE: int = 183

var handled_revival_packets: Array[Dictionary] = []
var last_sound_wave: int = -1


# @orig_method: 0x007C2020 CComponentAddOnRevival::OnPacket (vtable+20)
# @c_ref: ca_part1.c:sub_7C2020 -> 180:sub_7C1C50 (wave 129), 181:sub_7C1B08, 182:sub_7C1923, 183:sub_7C1E77
# TODO_VERIFY: full bomber FX/dialog wiring inside sub_7C1923/sub_7C1B08/sub_7C1C50/sub_7C1E77 (sub_5809EC/sub_580868/sub_582D9E).
func handle_packet_c(opcode: int, payload: Dictionary = {}) -> bool:
	if opcode < PKT_OP_REVIVE_START or opcode > PKT_OP_LIFE_RESTORE:
		return false
	var slot: int = int(payload.get("slot", -1))
	if opcode == PKT_OP_REVIVE_START:
		last_sound_wave = SOUND_WAVE_REVIVE_START
		if is_valid_slot(slot):
			var start_ms: int = int(payload.get("now_ms", 0))
			if bool(payload.get("is_local", false)):
				local_revive_start_ms = start_ms
			pending_contexts[slot] = AutoReviveContext.new(slot, revival_delay_ms)
	elif opcode == PKT_OP_REVIVE_DONE:
		last_sound_wave = SOUND_WAVE_REVIVE_DONE
		if is_valid_slot(slot):
			pending_contexts.erase(slot)
	elif opcode == PKT_OP_LIFE_RESTORE:
		if bool(payload.get("is_local", false)):
			local_revive_start_ms = int(payload.get("now_ms", local_revive_start_ms))
		var nick: String = str(payload.get("nickname", ""))
		if not nick.is_empty():
			notice_text = nick
	handled_revival_packets.append({
		"opcode": opcode,
		"slot": slot,
	})
	return true


func schedule_revive(player_slot: int) -> AutoReviveContext:
	if not allow_auto_revive or not is_valid_slot(player_slot):
		return null
	var ctx: AutoReviveContext = AutoReviveContext.new(player_slot, revival_delay_ms)
	pending_contexts[player_slot] = ctx
	return ctx


# @c_ref: ca_part1.c:sub_7C152D (vtable+8, 30ms/tick step, strict > revival_delay_ms)
func step_addon(delta_ms: int) -> void:
	var revived_slots: Array[int] = []
	for slot: int in pending_contexts.keys():
		var ctx: AutoReviveContext = pending_contexts[slot]
		if ctx != null and ctx.tick(delta_ms):
			revived_slots.append(slot)
	for s: int in revived_slots:
		pending_contexts.erase(s)
		last_sound_wave = SOUND_WAVE_REVIVE_DONE

