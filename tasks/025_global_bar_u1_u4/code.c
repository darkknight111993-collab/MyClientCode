// Extracted from ca_part1.c for task 025_global_bar_u1_u4
// Annotated with exact register/offset facts verified from AnalizeVNClient/ca_unpacked.exe.i64

//----- (0x004AD1C5) sub_4AD1C5 -----
// @asm: ecx+0x20E8 -> index 9 (Back)
int __stdcall sub_4AD1C5(int a1)
{
  return sub_A7195B(a1);
}

//----- (0x004AD1D4) sub_4AD1D4 -----
// @asm: ecx+0x00D8 -> index 0 (Shop)
int __stdcall sub_4AD1D4(int a1)
{
  return sub_A7195B(a1);
}

//----- (0x004AD1E3) sub_4AD1E3 -----
// @asm: ecx+0x0468 -> index 1 (MyItem)
int __stdcall sub_4AD1E3(int a1)
{
  return sub_A7195B(a1);
}

//----- (0x004AD1F2) sub_4AD1F2 -----
// @asm: ecx+0x07F8 -> index 2 (MyInfo)
int __stdcall sub_4AD1F2(int a1)
{
  return sub_A7195B(a1);
}

//----- (0x004AD201) sub_4AD201 -----
// @asm: ecx+0x0F18 -> index 4 (MyQuest)
int __stdcall sub_4AD201(int a1)
{
  return sub_A7195B(a1);
}

//----- (0x004AD210) sub_4AD210 -----
// @asm: ecx+0x1638 -> index 6 (Messenger)
int __stdcall sub_4AD210(int a1)
{
  return sub_A7195B(a1);
}

//----- (0x004AD21F) sub_4AD21F -----
// @asm: ecx+0x0B88 -> index 3 (MyGuild)
int __stdcall sub_4AD21F(int a1)
{
  return sub_A7195B(a1);
}

//----- (0x004AD22E) sub_4AD22E -----
// @asm: ecx+0x1D58 -> index 8 (Help/guide)
int __stdcall sub_4AD22E(int a1)
{
  return sub_A7195B(a1);
}

//----- (0x004AD455) sub_4AD455 -----
// @asm: ecx+0x12A8 -> index 5 (UserMarket); skip enable if sub_40176C(7), always disable if sub_8DAF28()
int __stdcall sub_4AD455(int a1)
{
  int result; // eax

  if ( !sub_40176C() )
    sub_A7195B(a1);
  result = sub_8DAF28();
  if ( result )
    return sub_A7195B(0);
  return result;
}

//----- (0x005DE0B4) sub_5DE0B4 -----
// @asm: ecx+0x32E4 (this[3257], slot #18, never created -> sub_A70CC3()==0)
int __thiscall sub_5DE0B4(char *this, int a2)
{
  int result; // eax

  result = sub_A70CC3(this + 13028);
  if ( result )
    return sub_A71989(a2);
  return result;
}

//----- (0x005DF2DC) sub_5DF2DC -----
// @asm: this+0xA4B8 (this[10542]) = arg1 (v5 = 43 in VN)
char __thiscall sub_5DF2DC(_DWORD *this, int a2)
{
  char result; // al

  result = sub_40176C();
  if ( !result )
  {
    result = a2;
    this[10542] = a2;
  }
  return result;
}

//----- (0x005DF7C6) sub_5DF7C6 -----
// @asm: esi = ecx+0x301C (this[3079] = 6029 BigEvent); show iff stage==11 && dword_E61024!=0 && sub_6547E0(dword_E61024, sub_8DAAD5())!=-1
int sub_5DF7C6()
{
  int result; // eax
  int v1; // eax

  sub_A71989(0);
  result = sub_8F8893(dword_E60838);
  if ( result == 11 && dword_E61024 )
  {
    v1 = sub_8DAAD5();
    result = sub_6547E0(v1);
    if ( result != -1 )
      return sub_A71989(1);
  }
  return result;
}

//----- (0x005DF810) sub_5DF810 -----
// @asm: calls sub_5DE0B4(0); if stage==11 && sub_8E7DA1(dword_E60884) calls sub_5DE0B4(1)
int __thiscall sub_5DF810(char *this)
{
  int result; // eax

  sub_5DE0B4(this, 0);
  result = sub_8F8893(dword_E60838);
  if ( result == 11 )
  {
    result = sub_8E7DA1(dword_E60884);
    if ( (_BYTE)result )
      return sub_5DE0B4(this, 1);
  }
  return result;
}

//----- (0x005E0AAD) nullsub_1289 -----
// @asm: retn 4 (stripped creator for slot #12 this[2189] @ +0x2234)
void __stdcall nullsub_1289(int a1)
{
  ;
}

