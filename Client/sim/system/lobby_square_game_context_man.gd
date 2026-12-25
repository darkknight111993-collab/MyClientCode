# @orig_class: CLobbySquareGameContextMan
# @c_ref: ca_part1.c:sub_4BEA8C (L155702, TSingleton<CLobbySquareGameContextMan> ctor -> dword_E60FCC)
# @c_ref: ca_part1.c:sub_4BEB13 (L155742, reset shared_ptr<CLobbySquareGameContext> at this+4)
# @c_ref: ca_part1.c:sub_4BEBA4 (L155780, dtor -> reset shared_ptr & clear dword_E60FCC = 0)
# @c_ref: ca_part1.c:sub_4BECBE (L155840, lazy-create 1962940B CLobbySquareGameContext, init(2,1,...), clock sync)
# @status: verified
class_name LobbySquareGameContextMan
extends RefCounted

# @c_ref: ca_part1.c:sub_4BECBE (L155864, L155878, L155886-155897)
const CONTEXT_OBJECT_SIZE_BYTES: int = 1962940
const LOBBY_SQUARE_INIT_CODE: int = 25
const CONTEXT_INIT_ARG0: int = 2
const CONTEXT_INIT_ARG1: int = 1

# @c_ref: ca_part1.c:sub_4BEA8C (L155709-155713): dword_E60FCC singleton & this+4 shared_ptr
var singleton_bound: bool = false
var game_context: Variant = null
var last_init_code: int = 0
var last_sync_clock_ms: int = 0

# Preserved Godot sim compatibility fields
var active_minigame_id: int = -1
var participant_ids: Array[int] = []
var context_data: Dictionary = {}


# @orig_method: 0x004BEA8C CLobbySquareGameContextMan::CLobbySquareGameContextMan
# @c_ref: ca_part1.c:sub_4BEA8C (L155702): binds singleton dword_E60FCC and zeroes shared_ptr at this+4.
func _init() -> void:
	singleton_bound = true
	game_context = null
	last_init_code = 0
	last_sync_clock_ms = 0
	active_minigame_id = -1
	participant_ids = []
	context_data = {}


# @c_ref: ca_part1.c:sub_4BEB13 (L155742): clears shared_ptr pointer & refcount control block.
func reset_context() -> void:
	game_context = null


# @orig_method: 0x004BEBA4 CLobbySquareGameContextMan::~CLobbySquareGameContextMan
# @c_ref: ca_part1.c:sub_4BEBA4 (L155780) / sub_4BEC11 (L155798): releases context & clears dword_E60FCC.
func dispose() -> void:
	reset_context()
	singleton_bound = false
	last_init_code = 0
	last_sync_clock_ms = 0
	participant_ids.clear()
	context_data.clear()
	active_minigame_id = -1


# @c_ref: ca_part1.c:sub_4BECBE (L155840-155902, called from CLobbySquareStage at L184975):
#   1) Captures start_tick_ms (dword_C0F658).
#   2) If this[1] == null: allocates 1962940B CLobbySquareGameContext (sub_4BE67D) & calls sub_6EBC30(25).
#   3) Calls context->vtable+12(2, 1, args...) and context->vtable+16().
#   4) Computes adjusted clock = server_clock_ms - start_tick_ms + end_tick_ms (sub_6E2054).
func acquire_or_init_context(
	server_clock_ms: int,
	start_tick_ms: int = 0,
	end_tick_ms: int = 0,
	context_factory: Callable = Callable(),
	context_args: Variant = null
) -> Variant:
	if game_context == null:
		if context_factory.is_valid():
			game_context = context_factory.call()
		else:
			game_context = {
				"size_bytes": CONTEXT_OBJECT_SIZE_BYTES,
				"init_code": LOBBY_SQUARE_INIT_CODE,
			}
		last_init_code = LOBBY_SQUARE_INIT_CODE
	if game_context is Object:
		if game_context.has_method("init_context"):
			game_context.call("init_context", CONTEXT_INIT_ARG0, CONTEXT_INIT_ARG1, context_args)
		if game_context.has_method("post_init_context"):
			game_context.call("post_init_context")
	elif game_context is Dictionary:
		game_context["arg0"] = CONTEXT_INIT_ARG0
		game_context["arg1"] = CONTEXT_INIT_ARG1
		game_context["args"] = context_args
	last_sync_clock_ms = server_clock_ms - start_tick_ms + end_tick_ms
	return game_context


func join_minigame(game_id: int, user_id: int) -> void:
	active_minigame_id = game_id
	if not participant_ids.has(user_id):
		participant_ids.append(user_id)
