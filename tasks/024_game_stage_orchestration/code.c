// task 024_game_stage_orchestration
// 700F05
int __thiscall sub_700F05(_DWORD *this)
{
  _DWORD *v1; // edi
  signed int v2; // eax
  int v3; // eax
  int result; // eax
  int v5; // [esp+10h] [ebp-3Ch]
  int v6; // [esp+30h] [ebp-1Ch]
  int v7; // [esp+3Ch] [ebp-10h]
  int v8; // [esp+40h] [ebp-Ch]

  v1 = this;
  sub_8EA0E1(dword_E60884);
  v8 = 0;
  if ( sub_8E78DB(dword_E60884) == 17 )
  {
    v1[5417] = sub_7E6E28();
    sub_683272(this, 25, 413, 442, 66, 0, 0, 0, 0, 0x400000, 2, 27, 481, 570, 12, 1, 2, dword_EEEBD8, dword_EEEBDC, 1);
    sub_67BE81(this, 145, 7, 565, 12);
    sub_A28030();
    this[5473] = sub_A28C50(aRpgRpgChatbg, 0, 0, 0);
    v1 = this;
LABEL_13:
    v8 = 1;
    goto LABEL_18;
  }
  v2 = sub_6DC025((void *)dword_E60930);
  v7 = sub_6DC339((_DWORD *)dword_E60930, v2);
  if ( sub_8E7E3F(dword_E60884) )
    goto LABEL_4;
  if ( sub_8E78DB(dword_E60884) == 18 || sub_8E78DB(dword_E60884) == 21 || sub_8E78DB(dword_E60884) == 25 )
  {
    v3 = sub_7E6DF2();
    goto LABEL_17;
  }
  if ( (unsigned __int8)sub_988CCC(v7) )
  {
    v1[5417] = sub_7E6E5C();
    if ( sub_99AEE3(dword_E60880) <= 1 )
    {
      v5 = 525;
      v6 = 457;
    }
    else
    {
      v5 = 500;
      v6 = 442;
    }
    sub_683272(this, 25, v6, 442, 66, 0, 0, 0, 0, 0x400000, 2, 27, v5, 570, 12, 1, 2, dword_EEEBD8, dword_EEEBDC, 1);
    sub_67BE81(this, 145, 7, 462, 12);
    v1 = this;
    goto LABEL_13;
  }
  if ( v7 != 114 )
LABEL_4:
    v3 = sub_7E6DBD();
  else
    v3 = sub_7E6E90();
LABEL_17:
  v1[5417] = v3;
LABEL_18:
  result = (*(int (__thiscall **)(_DWORD, _DWORD *))(*(_DWORD *)v1[5417] + 4))(v1[5417], v1);
  if ( !v8 )
  {
    sub_683272(this, 25, 463, 442, 66, 0, 0, 0, 0, 0x400000, 2, 25, 539, 438, 12, 1, 2, dword_EEEBD8, dword_EEEBDC, 1);
    return sub_67BE81(this, 647, 38, 140, 12);
  }
  return result;
}

// 70139A
int __thiscall sub_70139A(char *this, int a2)
{
  int result; // eax
  int *v3; // edi
  int v4; // esi
  int v5; // [esp+0h] [ebp-28h]
  int v6; // [esp+4h] [ebp-24h]
  int v8; // [esp+18h] [ebp-10h]

  result = sub_8E78DB(dword_E60884);
  if ( result == 17 )
  {
    v8 = 0;
    while ( 1 )
    {
      v3 = (int *)&this[4 * v8 + 21672];
      if ( *v3 )
        (**(void (__thiscall ***)(int, int))*v3)(*v3, 1);
      *v3 = 0;
      if ( !v8 )
        break;
      if ( v8 == 1 )
      {
        if ( !sub_A67890(1344) )
          goto LABEL_14;
        result = sub_7E36D6(v5, v6);
        goto LABEL_15;
      }
      result = v8 - 2;
      if ( v8 == 2 )
      {
        if ( sub_A67890(16236) )
        {
          result = sub_7E3A0E(v5, v6);
          goto LABEL_15;
        }
LABEL_14:
        result = 0;
        goto LABEL_15;
      }
LABEL_17:
      if ( ++v8 >= 3 )
        return result;
    }
    if ( !sub_A67890(3380) )
      goto LABEL_14;
    result = sub_7E54F0(v5, v6);
LABEL_15:
    v4 = result;
    if ( result )
    {
      result = (*(int (__thiscall **)(int, char *))(*(_DWORD *)result + 12))(result, this);
      *v3 = v4;
    }
    goto LABEL_17;
  }
  return result;
}

