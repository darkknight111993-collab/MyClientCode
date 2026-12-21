// 799BB2
int *__thiscall sub_799BB2(int *this)
{
  *this = (int)&CGridMan::`vftable';
  this[1] = 0;
  this[2] = 0;
  this[3] = 0;
  this[4] = 0;
  sub_799A8C(this + 7);
  sub_799A8C(this + 11);
  this[15] = 0;
  this[16] = 0;
  this[17] = 0;
  sub_7964F0(this + 15, 0x67u);
  return this;
}

// 799C10
int __thiscall sub_799C10(int *this)
{
  _DWORD *v2; // edi

  *this = (int)&CGridMan::`vftable';
  sub_7939DF();
  if ( this[1] )
    sub_9E0611(this[1]);
  v2 = (_DWORD *)this[2];
  this[1] = 0;
  if ( v2 )
  {
    sub_798C76(v2);
    sub_9DADB6(v2);
  }
  this[2] = 0;
  sub_79586C(this + 15);
  sub_79967D((int)(this + 11));
  return sub_79967D((int)(this + 7));
}

// 794ADC
_DWORD *__thiscall sub_794ADC(_DWORD *this, int a2, int a3, _DWORD *a4, int a5, int a6)
{
  _DWORD *result; // eax

  result = this;
  *this = 0;
  this[1] = 0;
  *this = *a4;
  this[1] = a4[1];
  this[2] = a2;
  this[3] = a3;
  this[4] = a5;
  this[5] = a6;
  return result;
}

// 7938FB
int __thiscall sub_7938FB(_DWORD *this)
{
  return *(_DWORD *)(dword_EA5734 + 4 * (*this + dword_EA5728 * this[1]));
}

// 793911
int __thiscall sub_793911(_DWORD *this)
{
  return this[2];
}

// 79396B
BOOL __thiscall sub_79396B(_DWORD *this)
{
  return *(_DWORD *)(dword_EA5738 + 4 * (*this + dword_EA5728 * this[1])) != 0;
}

// 7939B3
int __thiscall sub_7939B3(_DWORD *this)
{
  return this[3];
}

// 793B15
int __thiscall sub_793B15(_DWORD *this)
{
  return this[5];
}

// 793B89
int __thiscall sub_793B89(_DWORD *this, int a2)
{
  _DWORD *v2; // edx
  int result; // eax
  _DWORD *v4; // ecx
  _DWORD *v5; // ecx

  sub_79394A(this);
  v2[2] = a2;
  result = v2[3];
  if ( result )
  {
    if ( result == 2 )
      return sub_7939B7(v2, 0);
    if ( result == 3 )
    {
      result = v2[11];
      if ( result != -1 )
      {
        v2[11] = --result;
        if ( !result )
          return sub_7939B7(v2, 0);
      }
    }
  }
  else
  {
    sub_7939C8(v2, -1);
    result = sub_793B15(v4);
    if ( result != 2 )
      return sub_793B08(v5, 0);
  }
  return result;
}

// 793D20
int __usercall sub_793D20@<eax>(int a1@<eax>)
{
  return (a1 + 2) % 4;
}

// 793D34
BOOL __thiscall sub_793D34(_DWORD *this, int a2, int a3, int a4, int a5)
{
  _DWORD *v5; // eax
  _DWORD *v6; // esi
  int v8; // eax

  v5 = (_DWORD *)sub_793D17(this, a2, a3);
  v6 = v5;
  if ( !v5 )
    return 1;
  v8 = sub_7939B3(v5);
  if ( v8 == 1 )
    return 1;
  if ( v8 <= 1 )
    return a4 && sub_79396B(v6);
  if ( v8 <= 3 )
  {
    if ( !a5 )
      return a4 && sub_79396B(v6);
    return 1;
  }
  if ( v8 == 4 )
    return 1;
  return a4 && sub_79396B(v6);
}

// 793DC7
int __cdecl sub_793DC7(_DWORD *a1, unsigned int a2)
{
  int v3; // eax

  if ( a2 < sub_793911(a1) + 26 )
    return 0;
  v3 = sub_7938FB(a1);
  if ( a2 > v3 + 70 )
    return 0;
  else
    return v3 - a2 + 70;
}

// 793E62
int __stdcall sub_793E62(int *a1, unsigned int a2, unsigned int a3, _DWORD *a4)
{
  int v4; // edi
  int v5; // esi
  int v7; // [esp+Ch] [ebp-8h] BYREF

  v4 = sub_7938FB(a1);
  v5 = sub_793911(a1);
  sub_7938C8(a1, &v7);
  if ( v5 && a2 < v5 + 26 )
  {
    *a4 = 5 * (v5 - a2 + 26);
    return 0;
  }
  if ( v4 && a3 > v4 + 40 )
  {
    *a4 = a3 - v4 - 40;
    return 0;
  }
  if ( sub_793B15(a1) == 2 )
  {
    *a4 = 1000;
    return 0;
  }
  *a4 = 0;
  return 1;
}

// 793F27
BOOL __stdcall sub_793F27(_DWORD *a1, unsigned int a2)
{
  return a2 < sub_793911(a1) + 26;
}

