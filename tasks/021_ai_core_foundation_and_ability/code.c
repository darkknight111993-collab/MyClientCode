// 594E2C
int __thiscall sub_594E2C(void *this)
{
  float v2; // [esp+0h] [ebp-4h]

  v2 = (double)(*(int (__stdcall **)(_DWORD, void *))(*(_DWORD *)this + 56))(0, this) / dbl_C33EF8;
  return sub_9DC046(dbl_C25DE0 / v2);
}

// 7578CE
int __thiscall sub_7578CE(void *this)
{
  float v2; // [esp+0h] [ebp-4h]

  v2 = (double)(*(int (__stdcall **)(_DWORD, void *))(*(_DWORD *)this + 56))(0, this) / dbl_C33EF8;
  return sub_9DC046(dbl_C25DE0 / v2);
}

// 7879FE
_DWORD *__thiscall sub_7879FE(_DWORD *this)
{
  _DWORD *result; // eax

  result = this;
  *this = -1;
  this[1] = -1;
  this[2] = -1;
  return result;
}

// 787A0C
_DWORD *__thiscall sub_787A0C(_DWORD *this, int a2, int a3, int a4)
{
  _DWORD *result; // eax

  result = this;
  *this = a2;
  this[1] = a3;
  this[2] = a4;
  return result;
}

// 788215
BOOL __thiscall sub_788215(int this, int a2)
{
  int *v3; // [esp+4h] [ebp-4h] BYREF

  return *sub_7880A5((_DWORD *)(this + 4), &v3, &a2) != *(int **)(this + 8);
}

// 788261
int __thiscall sub_788261(_DWORD *this)
{
  *this = &CAIBattleAbility::`vftable';
  return sub_7812FE((int)(this + 1));
}

// 78831C
_DWORD *__thiscall sub_78831C(_DWORD *this)
{
  *this = &CAIBattleAbility::`vftable';
  sub_78828F(this + 1);
  return this;
}

// 788366
int *__thiscall sub_788366(_DWORD *this, int a2, int *a3)
{
  int *result; // eax
  int *v5; // edi
  int *v6; // [esp+8h] [ebp-4h] BYREF

  result = *sub_7880A5(this + 1, &v6, &a2);
  if ( result != (int *)this[2] )
  {
    result = sub_7882BB(this + 1, &a2);
    v5 = a3;
    *a3 = *result;
    *++v5 = result[1];
    v5[1] = result[2];
  }
  return result;
}

// 78839F
int *__thiscall sub_78839F(_DWORD *this, int a2, int *a3)
{
  int *result; // eax
  int v5; // [esp+4h] [ebp-Ch]
  int v6; // [esp+8h] [ebp-8h]
  int v7; // [esp+Ch] [ebp-4h]

  result = (int *)sub_788215((int)this, a2);
  if ( !result )
  {
    v5 = *a3;
    v6 = a3[1];
    v7 = a3[2];
    result = sub_7882BB(this + 1, &a2);
    *result = v5;
    result[1] = v6;
    result[2] = v7;
  }
  return result;
}

