# Class Bundle: `CStage`

- **Family:** `Stage / Screen` | **Confidence:** `proven`
- **Description:** Base screen/scene stage controller class inherited by all game stages (Login, Lobby, Prepare, Game, Square, Market, Chat, Hidden Catch). Vtable & addresses awaiting CA.exe.c scan.
- **Target Godot File:** `sim/stage.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** None
- **Derived Classes:** `CLoginStage`, `CSelectServerStage`, `CLobbyStage`, `CPrepareStage`, `CGameStage`, `CSquareStage`, `CLobbySquareStage`, `CSlotStage`, `CExchangeStage`, `CMagicBookMarketStage`, `CUserMarketStage`, `CCreditStage`, `CSessionStage`, `CChatStage`, `CChattingStage`, `CHiddenCatchPrepareStage`, `CHiddenCatchSinglePrepareStage`, `CHiddenCatchGameStage`
- **Owned / Embedded Children:**
  - `CUIDialog` (ui_child, offset=None): Stage-owned UI dialog/window overlays

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00 (+0)` | `m_vftable` | `void**` | 4 | vtable | Primary virtual method table pointer. |
| `this+0x90 (+144)` | `m_field_0x90` | `uint32_t` | 4 | decompile | Accessed as _DWORD[36] (+0x90) inside sub_6A588F. |
| `this+0xD0 (+208)` | `m_field_0xD0` | `uint32_t` | 4 | decompile | Accessed as _DWORD[52] (+0xD0) inside sub_6A588F. |
| `this+0xE0 (+224)` | `m_field_0xE0` | `uint32_t` | 4 | decompile | Accessed as _DWORD[56] (+0xE0) inside sub_6A588F. |
| `this+0xEC (+236)` | `m_field_0xEC` | `uint32_t` | 4 | decompile | Accessed as _DWORD[59] (+0xEC) inside sub_6A588F. |
| `this+0x120 (+288)` | `m_field_0x120` | `uint32_t` | 4 | decompile | Accessed as _DWORD[72] (+0x120) inside sub_6A588F. |
| `this+0x148 (+328)` | `m_field_0x148` | `uint32_t` | 4 | decompile | Accessed as _DWORD[82] (+0x148) inside sub_6A588F. |
| `this+0x168 (+360)` | `m_field_0x168` | `uint32_t` | 4 | decompile | Accessed as _DWORD[90] (+0x168) inside sub_6A588F. |
| `this+0x1F4 (+500)` | `m_field_0x1F4` | `uint32_t` | 4 | decompile | Accessed as _DWORD[125] (+0x1F4) inside sub_6A588F. |
| `this+0x1F8 (+504)` | `m_field_0x1F8` | `uint32_t` | 4 | decompile | Accessed as _DWORD[126] (+0x1F8) inside sub_6A588F. |
| `this+0x200 (+512)` | `m_field_0x200` | `uint32_t` | 4 | decompile | Accessed as _DWORD[128] (+0x200) inside sub_6A588F. |
| `None` | `m_elapsedTime` | `float` | 4 | guess | Elapsed stage timer in seconds. |
| `None` | `m_isActive` | `bool` | 1 | guess | Whether stage is currently entered and ticking. |
| `None` | `m_rootDialog` | `CUIDialog*` | 4 | guess | Root UI dialog overlay owned by this stage. |
| `None` | `m_stageId` | `int32_t` | 4 | guess | Active stage enum/ID. |

## 3. Target Methods (3)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `0x006A588F` | `sub_6A588F` | `ctor` | `int __thiscall sub_6A588F(char *this)` |
| `N/A` | `CStage::~CStage` | `dtor` | `virtual ~CStage()` |
| `0x006A92FB` | `sub_6A92FB` | `method` | `int __thiscall sub_6A92FB(int *this)` |

## 4. Related Enums (1)
- **`EStageId`** (`Stage & Flow`): Client screen / stage identifiers corresponding to CStage subclasses.
  - Members: `STAGE_LOGIN=0`, `STAGE_SELECT_SERVER=1`, `STAGE_LOBBY=2`, `STAGE_PREPARE=3`, `STAGE_GAME=4`, `STAGE_SQUARE=5`, `STAGE_LOBBY_SQUARE=6`, `STAGE_SLOT=7` ...

## 5. Events & Related Classes
- **Event `OnEnter`** (`N/A`): Stage transition entry -> `CStage::OnEnter`
- **Event `OnLeave`** (`N/A`): Stage transition exit -> `CStage::OnLeave`
- **Event `OnUpdate`** (`N/A`): Per-frame tick -> `CStage::OnUpdate`
- **Event `OnRender`** (`N/A`): Frame draw pass -> `CStage::OnRender`
- **Event `OnCommand`** (`N/A`): Child UI control command / button click -> `CStage::OnCommand`
- **Event `OnPacket`** (`N/A`): Incoming game server packet -> `CStage::OnPacket`
- **Related `CLoginStage`** (derived): Login screen stage
- **Related `CSelectServerStage`** (derived): Server & channel select stage
- **Related `CLobbyStage`** (derived): Channel lobby stage
- **Related `CPrepareStage`** (derived): Waiting room stage before match start
- **Related `CGameStage`** (derived): Active match gameplay stage
- **Related `CSquareStage`** (derived): Square social area stage
- **Related `CLobbySquareStage`** (derived): Lobby square social area stage
- **Related `CUIDialog`** (collaborator): Hosts stage UI dialogs and controls
- **Related `IUIContainer`** (collaborator): Co-assigned vftable in sub_6A92FB
- **Related `CSlotStage`** (derived): Direct subclass
- **Related `CExchangeStage`** (derived): Direct subclass
- **Related `CMagicBookMarketStage`** (derived): Direct subclass
- **Related `CUserMarketStage`** (derived): Direct subclass
- **Related `CCreditStage`** (derived): Direct subclass
- **Related `CSessionStage`** (derived): Direct subclass
- **Related `CChatStage`** (derived): Direct subclass
- **Related `CChattingStage`** (derived): Direct subclass
- **Related `CHiddenCatchPrepareStage`** (derived): Direct subclass
- **Related `CHiddenCatchSinglePrepareStage`** (derived): Direct subclass
- **Related `CHiddenCatchGameStage`** (derived): Direct subclass
- **Related `CStageEnvEffect`** (sibling): Related class name prefix
- **Related `CStageEnvEffectSnow`** (sibling): Related class name prefix
- **Related `CStageClearGolemGuide`** (sibling): Related class name prefix
- **Related `CStageMap`** (sibling): Related class name prefix
- **Related `CStageClearLobbyStrategy`** (sibling): Related class name prefix
- **Related `CStageClearComponent`** (sibling): Related class name prefix
- **Related `CStageCommandBase`** (sibling): Related class name prefix
- **Related `CStageCompositeCmdBase`** (sibling): Related class name prefix