//----- (0x005E1C29) sub_5E1C29 -----
// @asm: returns var_30 in eax -> 43 (0x2B) in VN (sub_40176C(7)==0) or when ch130!=0; 0 when sub_40176C(7)!=0 && !ch130
int __thiscall sub_5E1C29(_DWORD *this, _DWORD *a2)
{
  int *v3; // esi
  unsigned int v4; // eax
  int v5; // edx
  unsigned int v6; // eax
  int v7; // edx
  _DWORD *v8; // eax
  _DWORD *v9; // eax
  unsigned int v10; // eax
  int v11; // edx
  unsigned int v12; // eax
  int v13; // edx
  _DWORD *v14; // eax
  _DWORD *v15; // eax
  unsigned int v16; // eax
  int v17; // edx
  unsigned int v18; // eax
  int v19; // edx
  _DWORD *v20; // eax
  _DWORD *v21; // eax
  unsigned int v22; // eax
  int v23; // edx
  unsigned int v24; // eax
  int v25; // edx
  _DWORD *v26; // eax
  _DWORD *v27; // eax
  _DWORD *v28; // eax
  unsigned int v29; // eax
  int v30; // edx
  unsigned int v31; // eax
  int v32; // edx
  _DWORD *v33; // eax
  _DWORD *v34; // eax
  unsigned int v35; // eax
  int v36; // edx
  unsigned int v37; // eax
  int v38; // edx
  _DWORD *v39; // edi
  _DWORD *v40; // eax
  _DWORD *v41; // ecx
  _DWORD *v42; // eax
  _DWORD *v43; // ecx
  char v44; // al
  int v45; // edx
  int v46; // ecx
  _DWORD *v48; // [esp+E4h] [ebp-34h]
  _DWORD *v49; // [esp+E4h] [ebp-34h]
  _DWORD *v50; // [esp+E4h] [ebp-34h]
  _DWORD *v51; // [esp+E4h] [ebp-34h]
  _DWORD *v52; // [esp+E8h] [ebp-30h]
  int v53; // [esp+E8h] [ebp-30h]
  int v54[10]; // [esp+ECh] [ebp-2Ch] BYREF
  int v55; // [esp+114h] [ebp-4h]

  v3 = a2 + 9;
  sub_415D94(a2 + 9);
  a2[30] = a2[30] & 0xFFFFFFCF | 0x20;
  a2[32] = 6000;
  a2[29] = this;
  a2[25] = 17;
  a2[26] = 6;
  a2[27] = 0x10000000;
  a2[28] = 0x10000000;
  v4 = sub_9DB6D0(aGlobaluiBtmenu);
  sub_401555(a2 + 16, v5, (unsigned int)aGlobaluiBtmenu, v4);
  v6 = sub_9DB6D0(aMenuButton);
  sub_401555(a2 + 9, v7, (unsigned int)aMenuButton, v6);
  (*(void (__thiscall **)(_DWORD *, _DWORD *))(this[3793] + 140))(this + 3793, a2 + 9);
  sub_4015E9(v54, (unsigned int)aMenu);
  v55 = 0;
  v8 = (_DWORD *)sub_98DB56(v54);
  if ( v8[5] >= 0x10u )
    v8 = (_DWORD *)*v8;
  v52 = v8;
  v9 = a2 + 2;
  if ( a2[7] >= 0x10u )
    v9 = (_DWORD *)*v9;
  (*(void (__thiscall **)(_DWORD *, _DWORD *, _DWORD *, int, _DWORD, _DWORD, _DWORD, _DWORD, _DWORD, int, int))(this[3793] + 144))(
    this + 3793,
    v9,
    v52,
    30,
    0,
    *a2,
    a2[1],
    0,
    0,
    1,
    2);
  v55 = -1;
  sub_40121B(v54, 1, 0);
  sub_A7A1A0(23);
  sub_415D94(v3);
  a2[30] = a2[30] & 0xFFFFFFCF | 0x20;
  a2[32] = 6001;
  a2[29] = this;
  a2[25] = 101;
  a2[26] = 6;
  a2[27] = 0x10000000;
  a2[28] = 0x10000000;
  v10 = sub_9DB6D0(aGlobaluiBtback);
  sub_401555(a2 + 16, v11, (unsigned int)aGlobaluiBtback, v10);
  v12 = sub_9DB6D0(aBackButton);
  sub_401555(v3, v13, (unsigned int)aBackButton, v12);
  (*(void (__thiscall **)(_DWORD *, int *))(this[53] + 140))(this + 53, v3);
  sub_4015E9(v54, (unsigned int)aBackbutton);
  v55 = 1;
  v14 = (_DWORD *)sub_98DB56(v54);
  if ( v14[5] >= 0x10u )
    v14 = (_DWORD *)*v14;
  v48 = v14;
  v15 = a2 + 2;
  if ( a2[7] >= 0x10u )
    v15 = (_DWORD *)*v15;
  (*(void (__thiscall **)(_DWORD *, _DWORD *, _DWORD *, int, _DWORD, _DWORD, _DWORD, _DWORD, _DWORD, int, int))(this[53] + 144))(
    this + 53,
    v15,
    v48,
    30,
    0,
    *a2,
    a2[1],
    0,
    0,
    1,
    2);
  v55 = -1;
  sub_40121B(v54, 1, 0);
  sub_415D94(v3);
  a2[30] = a2[30] & 0xFFFFFFCF | 0x20;
  a2[32] = 6002;
  a2[29] = this;
  a2[25] = 144;
  a2[26] = 6;
  a2[27] = 0x10000000;
  a2[28] = 0x10000000;
  v16 = sub_9DB6D0(aGlobaluiBtshop);
  sub_401555(a2 + 16, v17, (unsigned int)aGlobaluiBtshop, v16);
  v18 = sub_9DB6D0(aShopButton);
  sub_401555(v3, v19, (unsigned int)aShopButton, v18);
  (*(void (__thiscall **)(_DWORD *, int *))(this[587] + 140))(this + 587, v3);
  sub_4015E9(v54, (unsigned int)aGotoshop);
  v55 = 2;
  v20 = (_DWORD *)sub_98DB56(v54);
  if ( v20[5] >= 0x10u )
    v20 = (_DWORD *)*v20;
  v49 = v20;
  v21 = a2 + 2;
  if ( a2[7] >= 0x10u )
    v21 = (_DWORD *)*v21;
  (*(void (__thiscall **)(_DWORD *, _DWORD *, _DWORD *, int, _DWORD, _DWORD, _DWORD, _DWORD, _DWORD, int, int))(this[587] + 144))(
    this + 587,
    v21,
    v49,
    30,
    0,
    *a2,
    a2[1],
    0,
    0,
    1,
    2);
  v55 = -1;
  sub_40121B(v54, 1, 0);
  if ( sub_99AEE3(dword_E60880) == 2 )
    sub_A7A1A0(23);
  v53 = 0;
  if ( !sub_40176C() && sub_40176C() )
  {
    if ( sub_8DAD22() )
    {
      sub_415D94(v3);
      a2[30] = a2[30] & 0xFFFFFFCF | 0x20;
      a2[32] = 6004;
      a2[29] = this;
      a2[25] = 222;
      a2[26] = 6;
      a2[27] = 0x10000000;
      a2[28] = 0x10000000;
      v22 = sub_9DB6D0(aGlobaluiBtlobb);
      sub_401555(a2 + 16, v23, (unsigned int)aGlobaluiBtlobb, v22);
      v24 = sub_9DB6D0(aLobbyButton);
      sub_401555(v3, v25, (unsigned int)aLobbyButton, v24);
      (*(void (__thiscall **)(_DWORD *, int *))(this[409] + 140))(this + 409, v3);
      sub_4015E9(v54, (unsigned int)aLobbybutton);
      v55 = 3;
      v26 = (_DWORD *)sub_98DB56(v54);
      if ( v26[5] >= 0x10u )
        v26 = (_DWORD *)*v26;
      v50 = v26;
      v27 = a2 + 2;
      if ( a2[7] >= 0x10u )
        v27 = (_DWORD *)*v27;
      (*(void (__thiscall **)(_DWORD *, _DWORD *, _DWORD *, int, _DWORD, _DWORD, _DWORD, _DWORD, _DWORD, int, int))(this[409] + 144))(
        this + 409,
        v27,
        v50,
        30,
        0,
        *a2,
        a2[1],
        0,
        0,
        1,
        2);
      v55 = -1;
      sub_40121B(v54, 1, 0);
      v28 = this + 409;
    }
    else
    {
      sub_415D94(v3);
      a2[30] = a2[30] & 0xFFFFFFCF | 0x20;
      a2[32] = 6003;
      a2[29] = this;
      a2[25] = 222;
      a2[26] = 6;
      a2[27] = 0x10000000;
      a2[28] = 0x10000000;
      v29 = sub_9DB6D0(aGlobaluiBtsqua);
      sub_401555(a2 + 16, v30, (unsigned int)aGlobaluiBtsqua, v29);
      v31 = sub_9DB6D0(aSquareButton);
      sub_401555(v3, v32, (unsigned int)aSquareButton, v31);
      (*(void (__thiscall **)(_DWORD *, int *))(this[231] + 140))(this + 231, v3);
      sub_4015E9(v54, (unsigned int)aSquarebutton);
      v55 = 4;
      v33 = (_DWORD *)sub_98DB56(v54);
      if ( v33[5] >= 0x10u )
        v33 = (_DWORD *)*v33;
      v51 = v33;
      v34 = a2 + 2;
      if ( a2[7] >= 0x10u )
        v34 = (_DWORD *)*v34;
      (*(void (__thiscall **)(_DWORD *, _DWORD *, _DWORD *, int, _DWORD, _DWORD, _DWORD, _DWORD, _DWORD, int, int))(this[231] + 144))(
        this + 231,
        v34,
        v51,
        30,
        0,
        *a2,
        a2[1],
        0,
        0,
        1,
        2);
      v55 = -1;
      sub_40121B(v54, 1, 0);
      v28 = this + 231;
    }
    this[3792] = v28;
    v53 = sub_8DAF28() != 0 ? 0 : 84;
  }
  sub_415D94(v3);
  a2[30] = a2[30] & 0xFFFFFFCF | 0x20;
  a2[32] = 6005;
  a2[29] = this;
  a2[25] = v53 + 212;
  a2[26] = 6;
  a2[27] = 0x10000000;
  a2[28] = 0x10000000;
  v35 = sub_9DB6D0(aGlobaluiBtuser);
  sub_401555(a2 + 16, v36, (unsigned int)aGlobaluiBtuser, v35);
  v37 = sub_9DB6D0(aUsermarketButt);
  sub_401555(v3, v38, (unsigned int)aUsermarketButt, v37);
  v39 = this + 1655;
  (*(void (__thiscall **)(_DWORD *, int *))(*v39 + 140))(v39, v3);
  if ( sub_8DAF28() )
  {
    sub_4015E9(v54, (unsigned int)aUsermarketcomi);
    v55 = 5;
    v40 = (_DWORD *)sub_98DB56(v54);
    if ( v40[5] >= 0x10u )
      v40 = (_DWORD *)*v40;
    v41 = a2 + 2;
    if ( a2[7] >= 0x10u )
      v41 = (_DWORD *)*v41;
    (*(void (__thiscall **)(_DWORD *, _DWORD *, _DWORD *, int, _DWORD, _DWORD, _DWORD, _DWORD, _DWORD, int, int))(*v39 + 144))(
      v39,
      v41,
      v40,
      30,
      0,
      *a2,
      a2[1],
      0,
      0,
      1,
      2);
    v55 = -1;
    sub_40121B(v54, 1, 0);
    sub_A7195B(0);
  }
  else
  {
    sub_4015E9(v54, (unsigned int)aUsermarket);
    v55 = 6;
    v42 = (_DWORD *)sub_98DB56(v54);
    if ( v42[5] >= 0x10u )
      v42 = (_DWORD *)*v42;
    v43 = a2 + 2;
    if ( a2[7] >= 0x10u )
      v43 = (_DWORD *)*v43;
    (*(void (__thiscall **)(_DWORD *, _DWORD *, _DWORD *, int, _DWORD, _DWORD, _DWORD, _DWORD, _DWORD, int, int))(*v39 + 144))(
      v39,
      v43,
      v42,
      30,
      0,
      *a2,
      a2[1],
      0,
      0,
      1,
      2);
    v55 = -1;
    sub_40121B(v54, 1, 0);
  }
  v44 = sub_40176C();
  v46 = 7;
  if ( v44 && !sub_8DAF28() )
    sub_A71989(0);
  return sub_9DB5CB(v46, v45);
}