// 794B11
int __thiscall sub_794B11(_DWORD *this, int *a2, int a3)
{
  int result; // eax
  int v5; // [esp+10h] [ebp-14h] BYREF
  int v6; // [esp+14h] [ebp-10h]
  int v7; // [esp+20h] [ebp-4h]

  if ( (dword_EA575C & 1) == 0 )
  {
    dword_EA575C |= 1u;
    dword_EA573C = -1;
    dword_EA5748 = -1;
    dword_EA5740 = 0;
    dword_EA5744 = 0;
    dword_EA574C = 1;
    dword_EA5750 = 0;
    dword_EA5754 = 0;
    dword_EA5758 = 1;
    v7 = -1;
  }
  sub_7938C8(a2, &v5);
  sub_A20F40(8 * a3 + 15357756);
  result = sub_793CC7(this, v5, v6);
  if ( result )
    return sub_793CED(this, v5, v6);
  return result;
}

// 794BAE
int __thiscall sub_794BAE(_DWORD *this, int *a2, int a3)
{
  return sub_794B11(this, a2, a3);
}

// 794BB7
int __thiscall sub_794BB7(_DWORD *this, int *a2, int *a3, int a4)
{
  int *v4; // esi
  int v6; // ebx
  int v7; // edi
  int *v8; // eax
  int *v9; // eax
  int v10; // [esp+4h] [ebp-1Ch] BYREF
  int v11; // [esp+Ch] [ebp-14h] BYREF
  int v12; // [esp+10h] [ebp-10h]
  int v13; // [esp+14h] [ebp-Ch] BYREF
  int v14; // [esp+18h] [ebp-8h]
  _DWORD *v15; // [esp+1Ch] [ebp-4h]

  v4 = a2;
  v15 = this;
  if ( a2 == a3 )
    return 1;
  sub_7938C8(a2, &v11);
  sub_7938C8(a3, &v13);
  if ( v11 == v13 )
  {
    v6 = 2 * (v12 - v14 <= 0) + 1;
  }
  else
  {
    if ( v12 != v14 )
      return 0;
    if ( v11 - v13 <= 0 )
      v6 = 2;
    else
      v6 = 0;
  }
  v7 = 0;
  if ( a4 > 0 )
  {
    while ( 1 )
    {
      v8 = (int *)sub_794BAE(v15, v4, v6);
      v4 = v8;
      if ( !v8 )
        break;
      if ( v8 == a3 )
        return 1;
      v9 = sub_7938C8(v8, &v10);
      if ( !sub_793D84(v15, v9, 0, 1) && ++v7 < a4 )
        continue;
      return 0;
    }
  }
  return 0;
}

// 794C6B
int __thiscall sub_794C6B(_DWORD *this, int *a2)
{
  int v2; // ebx
  int i; // edi
  int *v5; // eax
  int *v6; // eax
  int v8; // [esp+Ch] [ebp-8h] BYREF

  v2 = 0;
  for ( i = 0; i <= 3; ++i )
  {
    v5 = (int *)sub_794BAE(this, a2, i);
    if ( v5 )
    {
      v6 = sub_7938C8(v5, &v8);
      if ( !sub_793D84(this, v6, 1, 1) )
        ++v2;
    }
  }
  return v2;
}

// 794CB3
int __stdcall sub_794CB3(int *a1, unsigned int a2, unsigned int a3)
{
  int v4; // [esp+0h] [ebp-4h] BYREF

  v4 = 0;
  return sub_793E62(a1, a2, a3, &v4);
}

// 794D06
int __thiscall sub_794D06(_DWORD *this, int *a2, unsigned int a3, int a4, int a5)
{
  int result; // eax
  int *v7; // esi
  int *v8; // eax
  int *v9; // eax
  _DWORD v10[2]; // [esp+4h] [ebp-8h] BYREF
  int i; // [esp+14h] [ebp+8h]

  result = sub_793D17(this, *a2, a2[1]);
  if ( result )
  {
    v7 = (int *)sub_794BAE(this, (int *)result, a4);
    if ( v7 && (v8 = sub_7938C8(v7, v10), sub_793D84(this, v8, 1, 1)) )
    {
      for ( i = 0; i < a5 - 1; ++i )
      {
        v7 = (int *)sub_794BAE(this, v7, a4);
        if ( !v7 )
          break;
        v9 = sub_7938C8(v7, v10);
        if ( !sub_793D84(this, v9, 1, 1) && (sub_794C6B(this, v7) || !sub_7938FB(v7)) && !sub_793F27(v7, a3) )
          return 1;
      }
      return 0;
    }
    else
    {
      return 0;
    }
  }
  return result;
}

