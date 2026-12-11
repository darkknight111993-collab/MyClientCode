# Class Bundle: `CGameStage`

- **Family:** `Stage / Screen` | **Confidence:** `proven`
- **Description:** Active gameplay match stage (Game/CAStage, CAStage_M2, CAStage_SuperFighter) hosting map tiles, bombers, bombs, items, and match rules.
- **Target Godot File:** `sim/game_stage.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** `CStage`
- **Derived Classes:** None
- **Owned / Embedded Children:**
  - `CGOGameBomber` (pointer, offset=None): Active match bomber entities (up to 8 players)
  - `CGOBomb` (pointer, offset=None): Active water balloons on the match map
  - `CGOTile` (pointer, offset=None): 13×15 map grid tile instances

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00 (+0)` | `m_vftable` | `void**` | 4 | vtable | Vftable pointer &CGameStage::`vftable' assigned in sub_70CBAF. |
| `this+0x90 (+144)` | `m_field_0x90` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x90 inside sub_70CBAF. |
| `this+0xD0 (+208)` | `m_field_0xD0` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0xD0 inside sub_70CBAF. |
| `this+0xE0 (+224)` | `m_field_0xE0` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0xE0 inside sub_70CBAF. |
| `this+0xEC (+236)` | `m_field_0xEC` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0xEC inside sub_70CBAF. |
| `this+0x120 (+288)` | `m_field_0x120` | `uint32_t` | 4 | decompile | Accessed as _DWORD[72] (+0x120) inside sub_6A588F. |
| `this+0x148 (+328)` | `m_field_0x148` | `uint32_t` | 4 | decompile | Accessed as _DWORD[82] (+0x148) inside sub_6A588F. |
| `this+0x168 (+360)` | `m_field_0x168` | `uint32_t` | 4 | decompile | Accessed as _DWORD[90] (+0x168) inside sub_6A588F. |
| `this+0x1F4 (+500)` | `m_field_0x1F4` | `uint32_t` | 4 | decompile | Accessed as _DWORD[125] (+0x1F4) inside sub_6A588F. |
| `this+0x1F8 (+504)` | `m_field_0x1F8` | `uint32_t` | 4 | decompile | Accessed as _DWORD[126] (+0x1F8) inside sub_6A588F. |
| `this+0x200 (+512)` | `m_field_0x200` | `uint32_t` | 4 | decompile | Accessed as _DWORD[128] (+0x200) inside sub_6A588F. |
| `this+0x4A90 (+19088)` | `m_field_0x4A90` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x4A90 inside sub_70CBAF. |
| `this+0x4A98 (+19096)` | `m_field_0x4A98` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x4A98 inside sub_70CBAF. |
| `this+0x4A9C (+19100)` | `m_field_0x4A9C` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x4A9C inside sub_70CBAF. |
| `this+0x4AAC (+19116)` | `m_field_0x4AAC` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x4AAC inside sub_70CBAF. |
| `this+0x4C5C (+19548)` | `m_field_0x4C5C` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x4C5C inside sub_70CBAF. |
| `this+0x4C60 (+19552)` | `m_field_0x4C60` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x4C60 inside sub_70CBAF. |
| `this+0x4C64 (+19556)` | `m_field_0x4C64` | `uint16_t` | 2 | decompile | Accessed as _WORD at +0x4C64 inside sub_70CBAF. |
| `this+0x4CF4 (+19700)` | `m_field_0x4CF4` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x4CF4 inside sub_70CBAF. |
| `this+0x4CF8 (+19704)` | `m_field_0x4CF8` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x4CF8 inside sub_70CBAF. |
| `this+0x4D18 (+19736)` | `m_field_0x4D18` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x4D18 inside sub_70CBAF. |
| `this+0x4D1C (+19740)` | `m_field_0x4D1C` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x4D1C inside sub_70CBAF. |
| `this+0x4D20 (+19744)` | `m_field_0x4D20` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x4D20 inside sub_70CBAF. |
| `this+0x5378 (+21368)` | `m_field_0x5378` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x5378 inside sub_70CBAF. |
| `this+0x5448 (+21576)` | `m_field_0x5448` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x5448 inside sub_70CBAF. |
| `this+0x544C (+21580)` | `m_field_0x544C` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x544C inside sub_70CBAF. |
| `this+0x5450 (+21584)` | `m_field_0x5450` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x5450 inside sub_70CBAF. |
| `this+0x5468 (+21608)` | `m_field_0x5468` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x5468 inside sub_70CBAF. |
| `this+0x546C (+21612)` | `m_field_0x546C` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x546C inside sub_70CBAF. |
| `this+0x547C (+21628)` | `m_field_0x547C` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x547C inside sub_70CBAF. |
| `this+0x5480 (+21632)` | `m_field_0x5480` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x5480 inside sub_70CBAF. |
| `this+0x5484 (+21636)` | `m_field_0x5484` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x5484 inside sub_70CBAF. |
| `this+0x5488 (+21640)` | `m_field_0x5488` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x5488 inside sub_70CBAF. |
| `this+0x548C (+21644)` | `m_field_0x548C` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x548C inside sub_70CBAF. |
| `this+0x54A0 (+21664)` | `m_field_0x54A0` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x54A0 inside sub_70CBAF. |
| `this+0x54A4 (+21668)` | `m_field_0x54A4` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x54A4 inside sub_70CBAF. |
| `this+0x5584 (+21892)` | `m_field_0x5584` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x5584 inside sub_70CBAF. |
| `this+0x55E8 (+21992)` | `m_field_0x55E8` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x55E8 inside sub_70CBAF. |
| `this+0x55EC (+21996)` | `m_field_0x55EC` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x55EC inside sub_70CBAF. |
| `this+0x55FC (+22012)` | `m_field_0x55FC` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x55FC inside sub_70CBAF. |
| `this+0x5678 (+22136)` | `m_field_0x5678` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x5678 inside sub_70CBAF. |
| `this+0x567C (+22140)` | `m_field_0x567C` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x567C inside sub_70CBAF. |
| `this+0x56E0 (+22240)` | `m_field_0x56E0` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x56E0 inside sub_70CBAF. |
| `this+0x56E4 (+22244)` | `m_field_0x56E4` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x56E4 inside sub_70CBAF. |
| `this+0x56E8 (+22248)` | `m_field_0x56E8` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x56E8 inside sub_70CBAF. |
| `this+0x56EC (+22252)` | `m_field_0x56EC` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x56EC inside sub_70CBAF. |
| `this+0x56F0 (+22256)` | `m_field_0x56F0` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x56F0 inside sub_70CBAF. |
| `this+0x56F4 (+22260)` | `m_field_0x56F4` | `uint32_t` | 4 | decompile | Accessed as _DWORD at +0x56F4 inside sub_70CBAF. |
| `this+0x5708 (+22280)` | `m_field_0x5708` | `uint16_t` | 2 | decompile | Accessed as _WORD at +0x5708 inside sub_70CBAF. |
| `this+0x570A (+22282)` | `m_field_0x570A` | `uint16_t` | 2 | decompile | Accessed as _WORD at +0x570A inside sub_70CBAF. |
| `this+0x570C (+22284)` | `m_field_0x570C` | `uint8_t` | 1 | decompile | Accessed as _BYTE at +0x570C inside sub_70CBAF. |
| `None` | `m_aliveCount` | `int32_t` | 4 | guess | Number of surviving bombers in current round. |
| `None` | `m_mapId` | `int32_t` | 4 | guess | Active match map ID. |
| `None` | `m_matchTimer` | `float` | 4 | guess | Remaining match clock in seconds. |
| `None` | `m_roundState` | `int32_t` | 4 | guess | Match phase (intro / playing / sudden death / result). |
| `None` | `m_suddenDeath` | `bool` | 1 | guess | Whether hurry-up / falling blocks phase is active. |
| `None` | `m_elapsedTime` | `float` | 4 | guess | Elapsed stage timer in seconds. |
| `None` | `m_isActive` | `bool` | 1 | guess | Whether stage is currently entered and ticking. |
| `None` | `m_rootDialog` | `CUIDialog*` | 4 | guess | Root UI dialog overlay owned by this stage. |
| `None` | `m_stageId` | `int32_t` | 4 | guess | Active stage enum/ID. |

## 3. Target Methods (3)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `0x0070CBAF` | `sub_70CBAF` | `ctor` | `int __thiscall sub_70CBAF(int this)` |
| `N/A` | `CGameStage::~CGameStage` | `dtor` | `virtual ~CGameStage()` |
| `0x0070D0FC` | `sub_70D0FC` | `method` | `int __thiscall sub_70D0FC(int *this)` |

## 4. Related Enums (7)
- **`ESoundId`** (`Audio & Assets`): All 143 client sound indices mapped to Wave/* paths in off_917F70.
  - Members: `SOUND_BOMBER_WALK=0`, `SOUND_BOMB_EXPLODE=1`, `SOUND_BOMB_IGNITE=2`, `SOUND_BLOCK_DOWN=3`, `SOUND_BUTTON_DOWN_0=4`, `SOUND_BUTTON_DOWN_1=5`, `SOUND_BUTTON_DOWN_2=6`, `SOUND_CLOSE=7` ...
- **`EGameMode`** (`Gameplay`): Playable Crazy Arcade match & minigame modes referenced in Lobby/Gametype_bt_*, Theme/*, and Stage manifests.
  - Members: `MODE_NORMAL=0`, `MODE_SURVIVAL=1`, `MODE_CAPTAIN=2`, `MODE_HEDGEHOG=3`, `MODE_TIME_BOMB=4`, `MODE_MONSTER=5`, `MODE_MONSTER_SEASON2=6`, `MODE_AI_BATTLE=7` ...
- **`EGameResult`** (`Gameplay`): End-of-round match outcome states.
  - Members: `RESULT_WIN=0`, `RESULT_LOSE=1`, `RESULT_DRAW=2`
- **`ETeamColor`** (`Gameplay`): Player / squad team color identifiers used in CPrepareStage and CGameStage.
  - Members: `TEAM_NONE=0`, `TEAM_RED=1`, `TEAM_BLUE=2`, `TEAM_YELLOW=3`, `TEAM_GREEN=4`, `TEAM_PURPLE=5`, `TEAM_ORANGE=6`, `TEAM_PINK=7` ...
- **`EGameRoundState`** (`Stage & Flow`): Match lifecycle states driven inside CGameStage.
  - Members: `ROUND_INTRO=0`, `ROUND_PLAYING=1`, `ROUND_SUDDEN_DEATH=2`, `ROUND_RESULT=3`
- **`EStageId`** (`Stage & Flow`): Client screen / stage identifiers corresponding to CStage subclasses.
  - Members: `STAGE_LOGIN=0`, `STAGE_SELECT_SERVER=1`, `STAGE_LOBBY=2`, `STAGE_PREPARE=3`, `STAGE_GAME=4`, `STAGE_SQUARE=5`, `STAGE_LOBBY_SQUARE=6`, `STAGE_SLOT=7` ...
- **`EMapTheme`** (`Tile & Map`): Map theme & tileset families indexed in manifests/fx_manifest.json (Theme/* and Tile00..Tile33).
  - Members: `THEME_RANDOM=0`, `THEME_VILLAGE=1`, `THEME_FOREST=2`, `THEME_PATRIT=3`, `THEME_FACTORY=4`, `THEME_CAMP=5`, `THEME_MINE=6`, `THEME_CEMETERY=7` ...

## 5. Events & Related Classes
- **Event `OnMatchStart`** (`N/A`): All players ready / match start packet -> `CGameStage::OnMatchStart`
- **Event `OnMatchEnd`** (`N/A`): Win / draw / timeout condition -> `CGameStage::OnMatchEnd`
- **Event `OnEnter`** (`N/A`): Stage transition entry -> `CStage::OnEnter`
- **Event `OnLeave`** (`N/A`): Stage transition exit -> `CStage::OnLeave`
- **Event `OnUpdate`** (`N/A`): Per-frame tick -> `CStage::OnUpdate`
- **Event `OnRender`** (`N/A`): Frame draw pass -> `CStage::OnRender`
- **Event `OnCommand`** (`N/A`): Child UI control command / button click -> `CStage::OnCommand`
- **Event `OnPacket`** (`N/A`): Incoming game server packet -> `CStage::OnPacket`
- **Related `CStage`** (base): Direct parent class
- **Related `CGOGameBomber`** (collaborator): Playable match bombers
- **Related `CGOBomb`** (collaborator): Match water balloons
- **Related `CMapActionBomb`** (collaborator): Map bomb detonation & blast stream logic
- **Related `CSoundMan`** (collaborator): Match SFX & BGM playback
- **Related `CHiddenCatchGameStage`** (sibling): Hidden Catch gameplay stage variant