//----- (0x005E2588) sub_5E2588 -----
// @asm: 6006 CouponShop at (arg2 + 0xDB, 6) = (v5 + 219, 6)
int __thiscall sub_5E2588(_DWORD *this, _DWORD *a2, int a3)
{
  char v4; // al
  int v5; // edx
  int v6; // ecx
  int *v7; // esi
  int v8; // eax
  unsigned int v9; // eax
  int v10; // edx
  unsigned int v11; // eax
  int v12; // edx
  _DWORD *v13; // eax
  _DWORD *v14; // edx
  int v16[10]; // [esp+40h] [ebp-2Ch] BYREF
  int v17; // [esp+68h] [ebp-4h]

  v4 = sub_40176C();
  v6 = 80;
  if ( !v4 )
  {
    v7 = a2 + 9;
    v8 = sub_8F8893(dword_E60838);
    if ( v8 >= 11
      && (v8 <= 12 || v8 == 14 || (unsigned int)(v8 - 19) <= 3)
      && sub_8E7565(dword_E60884)
      && (sub_40176C() || !sub_8DAD87() && !sub_8DAD95())
      && !sub_8DADA3()
      && !sub_8DAF28() )
    {
      sub_415D94(v7);
      a2[30] = a2[30] & 0xFFFFFFCF | 0x20;
      a2[32] = 6006;
      a2[29] = this;
      a2[25] = a3 + 219;
      a2[26] = 6;
      a2[27] = 0x10000000;
      a2[28] = 0x10000000;
      v9 = sub_9DB6D0(aGlobaluiBtcoup);
      sub_401555(a2 + 16, v10, (unsigned int)aGlobaluiBtcoup, v9);
      v11 = sub_9DB6D0(aGcouponshopBut);
      sub_401555(v7, v12, (unsigned int)aGcouponshopBut, v11);
      (*(void (__thiscall **)(_DWORD *, int *))(this[1833] + 140))(this + 1833, v7);
      sub_4015E9(v16, (unsigned int)aGcouponshop);
      v17 = 0;
      v13 = (_DWORD *)sub_98DB56(v16);
      if ( v13[5] >= 0x10u )
        v13 = (_DWORD *)*v13;
      if ( a2[7] < 0x10u )
        v14 = a2 + 2;
      else
        v14 = (_DWORD *)a2[2];
      (*(void (__thiscall **)(_DWORD *, _DWORD *, _DWORD *, int, _DWORD, _DWORD, _DWORD, _DWORD, _DWORD, int, int))(this[1833] + 144))(
        this + 1833,
        v14,
        v13,
        30,
        0,
        *a2,
        a2[1],
        0,
        0,
        1,
        2);
      v17 = -1;
      sub_40121B(v16, 1, 0);
      nullsub_29((int)(this + 1833));
    }
  }
  return sub_9DB5CB(v6, v5);
}

