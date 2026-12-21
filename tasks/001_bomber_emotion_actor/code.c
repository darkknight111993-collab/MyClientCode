// 5AB9A5
_DWORD *__thiscall sub_5AB9A5(_DWORD *this)
{
  sub_58D298(this);
  *this = &CGOEmotionActor::`vftable';
  this[2] = &CGOEmotionActor::`vftable';
  sub_4419FE(this + 36, 0);
  sub_4419FE(this + 39, 0);
  sub_4419FE(this + 42, 0);
  sub_4419FE(this + 45, 0);
  this[49] = -1;
  this[48] = 0;
  return this;
}

// 5AB892
int __thiscall sub_5AB892(_DWORD *this)
{
  (*(void (__thiscall **)(_DWORD *, _DWORD))(*this + 12))(this, 0);
  sub_58D517(this, 0);
  return sub_58D4EA(this, 0);
}

// 5ABA84
int __thiscall sub_5ABA84(volatile signed __int32 **this)
{
  _DWORD *v2; // eax
  int v3; // edi
  _DWORD *v4; // eax
  _BYTE v6[4]; // [esp+10h] [ebp-18h] BYREF
  volatile signed __int32 *v7; // [esp+14h] [ebp-14h]
  int v8; // [esp+18h] [ebp-10h]
  int v9; // [esp+24h] [ebp-4h]

  v8 = 0;
  v2 = (_DWORD *)sub_58D719(this, (int)v6);
  v9 = 0;
  v3 = 1;
  v8 = 1;
  if ( !*v2 )
    sub_414543((int)(this + 7));
  v8 = 0;
  v9 = -1;
  if ( v7 )
    sub_401BFB(v7);
  if ( !sub_414543((int)(this + 7)) || (v4 = (_DWORD *)sub_58D719(this, (int)v6), v9 = 2, v8 |= 2u, !*v4) )
    v3 = 0;
  v9 = -1;
  if ( (v8 & 2) != 0 )
  {
    v8 &= ~2u;
    v9 = -1;
    if ( v7 )
      sub_401BFB(v7);
  }
  return v3;
}

// 5ABB87
char __thiscall sub_5ABB87(volatile signed __int32 **this, int a2)
{
  int v3; // eax

  v3 = sub_5ABA84(this);
  if ( v3 )
    LOBYTE(v3) = sub_58DA94(this, a2);
  return v3;
}

// 5ABBA5
int __thiscall sub_5ABBA5(int this)
{
  int result; // eax
  int v3; // eax
  int v4; // edi
  int v5; // ecx

  result = sub_5ABA84((volatile signed __int32 **)this);
  if ( result )
  {
    v3 = sub_58DF45((volatile signed __int32 **)this);
    v4 = v3;
    if ( v3 >= 0 )
    {
      if ( v3 <= 1 )
        goto LABEL_7;
      if ( v3 == 2 )
      {
        v5 = *(_DWORD *)(this + 192);
        if ( v5 > 0 )
        {
          *(_DWORD *)(this + 192) = v5 - 1;
          return v4;
        }
LABEL_7:
        (*(void (__thiscall **)(int, _DWORD))(*(_DWORD *)this + 12))(this, 0);
      }
    }
    return v4;
  }
  return result;
}

// 5ABBEC
_DWORD *__cdecl sub_5ABBEC(_DWORD *a1, int a2, int a3, int a4)
{
  int v4; // eax
  unsigned __int64 v6; // [esp-8h] [ebp-28h]
  unsigned __int64 v7; // [esp-8h] [ebp-28h]

  sub_971E0B(a1, a2, a3, a4);
  HIDWORD(v6) = sub_9DB6D0(asc_C12EE0);
  LODWORD(v6) = 0;
  if ( sub_42B5E9(a1, asc_C12EE0, v6) != -1 )
  {
    HIDWORD(v7) = sub_9DB6D0(asc_C12EE0);
    LODWORD(v7) = 0;
    v4 = sub_42B5E9(a1, asc_C12EE0, v7);
    sub_401264(a1, 0, v4 + 1);
  }
  return a1;
}