// 796297
int __thiscall sub_796297(_DWORD *this, _DWORD *a2, unsigned int a3, _DWORD *a4, _DWORD *a5, _DWORD *a6)
{
  int v6; // edx
  int v7; // ecx
  int v8; // eax
  _DWORD *v9; // edi
  int v10; // eax
  bool v11; // cc
  _DWORD *v12; // eax
  char v13; // cl
  int v15; // [esp+18h] [ebp-58h]
  int v17; // [esp+20h] [ebp-50h]
  int i; // [esp+24h] [ebp-4Ch]
  _DWORD v19[7]; // [esp+28h] [ebp-48h] BYREF
  _DWORD v20[10]; // [esp+44h] [ebp-2Ch] BYREF
  int v21; // [esp+6Ch] [ebp-4h]

  v6 = 0;
  *a4 = 0;
  *a5 = 0;
  *a6 = 0;
  v7 = *a2 - 2;
  for ( i = v7; i <= *a2 + 2; ++i )
  {
    v8 = a2[1];
    v7 = v8 - 2;
    v17 = v8 - 2;
    if ( v8 - 2 <= v8 + 2 )
    {
      do
      {
        if ( sub_793CC7(this, i, v17) && !sub_793D34(this, i, v17, 0, 1) )
        {
          v9 = (_DWORD *)sub_793CED(this, i, v17);
          v15 = sub_7938FB(v9);
          v10 = sub_793911(v9);
          if ( v15 || (v11 = a3 <= v10 + 26, v12 = a4, v11) )
            v12 = a5;
          ++*v12;
          if ( sub_79396B(v9) )
          {
            sub_793C5E(v9, (int)v19);
            v21 = 0;
            nullsub_52();
            v21 = -1;
            sub_40121B(v19, 1, 0);
            ++*a6;
          }
          else
          {
            sub_793C5E(v9, (int)v20);
            v21 = 1;
            nullsub_52();
            v21 = -1;
            sub_40121B(v20, v13, 0);
          }
        }
        ++v17;
      }
      while ( v17 <= a2[1] + 2 );
    }
  }
  return sub_9DB5CB(v7, v6);
}

// 797E56
int __thiscall sub_797E56(int this, int *a2, unsigned int a3, int a4, int a5, int a6, _DWORD *a7)
{
  int *v7; // esi
  int result; // eax
  unsigned int v10; // eax
  int v11; // eax
  int *v12; // esi
  int v13; // edi
  _DWORD *v14; // ebx
  char v15; // al
  _BYTE v16[8]; // [esp+Ch] [ebp-14h] BYREF
  int v17[3]; // [esp+14h] [ebp-Ch] BYREF

  v7 = a2;
  v17[2] = this;
  sub_7938C8(a2, v17);
  result = sub_793D84((_DWORD *)this, v17, 0, 1);
  if ( !result )
  {
    v10 = sub_7938FB(v7);
    if ( v10 && v10 < a3 )
      sub_7938DC(v7, v10);
    else
      sub_7938DC(v7, a3);
    v11 = sub_795B99(a7, &a2);
    sub_797088(a7, (int)v16, v11, 0);
    result = sub_79396B(v7);
    if ( result )
    {
      result = sub_793934(v7);
      v12 = (int *)result;
      if ( result )
      {
        sub_7934E3(*(_DWORD ****)(this + 8), result);
        result = sub_793CED((_DWORD *)this, *v12, v12[1]);
        if ( result )
          result = sub_798D25(result, v12[5], a3, a6, a7);
      }
    }
    if ( a4 )
    {
      v13 = a5;
      result = sub_794B11((_DWORD *)this, a2, a5);
      v14 = (_DWORD *)result;
      if ( result )
      {
        a2 = (int *)sub_793999(a2, 256, v13);
        v15 = sub_793D20(v13);
        result = sub_793999(v14, 256, v15);
        if ( a2 )
        {
          if ( result )
            return sub_797E56(v14, a3, a4 - 1, v13, a6, a7);
        }
      }
    }
  }
  return result;
}

// 79820A
int *__thiscall sub_79820A(_DWORD *this, int *a2, unsigned int a3, int a4, char a5, volatile signed __int32 *a6)
{
  int v7; // ebx
  int *result; // eax
  int *v9; // esi
  int *v10; // eax
  int v11; // [esp+10h] [ebp-18h] BYREF
  int *v12; // [esp+18h] [ebp-10h] BYREF
  int v13; // [esp+24h] [ebp-4h]

  v7 = 0;
  v13 = 0;
  do
  {
    result = (int *)sub_794B11(this, a2, v7);
    v9 = result;
    v12 = result;
    if ( result )
    {
      result = (int *)sub_793A42(result);
      if ( !result )
      {
        v10 = sub_7938C8(v9, &v11);
        result = (int *)sub_793D84(this, v10, 1, 1);
        if ( !result )
        {
          result = (int *)sub_7938FB(v9);
          if ( !result )
          {
            result = (int *)(sub_793911(v9) + 26);
            if ( a3 >= (unsigned int)result )
            {
              sub_797743(a4, &v12);
              result = (int *)sub_793A25(v9);
            }
          }
        }
      }
    }
    ++v7;
  }
  while ( v7 <= 3 );
  v13 = -1;
  if ( a6 )
    return (int *)sub_401BFB(a6);
  return result;
}

// 798D25
int *__thiscall sub_798D25(_DWORD *this, int *a2, int a3, unsigned int a4, _DWORD *a5, _DWORD *a6)
{
  _DWORD *v6; // esi
  int *result; // eax
  int v8; // edi
  int v9; // eax
  unsigned int v10; // eax
  int v11; // eax
  int *v12; // ebx
  char v13; // al
  _BYTE v14[4]; // [esp+4h] [ebp-Ch] BYREF
  int *v15; // [esp+8h] [ebp-8h] BYREF
  _DWORD *v16; // [esp+Ch] [ebp-4h]

  v6 = a5;
  v16 = this;
  result = *sub_7964B1(a5, &v15, (int *)&a2);
  if ( result == (int *)v6[1] )
  {
    v8 = 0;
    v9 = sub_795B99(v6, &a2);
    sub_797088(v6, (int)v14, v9, 0);
    v10 = sub_7938FB(a2);
    if ( !v10 || v10 >= a4 )
      v10 = a4;
    sub_7938DC(a2, v10);
    v11 = sub_795B99(a6, &a2);
    sub_797088(a6, (int)v14, v11, 0);
    do
    {
      result = (int *)sub_794B11(v16, a2, v8);
      v12 = result;
      if ( result )
      {
        v15 = (int *)sub_793999(a2, 256, v8);
        v13 = sub_793D20(v8);
        result = (int *)sub_793999(v12, 256, v13);
        if ( v15 )
        {
          if ( result )
            result = (int *)sub_797E56((int)v16, v12, a4, a3 - 1, v8, (int)a5, a6);
        }
      }
      ++v8;
    }
    while ( v8 <= 3 );
  }
  return result;
}