//----- (0x005E2717) nullsub_1290 -----
// @asm: retn 8 (stripped creator for slot #18 this[3257] @ +0x32E4)
void __stdcall nullsub_1290(int a1, int a2)
{
  ;
}

//----- (0x005E271A) sub_5E271A -----
// @asm: 6029 BigEvent at (arg2 + 0xD4, 3) = (v5 + 212, 3), anim Lobby/BigEventGlobalBar_bt_ani
void __thiscall sub_5E271A(_DWORD *this, int *a2, int a3)
{
  unsigned int v4; // eax
  int v5; // edx
  unsigned int v6; // eax
  int v7; // edx

  sub_415D94(a2 + 9);
  a2[30] = a2[30] & 0xFFFFFFCF | 0x20;
  a2[32] = 6029;
  a2[29] = (int)this;
  a2[25] = a3 + 212;
  a2[26] = 3;
  a2[27] = 0x10000000;
  a2[28] = 0x10000000;
  v4 = sub_9DB6D0(aLobbyBigeventg);
  sub_401555(a2 + 16, v5, (unsigned int)aLobbyBigeventg, v4);
  v6 = sub_9DB6D0(aBigeventButton);
  sub_401555(a2 + 9, v7, (unsigned int)aBigeventButton, v6);
  (*(void (__thiscall **)(_DWORD *, int *))(this[3079] + 140))(this + 3079, a2 + 9);
  sub_5DDFBC((int)this);
  sub_A71989(0);
  nullsub_29((int)(this + 3079));
}

//----- (0x005E27BD) sub_5E27BD -----
// @asm: 6023 IamBoss at (arg2 + 0xD4, 0) = (v5 + 212, 0), anim Lobby/ItemIamBossAni
void __thiscall sub_5E27BD(_DWORD *this, int *a2, int a3)
{
  unsigned int v4; // eax
  int v5; // edx
  unsigned int v6; // eax
  int v7; // edx

  if ( !sub_40176C() )
  {
    sub_415D94(a2 + 9);
    a2[30] = a2[30] & 0xFFFFFFCF | 0x20;
    a2[32] = 6023;
    a2[29] = (int)this;
    a2[26] = 0;
    a2[25] = a3 + 212;
    a2[27] = 0x10000000;
    a2[28] = 0x10000000;
    v4 = sub_9DB6D0(aIambossIamboss);
    sub_401555(a2 + 16, v5, (unsigned int)aIambossIamboss, v4);
    v6 = sub_9DB6D0(aIambossButton);
    sub_401555(a2 + 9, v7, (unsigned int)aIambossButton, v6);
    (*(void (__thiscall **)(_DWORD *, int *))(this[4861] + 140))(this + 4861, a2 + 9);
    (*(void (__thiscall **)(_DWORD *, char *, int))(this[10278] + 20))(this + 10278, aLobbyItemiambo, -1);
    (*(void (__thiscall **)(_DWORD *, _DWORD))(this[10278] + 12))(this + 10278, 0);
    sub_A71989(0);
    nullsub_29((int)(this + 4861));
  }
}

//----- (0x005E294A) sub_5E294A -----
// @asm: 6033 LevelBar at (arg2 + 0xD4, 3) = (v5 + 212, 3), anim lobby/levelupupup
void __thiscall sub_5E294A(_DWORD *this, int *a2, int a3)
{
  unsigned int v4; // eax
  int v5; // edx
  unsigned int v6; // eax
  int v7; // edx

  sub_415D94(a2 + 9);
  a2[30] = a2[30] & 0xFFFFFFCF | 0x20;
  a2[32] = 6033;
  a2[29] = (int)this;
  a2[25] = a3 + 212;
  a2[26] = 3;
  a2[27] = 0x10000000;
  a2[28] = 0x10000000;
  v4 = sub_9DB6D0(aGlobaluiLevelg);
  sub_401555(a2 + 16, v5, (unsigned int)aGlobaluiLevelg, v4);
  v6 = sub_9DB6D0(aCaheroButton);
  sub_401555(a2 + 9, v7, (unsigned int)aCaheroButton, v6);
  (*(void (__thiscall **)(_DWORD *, int *))(this[5217] + 140))(this + 5217, a2 + 9);
  (*(void (__thiscall **)(_DWORD *, char *, int))(this[10458] + 20))(this + 10458, aLobbyLevelupup, -1);
  (*(void (__thiscall **)(_DWORD *, _DWORD))(this[10458] + 12))(this + 10458, 0);
  sub_A71989(0);
  nullsub_29((int)(this + 4861));
}

