# `CGOAIBomber` (`CGOAIBattleBomber`)

## Behavior summary
**IDA Verification Finding:** There is **NO** `.?AVCGOAIBomber@@` RTTI in `AnalizeVNClient/ca_unpacked.exe.i64`; the real binary AI bomber class is **`CGOAIBattleBomber`** (RTTI `0x00E2254C`, primary vtable `0x00C6040C`, ctors `0x0078727A`, dtor `0x00786F97`, extends `CGOGameBomber`).
`CGOAIBattleBomber` adds AI decision/timer state, an allocated `0xA4`-byte AI controller helper at `this[3163]` (`sub_57487C`), optional secondary pointer `this[3162]`, fade/alpha timer `this[3151]` (`0x00786AD1..B00`), obfuscated action cooldown `this[3152]` (`+12608`), packet-send rate limiter `this[3155]` (`166` ms / `0xA6` cooldown in `0x00786B27`), and AI macro/emote packet `165` (`sub_88849F(v11, 165)` in `0x00786B27`).
- `StepAnim` (`0x00786A9D`, `vtable+0x54`): ticks `this+12656` (`sub_7EE84D`), decrements `this+12608` (`sub_441CA2`) and `fade_timer` `this+12604` (updating alpha `255 * v3 / 100` via `sub_5975C2`, or calling `sub_592ADE(this, 0)` -> `SetValid(false)` at `0x00786AE9` when `0`), ticks `this[3162]` and `this[3163]`, then calls `CGOGameBomber::StepAnim` (`0x005B1472`).
- `Draw` (`0x00786614`, `vtable+0x1C`): if `!sub_5AE52A(this)`, calls `CGOBomber::Draw` (`0x005A700B`), draws `this[3162]` (if non-null) and `this[3163]`, then calls `sub_5AED7E`.

## Class / state (`CGOAIBomber` -> `GOAIBomber` in `Client/sim/bomber/goai_bomber.gd`)

Extends `GOGameBomber` (`Client/sim/bomber/go_game_bomber.gd`).
Evidence: Constructor `0x0078727A`, Destructor `0x00786F97`, `Draw` `0x00786614`, `StepAnim` `0x00786A9D`, `SendMacroOrEmote` `0x00786B27`, vtable `0x00C6040C`.