// 798E02
int __thiscall sub_798E02(_DWORD *this, int a2, unsigned int a3, _DWORD *a4)
{
  int v5; // edx
  int v6; // ecx
  int v7; // eax
  int v8; // eax
  int *v9; // eax
  int i; // ecx
  int v11; // esi
  int v12; // edi
  int v13; // eax
  int v14; // edx
  int v15; // ecx
  int *v16; // ecx
  int v17; // ecx
  int *v18; // ecx
  int v19; // edi
  int v20; // esi
  _DWORD *v21; // eax
  _DWORD *v22; // eax
  _DWORD v24[2]; // [esp+10h] [ebp-68h] BYREF
  int v25; // [esp+18h] [ebp-60h]
  int v26; // [esp+1Ch] [ebp-5Ch]
  _DWORD *v27; // [esp+20h] [ebp-58h] BYREF
  _DWORD *v28; // [esp+24h] [ebp-54h]
  int v29; // [esp+28h] [ebp-50h]
  _DWORD *v30; // [esp+30h] [ebp-48h]
  _DWORD *v31; // [esp+34h] [ebp-44h]
  _DWORD *v32; // [esp+38h] [ebp-40h] BYREF
  int v33; // [esp+3Ch] [ebp-3Ch]
  int j; // [esp+40h] [ebp-38h]
  int v35; // [esp+44h] [ebp-34h]
  int v36; // [esp+48h] [ebp-30h] BYREF
  _DWORD v37[10]; // [esp+4Ch] [ebp-2Ch]
  int v38; // [esp+74h] [ebp-4h]

  v30 = this;
  v31 = a4;
  if ( sub_A21360(a2) >= 0 && sub_A21370(a2) >= 0 )
  {
    v7 = sub_A21380(a2);
    v6 = 40 * this[3];
    if ( v7 <= v6 )
    {
      v8 = sub_A21390(a2);
      v6 = 40 * this[3];
      if ( v8 <= v6 )
      {
        v9 = &v36;
        for ( i = 3; i >= 0; --i )
        {
          *v9 = 0;
          v9[1] = 0;
          v9 += 2;
        }
        v33 = 0;
        v11 = sub_A21370(a2) / 40;
        j = sub_A21390(a2) / 40;
        v12 = sub_A21360(a2) / 40;
        v13 = sub_A21380(a2) / 40;
        v14 = j;
        v35 = 1;
        v36 = v12;
        v37[0] = v11;
        if ( v11 != j )
        {
          v35 = 2;
          v37[1] = v12;
          v37[2] = j;
        }
        if ( v12 != v13 )
        {
          v15 = v35++;
          v16 = &v37[2 * v15 - 1];
          *v16 = v13;
          v16[1] = v11;
          if ( v11 != v14 )
          {
            v17 = v35++;
            v18 = &v37[2 * v17 - 1];
            *v18 = v13;
            v18[1] = v14;
          }
        }
        v27 = 0;
        v28 = 0;
        v29 = 0;
        v38 = 0;
        for ( j = 0; j < v35; ++j )
        {
          v19 = v37[2 * j];
          v20 = v37[2 * j - 1];
          v21 = (_DWORD *)sub_793D17(v30, v20, v19);
          v32 = v21;
          if ( v21 && !sub_794CB3(v21, a3, a3) )
          {
            v32 = (_DWORD *)sub_793DC7(v32, a3);
            sub_798A6E((int *)&v27, &v32);
            v24[0] = 40 * v20;
            v24[1] = 40 * v19;
            v25 = 40;
            v26 = 40;
            sub_A21800(a2);
            sub_A21950(v24);
            v33 += v25 * v26;
          }
        }
        if ( v33 >= 2 * *(_DWORD *)(a2 + 8) * *(_DWORD *)(a2 + 12) / 3 )
        {
          v22 = sub_79478B(v27, v28);
          if ( v22 == v28 )
            *v31 = 0;
          else
            *v31 = *v22;
        }
        v38 = -1;
        sub_79677D((int *)&v27);
      }
    }
  }
  return sub_9DB5CB(v6, v5);
}

