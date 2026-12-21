// Verified struct layouts & disassembly warnings from AnalizeVNClient/ca_unpacked.exe.i64 (IDA MCP)

// Common base for ALL 3 UI Bomber classes:
//   CGOAvatar (sub_58EC45 / sub_58E548; Godot: GOAvatar @ Client/sim/meta/avatar/go_avatar.gd)
//   +1288 (this[322]) : embedded CGOCharDecoratorSet (sub_5AA2F4; Godot: GOCharDecoratorSet)

// CGODisplayBomber (ctor sub_44ECDE, dtor sub_44ED1C):
//   +0..+1287   : CGOAvatar
//   +1288       : CGOCharDecoratorSet (this[322])
//   Draw (sub_44ED5A)     : shadow (sub_58DCBC) -> deco.DrawBack -> avatar.Draw -> deco.DrawFront
//   StepAnim (sub_44ED9A) : deco.StepAnim -> super.StepAnim

// CGONaviBomber (ctor sub_451FCE, dtor sub_45201E):
//   +0..+1287   : CGOAvatar
//   +1288       : CGOCharDecoratorSet (this[322])
//   +3212 (this[803]) : int step/slot index (init 0)
//   +3216 (this[804]) : int step width/multiplier (stride used in target_x = this[803]*this[804] + 18)
//   +3220             : uint8 flag (init 0; exact C++ name [UNKNOWN])

// CGOCAHeroDlgBomber (ctor sub_41DDFE, dtor sub_41DE82):
//   +0..+1287   : CGOAvatar
//   +1288       : CGOCharDecoratorSet (this[322])
//   +3212 (this[803]) : embedded CGOEmotionActor (sub_5AB9A5; stopped in ctor via sub_5AB892)
//   +3412 (this[853]) : int hero_dir / facing slot (init -2; getter sub_41E016)
//   +3416 (this[854]) : embedded chat balloon (sub_5AB2AF, offset (x + 20, y - 80))

// !!! CANH BAO HEX-RAYS POINTER ARITHMETIC TRONG sub_41DF68 (0x0041DF68) !!!
// Hex-Rays hien thi sai la (int)(this[853] + 3/4/5) do ep kieu con tro DWORD*!
// Disassembly goc (0x0041DFAC..0x0041DFC9) & Unicorn trace xac nhan:
//   action == 0 -> 0x18 = 24
//   action == 1 -> hero_dir + 0x0C = hero_dir + 12 (StopLeft..StopDown)
//   action == 2 -> hero_dir + 0x14 = hero_dir + 20 (WalkLeft..WalkDown)
//   action == 4 -> hero_dir + 0x10 = hero_dir + 16 (ThrowLeft..ThrowDown)
//   other       -> giu nguyen state hien tai