// 5ABC60
int __cdecl sub_5ABC60(int a1, int a2, int a3, int a4)
{
  const char *v4; // eax
  int v5; // edx
  int v6; // ecx
  _DWORD v8[10]; // [esp+18h] [ebp-2Ch] BYREF
  int v9; // [esp+40h] [ebp-4h]

  *(_DWORD *)(a1 + 20) = 15;
  *(_DWORD *)(a1 + 16) = 0;
  *(_BYTE *)a1 = 0;
  v9 = 0;
  v4 = (const char *)sub_5ABBEC(v8, a2, a3, a4);
  v9 = 1;
  if ( *((_DWORD *)v4 + 5) >= 0x10u )
    v4 = *(const char **)v4;
  sub_A205F0(a1, "ObjectTable/%s", v4);
  LOBYTE(v9) = 0;
  sub_40121B(v8, 1, 0);
  return sub_9DB5CB(v6, v5);
}

// 5ABCD6
int __cdecl sub_5ABCD6(int a1, int a2, int a3, int a4)
{
  const char *v4; // eax
  int v5; // edx
  int v6; // ecx
  _DWORD v8[10]; // [esp+18h] [ebp-2Ch] BYREF
  int v9; // [esp+40h] [ebp-4h]

  *(_DWORD *)(a1 + 20) = 15;
  *(_DWORD *)(a1 + 16) = 0;
  *(_BYTE *)a1 = 0;
  v9 = 0;
  v4 = (const char *)sub_5ABBEC(v8, a2, a3, a4);
  v9 = 1;
  if ( *((_DWORD *)v4 + 5) >= 0x10u )
    v4 = *(const char **)v4;
  sub_A205F0(a1, "Character/%s", v4);
  LOBYTE(v9) = 0;
  sub_40121B(v8, 1, 0);
  return sub_9DB5CB(v6, v5);
}

// 5ABD4C
int __cdecl sub_5ABD4C(int a1, int a2, int a3, int a4)
{
  _DWORD *v4; // eax
  int v5; // edx
  int v6; // ecx
  _DWORD *v8; // eax
  _DWORD *v9; // eax
  int v10; // eax
  int *v11; // ecx
  _DWORD *v12; // eax
  _DWORD v13[7]; // [esp+14h] [ebp-80h] BYREF
  _DWORD v14[7]; // [esp+30h] [ebp-64h] BYREF
  _DWORD v15[5]; // [esp+4Ch] [ebp-48h] BYREF
  unsigned int v16; // [esp+60h] [ebp-34h]
  int v17[5]; // [esp+68h] [ebp-2Ch] BYREF
  unsigned int v18; // [esp+7Ch] [ebp-18h]
  int v19; // [esp+90h] [ebp-4h]

  sub_5ABCD6((int)v14, a1, a2, a3);
  v19 = 0;
  v4 = (_DWORD *)v14[0];
  if ( v14[5] < 0x10u )
    v4 = v14;
  if ( (int)sub_5C6D04(v4) > -1 )
    goto LABEL_4;
  sub_5ABC60((int)v15, a1, a2, a3);
  LOBYTE(v19) = 1;
  v8 = (_DWORD *)v15[0];
  if ( v16 < 0x10 )
    v8 = v15;
  if ( sub_A392F0(v8) )
  {
    LOBYTE(v19) = 0;
    sub_40121B(v15, 1, 0);
LABEL_4:
    v19 = -1;
    sub_40121B(v14, 1, 0);
    return sub_9DB5CB(v6, v5);
  }
  if ( a4 )
  {
    v18 = 15;
    v17[4] = 0;
    LOBYTE(v17[0]) = 0;
    sub_4014BC(v17, dword_E2FBBC, 0, 0xFFFFFFFF);
    LOBYTE(v19) = 2;
    v9 = sub_5ABBEC(v13, a1, a2, a3);
    LOBYTE(v19) = 3;
    sub_414CF2(v17, v9, 0, 0xFFFFFFFF);
    LOBYTE(v19) = 2;
    sub_40121B(v13, 1, 0);
    v10 = sub_99EED7(v13, aCemotionmanHas);
    LOBYTE(v19) = 4;
    v11 = (int *)v17[0];
    if ( v18 < 0x10 )
      v11 = v17;
    sub_9A0875(v11, v10, 0, 0);
    LOBYTE(v19) = 2;
    sub_40121B(v13, 1, 0);
    v12 = (_DWORD *)v15[0];
    if ( v16 < 0x10 )
      v12 = v15;
    sub_A392F0(v12);
    LOBYTE(v19) = 1;
    sub_40121B(v17, 1, 0);
  }
  LOBYTE(v19) = 0;
  sub_40121B(v15, 1, 0);
  v19 = -1;
  sub_40121B(v14, 1, 0);
  return sub_9DB5CB(v6, v5);
}

