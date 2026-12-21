#ifndef AI_CORE_FOUNDATION_TYPES_H
#define AI_CORE_FOUNDATION_TYPES_H

// ===== Verified .rdata constants (AnalizeVNClient/ca_unpacked.exe) =====
static const double dbl_C33EF8 = 33.33333206176758; // tick duration ms (30 fps float cast)
static const double dbl_C25DE0 = 40.0;              // tile width in pixels
static const float  flt_C10674 = 4294967296.0f;     // 2^32 x87 uint32 -> double bias

// ===== Action bitmask flags (IAIAbleObject / CAIPlayer::sub_7929E9) =====
#define ACTION_MASK_DIR        0x000F  // 1..4 -> direction (dir_bits - 1) in [0..3]
#define ACTION_FLAG_BOMB       0x0010  // place bomb (CAIGoalBomb)
#define ACTION_FLAG_VTABLE_116 0x0020  // secondary action / vtable+116
#define ACTION_FLAG_VTABLE_16  0x1000  // provocation / emote (CAIGoalProvocation)
#define ACTION_FLAG_LOCK       0x2000  // lock bit (CAIGoalMoveOneDir)

// ===== CAIGoal status enum (this[3], offset +0x0C) =====
// Verified by sub_7889D2 (==2), sub_7889DC (==3), sub_789CE3, sub_78B43B, sub_78EBF3, sub_79176A
enum EGoalStatus {
    GOAL_STATUS_INACTIVE  = 0,
    GOAL_STATUS_ACTIVE    = 1,
    GOAL_STATUS_FAILED    = 2,
    GOAL_STATUS_COMPLETED = 3,
};

// ===== CAIGoal type IDs (this[4], offset +0x10) =====
// Verified across all 15 constructors (ID 15 does not exist in binary)
enum EGoalType {
    GOAL_TYPE_NONE          = 0,
    GOAL_TYPE_THINK         = 1,
    GOAL_TYPE_FIGHT         = 2,
    GOAL_TYPE_GET_ITEM      = 3,
    GOAL_TYPE_BLOCK_BREAK   = 4,
    GOAL_TYPE_ESCAPE        = 5,
    GOAL_TYPE_SAVE          = 6,
    GOAL_TYPE_MOVE_ASIDE    = 7,
    GOAL_TYPE_PUSH_BLOCK    = 8,
    GOAL_TYPE_STUPID        = 9,
    GOAL_TYPE_AVOID_STALKER = 10,
    GOAL_TYPE_MOVE_ONE_DIR  = 11,
    GOAL_TYPE_MOVE          = 12,
    GOAL_TYPE_WAIT          = 13,
    GOAL_TYPE_BOMB          = 14,
    // 15 absent in ca_unpacked.exe
    GOAL_TYPE_PROVOCATION   = 16,
};

// ===== Verified vtable addresses for IAIAbleObject =====
// Pure base:            0x00C33AEC
// CGOBomber (+1524):    0x00C34834
// CGOAIBattleBomber:    0x00C60254 (subclasses 0x00C11914, 0x00C1C43C)
// CGOTutorialBomber:    0x00C613AC
// CGOAINpcBasicMon:     0x00C5B0B4 (+1400, this[350], ctor sub_75A420)
// CGOZzolmanAIMonster:  0x00C65EA4 (+1400, this[350], ctor sub_7BC0A4)

// ===== Struct field layouts (32-bit DWORD indices) =====
// CAIGoal (24 B):
//   this[0]  (+0x00): vftable*
//   this[1..2] (+0x04): owner / shared_ptr or metadata
//   this[3]  (+0x0C): int status (0=INACTIVE, 1=ACTIVE, 2=FAILED, 3=COMPLETED)
//   this[4]  (+0x10): int goal_id
//
// CAIGoalComposite (52 B):
//   this[6..10] (+0x18..+0x28): subgoals list/deque (this[10] = count)
//   this[12] (+0x30): bool/int continue_on_fail (0 -> abort & return FAILED on subgoal fail)
//
// CAIGoalWait (32 B) & CAIGoalProvocation (32 B):
//   this[6]  (+0x18): uint32 duration_ticks
//   this[7]  (+0x1C): uint32 start_tick (from sub_8F2ADB)
//
// CAIGoalMoveOneDir (56 B, extends CAIGoalComposite):
//   this[13] (+0x34): int move_dir (0..3)
//
// CAIGoalBomb (24 B, extends CAIGoal):
//   uses IGridBaseBombUseAbleObject (vt+132 limit, vt+136 active) + CGridMan::sub_79942D
//
// CAIBattleAbility (20 B):
//   std::map<int, Tuple3i(p0, p1, p2)> mapping ability ID 0..12
//   sub_7879FE() -> (-1, -1, -1)
//   sub_787A0C(p0, p1, p2) -> (p0, p1, p2)
//   sub_7883DA(level 0..6) -> populates abilities
//   sub_788816() -> inserts ability 12 = (1, -1, 800) for Event NPCs

// ===== IAIAbleObject 44-slot vtable offsets (+0..+172) =====
// +0   dtor                       +88  GetTicksPerTile() (sub_594E2C / sub_7578CE)
// +4   StartMove()                +92  GetFeetHitboxRect(out[4]) (sub_594B2D)
// +8   StopMove()                 +96  GetCenterPos(out[2]) (sub_594881/A7)
// +12  MoveDir(dir 0..3)          +100 GetGridPos(out[2])
// +16  DoProvocation()            +104 GetScreenDrawPos(out[2])
// +20  SyncMove()                 +108 GetWorldPos(out[2])
// +24  PlaceBomb(out_id*)         +112 HasEquippedActiveItem()
// +28  GetGridX() (sub_5A01B2)    +116 DoSecondaryAction()
// +32  GetGridY() (sub_5A01A0)    +120 UseSpecialItem(slot, attr)
// +36  GetBombPower()             +124 IsPendingEvent5()
// +40  GetPlayerId()              +128 IsItemPickupDisabled()
// +44  GetEquippedSlotItemCount() +132 IsInvincibleOrProtected(a2)
// +48  GetSpecialItemCount(attr*) +136 IsAlive() (sub_594876)
// +52  GetMaxSpeed()              +140 GetBomberAttrB8() (sub_599CAA / sub_757995)
// +56  GetCurrentSpeed(flag)      +144 IsState70NoMount580() (sub_599726 / sub_757998)
// +60  GetEquippedActiveItemType()+148 IsCannotMoveOrProvoke()
// +64  GetBubbleEscapeThreshold() +152 IsTrappedInBubble()
// +68  GetTrapTimeA()             +156 IsDeadOrDisabled()
// +72  GetTrapTimeB()             +160 GetAILevel() (0..6)
// +76  GetNpcId()                 +164 CheckItemPickup() (sub_59C2B2/5B12D8/758CD3)
// +80  GetInvulnRemainA()         +168 OnPushBlockTick() (nullsub_291 / sub_758E88)
// +84  GetInvulnRemainB()         +172 CanPickItem(id*) (sub_41E602 / sub_757F48)

#endif