// 7883DA
int *__thiscall sub_7883DA(_DWORD *this, int a2)
{
  int *result; // eax
  int *v4; // eax
  int *v5; // eax
  int *v6; // eax
  int *v7; // eax
  int *v8; // eax
  int *v9; // eax
  int *v10; // eax
  char *v11; // ecx
  int *v12; // eax
  int *v13; // eax
  int *v14; // eax
  int *v15; // eax
  int *v16; // eax
  int *v17; // eax
  int *v18; // eax
  int *v19; // eax
  int *v20; // eax
  int *v21; // eax
  int *v22; // eax
  int *v23; // eax
  int *v24; // eax
  int *v25; // eax
  int *v26; // eax
  int *v27; // eax
  int *v28; // eax
  int *v29; // eax
  int *v30; // eax
  int *v31; // eax
  int *v32; // eax
  int *v33; // eax
  int *v34; // eax
  int v35; // edi
  int *v36; // eax
  char *v37; // ecx
  int *v38; // eax
  int *v39; // eax
  int *v40; // eax
  int *v41; // eax
  int *v42; // eax
  int *v43; // eax
  int *v44; // eax
  int *v45; // [esp-4h] [ebp-220h]
  char v46; // [esp+Ch] [ebp-210h] BYREF
  _DWORD v47[3]; // [esp+18h] [ebp-204h] BYREF
  _DWORD v48[3]; // [esp+24h] [ebp-1F8h] BYREF
  _DWORD v49[3]; // [esp+30h] [ebp-1ECh] BYREF
  _DWORD v50[3]; // [esp+3Ch] [ebp-1E0h] BYREF
  _DWORD v51[3]; // [esp+48h] [ebp-1D4h] BYREF
  _DWORD v52[3]; // [esp+54h] [ebp-1C8h] BYREF
  _DWORD v53[3]; // [esp+60h] [ebp-1BCh] BYREF
  _DWORD v54[3]; // [esp+6Ch] [ebp-1B0h] BYREF
  _DWORD v55[3]; // [esp+78h] [ebp-1A4h] BYREF
  _DWORD v56[3]; // [esp+84h] [ebp-198h] BYREF
  _DWORD v57[3]; // [esp+90h] [ebp-18Ch] BYREF
  _DWORD v58[3]; // [esp+9Ch] [ebp-180h] BYREF
  _DWORD v59[3]; // [esp+A8h] [ebp-174h] BYREF
  _DWORD v60[3]; // [esp+B4h] [ebp-168h] BYREF
  _DWORD v61[3]; // [esp+C0h] [ebp-15Ch] BYREF
  char v62; // [esp+CCh] [ebp-150h] BYREF
  _DWORD v63[3]; // [esp+D8h] [ebp-144h] BYREF
  _DWORD v64[3]; // [esp+E4h] [ebp-138h] BYREF
  _DWORD v65[3]; // [esp+F0h] [ebp-12Ch] BYREF
  _DWORD v66[3]; // [esp+FCh] [ebp-120h] BYREF
  _DWORD v67[3]; // [esp+108h] [ebp-114h] BYREF
  _DWORD v68[3]; // [esp+114h] [ebp-108h] BYREF
  _DWORD v69[3]; // [esp+120h] [ebp-FCh] BYREF
  _DWORD v70[3]; // [esp+12Ch] [ebp-F0h] BYREF
  _DWORD v71[3]; // [esp+138h] [ebp-E4h] BYREF
  _DWORD v72[3]; // [esp+144h] [ebp-D8h] BYREF
  _DWORD v73[3]; // [esp+150h] [ebp-CCh] BYREF
  _DWORD v74[3]; // [esp+15Ch] [ebp-C0h] BYREF
  _DWORD v75[3]; // [esp+168h] [ebp-B4h] BYREF
  _DWORD v76[3]; // [esp+174h] [ebp-A8h] BYREF
  _DWORD v77[3]; // [esp+180h] [ebp-9Ch] BYREF
  _DWORD v78[3]; // [esp+18Ch] [ebp-90h] BYREF
  _DWORD v79[3]; // [esp+198h] [ebp-84h] BYREF
  char v80; // [esp+1A4h] [ebp-78h] BYREF
  char v81; // [esp+1B0h] [ebp-6Ch] BYREF
  _DWORD v82[3]; // [esp+1BCh] [ebp-60h] BYREF
  _DWORD v83[3]; // [esp+1C8h] [ebp-54h] BYREF
  _DWORD v84[3]; // [esp+1D4h] [ebp-48h] BYREF
  _DWORD v85[3]; // [esp+1E0h] [ebp-3Ch] BYREF
  _DWORD v86[3]; // [esp+1ECh] [ebp-30h] BYREF
  _DWORD v87[3]; // [esp+1F8h] [ebp-24h] BYREF
  _DWORD v88[3]; // [esp+204h] [ebp-18h] BYREF
  _DWORD v89[3]; // [esp+210h] [ebp-Ch] BYREF

  if ( a2 )
  {
    if ( a2 != 1 )
    {
      switch ( a2 )
      {
        case 2:
          v23 = sub_7879FE(v89);
          sub_78839F(this, 4, v23);
          v24 = sub_787A0C(v88, 12, 8, 60);
          sub_78839F(this, 5, v24);
          v25 = sub_787A0C(v86, 3, 0, 30);
          sub_78839F(this, 6, v25);
          v26 = sub_787A0C(v84, 3, 2, 500);
          sub_78839F(this, 7, v26);
          v27 = sub_787A0C(v82, 50, -1, -1);
          sub_78839F(this, 10, v27);
          v11 = &v80;
          break;
        case 3:
          v19 = sub_7879FE(v59);
          sub_78839F(this, 4, v19);
          v20 = sub_787A0C(v71, 2, 1, 100);
          sub_78839F(this, 7, v20);
          v21 = sub_787A0C(v49, 50, -1, -1);
          sub_78839F(this, 9, v21);
          v22 = sub_787A0C(v69, 85, -1, -1);
          sub_78839F(this, 10, v22);
          v12 = sub_787A0C(v57, 1, -1, -1);
          return sub_78839F(this, 11, v12);
        case 4:
          v16 = sub_7879FE(v61);
          sub_78839F(this, 4, v16);
          v17 = sub_787A0C(v75, 100, -1, -1);
          sub_78839F(this, 9, v17);
          v18 = sub_787A0C(v53, 100, -1, -1);
          sub_78839F(this, 10, v18);
          v12 = sub_787A0C(v73, 1, -1, -1);
          return sub_78839F(this, 11, v12);
        case 5:
          v13 = sub_7879FE(v63);
          sub_78839F(this, 4, v13);
          v14 = sub_787A0C(v79, 100, -1, -1);
          sub_78839F(this, 9, v14);
          v15 = sub_787A0C(v47, 100, -1, -1);
          sub_78839F(this, 10, v15);
          v12 = sub_787A0C(v77, 1, -1, -1);
          return sub_78839F(this, 11, v12);
        default:
          result = (int *)(a2 - 6);
          if ( a2 != 6 )
            return result;
          v4 = sub_7879FE(v67);
          sub_78839F(this, 3, v4);
          v5 = sub_7879FE(v87);
          sub_78839F(this, 4, v5);
          v6 = sub_787A0C(v51, 11, 5, 60);
          sub_78839F(this, 5, v6);
          v7 = sub_787A0C(v85, 5, 2, 30);
          sub_78839F(this, 6, v7);
          v8 = sub_787A0C(v65, 4, 3, 800);
          sub_78839F(this, 7, v8);
          v9 = sub_787A0C(v83, 30, 10, 1000);
          sub_78839F(this, 8, v9);
          v10 = sub_787A0C(v55, 20, -1, -1);
          sub_78839F(this, 10, v10);
          v11 = &v81;
          break;
      }
      v12 = sub_787A0C(v11, 0, 1, -1);
      return sub_78839F(this, 11, v12);
    }
    v28 = sub_7879FE(v78);
    sub_78839F(this, 0, v28);
    v29 = sub_7879FE(v76);
    sub_78839F(this, 1, v29);
    v30 = sub_7879FE(v74);
    sub_78839F(this, 2, v30);
    v31 = sub_7879FE(v72);
    sub_78839F(this, 3, v31);
    v32 = sub_7879FE(v70);
    sub_78839F(this, 4, v32);
    v33 = sub_787A0C(v68, 10, 3, 60);
    sub_78839F(this, 5, v33);
    v34 = sub_787A0C(v66, 5, 3, 30);
    sub_78839F(this, 6, v34);
    v35 = 1000;
    v36 = sub_787A0C(v64, 5, 4, 1000);
    sub_78839F(this, 7, v36);
    v37 = &v62;
  }
  else
  {
    v38 = sub_7879FE(v60);
    sub_78839F(this, 0, v38);
    v39 = sub_7879FE(v58);
    sub_78839F(this, 1, v39);
    v40 = sub_7879FE(v56);
    sub_78839F(this, 2, v40);
    v41 = sub_7879FE(v54);
    sub_78839F(this, 3, v41);
    v42 = sub_787A0C(v52, 4, 1, 200);
    sub_78839F(this, 5, v42);
    v43 = sub_787A0C(v50, 5, 7, 30);
    sub_78839F(this, 6, v43);
    v35 = 2000;
    v44 = sub_787A0C(v48, 5, 7, 2000);
    sub_78839F(this, 7, v44);
    v37 = &v46;
  }
  v45 = sub_787A0C(v37, 30, 10, v35);
  return sub_78839F(this, 8, v45);
}