// 70C5DC
int __thiscall sub_70C5DC(_DWORD *this, int a2)
{
  int result; // eax
  _DWORD *v4; // eax
  _DWORD *v5; // edi
  _DWORD *v6; // eax
  _DWORD *v7; // edi
  signed int v8; // eax
  int v9; // [esp+4h] [ebp-4h] BYREF

  result = a2;
  if ( this[5402] != a2 )
  {
    if ( a2 )
    {
      if ( a2 == 1 )
      {
        sub_708772(this + 5404);
        v6 = (_DWORD *)this[5413];
        v7 = (_DWORD *)*v6;
        if ( (_DWORD *)*v6 != v6 )
        {
          do
          {
            v9 = v7[2];
            if ( v9 )
              sub_47AF33(this + 5404, this[5404], &v9);
            v7 = (_DWORD *)*v7;
          }
          while ( v7 != (_DWORD *)this[5413] );
        }
        sub_708772(this + 5413);
        this[5403] = this[5408];
        v8 = (*(int (__thiscall **)(_DWORD *, int))(*this + 608))(this, 1);
        sub_704E16(this, v8);
        sub_8E7A28(0);
        sub_8E7E46(1);
      }
      else if ( a2 != 2 )
      {
        result = a2 - 3;
        if ( a2 != 3 )
          return result;
        sub_708772(this + 5413);
        v4 = (_DWORD *)this[5404];
        v5 = (_DWORD *)*v4;
        if ( (_DWORD *)*v4 != v4 )
        {
          do
          {
            v9 = v5[2];
            if ( v9 )
              sub_47AF33(this + 5413, this[5413], &v9);
            v5 = (_DWORD *)*v5;
          }
          while ( v5 != (_DWORD *)this[5404] );
        }
        sub_708772(this + 5404);
        sub_704E16(this, this[5403]);
        this[5403] = -1;
        sub_8E7A28(0);
        sub_8E7E46(0);
      }
    }
    result = a2;
    this[5402] = a2;
  }
  return result;
}

// 70EEF3
int __stdcall sub_70EEF3(int a1)
{
  unsigned __int16 v1; // ax
  int v2; // esi
  signed int v3; // eax
  unsigned int v4; // eax
  char *v5; // eax
  __int64 v6; // rax
  int *v7; // eax
  int v8; // eax
  unsigned int v9; // eax
  const char *v10; // eax
  int v11; // edx
  int v12; // ecx
  int v14[6]; // [esp-20h] [ebp-98h] BYREF
  unsigned __int64 v15; // [esp-8h] [ebp-80h]
  int *v16; // [esp+10h] [ebp-68h]
  int v17[7]; // [esp+14h] [ebp-64h] BYREF
  int v18[7]; // [esp+30h] [ebp-48h] BYREF
  int v19[4]; // [esp+4Ch] [ebp-2Ch] BYREF
  unsigned int v20; // [esp+5Ch] [ebp-1Ch]
  unsigned int v21; // [esp+60h] [ebp-18h]
  int v22; // [esp+74h] [ebp-4h]

  v1 = sub_8E9977(dword_E60884);
  v2 = v1;
  v3 = sub_6DCD3E((_DWORD *)dword_E60930, v1);
  v21 = 15;
  v20 = 0;
  LOBYTE(v19[0]) = 0;
  v22 = 0;
  if ( v3 == -1 )
  {
    sub_4015E9(v18, (unsigned int)aEvent_0);
    LOBYTE(v22) = 1;
    v4 = sub_736FE3(v2);
    sub_4015E9(v17, v4);
    LOBYTE(v22) = 2;
    v5 = (char *)v18[0];
    if ( v18[5] < 0x10u )
      v5 = (char *)v18;
    HIDWORD(v15) = v18[4];
    LODWORD(v15) = 0;
    if ( sub_42B5E9(v17, v5, v15) != -1 )
    {
      v6 = sub_9DB6D0(aEventbgm);
      sub_401555(v19, SHIDWORD(v6), (unsigned int)aEventbgm, v6);
    }
    LOBYTE(v22) = 1;
    sub_40121B(v17, 1, 0);
    LOBYTE(v22) = 0;
    sub_40121B(v18, 1, 0);
  }
  else
  {
    v7 = sub_6DDBAB((_DWORD *)dword_E60930, v17, v3);
    LOBYTE(v22) = 3;
    sub_40E909(v19, v7);
    LOBYTE(v22) = 0;
    sub_40121B(v17, 1, 0);
    HIDWORD(v15) = sub_9DB6D0(aXmas);
    LODWORD(v15) = 0;
    if ( sub_42B5E9(v19, aXmas, v15) != -1 )
    {
      v8 = sub_9DEE5C() % 4;
      sub_A205F0(v19, "Carol%02d", v8);
    }
  }
  v9 = sub_9DB6D0((const char *)&dword_C10540);
  if ( sub_40E0D6(v19, 0, v20, (int)&dword_C10540, v9) )
  {
    v10 = (const char *)v19[0];
    if ( v21 < 0x10 )
      v10 = (const char *)v19;
    sub_A205F0(v19, "Mp3/%s", v10);
    HIDWORD(v15) = a1;
    v16 = v14;
    sub_4027AD(v14, v19);
    LOBYTE(v22) = 0;
    sub_67371F((int *)dword_E6083C, v14[0], v14[1], v14[2], v14[3], v14[4], v14[5], v15, SHIDWORD(v15));
  }
  v22 = -1;
  sub_40121B(v19, 1, 0);
  return sub_9DB5CB(v12, v11);
}