// 799014
int __thiscall sub_799014(_DWORD *this, int a2, unsigned int a3, int *a4, int a5, volatile signed __int32 *a6)
{
  unsigned int v6; // edi
  int *v7; // esi
  int *v8; // eax
  volatile signed __int32 *v9; // ecx
  bool v10; // zf
  int v11; // ecx
  int *v12; // esi
  volatile signed __int32 *v13; // ecx
  int v14; // ebx
  int *v15; // esi
  int v16; // eax
  volatile signed __int32 *v18; // [esp-8h] [ebp-48h] BYREF
  volatile signed __int32 *v19; // [esp-4h] [ebp-44h] BYREF
  _DWORD v20[4]; // [esp+10h] [ebp-30h] BYREF
  unsigned int v21; // [esp+20h] [ebp-20h]
  int v22; // [esp+28h] [ebp-18h] BYREF
  int *v23; // [esp+2Ch] [ebp-14h]
  _DWORD *v24; // [esp+30h] [ebp-10h]
  int v25; // [esp+3Ch] [ebp-4h]

  v24 = this;
  v6 = 0;
  v25 = 0;
  v7 = a4;
  v8 = sub_7938C8(a4, &v22);
  if ( sub_793D84(v24, v8, 1, 1) || sub_7938FB(v7) || sub_793B15(v7) == 4 )
  {
    v25 = -1;
    v9 = a6;
    v10 = a6 == 0;
LABEL_12:
    if ( !v10 )
      sub_401BFB(v9);
    return 0;
  }
  v23 = (int *)&v19;
  sub_7968E1(v20, v11);
  LOBYTE(v25) = 5;
  sub_793A5C();
  sub_797743((int)v20, &a4);
  sub_793A25(v7);
  if ( v21 )
  {
    do
    {
      v12 = *(int **)sub_798B5D(v20, v6);
      v19 = v13;
      v18 = v13;
      v23 = (int *)&v18;
      sub_78F8FE((int *)&v18, &a5);
      LOBYTE(v25) = 5;
      sub_79820A(v24, v12, a3, (int)v20, (char)v18, v19);
      if ( v21 > 0x14 )
        break;
      ++v6;
    }
    while ( v6 < v21 );
  }
  v14 = 0;
  if ( !v21 )
  {
LABEL_11:
    LOBYTE(v25) = 0;
    sub_798B2E(v20);
    v25 = -1;
    v9 = a6;
    v10 = a6 == 0;
    goto LABEL_12;
  }
  while ( 1 )
  {
    v15 = *(int **)sub_798B5D(v20, v14);
    v16 = (*(int (__thiscall **)(int))(*(_DWORD *)a2 + 36))(a2);
    if ( !sub_794BB7(v24, a4, v15, v16) )
      break;
    if ( ++v14 >= v21 )
      goto LABEL_11;
  }
  LOBYTE(v25) = 0;
  sub_798B2E(v20);
  v25 = -1;
  if ( a6 )
    sub_401BFB(a6);
  return 1;
}

// 79942D
int __thiscall sub_79942D(_DWORD *this, int a2, unsigned int a3)
{
  int result; // eax
  volatile signed __int32 *v5; // ecx
  int *v6; // ebx
  volatile signed __int32 *v7; // [esp-8h] [ebp-34h] BYREF
  volatile signed __int32 *v8; // [esp-4h] [ebp-30h]
  int v9[2]; // [esp+10h] [ebp-1Ch] BYREF
  int v10[4]; // [esp+18h] [ebp-14h] BYREF
  int v11; // [esp+28h] [ebp-4h]

  (*(void (__thiscall **)(int, int *))(*(_DWORD *)a2 + 100))(a2, v10);
  result = sub_793CED(this, v10[0], v10[1]);
  v6 = (int *)result;
  if ( result )
  {
    v9[0] = 0;
    v9[1] = 0;
    v11 = 1;
    v8 = v5;
    v7 = v5;
    sub_78F8FE((int *)&v7, v9);
    LOBYTE(v11) = 1;
    return sub_799014(this, a2, a3, v6, (int)v7, v8);
  }
  return result;
}

// 799565
int __thiscall sub_799565(_DWORD *this, int *a2, unsigned int a3, unsigned int a4, int a5, volatile signed __int32 *a6)
{
  int v7; // edi
  int *v8; // esi
  volatile signed __int32 *v9; // ecx
  bool v10; // zf
  int *v11; // eax
  int v12; // ecx
  int *v13; // esi
  volatile signed __int32 *v14; // ecx
  volatile signed __int32 *v16; // [esp-8h] [ebp-44h] BYREF
  volatile signed __int32 *v17; // [esp-4h] [ebp-40h] BYREF
  _DWORD v18[4]; // [esp+10h] [ebp-2Ch] BYREF
  unsigned int v19; // [esp+20h] [ebp-1Ch]
  _DWORD v20[4]; // [esp+28h] [ebp-14h] BYREF
  int v21; // [esp+38h] [ebp-4h]

  v7 = 0;
  v21 = 0;
  v8 = (int *)sub_793CED(this, *a2, a2[1]);
  a2 = v8;
  if ( !v8 || (v11 = sub_7938C8(v8, v20), sub_793D84(this, v11, 1, 1)) || sub_7938FB(v8) )
  {
    v21 = -1;
    v9 = a6;
    v10 = a6 == 0;
LABEL_9:
    if ( !v10 )
      sub_401BFB(v9);
    return 0;
  }
  v20[1] = &v17;
  sub_7968E1(v18, v12);
  LOBYTE(v21) = 5;
  sub_793A5C();
  sub_797743((int)v18, &a2);
  sub_793A25(v8);
  if ( !v19 )
  {
LABEL_8:
    LOBYTE(v21) = 0;
    sub_798B2E(v18);
    v21 = -1;
    v9 = a6;
    v10 = a6 == 0;
    goto LABEL_9;
  }
  while ( 1 )
  {
    v13 = *(int **)sub_798B5D(v18, v7);
    v17 = v14;
    v16 = v14;
    a2 = (int *)&v16;
    sub_78F8FE((int *)&v16, &a5);
    LOBYTE(v21) = 5;
    sub_79820A(this, v13, a3, (int)v18, (char)v16, v17);
    if ( v19 > a4 )
      break;
    if ( ++v7 >= v19 )
      goto LABEL_8;
  }
  LOBYTE(v21) = 0;
  sub_798B2E(v18);
  v21 = -1;
  if ( a6 )
    sub_401BFB(a6);
  return 1;
}