// 788816
int *sub_788816()
{
  int *v0; // eax
  _DWORD *v1; // edx
  _DWORD v3[3]; // [esp+0h] [ebp-Ch] BYREF

  v0 = sub_787A0C(v3, 1, -1, 800);
  return sub_78839F(v1, 12, v0);
}

// 789105
BOOL __cdecl sub_789105(int a1, volatile signed __int32 *a2, int a3, _DWORD *a4, _DWORD *a5)
{
  int v6; // esi
  int v7; // edi
  int v8; // eax
  int v9; // ecx
  double v10; // st7
  double v11; // st6
  double v12; // st7
  int v13; // esi
  int v14; // eax
  BOOL v15; // esi
  int v16; // [esp-10h] [ebp-50h]
  int v17[2]; // [esp+10h] [ebp-30h] BYREF
  int v18; // [esp+18h] [ebp-28h]
  int v19; // [esp+1Ch] [ebp-24h] BYREF
  int v20; // [esp+20h] [ebp-20h] BYREF
  _BYTE v21[4]; // [esp+24h] [ebp-1Ch] BYREF
  int v22; // [esp+28h] [ebp-18h]
  float v23; // [esp+2Ch] [ebp-14h]
  int v24[3]; // [esp+30h] [ebp-10h] BYREF
  int v25; // [esp+3Ch] [ebp-4h]

  v25 = 0;
  if ( sub_788215((int)a4, 5) )
  {
    sub_7879FE(v17);
    sub_788366(a4, 5, v17);
    v6 = v17[0];
    v19 = 0;
    v20 = 0;
    v24[0] = 0;
    v7 = v17[1];
    v22 = v17[0];
    v8 = 30 * sub_6E2146(a5);
    v9 = 1000 * v18;
    if ( v8 >= (unsigned int)(1000 * v18) )
    {
      v12 = 1.0;
    }
    else
    {
      v23 = *(float *)&v8;
      v10 = (double)v8;
      if ( v8 < 0 )
        v10 = v10 + flt_C10674;
      LODWORD(v23) = 1000 * v18;
      v11 = (double)v9;
      if ( v9 < 0 )
        v11 = v11 + flt_C10674;
      v12 = v10 / v11;
    }
    v23 = v12;
    v22 = v6 - v7;
    v13 = sub_9DC010();
    v16 = sub_8F2ADB(dword_E6092C);
    v14 = (*(int (__thiscall **)(int, _BYTE *))(*(_DWORD *)a3 + 100))(a3, v21);
    sub_796297(v14, v16, &v19, &v20, v24);
    nullsub_52(a1, "%s : %d", aAigoalutilIsma, v24[0]);
    v15 = v24[0] >= v13;
    v25 = -1;
    if ( a2 )
      sub_401BFB(a2);
    return v15;
  }
  else
  {
    v25 = -1;
    if ( a2 )
      sub_401BFB(a2);
    return 0;
  }
}

