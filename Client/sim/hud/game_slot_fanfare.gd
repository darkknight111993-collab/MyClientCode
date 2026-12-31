# @orig_class: CGameSlotFanfare
# @c_ref: ca_part1.c:482226-482272 (code_0234.c: sub_651965 dtor, sub_6519FD ctor)
# @status: partial
class_name GameSlotFanfare
extends GameSlot

# Verified in ca_part1.c (aItemItemcouple_1, sub_6519FD L482270) and assets_compact.txt: fx/Item/ItemCoupleRing_S/ [FIMST].
const COUPLE_RING_ASSET_KEY: String = "Item/ItemCoupleRing_S"

const RPG_GAME_TYPE: int = 17           # sub_651ADC @0x651AEA (CreateStrategy 0x700F34)
const STAGE_ALPHA_MIN: int = 128        # sub_651ADC @0x651B06 (fade-in 128/256)

var active: bool = false
var fanfare_type: int = 0
var remaining_ticks: int = 0
var pending_fanfare: int = 0 # this[1050] in sub_651ADC
var c_field_1053: int = -2 # this[1053] = -2 in sub_6519FD
var c_field_1057: int = -1 # this[1057] = -1 in sub_6519FD
var couple_ring_key: String = COUPLE_RING_ASSET_KEY # this[1056] in sub_6519FD


# @orig_method: 0x006519FD CGameSlotFanfare::CGameSlotFanfare
# @c_ref: ca_part1.c:482262-482272 (sub_6519FD)
func _init() -> void:
	super._init(-1, false)
	active = false
	fanfare_type = 0
	remaining_ticks = 0
	pending_fanfare = 0
	c_field_1053 = -2
	c_field_1057 = -1
	couple_ring_key = COUPLE_RING_ASSET_KEY


# @orig_method: 0x00651ADC CGameSlotFanfare::Update (auto-trigger condition)
func should_auto_trigger(game_type: int, stage_alpha: int) -> bool:
	return game_type != RPG_GAME_TYPE and pending_fanfare != 0 and stage_alpha >= STAGE_ALPHA_MIN and c_field_1053 >= -1


# @orig_method: 0x00651965 CGameSlotFanfare::~CGameSlotFanfare
# @c_ref: ca_part1.c:482226-482232 (sub_651965)
func dispose() -> void:
	active = false
	fanfare_type = 0
	remaining_ticks = 0
	super.dispose()


# TODO_VERIFY: local HUD helper (not CGameSlotFanfare ctor 0x006519FD).
func play_fanfare(p_fanfare_id: int = 1, duration_ticks: int = 60, _with_couple_ring: bool = false, _p_loop: bool = false, _p_play_sound: bool = true) -> bool:
	active = true
	fanfare_type = p_fanfare_id
	remaining_ticks = maxi(duration_ticks, 1)
	return true


func step_tick() -> void:
	if not active:
		return
	remaining_ticks -= 1
	if remaining_ticks <= 0:
		active = false
		fanfare_type = 0