| Offset | Original Field | Type | Default (`0x0078727A`) | Godot Property | Evidence |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+12600` (`+3150`) | `m_nAiStateFlags` | `int` | `0` | `ai_state_flags: int = 0` | `0x007872F2` |
| `this+12604` (`+3151`) | `m_nFadeTicks` | `int` | `0` (`100` in `sub_786609`) | `fade_ticks: int = 0` | `0x007872F8`, `0x00786AD1..B00` |
| `this+12608` (`+3152`) | `m_nAiCooldown` | `obf_int` | `0` | `ai_cooldown: int = 0` | `0x007872FE`, `0x00786ABD` |
| `this+12620` (`+3155`) | `m_dwLastEmoteTick` | `obf_int` (`sub_4A3C82`) | `0` | `last_emote_tick_ms: int = 0` | `0x0078730E`, `0x00786BD5` |
| `this+12632` (`+3158`) | `m_aiActionStruct` | `sub_75A3F4` (`16B`) | `sub_75A3F4` | *(internal AI action state)* | `0x0078731D`, `0x00787050` |
| `this+12648` (`+3162`) | `m_pExtraOverlay` | `CGameObject*` | `0` | `extra_overlay: GameObject` | `0x0078732B`, `0x0078662F` |
| `this+12652` (`+3163`) | `m_pAiController` | `0xA4` struct (`sub_57487C`) | `new(0xA4)` | `ai_controller: RefCounted` | `0x00787337..57` |
| `this+12656` (`+3164`) | `m_aiTimer` | `sub_7EE6D3` (`16B`) | `sub_7EE6D3` | `ai_think_timer: int = 0` | `0x0078735D`, `0x00786AA6` |
| `this+12672, 12676` (`+3168, +3169`) | `m_nEmoteTableMode, m_nAiSubMode` | `int, int` | `16, 0` | `emote_table_mode: int = 16`, `ai_sub_mode: int = 0` | `0x00787366..70`, `0x00786B53` |

## Formulas and constants (with addresses)
1. **Fade Alpha Calculation (`0x00786AD1..B00` in `StepAnim`):**
   ```c
   if (fade_ticks > 0) {
     --fade_ticks;
     if (fade_ticks > 0)
       SetAlpha(this, (255 * fade_ticks) / 100); // 0x786b00
     else
       SetValid(this, 0);                         // 0x786ae9 (sub_592ADE -> vtable+136 / sub_58D3BA)
   }
   ```
2. **Emote / AI Macro Send (`0x00786B27`):**
   - Guards `if (vtable+388(this) || !sub_59C61B(this)) return 0;` (`0x00786B4A`): rejects when `is_normal_alive()` (`vtable+388`) is `true` OR `is_popped` (`sub_59C61B`) is `false`. Selects `sub_67AB62(emote_id, state)` when `emote_table_mode == 16`, or `sub_67ABDC(emote_id, state)` when `emote_table_mode == 32` (returns `0` if invalid or resolved id `== -1`).
   - When matching local player slot (`slot == sub_8E7A7F(dword_E60884)`), throttles repeat sends to `>= 0xA6` (`166` ms) via `now_ms - last_emote_tick_ms >= 166`.
   - Emits packet `165` with `(player_slot, emote_id, resolved_anim_id)` (`0x00786BE7..C35`).

## Flow / state machine
- **StepAnim (`0x00786A9D`):** ticks `ai_think_timer` (`0x007EE84D`) -> if `IsValid()`, ticks `ai_cooldown` and `fade_ticks` -> ticks `extra_overlay` + `ai_controller` -> calls `CGOGameBomber::StepAnim` (`0x005B1472`).

## Enum mappings
- Inherits `CGOGameBomber` / `CGOBomber` enums (`EDirection`, `ECharacterId`, `EBomberState`).
- Packet opcode `165` (`0x00786BE7`) for AI/battle emote sync.

## Test vectors (source: code-evidence)
1. **Default AI Init (`0x0078727A`):**
   - `GOAIBomber.new()` -> `is GOGameBomber`, `emote_table_mode == 16`, `ai_sub_mode == 0`, `fade_ticks == 0`.
2. **Fade Alpha Curve (`0x00786AD1..B00`):**
   - `fade_ticks = 50` -> after 1 `step_anim()`, `fade_ticks == 49` and computed alpha `== int(255 * 49 / 100) == 124`.
   - `fade_ticks = 1` -> after 1 `step_anim()`, `fade_ticks == 0` and `is_valid` becomes `false` (`sub_592ADE(this, 0)` at `0x00786AE9`).
3. **Emote Guard & Throttle (`0x00786B4A`, `0x00786BD5`):**
   - When `is_normal_alive() == true` or `is_popped == false`, `send_emote_packet(...)` returns `false` (`0` at `0x00786B4A..51`).
   - When `is_normal_alive() == false` and `is_popped == true`: second local emote within `100 ms < 166 ms` (`0xA6`) is rejected (`false`); after `+166 ms`, succeeds (`true`).

## Functions covered (address list)
- `0x0078727A` `CGOAIBattleBomber::CGOAIBattleBomber` (ctor), `0x00786F97` `~CGOAIBattleBomber` (dtor)
- `0x00786614` `CGOAIBattleBomber::Draw` (`vftable+0x1C`), `0x00786A9D` `CGOAIBattleBomber::StepAnim` (`vftable+0x54`)
- `0x00786B27` `CGOAIBattleBomber::SendEmotePacket` (packet `165`), `0x007EE84D` `TickAiTimer`
- `0x00C6040C` `??_7CGOAIBattleBomber@@6B@` (vtable, RTTI `0x00E2254C`)

## UNKNOWN
1. **UNKNOWN:** `sub_57487C` (`0xA4`-byte AI controller internal fields at `this[3163]`) and `sub_75A3F4`/`sub_782C9D` AI pathfinding/decision logic — out of `Bomber` leaf scope; inspect when porting AI battle mode controller.
2. **R2 `view/` evaluation:** `No` separate `view/` file needed (`Draw` delegates to `CGOBomber::Draw` plus sub-objects).