//----- (0x005E2A19) sub_5E2A19 -----
// @asm: 6034 CAPointBar at (arg2 + 0xD4, 3) = (v5 + 212, 3), anim lobby/CAPointGlobalAni
void __thiscall sub_5E2A19(_DWORD *this, int *a2, int a3)
{
  unsigned int v4; // eax
  int v5; // edx
  unsigned int v6; // eax
  int v7; // edx

  sub_415D94(a2 + 9);
  a2[30] = a2[30] & 0xFFFFFFCF | 0x20;
  a2[32] = 6034;
  a2[29] = (int)this;
  a2[25] = a3 + 212;
  a2[26] = 3;
  a2[27] = 0x10000000;
  a2[28] = 0x10000000;
  v4 = sub_9DB6D0(aGlobaluiCapoin);
  sub_401555(a2 + 16, v5, (unsigned int)aGlobaluiCapoin, v4);
  v6 = sub_9DB6D0(aCaheroButton);
  sub_401555(a2 + 9, v7, (unsigned int)aCaheroButton, v6);
  (*(void (__thiscall **)(_DWORD *, int *))(this[5395] + 140))(this + 5395, a2 + 9);
  (*(void (__thiscall **)(_DWORD *, char *, int))(this[10494] + 20))(this + 10494, aLobbyCapointgl, -1);
  (*(void (__thiscall **)(_DWORD *, _DWORD))(this[10494] + 12))(this + 10494, 0);
  sub_A71989(0);
  nullsub_29((int)(this + 4861));
}

//----- (0x005E2AE8) sub_5E2AE8 -----
// @asm: 6017 BtMagic at (arg2 + 0xD8, 6) = (v5 + 216, 6); 6018 BtMagicMarket at (arg2 + 0x118, 6) = (v5 + 280, 6)
int __thiscall sub_5E2AE8(_DWORD *this, _DWORD *a2, int a3)
{
  char v4; // al
  int v5; // edx
  int v6; // ecx
  unsigned int v7; // eax
  int v8; // edx
  unsigned int v9; // eax
  int v10; // edx
  _DWORD *v11; // eax
  _DWORD *v12; // eax
  unsigned int v13; // eax
  int v14; // edx
  unsigned int v15; // eax
  int v16; // edx
  _DWORD *v17; // eax
  _DWORD *v18; // ecx
  _DWORD *v20; // [esp+60h] [ebp-34h]
  int v21[10]; // [esp+68h] [ebp-2Ch] BYREF
  int v22; // [esp+90h] [ebp-4h]

  v4 = sub_40176C();
  v6 = 60;
  if ( !v4 )
  {
    sub_415D94(a2 + 9);
    a2[30] = a2[30] & 0xFFFFFFCF | 0x20;
    a2[32] = 6017;
    a2[29] = this;
    a2[25] = a3 + 216;
    a2[26] = 6;
    a2[27] = 0x10000000;
    a2[28] = 0x10000000;
    v7 = sub_9DB6D0(aGlobaluiBtmagi);
    sub_401555(a2 + 16, v8, (unsigned int)aGlobaluiBtmagi, v7);
    v9 = sub_9DB6D0(aMagicBoxButton);
    sub_401555(a2 + 9, v10, (unsigned int)aMagicBoxButton, v9);
    (*(void (__thiscall **)(_DWORD *, _DWORD *))(this[2367] + 140))(this + 2367, a2 + 9);
    sub_4015E9(v21, (unsigned int)aMagicboxButton);
    v22 = 0;
    v11 = (_DWORD *)sub_98DB56(v21);
    if ( v11[5] >= 0x10u )
      v11 = (_DWORD *)*v11;
    v20 = v11;
    v12 = a2 + 2;
    if ( a2[7] >= 0x10u )
      v12 = (_DWORD *)*v12;
    (*(void (__thiscall **)(_DWORD *, _DWORD *, _DWORD *, int, _DWORD, _DWORD, _DWORD, _DWORD, _DWORD, int, int))(this[2367] + 144))(
      this + 2367,
      v12,
      v20,
      30,
      0,
      *a2,
      a2[1],
      0,
      0,
      1,
      2);
    v22 = -1;
    sub_40121B(v21, 1, 0);
    sub_A7A1A0(23);
    nullsub_29((int)(this + 2367));
    sub_415D94(a2 + 9);
    a2[30] = a2[30] & 0xFFFFFFCF | 0x20;
    a2[32] = 6018;
    a2[29] = this;
    a2[25] = a3 + 280;
    a2[26] = 6;
    a2[27] = 0x10000000;
    a2[28] = 0x10000000;
    v13 = sub_9DB6D0(aGlobaluiBtmagi_0);
    sub_401555(a2 + 16, v14, (unsigned int)aGlobaluiBtmagi_0, v13);
    v15 = sub_9DB6D0(aMagicBookMarke);
    sub_401555(a2 + 9, v16, (unsigned int)aMagicBookMarke, v15);
    (*(void (__thiscall **)(_DWORD *, _DWORD *))(this[2545] + 140))(this + 2545, a2 + 9);
    sub_4015E9(v21, (unsigned int)aMagicboxMarket);
    v22 = 1;
    v17 = (_DWORD *)sub_98DB56(v21);
    if ( v17[5] >= 0x10u )
      v17 = (_DWORD *)*v17;
    v18 = a2 + 2;
    if ( a2[7] >= 0x10u )
      v18 = (_DWORD *)*v18;
    (*(void (__thiscall **)(_DWORD *, _DWORD *, _DWORD *, int, _DWORD, _DWORD, _DWORD, _DWORD, _DWORD, int, int))(this[2545] + 144))(
      this + 2545,
      v18,
      v17,
      30,
      0,
      *a2,
      a2[1],
      0,
      0,
      1,
      2);
    v22 = -1;
    sub_40121B(v21, 1, 0);
    sub_A7A1A0(23);
    nullsub_29((int)(this + 2545));
  }
  return sub_9DB5CB(v6, v5);
}

//----- (0x005E2D04) sub_5E2D04 -----
// @asm: 6019 PlantTree at (arg2 + 0xD4, 4) = (v5 + 212, 4), anim Etc/PlantTreeAni
void __thiscall sub_5E2D04(_DWORD *this, int *a2, int a3)
{
  unsigned int v4; // eax
  int v5; // edx
  unsigned int v6; // eax
  int v7; // edx

  if ( !sub_40176C() )
  {
    sub_415D94(a2 + 9);
    a2[30] = a2[30] & 0xFFFFFFCF | 0x20;
    a2[32] = 6019;
    a2[29] = (int)this;
    a2[25] = a3 + 212;
    a2[26] = 4;
    a2[27] = 0x10000000;
    a2[28] = 0x10000000;
    v4 = sub_9DB6D0(aGlobaluiBtplan);
    sub_401555(a2 + 16, v5, (unsigned int)aGlobaluiBtplan, v4);
    v6 = sub_9DB6D0(aPlanttreeButto);
    sub_401555(a2 + 9, v7, (unsigned int)aPlanttreeButto, v6);
    (*(void (__thiscall **)(_DWORD *, int *))(this[2723] + 140))(this + 2723, a2 + 9);
    sub_A71989(0);
    (*(void (__thiscall **)(_DWORD *, char *, int))(this[10133] + 20))(this + 10133, aEtcPlanttreean, -1);
    nullsub_29((int)(this + 2723));
  }
}