// 5ABF0D
int __thiscall sub_5ABF0D(int this, int a2, volatile signed __int32 *a3, int a4, int a5)
{
  int v5; // edi
  int v7; // edx
  volatile signed __int32 *v8; // ecx
  int v9; // ebx
  _DWORD *v10; // eax
  int *v11; // eax
  int v12; // eax
  int v13; // ecx
  volatile signed __int32 *v14; // eax
  _DWORD *v15; // eax
  int v16; // eax
  int *v17; // eax
  const char *v18; // eax
  int *v19; // eax
  int v21[7]; // [esp-34h] [ebp-C8h] BYREF
  int v22; // [esp-18h] [ebp-ACh]
  int *v23; // [esp-14h] [ebp-A8h]
  int v24[7]; // [esp-Ch] [ebp-A0h] BYREF
  int v25; // [esp+10h] [ebp-84h] BYREF
  volatile signed __int32 *v26; // [esp+14h] [ebp-80h]
  _BYTE v27[4]; // [esp+18h] [ebp-7Ch] BYREF
  volatile signed __int32 *v28; // [esp+1Ch] [ebp-78h]
  int v29; // [esp+20h] [ebp-74h]
  int v30; // [esp+24h] [ebp-70h]
  int v31; // [esp+28h] [ebp-6Ch]
  char v32[4]; // [esp+2Ch] [ebp-68h] BYREF
  int v33[7]; // [esp+30h] [ebp-64h] BYREF
  int v34[7]; // [esp+4Ch] [ebp-48h] BYREF
  int v35[5]; // [esp+68h] [ebp-2Ch] BYREF
  unsigned int v36; // [esp+7Ch] [ebp-18h]
  int v37; // [esp+90h] [ebp-4h]

  v5 = a2;
  v31 = 0;
  v30 = a4;
  v28 = a3;
  v29 = a5;
  if ( sub_5ABA84((volatile signed __int32 **)this)
    && sub_414543(this + 144) == a2
    && (volatile signed __int32 *)sub_414543(this + 156) == a3
    && sub_414543(this + 168) == v30
    && sub_414543(this + 180) == v29 )
  {
    return sub_9DB5CB(v8, v7);
  }
  v9 = a2;
  if ( sub_9718F2(a2) )
  {
    if ( a2 == 12 || a2 == 13 )
    {
      v9 = sub_970B60(a2);
      if ( v9 == -1 )
        v9 = a2;
    }
    v5 = v9;
  }
  if ( !sub_5ABD4C(v5, v30, v29, 1) )
  {
    sub_5AB892((_DWORD *)this);
    return sub_9DB5CB(v8, v7);
  }
  v10 = (_DWORD *)sub_971E0B(v34, v5, v30, v29);
  v37 = 0;
  if ( v10[5] >= 0x10u )
    v10 = (_DWORD *)*v10;
  sub_5C8694(&v25, v10, v28);
  LOBYTE(v37) = 2;
  sub_40121B(v34, 1, 0);
  if ( !v25 )
  {
    sub_5AB892((_DWORD *)this);
    v37 = -1;
    v8 = v26;
    if ( !v26 )
      return sub_9DB5CB(v8, v7);
LABEL_48:
    sub_401BFB(v8);
    return sub_9DB5CB(v8, v7);
  }
  sub_413F32((_DWORD *)(this + 144), v5);
  sub_413F32((_DWORD *)(this + 156), (char)v28);
  sub_413F32((_DWORD *)(this + 168), v30);
  sub_413F32((_DWORD *)(this + 180), v29);
  if ( sub_5ABA84((volatile signed __int32 **)this) )
  {
    sub_58D719((volatile signed __int32 **)this, (int)v27);
    LOBYTE(v37) = 4;
    v31 = 1;
  }
  v37 = 2;
  if ( (v31 & 1) != 0 )
  {
    v31 &= ~1u;
    LOBYTE(v37) = 2;
    if ( v28 )
      sub_401BFB(v28);
  }
  if ( !sub_5ABA84((volatile signed __int32 **)this)
    || (v11 = (int *)sub_58D719((volatile signed __int32 **)this, (int)v27),
        LOBYTE(v37) = 6,
        v12 = *v11,
        v31 |= 2u,
        v32[0] = 1,
        v25 != v12) )
  {
    v32[0] = 0;
  }
  v37 = 2;
  if ( (v31 & 2) != 0 )
  {
    v31 &= ~2u;
    LOBYTE(v37) = 2;
    if ( v28 )
      sub_401BFB(v28);
  }
  if ( v32[0] )
  {
    v37 = -1;
    v8 = v26;
    if ( !v26 )
      return sub_9DB5CB(v8, v7);
    goto LABEL_48;
  }
  (*(void (__thiscall **)(int, int))(*(_DWORD *)this + 12))(this, 1);
  v24[1] = v13;
  v24[0] = v13;
  v28 = v24;
  sub_421E92(v24, &v25);
  LOBYTE(v37) = 9;
  v14 = *(volatile signed __int32 **)this;
  LOBYTE(v37) = 2;
  (*((void (__thiscall **)(int))v14 + 4))(this);
  sub_58D719((volatile signed __int32 **)this, (int)v27);
  LOBYTE(v37) = 2;
  if ( v28 )
    sub_401BFB(v28);
  (*(void (__thiscall **)(int, _DWORD))(*(_DWORD *)this + 92))(this, 0);
  v36 = 15;
  v35[4] = 0;
  LOBYTE(v35[0]) = 0;
  LOBYTE(v37) = 12;
  v15 = (_DWORD *)sub_971E0B(v34, v5, v30, v29);
  LOBYTE(v37) = 13;
  if ( v15[5] >= 0x10u )
    v15 = (_DWORD *)*v15;
  sub_4015E9(v33, (unsigned int)v15);
  LOBYTE(v37) = 15;
  sub_40121B(v34, 1, 0);
  v32[0] = 95;
  v16 = sub_42B5E9(v33, v32, 0x100000000uLL);
  v17 = sub_415008(v33, v34, v16 + 1, 0xFFFFFFFF);
  LOBYTE(v37) = 16;
  sub_40E909(v35, v17);
  LOBYTE(v37) = 15;
  sub_40121B(v34, 1, 0);
  v18 = (const char *)v35[0];
  if ( v36 < 0x10 )
    v18 = (const char *)v35;
  sub_A205F0(v35, "Wave/%s", v18);
  if ( *(_DWORD *)(this + 196) != -1 )
    sub_67171F(*(_DWORD *)(this + 196));
  v19 = (int *)v35[0];
  if ( v36 < 0x10 )
    v19 = v35;
  v23 = v19;
  sub_A34B50();
  if ( sub_A392F0(v23) )
  {
    v23 = 0;
    v22 = 1;
    v28 = v21;
    sub_4027AD(v21, v35);
    LOBYTE(v37) = 15;
    *(_DWORD *)(this + 196) = sub_675048(v21[0], v21[1], v21[2], v21[3], v21[4], v21[5], v21[6], v22, v23);
  }
  LOBYTE(v37) = 12;
  sub_40121B(v33, 1, 0);
  LOBYTE(v37) = 2;
  sub_40121B(v35, 1, 0);
  v37 = -1;
  v8 = v26;
  if ( v26 )
    sub_401BFB(v26);
  return sub_9DB5CB(v8, v7);
}

