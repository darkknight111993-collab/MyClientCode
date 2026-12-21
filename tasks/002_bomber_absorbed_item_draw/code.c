// 595F46
int __thiscall sub_595F46(_DWORD *this, int a2)
{
  int result; // eax
  int v3; // ecx

  result = sub_594D4A(this);
  if ( result )
  {
    result = a2;
    *(_DWORD *)(v3 + 9892) = 0;
    *(_DWORD *)(v3 + 9896) = a2;
  }
  return result;
}

// 59900F
int __fastcall sub_59900F(_DWORD *a1, int a2, int a3)
{
  int v4; // eax
  _DWORD *v5; // eax
  int v6; // edi
  int v7; // esi
  double v8; // st7
  int v9; // eax
  int v10; // eax
  int v12; // [esp+8h] [ebp-54h]
  int v13; // [esp+Ch] [ebp-50h]
  _DWORD *v14; // [esp+10h] [ebp-4Ch]
  int v15; // [esp+28h] [ebp-34h] BYREF
  int v16; // [esp+2Ch] [ebp-30h] BYREF
  _DWORD v17[10]; // [esp+30h] [ebp-2Ch] BYREF
  int v18; // [esp+58h] [ebp-4h]

  if ( a1[2335] != -1 )
  {
    sub_6E2075(a1[2469]);
    v4 = sub_89AF47(a1[2335]);
    if ( v4 != -1 )
    {
      v5 = (_DWORD *)sub_89CA61(v17, v4);
      v18 = 0;
      if ( v5[5] >= 0x10u )
        v5 = (_DWORD *)*v5;
      v14 = v5;
      sub_8D8A48();
      v6 = sub_8D98E8(v14);
      v18 = -1;
      sub_40121B(v17, 1, 0);
      sub_58D66D(a1, &v16, &v15);
      v16 += 12;
      v7 = *(_DWORD *)(v6 + 56);
      v8 = dbl_C34088;
      v9 = sub_9DC010(v6, 0, 153, dbl_C34088);
      v10 = sub_9DC010(v9, v12, v13, v8 * (double)*(int *)(v7 + 32));
      sub_A270D0(a3, v16, v15, v10);
    }
  }
  return sub_9DB5CB(a1, a2);
}

// 594D4A
int __thiscall sub_594D4A(_DWORD *this)
{
  return this[2333];
}

// 594DAF
int __thiscall sub_594DAF(_DWORD *this)
{
  return this[2336];
}

// 594866
int __thiscall sub_594866(_DWORD *this, int a2)
{
  int result; // eax

  result = a2;
  this[2336] = a2;
  return result;
}

// 5B5828
int __thiscall sub_5B5828(_DWORD *this, int a2, int a3, int a4)
{
  int v5; // ecx
  int v6; // eax
  int v7; // edx
  int result; // eax

  v5 = this[45];
  this[58] = 0;
  this[57] = 0;
  this[63] = 0;
  this[64] = a2;
  this[65] = a3;
  v6 = this[44];
  this[62] = v5;
  this[60] = a4;
  v7 = *this;
  *((_BYTE *)this + 236) = 1;
  this[61] = v6;
  (*(void (__thiscall **)(_DWORD *, int, int))(v7 + 104))(this, v6, v5);
  result = (*(int (__thiscall **)(_DWORD *, _DWORD))(*this + 92))(this, 0);
  this[37] = 1000000;
  return result;
}

// 5B58E1
int __thiscall sub_5B58E1(_DWORD *this)
{
  return this[60];
}

// 5B590C
int __thiscall sub_5B590C(_DWORD *this)
{
  return this[47];
}

// 5B5FC0
int __thiscall sub_5B5FC0(_DWORD *this)
{
  int result; // eax

  sub_5B5D09(this);
  sub_5B5D09(this);
  sub_5B5D09(this);
  sub_5B5D09(this);
  sub_5B5D09(this);
  result = sub_5B5D09(this);
  this[37] = 0;
  return result;
}