// 70572A
char __thiscall sub_70572A(_DWORD *this, int a2, int a3)
{
  unsigned int v4; // eax
  _DWORD *v5; // ecx
  int v6; // edx
  int v7; // edx
  int v8; // edx
  unsigned int v10[8]; // [esp+10h] [ebp-24h] BYREF
  int v11; // [esp+30h] [ebp-4h]

  LOBYTE(v4) = sub_6A32F1(this, a2, a3);
  v5 = (_DWORD *)this[5342];
  if ( v5 )
  {
    if ( !sub_6E1AB7(v5) )
    {
      sub_4E71E6(v10, 0x37u, 0x408u, 0x64u);
      v11 = 0;
      (*(void (__thiscall **)(_DWORD *))(*this + 644))(this);
      v11 = -1;
      sub_4E74FB(v10, v6);
    }
    if ( sub_6E19F6((_DWORD *)this[5342]) )
    {
      sub_4E71E6(v10, 0x37u, 0x413u, 0x64u);
      v11 = 1;
      (*(void (__thiscall **)(_DWORD *, int, int))(*this + 636))(this, a2, a3 - a2 + 1);
      v11 = -1;
      sub_4E74FB(v10, v7);
      v4 = sub_704EA8(this) - 1001;
      if ( v4 <= 0x2326 )
      {
        sub_4E71E6(v10, 0x37u, 0x41Fu, 0x64u);
        v11 = 2;
        sub_6734D5((int *)dword_E6083C, 165, 1, 0);
        v11 = -1;
        LOBYTE(v4) = sub_4E74FB(v10, v8);
      }
    }
    else
    {
      LOBYTE(v4) = (unsigned __int8)sub_704837(this);
    }
  }
  return v4;
}

