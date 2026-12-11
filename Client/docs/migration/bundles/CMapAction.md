# Class Bundle: `CMapAction`

- **Family:** `Manager / System` | **Confidence:** `proven`
- **Description:** Base map-level action handler (CGOBomb_notes.md notes blast streams and damage reside in map/CMapAction*).
- **Target Godot File:** `sim/map_action.gd`

## 1. Current Port Status
- **Status:** `not_started`
- **Already ported methods (0):** None
- **Missing:** None listed

## 2. Hierarchy & Struct Layout
- **Base Classes:** None
- **Derived Classes:** `CMapActionBomb`

| Offset | Field | Type | Size | Evidence | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `this+0x00 (+0)` | `m_vftable` | `void**` | 4 | vtable | Virtual method table pointer (scan CA.exe.c to prove exact struct layout). |

## 3. Target Methods (4)
| Addr | Name | Kind | Signature |
| :--- | :--- | :--- | :--- |
| `N/A` | `CMapAction::CMapAction` | `ctor` | `CMapAction()` |
| `N/A` | `CMapAction::~CMapAction` | `dtor` | `virtual ~CMapAction()` |
| `0x007DF4EE` | `sub_7DF4EE` | `method` | `_DWORD *__thiscall sub_7DF4EE(_DWORD *this)` |
| `0x007DF533` | `sub_7DF533` | `method` | `int __thiscall sub_7DF533(_DWORD *this)` |

## 4. Related Enums (0)

## 5. Events & Related Classes
- **Related `CMapActionBomb`** (derived): Bomb action / detonation subclass
- **Related `CMapActionLobbySquareDefault`** (sibling): Related class name prefix
- **Related `CMapActionAirplane`** (sibling): Related class name prefix
- **Related `CMapActionGround`** (sibling): Related class name prefix
- **Related `CMapActionItem`** (sibling): Related class name prefix
- **Related `CMapActionMp3`** (sibling): Related class name prefix
- **Related `CMapActionState`** (sibling): Related class name prefix
- **Related `CMapActionWave`** (sibling): Related class name prefix
- **Related `CMapActionAttack`** (sibling): Related class name prefix
- **Related `CMapActionChageBGM`** (sibling): Related class name prefix
- **Related `CMapActionCreateCollidingObj`** (sibling): Related class name prefix
- **Related `CMapActionCreateEffectArea`** (sibling): Related class name prefix
- **Related `CMapActionMissileAttack`** (sibling): Related class name prefix
- **Related `CMapActionCreateScriptObj`** (sibling): Related class name prefix
- **Related `CMapActionDestroyBox`** (sibling): Related class name prefix
- **Related `CMapActionDropItem`** (sibling): Related class name prefix
- **Related `CMapActionEventMessage`** (sibling): Related class name prefix
- **Related `CMapActionMove`** (sibling): Related class name prefix
- **Related `CMapActionObjAnim`** (sibling): Related class name prefix
- **Related `CMapActionObjState`** (sibling): Related class name prefix
- **Related `CMapActionOrderScript`** (sibling): Related class name prefix
- **Related `CMapActionPattern`** (sibling): Related class name prefix
- **Related `CMapActionSay`** (sibling): Related class name prefix
- **Related `CMapActionSetGameArea`** (sibling): Related class name prefix
- **Related `CMapActionShowEffect`** (sibling): Related class name prefix
- **Related `CMapActionSpecialAttack`** (sibling): Related class name prefix
- **Related `CMapActionTeleport`** (sibling): Related class name prefix
- **Related `CMapActionTileControl`** (sibling): Related class name prefix
- **Related `CMapActionTriggerOption`** (sibling): Related class name prefix
- **Related `CMapActionTurn`** (sibling): Related class name prefix
- **Related `CMapActionWait`** (sibling): Related class name prefix
- **Related `CMapActionRabbitAppear`** (sibling): Related class name prefix
- **Related `CMapActionRabbitCreate`** (sibling): Related class name prefix
- **Related `CMapActionRabbitDisappear`** (sibling): Related class name prefix
- **Related `CMapActionRabbitSuicide`** (sibling): Related class name prefix
- **Related `CMapActionRabbitTransfer`** (sibling): Related class name prefix
- **Related `CMapActionRabbitWait`** (sibling): Related class name prefix
- **Related `CMapActionWrigglePattern`** (sibling): Related class name prefix
- **Related `CMapActionWriggleState`** (sibling): Related class name prefix
- **Related `CMapActionSquareDefault`** (sibling): Related class name prefix
- **Related `CMapActionSquareInit`** (sibling): Related class name prefix
