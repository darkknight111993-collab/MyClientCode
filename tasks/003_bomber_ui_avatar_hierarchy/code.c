// 44ECDE
_DWORD *__thiscall sub_44ECDE(_DWORD *this)
{
  sub_58EC45();
  *this = &CGODisplayBomber::`vftable';
  this[2] = &CGODisplayBomber::`vftable';
  sub_5AA2F4();
  return this;
}

// 44ED1C
int __thiscall sub_44ED1C(_DWORD *this)
{
  *this = &CGODisplayBomber::`vftable';
  this[2] = &CGODisplayBomber::`vftable';
  sub_5AA22A();
  return sub_58E548();
}

// 44ED5A
int __thiscall sub_44ED5A(_DWORD *this, int a2)
{
  sub_58DCBC(a2);
  (*(void (__thiscall **)(_DWORD *, int))(this[322] + 16))(this + 322, a2);
  sub_58DA94(a2);
  return (*(int (__thiscall **)(_DWORD *, int))(this[322] + 24))(this + 322, a2);
}

// 44ED9A
int __thiscall sub_44ED9A(_DWORD *this)
{
  (*(void (__thiscall **)(_DWORD *))(this[322] + 60))(this + 322);
  return sub_58DF45();
}

// 451FCE
_DWORD *__thiscall sub_451FCE(_DWORD *this)
{
  sub_58EC45();
  *this = &CGONaviBomber::`vftable';
  this[2] = &CGONaviBomber::`vftable';
  sub_5AA2F4();
  this[803] = 0;
  *((_BYTE *)this + 3220) = 0;
  return this;
}

// 45201E
int __thiscall sub_45201E(_DWORD *this)
{
  *this = &CGONaviBomber::`vftable';
  this[2] = &CGONaviBomber::`vftable';
  sub_5AA22A();
  return sub_58E548();
}

// 452076
int __stdcall sub_452076(int a1, int a2)
{
  sub_58D42B(a1, a2);
  return sub_5A941E(a1, a2);
}

// 45209D
int __thiscall sub_45209D(_DWORD *this, int a2)
{
  (*(void (__thiscall **)(_DWORD *, int))(this[322] + 16))(this + 322, a2);
  sub_58DA94(a2);
  return (*(int (__thiscall **)(_DWORD *, int))(this[322] + 24))(this + 322, a2);
}

// 4520D8
int __thiscall sub_4520D8(_DWORD *this)
{
  int v2; // edi
  int v3; // eax
  int v4; // ebx

  v2 = sub_58D56D(this);
  v3 = sub_58D575(this);
  v4 = 0;
  if ( v2 < this[803] * this[804] + 18 )
  {
    (*(void (__thiscall **)(_DWORD *, int, int))(*this + 104))(this, v2 + 1, v3);
    v4 = 1;
  }
  if ( (*(int (__thiscall **)(_DWORD *))(*this + 136))(this) != v4 )
    (*(void (__thiscall **)(_DWORD *, int))(*this + 92))(this, v4);
  (*(void (__thiscall **)(_DWORD *))(this[322] + 60))(this + 322);
  return sub_58DF45();
}

// 452137
int __thiscall sub_452137(void *this, int a2)
{
  int v2; // esi
  int v4; // [esp-4h] [ebp-Ch]

  v2 = sub_58D53C(this);
  if ( !a2 )
  {
    v4 = 14;
    goto LABEL_5;
  }
  if ( a2 == 1 )
  {
    v4 = 22;
LABEL_5:
    v2 = v4;
  }
  sub_58D3E9(v2);
  return v2;
}

// 452177
BOOL __thiscall sub_452177(void *this)
{
  int v1; // eax

  v1 = sub_58D53C(this);
  return v1 != 14 && v1 == 22;
}

// 41DDFE
_DWORD *__thiscall sub_41DDFE(_DWORD *this)
{
  sub_58EC45();
  *this = &CGOCAHeroDlgBomber::`vftable';
  this[2] = &CGOCAHeroDlgBomber::`vftable';
  sub_5AA2F4();
  sub_5AB9A5();
  this[853] = -2;
  sub_5AB2AF();
  sub_5AB342(0, 127);
  sub_5AB892(this + 803);
  return this;
}

