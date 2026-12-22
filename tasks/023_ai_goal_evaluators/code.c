// 78BB75
int __stdcall sub_78BB75(int a1, int a2)
{
  if ( a1 < a2 )
    return a1 + (int)sub_654153(1u) % (a2 - a1);
  else
    return a1;
}

// 78BBB2
bool __cdecl sub_78BBB2(_DWORD *a1, _DWORD *a2)
{
  int v2; // ecx
  int v3; // esi

  v2 = a1[1];
  v3 = a2[1];
  if ( v2 == v3 )
    return *a1 > *a2;
  else
    return v2 > v3;
}

// 78883B
int __cdecl sub_78883B(int a1)
{
  int v1; // esi
  int v2; // edi

  v1 = sub_9DF38D(a1, 0, &IAIAbleObject `RTTI Type Descriptor', &IGridBaseBombUseAbleObject `RTTI Type Descriptor', 0);
  v2 = (*(int (__thiscall **)(int))(*(_DWORD *)v1 + 136))(v1);
  return (*(int (__thiscall **)(int))(*(_DWORD *)v1 + 132))(v1) - v2;
}

// 78CBD1
_DWORD *__thiscall sub_78CBD1(_DWORD *this, int a2)
{
  *this = &CAIGoalEvaluator::`vftable';
  this[1] = 0;
  this[2] = 0;
  this[3] = 0;
  this[5] = 0;
  sub_78BA52(this + 6);
  this[12] = a2;
  return this;
}

// 78CC22
int __thiscall sub_78CC22(_DWORD *this)
{
  int result; // eax

  *this = &CAIGoalEvaluator::`vftable';
  sub_78AABE(this + 6);
  result = this[2];
  if ( result )
    return sub_401BFB((volatile signed __int32 *)this[2]);
  return result;
}

// 78D448
_DWORD *__thiscall sub_78D448(_DWORD *this, _DWORD *a2)
{
  return sub_78D213(a2, this + 6);
}

// 78CC67
_DWORD *__thiscall sub_78CC67(_DWORD *this)
{
  sub_78CBD1(this, 4);
  *this = &CAIGoalBlockBreakEvaluator::`vftable';
  return this;
}

// 78CC95
int __thiscall sub_78CC95(_DWORD *this)
{
  *this = &CAIGoalBlockBreakEvaluator::`vftable';
  return sub_78CC22(this);
}

// 78CCB9
int __thiscall sub_78CCB9(int this)
{
  int v2; // edi
  int v3; // ebx

  v2 = sub_9DF38D(
         *(_DWORD *)(this + 12),
         0,
         &IAIAbleObject `RTTI Type Descriptor',
         &IGridBaseBombUseAbleObject `RTTI Type Descriptor',
         0);
  v3 = (*(int (__thiscall **)(int))(*(_DWORD *)v2 + 136))(v2);
  if ( v3 == (*(int (__thiscall **)(int))(*(_DWORD *)v2 + 132))(v2) )
    return 0;
  sub_78A89C((_DWORD *)(this + 24));
  if ( !(*(int (__thiscall **)(_DWORD, int, int))(**(_DWORD **)(this + 16) + 32))(*(_DWORD *)(this + 16), 4, this + 24) )
    return 0;
  if ( *(_DWORD *)(this + 40) <= 5u )
    return sub_78BB75(20, 40);
  return sub_78BB75(10, 30);
}

// 78CD2B
_DWORD *__thiscall sub_78CD2B(_DWORD *this)
{
  sub_78CBD1(this, 2);
  *this = &CAIGoalFightEvaluator::`vftable';
  return this;
}

// 78CD59
int __thiscall sub_78CD59(_DWORD *this)
{
  *this = &CAIGoalFightEvaluator::`vftable';
  return sub_78CC22(this);
}

// 78CD7D
int __thiscall sub_78CD7D(int this)
{
  int v2; // edi
  int v3; // ebx

  v2 = sub_9DF38D(
         *(_DWORD *)(this + 12),
         0,
         &IAIAbleObject `RTTI Type Descriptor',
         &IGridBaseBombUseAbleObject `RTTI Type Descriptor',
         0);
  v3 = (*(int (__thiscall **)(int))(*(_DWORD *)v2 + 136))(v2);
  if ( v3 == (*(int (__thiscall **)(int))(*(_DWORD *)v2 + 132))(v2) )
    return 0;
  sub_78A89C((_DWORD *)(this + 24));
  if ( !(*(int (__thiscall **)(_DWORD, int, int))(**(_DWORD **)(this + 16) + 32))(*(_DWORD *)(this + 16), 1, this + 24) )
    return 0;
  if ( sub_788215(*(_DWORD *)(this + 20), 0) )
    return sub_78BB75(25, 45);
  return sub_78BB75(35, 55);
}

// 78CDF7
_DWORD *__thiscall sub_78CDF7(_DWORD *this)
{
  sub_78CBD1(this, 7);
  *this = &CAIGoalMoveAsideEvaluator::`vftable';
  return this;
}

// 78CE25
int __thiscall sub_78CE25(_DWORD *this)
{
  *this = &CAIGoalMoveAsideEvaluator::`vftable';
  return sub_78CC22(this);
}

// 78CE49
int __thiscall sub_78CE49(int this)
{
  int v2; // edi
  int result; // eax

  v2 = this + 24;
  sub_78A89C((_DWORD *)(this + 24));
  result = (*(int (__thiscall **)(_DWORD, int, int))(**(_DWORD **)(this + 16) + 32))(*(_DWORD *)(this + 16), 6, v2);
  if ( result )
  {
    if ( sub_788215(*(_DWORD *)(this + 20), 1) )
      return sub_78BB75(5, 30);
    else
      return sub_78BB75(5, 15);
  }
  return result;
}

// 78CE86
_DWORD *__thiscall sub_78CE86(_DWORD *this)
{
  sub_78CBD1(this, 8);
  *this = &CAIGoalPushBlockEvaluator::`vftable';
  return this;
}

// 78CEB4
int __thiscall sub_78CEB4(_DWORD *this)
{
  *this = &CAIGoalPushBlockEvaluator::`vftable';
  return sub_78CC22(this);
}

// 78CED8
int __thiscall sub_78CED8(int this)
{
  int v2; // edi
  int result; // eax

  v2 = this + 24;
  sub_78A89C((_DWORD *)(this + 24));
  result = (*(int (__thiscall **)(_DWORD, int, int))(**(_DWORD **)(this + 16) + 32))(*(_DWORD *)(this + 16), 7, v2);
  if ( result )
    return sub_78BB75(1, 10);
  return result;
}

// 78D45B
_DWORD *__thiscall sub_78D45B(_DWORD *this)
{
  int v2; // eax
  int v3; // eax
  int v4; // eax
  _BYTE v6[4]; // [esp+14h] [ebp-14h] BYREF
  _DWORD v7[3]; // [esp+18h] [ebp-10h] BYREF
  int v8; // [esp+24h] [ebp-4h]

  sub_78CBD1(this, 3);
  v8 = 0;
  *this = &CAIGoalGetItemEvaluator::`vftable';
  sub_4859A2(this + 13);
  LOBYTE(v8) = 1;
  v7[0] = 7;
  v2 = sub_78C06B(this + 13, v7);
  sub_48547F(this + 13, (int)v6, v2, 0);
  v7[0] = 8;
  v3 = sub_78C06B(this + 13, v7);
  sub_48547F(this + 13, (int)v6, v3, 0);
  v7[0] = 11;
  v4 = sub_78C06B(this + 13, v7);
  sub_48547F(this + 13, (int)v6, v4, 0);
  return this;
}

// 78D1D8
int __thiscall sub_78D1D8(_DWORD *this)
{
  *this = &CAIGoalGetItemEvaluator::`vftable';
  sub_48594A((int)(this + 13));
  return sub_78CC22(this);
}

// 78D51A
int __thiscall sub_78D51A(_DWORD *this, int *a2)
{
  int *v3; // edi
  int v4; // eax
  int v5; // eax
  int v6; // ecx
  int v7; // edx
  int v8; // ebx
  int v9; // eax
  int v10; // edx
  int v11; // esi
  int v12; // edi
  char *v13; // ebx
  unsigned int v14; // esi
  unsigned int i; // edi
  bool v16; // cc
  char *v18; // [esp+10h] [ebp-24h] BYREF
  char *v19; // [esp+14h] [ebp-20h]
  int v20; // [esp+18h] [ebp-1Ch]
  int v21; // [esp+20h] [ebp-14h] BYREF
  _DWORD v22[3]; // [esp+24h] [ebp-10h] BYREF
  int v23; // [esp+30h] [ebp-4h]

  v3 = (int *)sub_9DF38D(
                this[3],
                0,
                &IAIAbleObject `RTTI Type Descriptor',
                &IGridBaseBombUseAbleObject `RTTI Type Descriptor',
                0);
  v18 = 0;
  v19 = 0;
  v20 = 0;
  v23 = 0;
  v4 = *(_DWORD *)this[3];
  v22[0] = this[3];
  v5 = (*(int (__stdcall **)(_DWORD))(v4 + 56))(0);
  v6 = v22[0];
  v7 = *(_DWORD *)v22[0];
  v22[0] = v5;
  v8 = (*(int (__thiscall **)(int))(v7 + 52))(v6) - v5;
  v9 = (*(int (__thiscall **)(_DWORD))(*(_DWORD *)this[3] + 36))(this[3]);
  v10 = *v3;
  v22[0] = v9;
  v11 = (*(int (__thiscall **)(int *))(v10 + 144))(v3) - v9;
  v22[0] = (*(int (__thiscall **)(int *))(*v3 + 140))(v3);
  v12 = v22[0] - (*(int (__thiscall **)(int *))(*v3 + 132))(v3);
  v22[0] = v8 + 1;
  v21 = 112;
  sub_78D3CE((int *)&v18, &v21);
  v21 = 2;
  v22[0] = v8;
  sub_78D3CE((int *)&v18, &v21);
  v22[0] = v11 + 1;
  v21 = 5;
  sub_78D3CE((int *)&v18, &v21);
  v21 = 1;
  v22[0] = v11;
  sub_78D3CE((int *)&v18, &v21);
  v21 = 0;
  v22[0] = v12;
  sub_78D3CE((int *)&v18, &v21);
  v21 = 117;
  v22[0] = 10;
  sub_78D3CE((int *)&v18, &v21);
  v21 = 123;
  v22[0] = 10;
  sub_78D3CE((int *)&v18, &v21);
  v13 = v18;
  v14 = (v19 - v18) >> 3;
  sub_78CFC1((int *)v18, (int *)v19, v14, (unsigned __int8 (__cdecl *)(int *, int *))sub_78BBB2);
  v22[0] = 10;
  sub_414F70(a2, v22);
  for ( i = 0; i < v14; ++i )
  {
    v16 = *(_DWORD *)&v13[8 * i + 4] <= 0;
    v22[0] = *(_DWORD *)&v13[8 * i];
    if ( !v16 )
      sub_41D3CB(a2, v22);
  }
  v23 = -1;
  return sub_78CF03((int *)&v18);
}

// 78D754
int __thiscall sub_78D754(int this)
{
  int v2; // edx
  int v3; // ecx
  int v5; // edi
  int *v6; // ecx
  int v7; // eax
  unsigned int v8; // edi
  int *v9; // ecx
  int v10; // edx
  int v11; // eax
  int v12; // edx
  unsigned int v13; // eax
  unsigned int v14; // ecx
  _DWORD *v15; // edi
  int v16; // eax
  const char *v17; // ecx
  int v18; // edi
  int *v19; // ecx
  int v20; // eax
  int v21; // eax
  const char *v22; // ecx
  int v23; // [esp-14h] [ebp-80h]
  _DWORD v24[6]; // [esp-4h] [ebp-70h] BYREF
  int v25; // [esp+14h] [ebp-58h] BYREF
  int v26; // [esp+18h] [ebp-54h]
  int v27; // [esp+1Ch] [ebp-50h]
  int v28; // [esp+24h] [ebp-48h] BYREF
  int v29; // [esp+28h] [ebp-44h]
  int v30; // [esp+2Ch] [ebp-40h]
  int *v31; // [esp+34h] [ebp-38h] BYREF
  _DWORD *v32; // [esp+38h] [ebp-34h] BYREF
  int v33; // [esp+3Ch] [ebp-30h]
  int v34[10]; // [esp+40h] [ebp-2Ch] BYREF
  int v35; // [esp+68h] [ebp-4h]

  sub_78A89C((_DWORD *)(this + 24));
  if ( !(*(int (__thiscall **)(_DWORD))(**(_DWORD **)(this + 12) + 128))(*(_DWORD *)(this + 12)) )
  {
    v5 = sub_8F2ADB(dword_E6092C);
    v28 = 0;
    v29 = 0;
    v30 = 0;
    v35 = 0;
    v6 = *(int **)(this + 16);
    v7 = *v6;
    v24[1] = v6;
    v24[0] = v6;
    v32 = v24;
    (*(void (**)(void))(v7 + 48))();
    LOBYTE(v35) = 1;
    v23 = *(_DWORD *)(this + 12);
    LOBYTE(v35) = 0;
    if ( sub_79AEEC(v23, v5, &v28, (char)v24, v24[0]) )
    {
      v25 = 0;
      v26 = 0;
      v27 = 0;
      LOBYTE(v35) = 2;
      sub_78D51A((_DWORD *)this, &v25);
      if ( sub_788215(*(_DWORD *)(this + 20), 2) || (v33 = 0, v8 = (v26 - v25) >> 2, (v32 = (_DWORD *)v8) == 0) )
      {
        v12 = v28;
LABEL_21:
        v18 = 0;
        if ( (v29 - v12) >> 5 )
        {
          v33 = 0;
          while ( 1 )
          {
            v19 = *(int **)(this + 12);
            v20 = *v19;
            v32 = *(_DWORD **)(v33 + v12 + 24);
            if ( (*(int (__thiscall **)(int *, _DWORD *))(v20 + 172))(v19, v32) )
            {
              if ( *sub_4853FB((_DWORD *)(this + 52), &v31, (int *)&v32) == *(int **)(this + 56) )
                break;
            }
            v12 = v28;
            v33 += 32;
            if ( ++v18 >= (unsigned int)((v29 - v28) >> 5) )
              goto LABEL_26;
          }
          sub_78D213((_DWORD *)(this + 24), (_DWORD *)(v28 + 32 * v18));
          v21 = sub_789F9C(v34, (_DWORD *)(this + 24));
          LOBYTE(v35) = 4;
          if ( *(_DWORD *)(v21 + 20) < 0x10u )
            v22 = (const char *)v21;
          else
            v22 = *(const char **)v21;
          nullsub_52(*(_DWORD *)(this + 4), "%s : %s", aCaigoalgetitem, v22);
          LOBYTE(v35) = 2;
          sub_40121B(v34, 1, 0);
          sub_78BB75(20, 40);
          LOBYTE(v35) = 0;
          sub_414B9F(&v25);
          goto LABEL_4;
        }
LABEL_26:
        LOBYTE(v35) = 0;
      }
      else
      {
        while ( 1 )
        {
          v9 = *(int **)(this + 12);
          v24[0] = *(_DWORD *)(v25 + 4 * v33);
          v10 = *v9;
          v31 = (int *)(v25 + 4 * v33);
          v11 = (*(int (__thiscall **)(int *, _DWORD))(v10 + 172))(v9, v24[0]);
          v12 = v28;
          if ( v11 )
          {
            v13 = (v29 - v28) >> 5;
            v14 = 0;
            if ( v13 )
              break;
          }
LABEL_13:
          if ( ++v33 >= v8 )
            goto LABEL_21;
        }
        v15 = (_DWORD *)(v28 + 24);
        while ( *v31 != *v15 )
        {
          ++v14;
          v15 += 8;
          if ( v14 >= v13 )
          {
            v8 = (unsigned int)v32;
            goto LABEL_13;
          }
        }
        sub_78D213((_DWORD *)(this + 24), (_DWORD *)(v28 + 32 * v14));
        v16 = sub_789F9C(v34, (_DWORD *)(this + 24));
        LOBYTE(v35) = 3;
        if ( *(_DWORD *)(v16 + 20) < 0x10u )
          v17 = (const char *)v16;
        else
          v17 = *(const char **)v16;
        nullsub_52(*(_DWORD *)(this + 4), "%s : %s", aCaigoalgetitem, v17);
        LOBYTE(v35) = 2;
        sub_40121B(v34, 1, 0);
        sub_78BB75(30, 50);
        LOBYTE(v35) = 0;
      }
      sub_414B9F(&v25);
    }
LABEL_4:
    v35 = -1;
    sub_78D71A(&v28);
  }
  return sub_9DB5CB(v3, v2);
}

// 793DF6
bool __cdecl sub_793DF6(_DWORD *a1, _DWORD *a2)
{
  int v2; // esi
  int v3; // esi
  unsigned int v5; // esi

  v2 = sub_793AF3(a1);
  if ( v2 == sub_793AF3(a2) )
  {
    v3 = sub_793AE2(a1);
    return v3 < sub_793AE2(a2);
  }
  else
  {
    v5 = sub_793AF3(a1);
    return v5 < sub_793AF3(a2);
  }
}

// 7980A2
int *__thiscall sub_7980A2(_DWORD *this, int *a2, int *a3, int *a4, int *a5)
{
  int v5; // edi
  unsigned int v6; // eax
  int *result; // eax
  int *v8; // ebx
  BOOL v9; // esi
  char v10; // al
  int v11; // esi
  int v12; // eax
  int v13; // eax
  int v14; // ebx
  int v15[2]; // [esp+Ch] [ebp-1Ch] BYREF
  int v16; // [esp+14h] [ebp-14h]
  unsigned int v17; // [esp+18h] [ebp-10h]
  int v18; // [esp+1Ch] [ebp-Ch]
  _DWORD *v19; // [esp+20h] [ebp-8h]
  int v20; // [esp+24h] [ebp-4h]

  v20 = 0;
  v5 = *a3;
  v6 = a3[1];
  v19 = this;
  v17 = v6;
  do
  {
    result = (int *)sub_794B11(v19, a2, v20);
    v8 = result;
    a3 = result;
    if ( result )
    {
      result = (int *)sub_793A42(result);
      if ( !result )
      {
        v9 = sub_793999(a2, 1, v20);
        v10 = sub_793D20(v20);
        result = (int *)sub_793999(v8, 1, v10);
        if ( v9 )
        {
          if ( result )
          {
            sub_7938C8(v8, v15);
            v11 = sub_793AE2(a2) + 1;
            v16 = sub_793AF3(a2);
            v12 = (*(int (__thiscall **)(int))(*(_DWORD *)v5 + 128))(v5);
            result = (int *)sub_793D84(v19, v15, 1, v12 == 0);
            if ( !result )
            {
              v18 = sub_8F2ADB(dword_E6092C);
              v13 = (*(int (__thiscall **)(int))(*(_DWORD *)v5 + 88))(v5);
              result = (int *)sub_794CB3(v8, v17, v18 + v11 * v13 / 0x1Eu);
              if ( result )
              {
                if ( sub_7939D5(v8) )
                {
                  if ( !sub_7938FB(v8) )
                  {
                    sub_79769A(a5, &a3);
                    v8 = a3;
                  }
                }
                v14 = sub_794CD1(v19, v8);
                sub_79769A(a4, &a3);
                sub_793A25(a3);
                sub_793ABF(a3, (int)a2);
                sub_793AD5(a3, v11);
                result = (int *)sub_793AE6(a3, v16 + v14);
              }
            }
          }
        }
      }
    }
    ++v20;
  }
  while ( v20 <= 3 );
  return result;
}

// 79AEEC
BOOL __thiscall sub_79AEEC(int *this, int a2, unsigned int a3, int *a4, int a5, volatile signed __int32 *a6)
{
  _DWORD *v8; // eax
  volatile signed __int32 *v10; // ecx
  int *v11; // edi
  int v12; // eax
  unsigned int v13; // ecx
  unsigned int v14; // esi
  int v15; // eax
  unsigned int v16; // edi
  _DWORD *v17; // edi
  int v18; // eax
  int v19; // eax
  volatile signed __int32 *v20; // ecx
  int v21; // eax
  BOOL v22; // esi
  volatile signed __int32 *v23; // [esp-8h] [ebp-88h] BYREF
  volatile signed __int32 *v24; // [esp-4h] [ebp-84h]
  _DWORD v25[6]; // [esp+10h] [ebp-70h] BYREF
  int v26; // [esp+28h] [ebp-58h]
  volatile signed __int32 *v27[5]; // [esp+30h] [ebp-50h] BYREF
  _DWORD *v28; // [esp+44h] [ebp-3Ch] BYREF
  int v29; // [esp+48h] [ebp-38h]
  int v30; // [esp+4Ch] [ebp-34h]
  int *v31; // [esp+54h] [ebp-2Ch] BYREF
  int *v32; // [esp+58h] [ebp-28h]
  int v33; // [esp+5Ch] [ebp-24h]
  int v34[2]; // [esp+64h] [ebp-1Ch] BYREF
  int v35[4]; // [esp+6Ch] [ebp-14h] BYREF
  int v36; // [esp+7Ch] [ebp-4h]
  _DWORD *v37; // [esp+88h] [ebp+8h]
  unsigned int v38; // [esp+8Ch] [ebp+Ch]
  _DWORD *v39; // [esp+8Ch] [ebp+Ch]
  int v40; // [esp+8Ch] [ebp+Ch]

  v36 = 0;
  (*(void (__thiscall **)(int, int *))(*(_DWORD *)a2 + 100))(a2, v35);
  v8 = (_DWORD *)sub_793CED(this, v35[0], v35[1]);
  v37 = v8;
  if ( !v8 || sub_793F27(v8, a3) )
  {
    v36 = -1;
    if ( a6 )
      sub_401BFB(a6);
    return 0;
  }
  else
  {
    sub_79854F(v37, this + 15);
    v24 = v10;
    v23 = v10;
    sub_78F8FE((int *)&v23, &a5);
    LOBYTE(v36) = 0;
    sub_797344((int *)v27, a2, a3, (int)v23, v24);
    v11 = 0;
    v32 = 0;
    v33 = 0;
    v31 = 0;
    LOBYTE(v36) = 5;
    v12 = this[15];
    v38 = 0;
    if ( (this[16] - v12) >> 2 )
    {
      do
      {
        sub_7980A2(this, *(int **)(v12 + 4 * v38), (int *)v27, this + 15, (int *)&v31);
        v12 = this[15];
        v13 = (this[16] - v12) >> 2;
        if ( v13 >= 0x64 )
          break;
        ++v38;
      }
      while ( v38 < v13 );
      v11 = v32;
    }
    sub_799B0A(v31, v11, (unsigned __int8 (__cdecl *)(int, int))sub_793DF6);
    v14 = 0;
    v15 = 0;
    v29 = 0;
    v28 = 0;
    v30 = 0;
    LOBYTE(v36) = 6;
    v16 = v11 - v31;
    if ( v16 )
    {
      do
      {
        v39 = (_DWORD *)v31[v14];
        sub_798C48(v25);
        LOBYTE(v36) = 7;
        v26 = sub_7939C4(v39);
        sub_798074((int)v39, v25);
        sub_79AE89((int *)&v28, v25);
        LOBYTE(v36) = 6;
        sub_78AABE(v25);
        ++v14;
      }
      while ( v14 < v16 );
      v15 = v29;
    }
    v17 = v28;
    v18 = (v15 - (int)v28) >> 5;
    if ( v18 )
    {
      v40 = v18;
      do
      {
        v19 = sub_78AB05(v17);
        v20 = *(volatile signed __int32 **)v19;
        v21 = *(_DWORD *)(v19 + 4);
        v24 = v20;
        v23 = v20;
        v34[1] = v21;
        v34[0] = (int)v20;
        sub_78F8FE((int *)&v23, &a5);
        LOBYTE(v36) = 6;
        if ( !sub_79AC4A(this, v34, (int)v23, v24) )
        {
          sub_798C48(v25);
          LOBYTE(v36) = 10;
          v26 = v17[6];
          sub_799A42(v25, v17);
          sub_79AE89(a4, v25);
          LOBYTE(v36) = 6;
          sub_78AABE(v25);
        }
        v17 += 8;
        --v40;
      }
      while ( v40 );
    }
    v22 = *a4 != a4[1];
    LOBYTE(v36) = 5;
    sub_78D71A(&v28);
    LOBYTE(v36) = 4;
    sub_79586C((int *)&v31);
    LOBYTE(v36) = 0;
    sub_79570D(v27);
    v36 = -1;
    if ( a6 )
      sub_401BFB(a6);
    return v22;
  }
}