// 7888EE
_DWORD *__thiscall sub_7888EE(_DWORD *this, int a2, int a3)
{
  _DWORD *result; // eax

  result = this;
  this[1] = 0;
  this[2] = 0;
  this[3] = 0;
  this[4] = a2;
  *this = &CAIGoal::`vftable';
  this[5] = a3;
  return result;
}

// 788914
void __thiscall sub_788914(_DWORD *this)
{
  *this = &CAIGoal::`vftable';
}

// 78891B
void __thiscall sub_78891B(_DWORD *this)
{
  this[3] = 1;
}

// 7889AE
int __thiscall sub_7889AE(_DWORD *this)
{
  return this[4];
}

// 7889D2
BOOL __thiscall sub_7889D2(_DWORD *this)
{
  return this[3] == 2;
}

// 7889DC
BOOL __thiscall sub_7889DC(_DWORD *this)
{
  return this[3] == 3;
}

// 788A3C
int __thiscall sub_788A3C(_DWORD *this)
{
  int result; // eax
  int v2; // ecx

  result = sub_7889BF(this);
  if ( result )
    return (*(int (__thiscall **)(int))(*(_DWORD *)v2 + 4))(v2);
  return result;
}

// 789C68
_DWORD *__thiscall sub_789C68(_DWORD *this, int a2, int a3)
{
  sub_7888EE(this, a2, a3);
  *this = &CAIGoalComposite::`vftable';
  sub_789760(this + 6);
  this[12] = 0;
  return this;
}

// 789CAC
int __thiscall sub_789CAC(_DWORD *this)
{
  unsigned int i; // ebx
  _DWORD *v3; // eax
  void (__thiscall ***v4)(_DWORD, int); // esi

  for ( i = 0; i < this[10]; ++i )
  {
    v3 = (_DWORD *)sub_789A94(this + 6, i);
    v4 = (void (__thiscall ***)(_DWORD, int))*v3;
    (*(void (__thiscall **)(_DWORD))(*(_DWORD *)*v3 + 8))(*v3);
    (**v4)(v4, 1);
  }
  return sub_7898AA(this + 6);
}

// 789CE3
int __thiscall sub_789CE3(_DWORD *this, int a2)
{
  int **v3; // eax
  _DWORD *v4; // edi
  _DWORD *v5; // ecx
  int **v6; // eax
  _DWORD *v7; // eax
  int result; // eax
  _DWORD v10[3]; // [esp+Ch] [ebp-Ch] BYREF

  while ( this[10] )
  {
    v3 = (int **)sub_7892FD(this + 6, v10);
    v4 = *(_DWORD **)sub_788A6D(v3);
    if ( !sub_7889DC(v4) )
    {
      if ( !sub_7889D2(v5) )
        break;
      if ( !this[12] )
      {
        sub_789CAC(this);
        return 2;
      }
    }
    (*(void (__thiscall **)(_DWORD *))(*v4 + 8))(v4);
    (*(void (__thiscall **)(_DWORD *, int))*v4)(v4, 1);
    sub_789345(this + 6);
  }
  if ( !this[10] )
    return 3;
  v6 = (int **)sub_7892FD(this + 6, v10);
  v7 = (_DWORD *)sub_788A6D(v6);
  result = (*(int (__thiscall **)(_DWORD, int))(*(_DWORD *)*v7 + 12))(*v7, a2);
  if ( result == 3 && this[10] > 1u )
    return 1;
  return result;
}

// 789E9E
void __thiscall sub_789E9E(_DWORD *this)
{
  *this = &CAIGoalComposite::`vftable';
  sub_789CAC(this);
  sub_789A65(this + 6);
  sub_788914(this);
}