// 71BF9A
int __thiscall sub_71BF9A(_DWORD *this, unsigned int a2, int a3)
{
  int v4; // ebx
  int result; // eax
  int v6; // edx
  unsigned int v7; // ebx

  sub_705E73();
  sub_445516(this + 5500);
  sub_940C7A(this[68]);
  sub_7060B2((int)this);
  v4 = 0;
  if ( a2 )
  {
    while ( 1 )
    {
      sub_70485C(this, (int)this);
      sub_701646(this);
      result = sub_414543((int)(this + 5343));
      if ( result )
        break;
      sub_701668();
      sub_718CF3(this);
      sub_70B57D((int)this);
      sub_708BF6(this);
      sub_6FFE5A(this);
      if ( ++v4 >= a2 )
        goto LABEL_4;
    }
  }
  else
  {
LABEL_4:
    sub_701673(this);
    sub_705942(this);
    sub_6FFE4C(this);
    sub_71B521(this);
    sub_6FFE7A((_DWORD **)this);
    sub_707535(this, v6);
    sub_703986(this);
    sub_715E1B(this, a2, a3);
    if ( a2 )
    {
      v7 = a2;
      do
      {
        sub_719C5D(this);
        --v7;
      }
      while ( v7 );
    }
    sub_8FE99F(31);
    sub_8FE8CE(1, -1);
    if ( sub_8FE911(2, 0) )
      sub_8FE8CE(3, -1);
    sub_8FE94F(4);
    return sub_8FEA1A();
  }
  return result;
}

// 708FFE
void __thiscall sub_708FFE(_DWORD *this, int a2, int a3)
{
  BOOL v4; // esi
  _DWORD *v5; // eax
  int v6; // eax
  int v7; // [esp+0h] [ebp-8h]

  sub_707F0F((int)this);
  sub_8ED35E(1);
  if ( sub_8DB058() )
  {
    sub_8F391D(20);
    sub_8F2F55(dword_E6092C);
  }
  else
  {
    sub_8F391D(11);
    sub_8F2F14(v7);
  }
  v4 = sub_414543((int)(this + 5343)) == 0;
  sub_413F32(this + 5343, 1);
  sub_672E6A(dword_E6083C, 0);
  if ( dword_E6101C )
  {
    if ( v4 )
    {
      v5 = (_DWORD *)sub_6FFFDB(this);
      v6 = sub_6E1F1C(v5);
      sub_4E744F(dword_E6101C, a2, a3, v6);
    }
  }
}

// 708BF6
_DWORD *__thiscall sub_708BF6(_DWORD *this)
{
  _DWORD *result; // eax
  _DWORD *v3; // esi
  int v4; // ecx

  result = (_DWORD *)this[5413];
  v3 = (_DWORD *)*result;
  if ( (_DWORD *)*result != result )
  {
    do
    {
      v4 = v3[2];
      if ( v4 )
        result = (_DWORD *)(*(int (__thiscall **)(int))(*(_DWORD *)v4 + 20))(v4);
      v3 = (_DWORD *)*v3;
    }
    while ( v3 != (_DWORD *)this[5413] );
  }
  return result;
}

// 6FFE5A
int __thiscall sub_6FFE5A(_DWORD *this)
{
  _DWORD *v1; // esi
  int v2; // edi
  int result; // eax

  v1 = this + 5418;
  v2 = 3;
  do
  {
    if ( *v1 )
      result = (*(int (__thiscall **)(_DWORD))(*(_DWORD *)*v1 + 16))(*v1);
    ++v1;
    --v2;
  }
  while ( v2 );
  return result;
}

// 70151D
int __thiscall sub_70151D(_DWORD *this)
{
  int result; // eax
  bool v2; // zf
  unsigned int v3; // eax
  _DWORD *v4; // eax
  unsigned int v5; // edi
  _DWORD *v6; // eax

  result = this[5498];
  if ( result )
  {
    v2 = (dword_EA4FB0 & 1) == 0;
    this[5498] = result - 1;
    if ( v2 )
    {
      dword_EA4FB0 |= 1u;
      dword_EA4F70[0] = this[5499];
      dword_EA4F74[0] = dword_EA4F70[0];
      dword_EA4F78 = this[5499];
      dword_EA4F7C = -dword_EA4F78;
      dword_EA4F84 = this[5499];
      dword_EA4F80 = -dword_EA4F84;
      dword_EA4F8C = -this[5499];
      dword_EA4F88 = 0;
      dword_EA4F90 = -this[5499];
      dword_EA4F94 = dword_EA4F90;
      dword_EA4F98 = this[5499];
      dword_EA4F9C = 0;
      dword_EA4FA4 = this[5499];
      dword_EA4FA0 = 0;
      dword_EA4FA8 = -this[5499];
      dword_EA4FAC = 0;
    }
    v3 = this[5498];
    if ( v3 )
    {
      v5 = (v3 / 3) & 7;
      v6 = (_DWORD *)sub_6FFFDB(this);
      result = sub_6E206E(v6);
      if ( result )
        return sub_7291A3(dword_EA4F70[2 * v5], dword_EA4F74[2 * v5]);
    }
    else
    {
      v4 = (_DWORD *)sub_6FFFDB(this);
      result = sub_6E206E(v4);
      if ( result )
        return sub_7291A3(0, 0);
    }
  }
  return result;
}