//----- (0x005E3BD9) sub_5E3BD9 -----
// @asm: 0x0EBC=6010, 0x24FC=6017, 0x27C4=6018, 0x40D4=6022, 0x4BF4=6023, 0x4664=6028, 0x0BF4=PromoBox, 0x9D34=PromoAnim, 0x1F6C=6016, 0x9DC4=TournamentAnim, 0x2234=dead slot#12, 0x3B40=BtSquare/BtLobby, sub_5DE04F=6013, sub_4AD22E=Menu[8] guide
void __thiscall sub_5E3BD9(int this, int a2)
{
  int v3; // eax
  int v4; // ebx
  int v5; // eax
  unsigned int v6; // eax
  int v7; // ecx
  int v8; // [esp-8h] [ebp-18h]
  int v9; // [esp-8h] [ebp-18h]
  int v10; // [esp+8h] [ebp-8h]
  int v11; // [esp+Ch] [ebp-4h]

  sub_A71989(a2);
  v10 = sub_8F8893(dword_E60838);
  if ( !sub_40176C() || !sub_40176C() )
    sub_5DF43F(this);
  if ( !sub_40176C() )
  {
    sub_A71989(0);
    v3 = sub_8E753E(dword_E60884);
    if ( (unsigned __int8)sub_9D48CD(v3) )
    {
      if ( sub_8F8893(dword_E60838) == 10 || sub_8F8893(dword_E60838) == 17 || sub_8F8893(dword_E60838) == 12 )
        sub_A7128D(1);
      else
        sub_A71989(1);
    }
  }
  if ( !sub_40176C() )
  {
    v4 = 1;
    v11 = 1;
    if ( sub_8DAD87() || sub_8DAD95() || sub_8DAD22() || sub_8DADA3() )
    {
      v11 = 0;
      v4 = 0;
    }
    switch ( v10 )
    {
      case 11:
        goto LABEL_24;
      case 14:
        if ( *(_DWORD *)(dword_E63FD0 + 40) == 11 )
        {
LABEL_24:
          if ( !sub_9955BB(dword_E61030) )
          {
            v11 = 0;
            v4 = 0;
          }
          sub_A71989(v11);
          sub_A71989(v4);
          if ( v11 )
          {
            sub_A71989(0);
            sub_A71989(0);
            sub_A71989(0);
          }
          goto LABEL_28;
        }
        break;
      case 21:
LABEL_23:
        v4 = 0;
        goto LABEL_24;
    }
    v11 = 0;
    goto LABEL_23;
  }
LABEL_28:
  if ( !sub_40176C() )
  {
    if ( !sub_A70C95(this + 10180) && ((v5 = sub_8F8893(dword_E60838), v5 == 11) || v5 == 14 || v5 > 18 && v5 <= 21) )
    {
      v8 = sub_8E7565(dword_E60884);
      sub_5DF961((char *)this, v8);
    }
    else
    {
      sub_5DF961((char *)this, 0);
    }
  }
  if ( !sub_40176C() )
  {
    if ( (sub_8DAD87() || sub_8DAD95()) && sub_8F8893(dword_E60838) != 10 )
    {
      sub_A71989(0);
      (*(void (__thiscall **)(int, _DWORD))(*(_DWORD *)(this + 40244) + 12))(this + 40244, 0);
      if ( !sub_40176C() )
        sub_5DF961((char *)this, 0);
      if ( sub_8DAD87() )
        sub_A71989(1);
      (*(void (__thiscall **)(int, int))(*(_DWORD *)(this + 40388) + 12))(this + 40388, 1);
    }
    else
    {
      sub_A71989(0);
      (*(void (__thiscall **)(int, _DWORD))(*(_DWORD *)(this + 40388) + 12))(this + 40388, 0);
    }
  }
  if ( sub_8F8893(dword_E60838) == 14 )
  {
    sub_5DE026((_DWORD *)this, 0);
    goto LABEL_53;
  }
  if ( sub_8F8893(dword_E60838) == 10 )
  {
    sub_5DE026((_DWORD *)this, 0);
    sub_5DF8BA((_DWORD *)this, 0);
LABEL_52:
    sub_5DF916((_DWORD *)this, 0);
    goto LABEL_53;
  }
  if ( sub_8F8893(dword_E60838) == 19 || sub_8F8893(dword_E60838) == 21 )
    goto LABEL_52;
LABEL_53:
  if ( !sub_40176C() )
  {
    if ( sub_8F8893(dword_E60838) == 20 )
    {
      sub_5DDFFE((_DWORD *)this, 1);
    }
    else if ( sub_8F8893(dword_E60838) == 11 && (v6 = sub_9995C2(dword_E60784), v6 <= 0x3FF) )
    {
      v9 = sub_99433A(v6);
      sub_5DDFFE((_DWORD *)this, v9);
    }
    else
    {
      sub_5DDFFE((_DWORD *)this, 0);
    }
  }
  if ( !sub_40176C() )
  {
    if ( sub_8F8893(dword_E60838) != 11 || sub_8DAF28() )
      sub_A7195B(0);
    else
      sub_A7195B(1);
  }
  if ( !sub_8E770D(dword_E60884) )
    sub_5DF916((_DWORD *)this, 0);
  if ( sub_8DADA3() )
  {
    sub_A71989(0);
    (*(void (__thiscall **)(int, _DWORD))(*(_DWORD *)(this + 40244) + 12))(this + 40244, 0);
    sub_A71989(0);
    sub_A71989(0);
    sub_5DE026((_DWORD *)this, 0);
    sub_5DF8BA((_DWORD *)this, 0);
    if ( *(_DWORD *)(this + 40224) )
      sub_4AD21F(0);
    sub_5DF916((_DWORD *)this, 0);
    if ( !sub_40176C() )
      sub_5DF961((char *)this, 0);
  }
  if ( sub_8DAF28() )
  {
    v7 = *(_DWORD *)(this + 15168);
    if ( v7 )
    {
      if ( sub_A70CC3(v7) )
        sub_A71989(0);
    }
  }
  sub_5DF5A1((_DWORD *)this);
  sub_5DF628((_DWORD *)this);
  sub_5DF844(this);
  sub_5DF73B((_DWORD *)this);
  sub_5DF7C6();
  sub_5DF810((char *)this);
  sub_5DF6D9((_DWORD *)this);
  sub_5E2FA5((_DWORD *)this);
  sub_5E118E((_DWORD *)this);
  sub_5E0EB5((_DWORD *)this);
  if ( sub_40176C() )
    sub_5DE04F((_DWORD *)this, 0);
  if ( !sub_40176C() && (unsigned __int8)sub_8DAF47() )
  {
    sub_5DE212((_DWORD *)this);
    sub_4AD22E(0);
  }
  sub_5E01AA(a2);
  nullsub_28();
}