// 5AA2F4
_DWORD *__thiscall sub_5AA2F4(_DWORD *this)
{
  sub_A67870();
  *this = &CGOCharDecoratorSet::`vftable';
  sub_9DC18E(this + 2, 212, 9, sub_5AA26B, sub_41AF67);
  this[480] = 0;
  *((_BYTE *)this + 1916) = 1;
  return this;
}

// 5AA26B
int __thiscall sub_5AA26B(int this)
{
  sub_5A9280((_DWORD *)this);
  *(_DWORD *)this = &CGOCharDecoratorFollower::`vftable';
  *(_DWORD *)(this + 8) = &CGOCharDecoratorFollower::`vftable';
  sub_5AA0CA((_DWORD *)(this + 180));
  *(_WORD *)(this + 196) = 256;
  *(_BYTE *)(this + 198) = 0;
  *(_DWORD *)(this + 168) = 0;
  *(_DWORD *)(this + 172) = 0;
  *(_DWORD *)(this + 176) = 0;
  return this;
}

// 5A9280
_DWORD *__thiscall sub_5A9280(_DWORD *this)
{
  sub_58D298(this);
  *this = &CGOCharDecorator::`vftable';
  this[2] = &CGOCharDecorator::`vftable';
  this[37] = 0;
  this[41] = 0;
  return this;
}

// 5A941E
int __thiscall sub_5A941E(char *this, int a2, int a3)
{
  char *v3; // esi
  int v4; // edi
  int result; // eax

  v3 = this + 8;
  v4 = 9;
  do
  {
    result = (*(int (__thiscall **)(char *, int, int))(*(_DWORD *)v3 + 104))(v3, a2, a3);
    v3 += 212;
    --v4;
  }
  while ( v4 );
  return result;
}

// 5A9AB0
int __thiscall sub_5A9AB0(volatile signed __int32 **this)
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

// 5A9B85
int __thiscall sub_5A9B85(_DWORD *this, int a2)
{
  int result; // eax
  int v4; // edx

  result = sub_414543((int)(this + 7));
  if ( *((_BYTE *)this + 144) )
  {
    v4 = *this;
    this[37] = a2;
    return (*(int (__thiscall **)(_DWORD *, int))(v4 + 92))(this, a2);
  }
  return result;
}

// 5A9BE6
void __thiscall sub_5A9BE6(volatile signed __int32 **this, int a2)
{
  volatile signed __int32 **v2; // esi
  int v3; // edi

  if ( *((_BYTE *)this + 1916) )
  {
    v2 = this + 2;
    v3 = 9;
    do
    {
      if ( sub_5A9AB0(v2) )
        (*((void (__thiscall **)(volatile signed __int32 **, int))*v2 + 39))(v2, a2);
      v2 += 53;
      --v3;
    }
    while ( v3 );
  }
}

// 5A9C8B
int __thiscall sub_5A9C8B(volatile signed __int32 **this, int a2, int a3)
{
  volatile signed __int32 **v3; // esi
  int v4; // edi
  int result; // eax

  v3 = this + 2;
  v4 = 9;
  do
  {
    result = sub_5A9AB0(v3);
    if ( result )
    {
      if ( a3 || (result = sub_5A9B7D(v3), a2 != result) )
        result = sub_5A9B85(v3, a2);
    }
    v3 += 53;
    --v4;
  }
  while ( v4 );
  return result;
}

// 5A9CCC
void __thiscall sub_5A9CCC(volatile signed __int32 **this, int a2)
{
  volatile signed __int32 **v2; // esi
  int v3; // edi

  if ( *((_BYTE *)this + 1916) )
  {
    v2 = this + 2;
    v3 = 9;
    do
    {
      if ( sub_5A9AB0(v2) )
        (*((void (__thiscall **)(volatile signed __int32 **, int))*v2 + 41))(v2, a2);
      v2 += 53;
      --v3;
    }
    while ( v3 );
  }
}

// 5A9F3E
int __thiscall sub_5A9F3E(volatile signed __int32 **this)
{
  volatile signed __int32 **v2; // esi
  int v3; // edi

  if ( !*((_BYTE *)this + 1916) )
    return 0;
  v2 = this + 2;
  v3 = 9;
  do
  {
    if ( sub_5A9AB0(v2) )
      (*((void (__thiscall **)(volatile signed __int32 **))*v2 + 21))(v2);
    v2 += 53;
    --v3;
  }
  while ( v3 );
  return 4;
}

// 5A96B1
char __thiscall sub_5A96B1(int this, int a2)
{
  int v3; // eax
  int v5; // [esp+10h] [ebp-14h] BYREF
  volatile signed __int32 *v6; // [esp+14h] [ebp-10h]
  int v7; // [esp+20h] [ebp-4h]

  LOBYTE(v3) = sub_58D719((volatile signed __int32 **)this, (int)&v5);
  v7 = 0;
  if ( v5 )
  {
    v3 = sub_5C37ED(*(_DWORD *)(this + 148));
    if ( v3 == 1 )
      LOBYTE(v3) = sub_58DA94((volatile signed __int32 **)this, a2);
  }
  v7 = -1;
  if ( v6 )
    LOBYTE(v3) = sub_401BFB(v6);
  return v3;
}

// 5A9601
char __thiscall sub_5A9601(int this, int a2)
{
  int v3; // eax
  int v5; // [esp+10h] [ebp-14h] BYREF
  volatile signed __int32 *v6; // [esp+14h] [ebp-10h]
  int v7; // [esp+20h] [ebp-4h]

  LOBYTE(v3) = sub_58D719((volatile signed __int32 **)this, (int)&v5);
  v7 = 0;
  if ( v5 )
  {
    v3 = sub_5C37ED(*(_DWORD *)(this + 148));
    if ( !v3 )
      LOBYTE(v3) = sub_58DA94((volatile signed __int32 **)this, a2);
  }
  v7 = -1;
  if ( v6 )
    LOBYTE(v3) = sub_401BFB(v6);
  return v3;
}


// 598F08 (tu IDA MCP - bo sung vi regex pack.py bo qua kieu tra ve ham)
int (__fastcall *__thiscall sub_598F08(_DWORD *this))(_DWORD)
{
  int (__fastcall *result)(_DWORD); // eax
  _DWORD *v3; // eax
  char v4; // al

  result = (int (__fastcall *)(_DWORD))sub_414543((int)(this + 2460));
  if ( (int)result <= 0 )
  {
    this[2335] = -1;
  }
  else
  {
    v3 = (_DWORD *)sub_6E2075((_DWORD *)this[2469]);
    this[2335] = sub_89C8C2(v3, (int)this, 0);
    v4 = sub_414543((int)(this + 2460));
    return sub_413F32(this + 2460, v4 - 1);
  }
  return result;
}
