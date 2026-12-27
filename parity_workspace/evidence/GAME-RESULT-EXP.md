# Evidence: CGameResultDocument EXP & Bonus Math

- **Binary**: `AnalizeVNClient/ca_unpacked.exe` (`ca_unpacked.exe.i64`, imagebase `0x400000`)
- **C Reference**: `AnalizeVNClient/ca.exe.c`
- **Verified Functions**:
  - `sub_6F7DC1 @ 0x006F7DC1` (ca.exe.c L616359-616508): Per-player slot deserializer (`type` 0/1/2/3). Clamps `prev_exp` (`+68`), `new_exp` (`+72`), and `sub_exp` (`+116`) to `[0, 999]`. Reads `level` (`+76`), `bonus_exp` (`+104`), `lucci_reward` (`+108`).
  - `sub_6F703D @ 0x006F703D` (ca.exe.c L615722-615744): EXP permille animation tick. Half-speed when badge `3` (`sub_6F6DC2(this, idx, 3)`) is set, using signed truncation toward zero (`cdq; sub eax, edx; sar eax, 1`). When `prev_exp > new_exp` (level-up), wraps across `1000` (`cur -= 1000` if `cur >= 1000`), then clamps `cur` to `new_exp`.
  - `sub_6F7532 @ 0x006F7532` (ca.exe.c L616007-616064): EXP bar width `int(60 * exp_permille / 999)`, split into up to 4 slices at `x = 0, 30, 45, 55` with frames `0x4E, 0x4F, 0x50, 0x51` and height `17`. Text format is `"100%"` at `1000`, otherwise `"<val/10>.<val%10>%"`.
  - `sub_6F6CE4 @ 0x006F6CE4` (ca.exe.c L615508-615538): Bonus calc uses `dbl_C547B0` (`0x00C547B0`, bytes `00 00 00 40 e1 7a 84 3f` = `0.01`), stores intermediate as 32-bit `float` (`fstp [ebp+var_C]`), multiplies by base int, calls `sub_9DC010` (`ftol`), then optionally multiplies by `sub_9B7497(...) / 100`.
  - `sub_6F77B5 @ 0x006F77B5` (ca.exe.c L616106-616246): Computes badge flags (`sub_6F6DEC @ 0x006F6DEC`, `sub_6F6E04 @ 0x006F6E04`) for active player slots (`type == 1`): bitmask `1..30`, `delta_flag` (`>0` -> `32`, `<0` -> `33`), `champ_flag` (`1` -> `34`, `-1` -> `35` since `sub_943287() == 1` when `sub_40176C() == 0`), and MVP (`41`). Also resolves `field_5230` (overall result status) and `field_5229` (2P winner local slot index `-1/0/1`). Note: Hex-Rays in `ca.exe.c` dropped register constant `1` in the 2P branch; verified directly against assembly (`0x6F799B..0x6F7A52`).
  - `sub_5B29DE @ 0x005B29DE`, `sub_5B370C @ 0x005B370C`, `sub_5B33FB @ 0x005B33FB`: `CGOGameResultNew` defaults, 7-column rendering with 33/66-tick bonus alternation (`tick % 66 >= 33`), badge column visibility at `tick >= 66`, and exact `[1P, 2P-P1, 2P-P2]` self-panel pixel coordinates.
  - `sub_6F5FC6 @ 0x006F5FC6` (ca.exe.c L614762-614778), `sub_6F605F @ 0x006F605F` (ca.exe.c L614819-614822), `sub_6F61E5 @ 0x006F61E5` (ca.exe.c L614957-614960): Column X lookup, row Y lookup, and `elapsed_ticks` getter (`this[14372]`, offset `0xE090` = `57488`, confirming `sub_6F703D` uses `elapsed_ticks` directly as the step count).

## Unicorn Verification (`emu-mcp` session `emu-1`)

| Function | Inputs (`prev_exp`, `new_exp`, `anim_step`, `badge3`) | Instructions | `eax` (hex / dec) | Status |
|---|---|---|---|---|
| `sub_6F703D` | `(200, 450, 100, 0)` | 34 | `0x12c` / `300` | PASS |
| `sub_6F703D` | `(900, 150, 150, 0)` | 37 | `0x32` / `50` | PASS |
| `sub_6F703D` | `(200, 450, 100, 1)` | 38 | `0xfa` / `250` | PASS |

## Note on Server-Side Logic `[UNKNOWN]`
- No `exp_required[level]` table or match reward formula exists in `ca_unpacked.exe`. Level-up calculation and reward amounts are server-authoritative.