// 789EDE
char __thiscall sub_789EDE(_DWORD *this, int a2)
{
  _DWORD *v2; // ebx
  int ****v3; // eax
  int **v4; // ecx
  int v5; // esi
  _DWORD *v6; // eax
  _DWORD **v7; // eax
  int v8; // edi
  _DWORD *v10[7]; // [esp-Ch] [ebp-40h] BYREF
  _DWORD v11[3]; // [esp+10h] [ebp-24h] BYREF
  int *v12[2]; // [esp+1Ch] [ebp-18h] BYREF
  int v13; // [esp+24h] [ebp-10h]
  int v14; // [esp+30h] [ebp-4h]

  v12[0] = 0;
  v12[1] = 0;
  v2 = this + 6;
  v3 = (int ****)sub_7892FD(this + 6, v11);
  if ( *v3 )
  {
    v4 = **v3;
    if ( v4 )
      v12[0] = *v4;
  }
  v13 = (int)v3[2];
  v5 = v13;
  LOBYTE(v6) = v5 != sub_789313(v2, v11)[2];
  if ( (_BYTE)v6 )
  {
    while ( 1 )
    {
      v7 = (_DWORD **)sub_788A6D(v12);
      v8 = (int)*v7;
      if ( *v7 )
      {
        if ( sub_7889AE(*v7) == a2 )
          break;
      }
      v13 = ++v5;
      v6 = sub_789313(v2, v11);
      if ( v5 == v6[2] )
        return (char)v6;
    }
    (*(void (__thiscall **)(int))(*(_DWORD *)v8 + 8))(v8);
    (**(void (__thiscall ***)(int, int))v8)(v8, 1);
    sub_4287E8(v10, v12);
    v14 = -1;
    LOBYTE(v6) = (unsigned __int8)sub_789E43(v2, v11, v10[0], (int)v10[1], v5);
  }
  return (char)v6;
}

// 7916D4
_DWORD *__thiscall sub_7916D4(_DWORD *this, int a2, int a3)
{
  sub_7888EE(this, 13, a2);
  *this = &CAIGoalWait::`vftable';
  this[6] = a3;
  return this;
}

// 79170D
void __thiscall sub_79170D(_DWORD *this)
{
  *this = &CAIGoalWait::`vftable';
  sub_788914(this);
}

// 791750
int __thiscall sub_791750(_DWORD *this)
{
  int result; // eax

  result = sub_8F2ADB(dword_E6092C);
  this[7] = result;
  this[3] = 1;
  return result;
}

// 79176A
int __thiscall sub_79176A(_DWORD *this, int a2)
{
  int result; // eax

  sub_788A3C(this);
  if ( sub_8F2ADB(dword_E6092C) <= (unsigned int)(this[6] + this[7]) )
    return this[3];
  result = 3;
  this[3] = 3;
  return result;
}