// 799C96
int __thiscall sub_799C96(_DWORD *this)
{
  int v2; // ecx
  int *i; // edi
  int *v4; // ebx
  _DWORD *v5; // eax
  int *v6; // edi
  _DWORD *v7; // ebx
  int *v8; // edi
  unsigned int v9; // edi
  int **v10; // eax
  int *v11; // ebx
  int v13; // [esp-4h] [ebp-58h] BYREF
  _DWORD v14[4]; // [esp+10h] [ebp-44h] BYREF
  _DWORD *v15; // [esp+20h] [ebp-34h] BYREF
  _DWORD *v16; // [esp+24h] [ebp-30h]
  int v17; // [esp+28h] [ebp-2Ch]
  int *v18[3]; // [esp+30h] [ebp-24h] BYREF
  int *v19; // [esp+3Ch] [ebp-18h] BYREF
  int *v20; // [esp+40h] [ebp-14h] BYREF
  int *v21; // [esp+44h] [ebp-10h] BYREF
  int v22; // [esp+50h] [ebp-4h]

  sub_793A7D();
  sub_793A9E();
  sub_797673(this + 7);
  v20 = &v13;
  sub_795889(v18, v2);
  v22 = 1;
  sub_793888(this[2], v18);
  for ( i = (int *)*v18[0]; i != v18[0]; i = (int *)*i )
  {
    v4 = (int *)i[2];
    v5 = (_DWORD *)sub_793CED(this, *v4, v4[1]);
    if ( v5 )
      sub_793915(v5, (int)v4);
  }
  v15 = 0;
  v16 = 0;
  v17 = 0;
  LOBYTE(v22) = 2;
  sub_799A8C(v14);
  LOBYTE(v22) = 3;
  v21 = (int *)*v18[0];
  if ( v21 == v18[0] )
    goto LABEL_11;
  do
  {
    v6 = (int *)v21[2];
    v20 = (int *)sub_793CED(this, *v6, v6[1]);
    if ( v20 )
    {
      v7 = v6 + 4;
      sub_798D25(this, v20, v6[5], v6[4], v14, this + 7);
      v8 = (int *)this[12];
      if ( *sub_7964B1(this + 11, &v19, (int *)&v20) != v8 )
        sub_798AC8((int *)&v15, v7);
    }
    v21 = (int *)*v21;
  }
  while ( v21 != v18[0] );
  if ( v15 == v16 )
  {
LABEL_11:
    LOBYTE(v22) = 2;
    sub_79967D((int)v14);
    LOBYTE(v22) = 1;
    sub_79677D((int *)&v15);
    v22 = 5;
  }
  else
  {
    v9 = *sub_79478B(v15, v16);
    v10 = (int **)this[12];
    v21 = *v10;
    if ( v21 != (int *)v10 )
    {
      do
      {
        v11 = (int *)v21[3];
        if ( !sub_7939B3(v11) )
          sub_798D25(this, v11, 1, v9, v14, this + 7);
        sub_794EE5(&v21);
      }
      while ( v21 != (int *)this[12] );
    }
    LOBYTE(v22) = 2;
    sub_79967D((int)v14);
    LOBYTE(v22) = 1;
    sub_79677D((int *)&v15);
    v22 = 7;
  }
  sub_793282(v18);
  v22 = -1;
  return sub_9DADB6(v18[0]);
}

// 799E3A
int __thiscall sub_799E3A(int this, int a2, int a3, int i, int a5)
{
  int result; // eax
  int *v7; // edi
  int v8; // ebx
  int v9; // eax
  int *v10; // edi
  char *v11; // eax
  int v12; // eax
  int v13; // [esp+10h] [ebp-24h] BYREF
  int *v14; // [esp+14h] [ebp-20h]
  int v15[4]; // [esp+20h] [ebp-14h] BYREF
  int v16; // [esp+30h] [ebp-4h]

  result = sub_793CC7((_DWORD *)this, a3, i);
  if ( result )
  {
    v7 = (int *)sub_793CED((_DWORD *)this, a3, i);
    result = sub_79396B(v7);
    if ( result )
    {
      v8 = sub_793934(v7);
      sub_7934E3(*(_DWORD ****)(this + 8), v8);
      result = *(_DWORD *)(v8 + 8);
      if ( result == a2 )
      {
        sub_799A8C(&v13);
        v16 = 0;
        sub_79739E(this, v7, a5, (int)&v13);
        v9 = *v14;
        for ( i = v9; (int *)i != v14; v9 = i )
        {
          v10 = *(int **)(v9 + 12);
          sub_7939B3(v10);
          sub_793B89(v10, a5);
          sub_7938C8(v10, v15);
          v11 = sub_71F9C2(*(char **)(this + 24), v15[1], v15[0]);
          if ( v11 )
          {
            v12 = sub_5B61B4(v11);
            sub_7939C8(v10, v12);
          }
          sub_794EE5(&i);
        }
        sub_799C96((_DWORD *)this);
        ++*(_DWORD *)(this + 20);
        v16 = -1;
        return sub_79967D((int)&v13);
      }
    }
  }
  return result;
}