// 5AC2BB
int __thiscall sub_5AC2BB(_DWORD *this, int a2, volatile signed __int32 *a3, int a4, int a5, char a6)
{
  if ( !sub_5ABF0D((int)this, a2, a3, a4, a5) )
    return 0;
  sub_58D517(this, a6);
  return 1;
}

// 5AC39E
int __thiscall sub_5AC39E(_DWORD *this, int a2, int a3, int a4, char a5)
{
  volatile signed __int32 *v6; // eax

  v6 = (volatile signed __int32 *)sub_414543((int)(this + 39));
  return sub_5AC2BB(this, a2, v6, a3, a4, a5);
}

// 595D7A
int __thiscall sub_595D7A(_DWORD *this, int a2, int a3, int a4, int a5)
{
  if ( sub_58D4DA(this + 526)
    || !(*(int (__thiscall **)(_DWORD *))(*this + 196))(this)
    || sub_594D4A(this)
    || !sub_5AC39E(a2, a3, a4, a5) )
  {
    return 0;
  }
  if ( (*(int (__thiscall **)(_DWORD *, int))(*this + 220))(this, -1) )
    (*(void (__thiscall **)(_DWORD *))(*this + 260))(this);
  return 1;
}

// 594CA9
int sub_594CA9()
{
  return sub_5ABA84();
}