// 78EB5D
_DWORD *__thiscall sub_78EB5D(_DWORD *this, int a2, int a3)
{
  sub_7888EE(this, 16, a2);
  *this = &CAIGoalProvocation::`vftable';
  this[6] = a3;
  return this;
}

// 78EB96
void __thiscall sub_78EB96(_DWORD *this)
{
  *this = &CAIGoalProvocation::`vftable';
  sub_788914(this);
}

// 78EBD9
int __thiscall sub_78EBD9(_DWORD *this)
{
  int result; // eax

  result = sub_8F2ADB(dword_E6092C);
  this[7] = result;
  this[3] = 1;
  return result;
}

// 78EBF3
int __thiscall sub_78EBF3(_DWORD *this, _DWORD *a2)
{
  int result; // eax

  sub_788A3C(this);
  if ( sub_8F2ADB(dword_E6092C) <= (unsigned int)(this[6] + this[7]) )
  {
    *a2 = 4096;
    return this[3];
  }
  else
  {
    result = 3;
    this[3] = 3;
  }
  return result;
}

// 78EA44
_DWORD *__thiscall sub_78EA44(_DWORD *this, int a2, int a3)
{
  sub_789C68(this, 11, a2);
  *this = CAIGoalMoveOneDir::`vftable';
  this[13] = a3;
  return this;
}

// 78EA7D
void __thiscall sub_78EA7D(_DWORD *this)
{
  *this = CAIGoalMoveOneDir::`vftable';
  sub_789E9E(this);
}

// 78EAA9
int __thiscall sub_78EAA9(_DWORD *this, _DWORD *a2)
{
  sub_788A3C(this);
  *a2 |= (this[13] + 1) | 0x2000;
  return this[3];
}

// 78B323
_DWORD *__thiscall sub_78B323(_DWORD *this, int a2)
{
  sub_7888EE(this, 14, a2);
  *this = &CAIGoalBomb::`vftable';
  return this;
}

// 78B356
void __thiscall sub_78B356(_DWORD *this)
{
  *this = &CAIGoalBomb::`vftable';
  sub_788914(this);
}

// 78B399
int __thiscall sub_78B399(_DWORD *this)
{
  _DWORD *v2; // eax
  int result; // eax
  _BYTE v4[4]; // [esp+10h] [ebp-14h] BYREF
  volatile signed __int32 *v5; // [esp+14h] [ebp-10h]
  int v6; // [esp+20h] [ebp-4h]

  sub_78891B(this);
  v2 = (_DWORD *)(*(int (__thiscall **)(_DWORD *, _BYTE *))(*this + 40))(this, v4);
  v6 = 0;
  result = nullsub_52(*v2, "%s", aCaigoalbombAct);
  v6 = -1;
  if ( v5 )
    return sub_401BFB(v5);
  return result;
}

// 78B3E6
int __thiscall sub_78B3E6(void *this)
{
  int v2; // esi
  int v3; // eax
  int v4; // esi
  int v6; // [esp+10h] [ebp-14h] BYREF
  volatile signed __int32 *v7; // [esp+14h] [ebp-10h]
  int v8; // [esp+20h] [ebp-4h]

  (*(void (__thiscall **)(void *, int *))(*(_DWORD *)this + 40))(this, &v6);
  v8 = 0;
  v2 = (*(int (__thiscall **)(void *))(*(_DWORD *)this + 36))(this);
  v3 = sub_8F2ADB(dword_E6092C);
  v4 = sub_79942D(v2, v3);
  v8 = -1;
  if ( v7 )
    sub_401BFB(v7);
  return v4;
}

// 78B43B
int __thiscall sub_78B43B(_DWORD *this, _DWORD *a2)
{
  int result; // eax
  int v4; // eax
  int v5; // esi
  int v6; // ebx

  sub_788A3C(this);
  result = this[3];
  if ( result == 1 )
  {
    v4 = (*(int (__thiscall **)(_DWORD *))(*this + 36))(this);
    v5 = sub_9DF38D(v4, 0, &IAIAbleObject `RTTI Type Descriptor', &IGridBaseBombUseAbleObject `RTTI Type Descriptor', 0);
    v6 = (*(int (__thiscall **)(int))(*(_DWORD *)v5 + 136))(v5);
    if ( v6 < (*(int (__thiscall **)(int))(*(_DWORD *)v5 + 132))(v5) )
    {
      if ( sub_78B3E6(this) )
        *a2 |= 0x10u;
      this[3] = 3;
    }
    return this[3];
  }
  return result;
}