//----- (0x005E4143) sub_5E4143 -----
// @asm: 6031 QuestMarble at (this[10542] + 212, 4), sprite Quest/Marble_GlobalBar_Bt.bmp
int __thiscall sub_5E4143(_DWORD *this)
{
  char v2; // al
  int v3; // edx
  int v4; // ecx
  int v5; // ebx
  int v6; // eax
  unsigned int v7; // eax
  int v8; // edx
  int v9; // eax
  unsigned int v10; // eax
  int v11; // edx
  unsigned int v12; // eax
  int v13; // edx
  _DWORD v15[2]; // [esp+10h] [ebp-C4h] BYREF
  int v16[7]; // [esp+18h] [ebp-BCh] BYREF
  int v17[7]; // [esp+34h] [ebp-A0h] BYREF
  int v18[14]; // [esp+50h] [ebp-84h] BYREF
  int v19; // [esp+88h] [ebp-4Ch]
  int v20; // [esp+90h] [ebp-44h]
  int v21; // [esp+D0h] [ebp-4h]

  v2 = sub_40176C();
  v4 = 173;
  if ( !v2 && sub_8F8893(dword_E60838) == 11 )
  {
    v5 = sub_8E7BD3(dword_E58748);
    v6 = sub_8E7BD3(dword_E58764);
    if ( (v5 > 0 || v6 > 0) && !sub_A70CC3(this + 2901) )
    {
      sub_5E36CF(v15);
      v21 = 0;
      v15[0] = sub_A2A5E0(0, 55, 119);
      v15[1] = sub_A2A5E0(0, 255, 255);
      v7 = sub_9DB6D0(aGlobaluiGlobTo);
      sub_401555(v16, v8, (unsigned int)aGlobaluiGlobTo, v7);
      sub_415D94(v17);
      v9 = this[10542];
      v19 &= ~0x10u;
      v19 |= 0x20u;
      v18[9] = v9 + 212;
      v20 = 6031;
      v18[13] = (int)this;
      v18[10] = 4;
      v18[11] = 0x10000000;
      v18[12] = 0x10000000;
      v10 = sub_9DB6D0(aQuestMarbleGlo);
      sub_401555(v18, v11, (unsigned int)aQuestMarbleGlo, v10);
      v12 = sub_9DB6D0(aCamarbleButton);
      sub_401555(v17, v13, (unsigned int)aCamarbleButton, v12);
      (*(void (__thiscall **)(_DWORD *, int *))(this[2901] + 140))(this + 2901, v17);
      sub_A71989(0);
      nullsub_29((int)(this + 2901));
      v21 = -1;
      sub_5E09EB(v15);
    }
  }
  return sub_9DB5CB(v4, v3);
}