// 594CB4
int __thiscall sub_594CB4(char *this)
{
  return sub_5AB892(this + 2420);
}

// 595C71
int __thiscall sub_595C71(_DWORD *this)
{
  int result; // eax

  result = sub_594D61(this);
  if ( !result )
  {
    this[2334] = 1;
    if ( sub_5ABA84() )
      sub_5AB892(this + 605);
    return (*(int (__thiscall **)(_DWORD *, int, int))(*this + 424))(this, 57, 2412);
  }
  return result;
}

// 594D4A
int __thiscall sub_594D4A(_DWORD *this)
{
  return this[2333];
}

// 5A1A97
char __thiscall sub_5A1A97(_DWORD *this, int a2, int *a3)
{
  int v4; // edi
  bool v6; // zf
  signed int v7; // eax
  int v8; // edi
  int v9; // eax
  int v10; // edi
  int v11; // eax
  int v12; // eax
  int v13; // eax
  int v14; // edi
  int v15; // eax
  _DWORD v16[2]; // [esp+8h] [ebp-8h] BYREF

  (*(void (__thiscall **)(_DWORD *, _DWORD *))(this[381] + 100))(this + 381, v16);
  sub_6E206E(this[2469]);
  v4 = sub_729794(v16[1], v16[0]);
  if ( (*(int (__thiscall **)(_DWORD *))(*this + 584))(this) )
    return (*(int (__thiscall **)(int *, int, int))(*a3 + 36))(a3, a2, dword_EEEBF0);
  if ( sub_599613(this) || sub_5995F6(this) || sub_599864(this) && !sub_58D4DA(this + 526) && v4 && sub_5BFE05(v4) )
  {
    v14 = sub_59631A(this);
    v15 = sub_414543((int)(this + 39));
    if ( !(*(unsigned __int8 (__thiscall **)(int, int))(*(_DWORD *)v14 + 96))(v14, v15) && !sub_599613(this) )
      return (*(int (__thiscall **)(int *, int))(*a3 + 56))(a3, a2);
    goto LABEL_29;
  }
  if ( sub_59C53F(this) )
  {
    v7 = sub_59C53F(this) & 0x80000007;
    v6 = v7 == 0;
    if ( v7 < 0 )
      v6 = (((_BYTE)v7 - 1) | 0xFFFFFFF8) == -1;
    if ( v6 )
      return sub_58DB28((volatile signed __int32 **)this, a2, dword_EEEBD8);
  }
  if ( !sub_5A01C4(this) )
  {
    if ( !sub_5999F5(this)
      || (v8 = sub_59631A(this),
          v9 = sub_414543((int)(this + 39)),
          !(*(unsigned __int8 (__thiscall **)(int, int))(*(_DWORD *)v8 + 96))(v8, v9)) )
    {
      if ( !(*(int (__thiscall **)(_DWORD *))(*this + 344))(this) )
      {
        if ( sub_414543((int)(this + 479)) < 255 )
        {
          v13 = sub_414543((int)(this + 479));
          return (*(int (__thiscall **)(int *, int, int))(*a3 + 48))(a3, a2, v13);
        }
        v12 = *a3;
        return (*(int (__stdcall **)(int))(v12 + 28))(a2);
      }
      v10 = sub_59631A(this);
      v11 = sub_414543((int)(this + 39));
      v6 = (*(unsigned __int8 (__thiscall **)(int, int))(*(_DWORD *)v10 + 96))(v10, v11) == 0;
      v12 = *a3;
      if ( v6 )
        return (*(int (__stdcall **)(int))(v12 + 28))(a2);
      return (*(int (__stdcall **)(int, int))(v12 + 48))(a2, 128);
    }
LABEL_29:
    v12 = *a3;
    return (*(int (__stdcall **)(int, int))(v12 + 48))(a2, 128);
  }
  return (*(int (__thiscall **)(int *, int, int))(*a3 + 36))(a3, a2, dword_EEEBD8);
}

