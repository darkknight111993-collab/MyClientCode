// Verified struct layouts from AnalizeVNClient/ca_unpacked.exe.i64 (IDA MCP)

// CGameObject: 144 bytes (base class; Godot: Client/sim/game_object.gd -> GameObject)
//   +0x00 (this[0])   : vftable
//   +0x08 (this[2])   : secondary vftable (IEffectRegister)
//   +0x1C (this[7])   : is_valid (protected int via sub_414543 / vtable+12)
//
// CGameObject::StepAnim (sub_58DF45) return values:
//   < 0 : dang chay
//   0/1 : dung / khong hop le
//   2   : ANIM_FINISHED (ket thuc 1 chu ky animation)

// CGOEmotionActor: 200 bytes (extends CGameObject @ 0x005AB9A5)
//   +144 (this[36]) : char_id (int, wrapped via sub_4419FE/sub_413F32/sub_414543)
//   +156 (this[39]) : team_color (int, wrapped)
//   +168 (this[42]) : category (int, wrapped; 0..7 -> 'A'..'H')
//   +180 (this[45]) : anim_id (int, wrapped; 0..999 -> %03d)
//   +192 (this[48]) : repeat_count (int, init 0)
//   +196 (this[49]) : sound_handle (int, init -1)

// CGOBomber (offsets relevant to CGOEmotionActor):
//   +2104 (this[526])  : CGOShip (sub_58D4DA checks ship valid/mounted)
//   +2420 (this[605])  : embedded CGOEmotionActor
//   +9332 (this[2333]) : flag checked by sub_594D4A (non-zero blocks play_emotion; exact C++ name [UNKNOWN])

// CBomberAttr (global dword_E60844, stride 412 B per slot, 43 slots id=0..42; Godot: BomberAttr):
//   +36  : category_counts[2] (so luong nhan vat cat == 2 -> 6)
//   +108 : category_starts[1] (bat dau cat == 2 -> 10)
//   +400 + 412 * char_id : emotion_path ("Character/<Code>_Emotion")

// Global asset tables:
//   dword_E60948 : EmoTEObjectTable / ObjectTable lookup (sub_5C8694)
//   dword_E6083C : Sound manager (sub_675048 play, sub_67171F stop)
//   fx/Wave/Emotion*.ogg : am thanh di kem emote (KHONG nam trong emote/Wave/)