//----- (0x005E50CD) sub_5E50CD -----
// @asm: saves eax from sub_5E1C29 into edi (v5) and passes it to U1 creators + sub_5DF2DC
int __thiscall sub_5E50CD(_DWORD *this)
{
  int v2; // ebx
  unsigned int v3; // eax
  int v4; // edx
  int v5; // edi
  _DWORD *v6; // ecx
  int *v7; // eax
  _DWORD *v8; // ecx
  unsigned int v9; // eax
  int v10; // edx
  unsigned int v11; // eax
  int v12; // edx
  int v13; // eax
  unsigned int v14; // eax
  int v15; // edx
  unsigned int v16; // eax
  int v17; // edx
  int v18; // ebx
  unsigned int v19; // eax
  int v20; // edx
  unsigned int v21; // eax
  int v22; // edx
  unsigned int v23; // eax
  int v24; // edx
  unsigned int v25; // eax
  int v26; // edx
  unsigned int v27; // eax
  int v28; // edx
  unsigned int v29; // eax
  int v30; // edx
  _DWORD *v31; // eax
  int *v32; // edx
  int v33; // edx
  int v34; // ecx
  int v36[7]; // [esp+74h] [ebp-E0h] BYREF
  int v37; // [esp+90h] [ebp-C4h] BYREF
  int v38; // [esp+94h] [ebp-C0h]
  int v39[7]; // [esp+98h] [ebp-BCh] BYREF
  int v40[7]; // [esp+B4h] [ebp-A0h] BYREF
  int v41[9]; // [esp+D0h] [ebp-84h] BYREF
  int v42; // [esp+F4h] [ebp-60h]
  int v43; // [esp+F8h] [ebp-5Ch]
  int v44; // [esp+FCh] [ebp-58h]
  int v45; // [esp+100h] [ebp-54h]
  _DWORD *v46; // [esp+104h] [ebp-50h]
  int v47; // [esp+108h] [ebp-4Ch]
  int v48; // [esp+110h] [ebp-44h]
  int v49; // [esp+150h] [ebp-4h]

  sub_5E36CF(&v37);
  v2 = 0;
  v49 = 0;
  v37 = sub_A2A5E0(0, 55, 119);
  v38 = sub_A2A5E0(0, 255, 255);
  v3 = sub_9DB6D0(aGlobaluiGlobTo);
  sub_401555(v39, v4, (unsigned int)aGlobaluiGlobTo, v3);
  v5 = sub_5E1C29(this, &v37);
  nullsub_1289(v5 + 216);
  sub_5E2588(v6, &v37, v5);
  sub_5E2AE8(this, &v37, v5);
  sub_5E2D04(this, &v37, v5);
  sub_5E271A(this, &v37, v5);
  sub_5E27BD(this, &v37, v5);
  nullsub_1290((int)&v37, v5);
  sub_5E2DC2(v8, v7);
  sub_5DF2DC(this, v5);
  sub_5E294A(this, &v37, v5);
  sub_5E2A19(this, &v37, v5);
  sub_5E288D(this, &v37);
  sub_5E316B(this, &v37);
  sub_5E229A(this, &v37);
  if ( (unsigned __int8)sub_5E2E93(this, &v37, 0) )
    v2 = -76;
  if ( sub_5E4387(this, (int)&v37, v2) )
    v2 -= 76;
  if ( !sub_40176C() )
  {
    sub_415D94(v40);
    v47 &= ~0x10u;
    v47 |= 0x20u;
    v48 = 6010;
    v46 = this;
    v42 = v2 + 545;
    v43 = 8;
    v44 = 0x10000000;
    v45 = 0x10000000;
    v9 = sub_9DB6D0(aGlobaluiBtgach);
    sub_401555(v41, v10, (unsigned int)aGlobaluiBtgach, v9);
    v11 = sub_9DB6D0(aEventButton);
    sub_401555(v40, v12, (unsigned int)aEventButton, v11);
    (*(void (__thiscall **)(_DWORD *, int *))(this[943] + 140))(this + 943, v40);
    sub_A7A1A0(23);
    v13 = sub_8E753E(dword_E60884);
    if ( (unsigned __int8)sub_9D48CD(v13) )
      v2 -= 76;
  }
  sub_415D94(v40);
  v47 &= ~0x10u;
  v47 |= 0x20u;
  v48 = 6028;
  v46 = this;
  v42 = v2 + 578;
  v43 = 5;
  v44 = 0x10000000;
  v45 = 0x10000000;
  v14 = sub_9DB6D0(aLobbyAttendkin);
  sub_401555(v41, v15, (unsigned int)aLobbyAttendkin, v14);
  v16 = sub_9DB6D0(aAttancekingBut);
  sub_401555(v40, v17, (unsigned int)aAttancekingBut, v16);
  (*(void (__thiscall **)(_DWORD *, int *))(this[4505] + 140))(this + 4505, v40);
  sub_A71989(0);
  (*(void (__thiscall **)(_DWORD *, char *, int))(this[10350] + 20))(this + 10350, aLobbyItemattan, -1);
  (*(void (__thiscall **)(_DWORD *, _DWORD))(this[10350] + 12))(this + 10350, 0);
  v18 = v2 - 43;
  if ( !sub_40176C() )
  {
    sub_415D94(v40);
    v47 &= ~0x10u;
    v47 |= 0x20u;
    v48 = 6022;
    v46 = this;
    v42 = v18 + 528;
    v43 = 3;
    v44 = 0x10000000;
    v45 = 0x10000000;
    v19 = sub_9DB6D0(aSnowychampWarr_0);
    sub_401555(v41, v20, (unsigned int)aSnowychampWarr_0, v19);
    v21 = sub_9DB6D0(aSnowychampButt);
    sub_401555(v40, v22, (unsigned int)aSnowychampButt, v21);
    (*(void (__thiscall **)(_DWORD *, int *))(this[4149] + 140))(this + 4149, v40);
    sub_A71989(0);
    (*(void (__thiscall **)(_DWORD *, char *, int))(this[10242] + 20))(this + 10242, aLobbyItemsnowy, -1);
    (*(void (__thiscall **)(_DWORD *, _DWORD))(this[10242] + 12))(this + 10242, 0);
    v18 -= 93;
  }
  if ( !sub_40176C() )
  {
    sub_415D94(v40);
    v47 &= ~0x10u;
    v47 |= 0x20u;
    v48 = 6016;
    v46 = this;
    v42 = v18 + 545;
    v43 = 8;
    v44 = 0x10000000;
    v45 = 0x10000000;
    v23 = sub_9DB6D0(aGlobaluiBttour);
    sub_401555(v41, v24, (unsigned int)aGlobaluiBttour, v23);
    v25 = sub_9DB6D0(aTournamentMatc);
    sub_401555(v40, v26, (unsigned int)aTournamentMatc, v25);
    (*(void (__thiscall **)(_DWORD *, int *))(this[2011] + 140))(this + 2011, v40);
    sub_A7A1A0(23);
    v18 -= 76;
  }
  if ( !sub_40176C() )
  {
    sub_415D94(v40);
    v47 &= ~0x10u;
    v47 |= 0x20u;
    v44 = 0x10000000;
    v45 = 0x10000000;
    v48 = 6027;
    v46 = this;
    v42 = 426;
    v43 = 5;
    v27 = sub_9DB6D0(aSpecialloginGl);
    sub_401555(v41, v28, (unsigned int)aSpecialloginGl, v27);
    v29 = sub_9DB6D0(aSpecialloginBu);
    sub_401555(v40, v30, (unsigned int)aSpecialloginBu, v29);
    (*(void (__thiscall **)(_DWORD *, int *))(this[4683] + 140))(this + 4683, v40);
    sub_A71989(0);
    sub_4015E9(v36, (unsigned int)aSpecialloginto);
    LOBYTE(v49) = 2;
    v31 = (_DWORD *)sub_98DB56(v36);
    if ( v31[5] >= 0x10u )
      v31 = (_DWORD *)*v31;
    v32 = (int *)v39[0];
    if ( v39[5] < 0x10u )
      v32 = v39;
    (*(void (__thiscall **)(_DWORD *, int *, _DWORD *, int, _DWORD, int, int, _DWORD, _DWORD, int, int))(this[4683] + 144))(
      this + 4683,
      v32,
      v31,
      30,
      0,
      v37,
      v38,
      0,
      0,
      1,
      2);
    LOBYTE(v49) = 0;
    sub_40121B(v36, 1, 0);
    (*(void (__thiscall **)(_DWORD *, char *, int))(this[10386] + 20))(this + 10386, aLobbyItemspeci, -1);
    (*(void (__thiscall **)(_DWORD *, _DWORD))(this[10386] + 12))(this + 10386, 0);
  }
  sub_5E4DD8(this);
  sub_5E3273(this, (int)&v37);
  this[10541] = v18;
  if ( !sub_40176C() )
    (*(void (__thiscall **)(_DWORD *, char *, int))(this[10097] + 20))(this + 10097, aEtcTournamenta, -1);
  v49 = -1;
  sub_5E09EB(&v37);
  return sub_9DB5CB(v34, v33);
}