// 970B60
int __stdcall sub_970B60(int a1)
{
  int result; // eax
  int v2; // [esp-4h] [ebp-4h]

  switch ( a1 )
  {
    case 8:
    case 15:
      v2 = 8;
      goto LABEL_3;
    case 9:
      v2 = 9;
      goto LABEL_3;
    case 10:
      v2 = 4;
      goto LABEL_3;
    case 11:
      v2 = 7;
      goto LABEL_3;
    case 12:
      v2 = 6;
      goto LABEL_3;
    case 13:
      return 0;
    case 14:
      v2 = 5;
LABEL_3:
      result = v2;
      break;
    default:
      result = -1;
      break;
  }
  return result;
}

// 971E0B
int __thiscall sub_971E0B(const char *this, int a2, int a3, int a4, int a5)
{
  if ( sub_40176C() && a3 >= 0 )
    sub_414543((int)(this + 12));
  *(_DWORD *)(a2 + 20) = 15;
  *(_DWORD *)(a2 + 16) = 0;
  *(_BYTE *)a2 = 0;
  sub_A205F0(a2, "%s%c%03d", &this[412 * a3 + 400], a4 + 65, a5);
  return a2;
}

// 9718F2
BOOL __thiscall sub_9718F2(void *this, int a2)
{
  int v3; // edi
  BOOL result; // eax

  result = 0;
  if ( a2 >= sub_971844(this) )
  {
    v3 = sub_971844(this);
    if ( a2 < sub_971804(this) + v3 )
      return 1;
  }
  return result;
}

// 971844
int __thiscall sub_971844(void *this)
{
  return sub_414543((int)this + 108);
}

// 971804
int __thiscall sub_971804(void *this)
{
  return sub_414543((int)this + 36);
}


// 5AB889 (tu IDA MCP - bo sung vi regex pack.py bo qua kieu tra ve ham)
int (__fastcall *__thiscall sub_5AB889(_DWORD *this, char a2))(_DWORD)
{
  return sub_58D3BA(this, a2);
}

// 5ABA45 (tu IDA MCP - bo sung vi regex pack.py bo qua kieu tra ve ham)
int (__fastcall *__thiscall sub_5ABA45(_DWORD *this, char a2))(_DWORD)
{
  return sub_413F32(this + 36, a2);
}

// 5ABA54 (tu IDA MCP - bo sung vi regex pack.py bo qua kieu tra ve ham)
int (__fastcall *__thiscall sub_5ABA54(_DWORD *this, char a2))(_DWORD)
{
  return sub_413F32(this + 39, a2);
}