// 79A241
int __thiscall sub_79A241(_DWORD *this, int a2, int a3, int a4, int a5, int a6, int a7, _DWORD *a8)
{
  int v9; // ebx
  int v10; // edi
  int result; // eax
  _DWORD *v12; // ecx
  _DWORD *v13; // edi
  int **v14; // ecx
  int *v15; // eax
  int *v16; // edi
  int **v17; // eax
  _DWORD *v18; // eax
  int v19; // eax
  _DWORD *v20; // ecx
  _DWORD v21[4]; // [esp+10h] [ebp-30h] BYREF
  _BYTE v22[8]; // [esp+20h] [ebp-20h] BYREF
  _DWORD v23[2]; // [esp+28h] [ebp-18h] BYREF
  _DWORD *v24; // [esp+30h] [ebp-10h]
  int v25; // [esp+3Ch] [ebp-4h]

  v9 = a5;
  v10 = a4;
  result = sub_793CED(this, a4, a5);
  v24 = (_DWORD *)result;
  if ( result )
  {
    v23[0] = v10;
    v23[1] = v9;
    v12 = (_DWORD *)sub_9DBE57(24);
    a5 = (int)v12;
    v13 = 0;
    v25 = 0;
    if ( v12 )
      v13 = sub_794ADC(v12, a2, a3, v23, a7, a6);
    v25 = -1;
    v14 = (int **)this[2];
    if ( a2 == -1 )
    {
      sub_793814(v14, (int)v13);
    }
    else
    {
      sub_7936EF(v14, a3);
      sub_79378C((_DWORD *)this[2], (int)v13);
    }
    sub_79973F(v21, (int)(this + 7));
    v25 = 2;
    sub_799C96(this);
    v15 = (int *)this[8];
    a3 = *v15;
    if ( (int *)a3 != v15 )
    {
      do
      {
        v16 = *(int **)(a3 + 12);
        a5 = (int)v16;
        v17 = sub_7964B1(v21, (int **)&a6, &a5);
        if ( *v17 == (int *)v21[1] )
        {
          v18 = sub_7938C8(v16, v23);
          v19 = sub_5AFE30(a8, v18);
          sub_5B0ED8(a8, (int)v22, v19, 0);
        }
        sub_794EE5(&a3);
      }
      while ( a3 != this[8] );
    }
    v20 = v24;
    ++this[5];
    if ( sub_793B37(v20) )
      sub_799E3A((int)this, a2, a4, v9, a7);
    v25 = -1;
    return sub_79967D((int)v21);
  }
  return result;
}

// 79A866
int __thiscall sub_79A866(_DWORD *this, int *a2, int a3, int a4)
{
  int result; // eax
  _DWORD *v5; // esi
  int v6; // ecx
  int v7; // ebx
  _DWORD *v8; // edi
  _DWORD *v9; // esi
  int *v10; // esi
  int *v11; // edi
  int v12; // ecx
  int v13; // eax
  int v14; // edx
  _DWORD *i; // edi
  int v16; // eax
  _DWORD v17[5]; // [esp-4h] [ebp-4Ch] BYREF
  _DWORD *v18[3]; // [esp+10h] [ebp-38h] BYREF
  int v19[3]; // [esp+1Ch] [ebp-2Ch] BYREF
  int v20; // [esp+28h] [ebp-20h] BYREF
  _DWORD v21[2]; // [esp+30h] [ebp-18h] BYREF
  _DWORD *v22; // [esp+38h] [ebp-10h]
  int v23; // [esp+44h] [ebp-4h]

  v22 = this;
  result = sub_793CED(this, *a2, a2[1]);
  v5 = (_DWORD *)result;
  a2 = (int *)result;
  if ( result )
  {
    sub_793A5C();
    v21[1] = v17;
    sub_795908(v19, v6);
    v7 = 1;
    v23 = 1;
    sub_793A25(v5);
    sub_793ABF(v5, 0);
    sub_793AD5(v5, 0);
    v17[0] = &a2;
    v8 = (_DWORD *)(v19[0] + 4);
    v9 = sub_796A64(v19, v19[0], *(_DWORD *)(v19[0] + 4), &a2);
    sub_795090(v19, 1u);
    *v8 = v9;
    *(_DWORD *)v9[1] = v9;
    v10 = *(int **)v19[0];
    if ( *(_DWORD *)v19[0] != v19[0] )
    {
      while ( 1 )
      {
        v17[0] = a3;
        v11 = (int *)v10[2];
        sub_7938C8(v11, &v20);
        if ( sub_A20E40(v17[0]) )
        {
          v13 = sub_793AE2(v11);
          if ( v13 < a4 )
          {
            v23 = 2;
            goto LABEL_11;
          }
        }
        a2 = v17;
        sub_795908(v18, v12);
        LOBYTE(v23) = 4;
        sub_79949B(v22, v11, (int *)v18);
        for ( i = (_DWORD *)*v18[0]; i != v18[0]; i = (_DWORD *)*i )
        {
          a2 = (int *)i[2];
          sub_7938C8(a2, v21);
          v16 = sub_A21010(v21);
          sub_793AF7(a2, v16);
        }
        sub_79A3F4((int)v18, v14, (int (__cdecl *)(int, int))sub_793CA8);
        sub_797A69(v19, *v10, *(_DWORD **)v18[0], v18[0], a3);
        if ( v19[1] > 0x28u )
          break;
        LOBYTE(v23) = 6;
        sub_79663E(v18);
        LOBYTE(v23) = 1;
        sub_9DADB6(v18[0]);
        v10 = (int *)*v10;
        if ( v10 == (int *)v19[0] )
          goto LABEL_13;
      }
      LOBYTE(v23) = 5;
      sub_79663E(v18);
      LOBYTE(v23) = 1;
      sub_9DADB6(v18[0]);
    }
LABEL_13:
    v23 = 7;
    v7 = 0;
LABEL_11:
    sub_79663E(v19);
    v23 = -1;
    sub_9DADB6(v19[0]);
    return v7;
  }
  return result;
}