// 41DE82
int __thiscall sub_41DE82(_DWORD *this)
{
  *this = &CGOCAHeroDlgBomber::`vftable';
  this[2] = &CGOCAHeroDlgBomber::`vftable';
  sub_5AB203();
  sub_5AB910();
  sub_5AA22A();
  return sub_58E548();
}

// 41DEE1
int __thiscall sub_41DEE1(_DWORD *this, int a2)
{
  if ( sub_5ABA84() )
  {
    (*(void (__thiscall **)(_DWORD *, int))(this[803] + 64))(this + 803, a2);
    (*(void (__thiscall **)(_DWORD *, int))(this[803] + 28))(this + 803, a2);
  }
  else
  {
    (*(void (__thiscall **)(_DWORD *, int))(this[322] + 16))(this + 322, a2);
    sub_58DA94(a2);
    (*(void (__thiscall **)(_DWORD *, int))(this[322] + 24))(this + 322, a2);
  }
  return (*(int (__thiscall **)(_DWORD *))(this[854] + 28))(this + 854);
}

// 41DF68
int __thiscall sub_41DF68(_DWORD *this, int a2, int a3)
{
  int v4; // esi

  if ( a3 != -1 )
  {
    this[853] = a3;
    sub_5A9C8B(a3, 1);
  }
  v4 = sub_58D53C(this);
  if ( a2 )
  {
    switch ( a2 )
    {
      case 1:
        v4 = this[853] + 12;
        break;
      case 2:
        v4 = this[853] + 20;
        break;
      case 4:
        v4 = this[853] + 16;
        break;
    }
  }
  else
  {
    v4 = 24;
  }
  if ( sub_58D53C(this) != v4 )
    sub_58D3E9(v4);
  return v4;
}

// 41DFE5
int __thiscall sub_41DFE5(void *this)
{
  int v1; // esi
  int v2; // eax

  v1 = 1;
  v2 = sub_58D53C(this);
  if ( v2 >= 16 )
  {
    if ( v2 <= 19 )
      return 4;
    if ( v2 > 23 )
      return v2 != 24;
    return 2;
  }
  return v1;
}

// 41E016
int __thiscall sub_41E016(_DWORD *this)
{
  return this[853];
}

// 41E02D
int __thiscall sub_41E02D(char *this)
{
  return sub_5AB892(this + 3212);
}

// 41E09E
int __thiscall sub_41E09E(int this, int a2, int a3)
{
  sub_58D42B(a2, a3);
  sub_5A941E(a2, a3);
  (*(void (__thiscall **)(int, int, int))(*(_DWORD *)(this + 3416) + 104))(this + 3416, a2 + 20, a3 - 80);
  (*(void (__thiscall **)(int, int, int))(*(_DWORD *)(this + 3212) + 104))(this + 3212, a2, a3);
  return sub_41E02D((char *)this);
}

// 41E0EE
int __thiscall sub_41E0EE(_DWORD *this)
{
  int v2; // ebx
  int v3; // eax
  unsigned int v4; // eax
  int v5; // eax

  if ( sub_5ABA84() )
    (*(void (__thiscall **)(_DWORD *))(this[803] + 84))(this + 803);
  (*(void (__thiscall **)(_DWORD *))(this[322] + 60))(this + 322);
  v2 = sub_58DF45();
  v3 = (*(int (__thiscall **)(_DWORD *))(*this + 140))(this);
  if ( v3 )
  {
    if ( v3 == 4 && v2 == 2 )
    {
      v4 = sub_41E016(this);
      if ( v4 < 2 )
      {
        (*(void (__stdcall **)(int, _DWORD))(*this + 136))(1, 0);
      }
      else if ( v4 == 3 || v4 == 2 )
      {
        (*(void (__stdcall **)(int, int))(*this + 136))(1, 2);
      }
    }
  }
  else
  {
    if ( sub_58D534(this) <= 20 )
    {
      v5 = sub_58D534(this) % 4;
      sub_5A9C8B(3 - v5, 1);
    }
    if ( v2 == 2 )
      (*(void (__stdcall **)(int, int))(*this + 136))(1, 3);
  }
  return v2;
}