// 704E16
void __thiscall sub_704E16(_DWORD *this, signed int a2)
{
  if ( a2 >= 0 && a2 <= ((this[5410] - this[5409]) >> 2) - 1 )
  {
    this[5408] = a2;
    this[5407] = sub_704AC8(this, a2);
  }
}

// 6FFFF5
int __thiscall sub_6FFFF5(_DWORD *this)
{
  _DWORD *v2; // eax
  int result; // eax

  v2 = (_DWORD *)sub_6FFFDB(this);
  result = sub_6E1FF9(v2);
  if ( result != 1 || this[5402] != 1 )
    return 0;
  return result;
}

// 6FFFDB
int __thiscall sub_6FFFDB(_DWORD *this)
{
  return this[5407];
}

// 704EA8
unsigned int __thiscall sub_704EA8(_DWORD *this)
{
  _DWORD *v2; // eax

  if ( sub_6FFFF5(this) )
    v2 = (_DWORD *)sub_704AC8(this, this[5403]);
  else
    v2 = (_DWORD *)sub_6FFFDB(this);
  return sub_6E1F27(v2);
}

// 71AD24
int __thiscall sub_71AD24(int this, int a2, int a3, int a4)
{
  int v5; // eax
  _BYTE v7[52]; // [esp+10h] [ebp-38h] BYREF
  int v8; // [esp+44h] [ebp-4h]

  *(_BYTE *)(this + 22281) = 1;
  if ( a4 && sub_A26B90() )
  {
    v5 = sub_A26B90();
    sub_A26D10(v5, 255, a4);
  }
  sub_8EAB95(a2);
  sub_70319B((_DWORD *)this);
  sub_70D514(this, 1);
  sub_9A2587(dword_E6102C);
  *(_BYTE *)(this + 22280) = 1;
  sub_71A9EC((_DWORD *)this, 1);
  (*(void (__thiscall **)(int, int))(*(_DWORD *)this + 620))(this, 1);
  *(_DWORD *)(this + 19700) = 0;
  if ( a4 )
    sub_69280F((_DWORD *)this, 0, a4);
  sub_88849F(140);
  v8 = 0;
  sub_A65240(1);
  sub_888609(v7);
  v8 = -1;
  return sub_8884DC();
}

// 988CCC
bool __cdecl sub_988CCC(int a1)
{
  return a1 == 113 || a1 == 115;
}

// 7E6DBD
int __cdecl sub_7E6DBD()
{
  int result; // eax
  int v1; // [esp+10h] [ebp-10h]

  v1 = sub_9DBE57(2356);
  result = 0;
  if ( v1 )
    return sub_7E9613(0);
  return result;
}

// 7E6DF2
int __cdecl sub_7E6DF2()
{
  int result; // eax
  int v1; // [esp+10h] [ebp-10h]

  v1 = sub_9DBE57(2356);
  result = 0;
  if ( v1 )
    return sub_7E9613(1);
  return result;
}

// 7E6E28
int __cdecl sub_7E6E28()
{
  int result; // eax
  int v1; // [esp+10h] [ebp-10h]

  v1 = sub_9DBE57(3100);
  result = 0;
  if ( v1 )
    return sub_7EBA6D();
  return result;
}

// 7E6E5C
int __cdecl sub_7E6E5C()
{
  int result; // eax
  int v1; // [esp+10h] [ebp-10h]

  v1 = sub_9DBE57(4304);
  result = 0;
  if ( v1 )
    return sub_7E7BA1();
  return result;
}

// 7E6E90
int __cdecl sub_7E6E90()
{
  _DWORD *v0; // ecx
  int result; // eax

  v0 = (_DWORD *)sub_9DBE57(2408);
  result = 0;
  if ( v0 )
    return sub_7E6807(v0);
  return result;
}