// 79AA0D
int __thiscall sub_79AA0D(_DWORD *this, int *a2, int a3, int ***a4, volatile signed __int32 *a5)
{
  int **v5; // esi
  int v6; // edi
  _DWORD v8[2]; // [esp+10h] [ebp-18h] BYREF
  _DWORD *v9; // [esp+18h] [ebp-10h]
  int v10; // [esp+24h] [ebp-4h]

  v9 = this;
  v10 = 0;
  if ( !a4 || (v5 = (int **)**a4, v5 == *a4) )
  {
LABEL_7:
    v10 = -1;
    if ( a5 )
      sub_401BFB(a5);
    return 0;
  }
  else
  {
    while ( 1 )
    {
      if ( (*(int (__thiscall **)(int *))(*v5[2] + 136))(v5[2]) )
      {
        (*(void (__thiscall **)(int *, _DWORD *))(*v5[2] + 100))(v5[2], v8);
        v6 = sub_9DF661(a2[1] - v8[1]);
        if ( sub_9DF661(*a2 - v8[0]) + v6 <= a3 )
        {
          if ( sub_79A866(v9, a2, (int)v8, a3) )
            break;
        }
      }
      v5 = (int **)*v5;
      if ( v5 == *a4 )
        goto LABEL_7;
    }
    v10 = -1;
    if ( a5 )
      sub_401BFB(a5);
    return 1;
  }
}

// 79AABD
int __thiscall sub_79AABD(_DWORD *this, int *a2, int a3, int a4, int a5, volatile signed __int32 *a6)
{
  volatile signed __int32 *v7; // ecx
  int ***v9; // [esp+0h] [ebp-28h] BYREF
  volatile signed __int32 *v10; // [esp+4h] [ebp-24h]
  int ****v11; // [esp+18h] [ebp-10h]
  int v12; // [esp+24h] [ebp-4h]

  v12 = 0;
  v11 = &v9;
  sub_78F8FE((int *)&v9, &a5);
  LOBYTE(v12) = 0;
  if ( sub_796401(this, a2, a3, v9, v10)
    || (v10 = v7, v9 = (int ***)v7, sub_78F8FE((int *)&v9, &a5), LOBYTE(v12) = 0, sub_79AA0D(this, a2, a4, v9, v10)) )
  {
    v12 = -1;
    if ( a6 )
      sub_401BFB(a6);
    return 1;
  }
  else
  {
    v12 = -1;
    if ( a6 )
      sub_401BFB(a6);
    return 0;
  }
}

// 79ABC2
int __thiscall sub_79ABC2(_DWORD *this, int *a2, int a3, volatile signed __int32 *a4)
{
  int v5; // eax
  volatile signed __int32 *v6; // ecx
  int *v8; // eax
  int ***v9; // [esp-8h] [ebp-30h] BYREF
  volatile signed __int32 *v10; // [esp-4h] [ebp-2Ch]
  _DWORD v11[5]; // [esp+10h] [ebp-18h] BYREF
  int v12; // [esp+24h] [ebp-4h]

  v12 = 0;
  v5 = sub_794C6B(this, a2);
  if ( !v5
    || v5 <= 1
    && (v10 = v6,
        v9 = (int ***)v6,
        v11[2] = &v9,
        sub_78F8FE((int *)&v9, &a3),
        LOBYTE(v12) = 3,
        v8 = sub_7938C8(a2, v11),
        LOBYTE(v12) = 0,
        sub_79AA0D(this, v8, 4, v9, v10)) )
  {
    v12 = -1;
    if ( a4 )
      sub_401BFB(a4);
    return 1;
  }
  else
  {
    v12 = -1;
    if ( a4 )
      sub_401BFB(a4);
    return 0;
  }
}

// 79AC4A
int __thiscall sub_79AC4A(_DWORD *this, int *a2, int a3, volatile signed __int32 *a4)
{
  volatile signed __int32 *v5; // ecx
  int *v6; // edi
  int v8; // esi
  volatile signed __int32 *v9; // [esp-8h] [ebp-24h] BYREF
  volatile signed __int32 *v10; // [esp-4h] [ebp-20h]
  int v11; // [esp+18h] [ebp-4h]

  v11 = 0;
  v6 = (int *)sub_793CED(this, *a2, a2[1]);
  if ( v6 )
  {
    v10 = v5;
    v9 = v5;
    sub_78F8FE((int *)&v9, &a3);
    LOBYTE(v11) = 0;
    v8 = sub_79ABC2(this, v6, (int)v9, v10);
    v11 = -1;
    if ( a4 )
      sub_401BFB(a4);
    return v8;
  }
  else
  {
    v11 = -1;
    if ( a4 )
      sub_401BFB(a4);
    return 0;
  }
}