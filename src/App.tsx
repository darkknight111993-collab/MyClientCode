import React from 'react';
import { CheckCircle2, Code2, Layers, ShieldCheck, ShoppingBag, Gamepad2 } from 'lucide-react';

interface WorkLogEntry {
  id: string;
  date: string;
  title: string;
  scope: string;
  cRefs: string[];
  summary: string;
  details: string[];
}

const WORK_LOG_ENTRIES: WorkLogEntry[] = [
  {
    id: 'bomber-c-parity-2026-12-14',
    date: '2026-12-14',
    title: 'Bomber & Avatar C-Parity Refactor (Zero Hand-Drawing)',
    scope: 'Godot Client — Sim, View, Shop & Game Screens',
    cRefs: [
      '0x0058E281',
      '0x0058E2DA',
      '0x0058E4E0',
      '0x0058EBA9',
      '0x0058ED4D',
      '0x0058EE0D',
      '0x0058EF7E',
      '0x0058F471',
      '0x005C9FF4',
      '0x00592A2B',
      '0x0059923A',
      '0x005A0F21',
      '0x005A700B',
      '0x005AFA39',
      '0x007EECF2',
    ],
    summary:
      'Aligned the full Avatar/Bomber hierarchy with ca_part1.c & ca_part2.c, indexed all Assets/fx/Character multi-character state/layer folders, eliminated 100% of hand-drawn bomber/avatar/shop-bomb/motion-blur fallbacks, and wired the unified pipeline into both Shop and Game screens.',
    details: [
      'Rebuilt GOAvatar as the real 13-slot CGOAvatar base class (slots 0=_A, 2=_B, 4=_C, slot code mapping 0..9->10*s, 10->21, 11->41, 12->22, slot 10/11/12 overrides, char 5/10/14 defaults, and Ghost/Hedgehog/Die/Faint team-color skip).',
      'Reparented GOBomberBase -> GOAvatar (0x00592A2B), added m_goBubble (Bomb/Bubble), CharDeco front/back directional sorting (byte_E2E8E8) and offset table (dword_E2E810), ship low-fuel blink (0x0059923A), and Game/MyMark overhead indicator on GOGameBomber (0x005AFA39).',
      'Expanded CatalogDB to dynamically index every <CharCode>-<State>[_<Part>]Layer<Pass> folder in Assets/fx/Character (B01, C00..C18, N01..N19, Z01, and any additional prefix) across A/B/C parts and both LayerStatic + LayerAdjust passes.',
      'Removed every procedural draw_* fallback from GOBomberView, CAAvatarRenderer, ShopStageView preview bombs, and GameStageView bomber/mount/bubble/shield/badge/motion-blur layers; missing assets hide cleanly.',
      'Synchronized GOShopBomber preview direction/cosmetics/bomb-deco in ShopStageView and 13-slot avatar + transform rebinding in MatchController and GameStageView, backed by TestGOAvatarCParity and updated manifest wiring tests.',
    ],
  },
];

export default function App() {
  return (
    <div className="min-h-screen bg-slate-950 text-slate-100">
      <header className="border-b border-slate-800 bg-slate-950/90">
        <div className="mx-auto flex max-w-4xl items-center justify-between px-6 py-5">
          <div>
            <p className="text-xs font-medium uppercase tracking-widest text-sky-400">
              Godot Engine Project
            </p>
            <h1 className="mt-1 text-xl font-semibold tracking-tight text-white">
              Engineering Work Log
            </h1>
          </div>
          <div className="text-right text-xs text-slate-400">
            <div>GDScript Client</div>
            <div className="text-slate-500">C Decompilation Parity</div>
          </div>
        </div>
      </header>

      <main className="mx-auto max-w-4xl px-6 py-8">
        <section className="mb-8 grid grid-cols-1 gap-4 sm:grid-cols-3">
          <div className="rounded-xl border border-slate-800 bg-slate-900/60 p-4">
            <div className="flex items-center gap-2 text-xs font-medium text-slate-400">
              <Layers className="h-4 w-4 text-sky-400" />
              Avatar &amp; Character Assets
            </div>
            <div className="mt-2 text-lg font-semibold text-white">13 Slots × 2 Passes</div>
            <p className="mt-1 text-xs text-slate-400">
              Full <code className="text-slate-300">Assets/fx/Character</code> indexing across{' '}
              <code className="text-slate-300">A/B/C</code> &amp;{' '}
              <code className="text-slate-300">Static/Adjust</code>
            </p>
          </div>

          <div className="rounded-xl border border-slate-800 bg-slate-900/60 p-4">
            <div className="flex items-center gap-2 text-xs font-medium text-slate-400">
              <ShieldCheck className="h-4 w-4 text-emerald-400" />
              Rendering Policy
            </div>
            <div className="mt-2 text-lg font-semibold text-white">Zero Hand-Drawing</div>
            <p className="mt-1 text-xs text-slate-400">
              100% original C sprite pipeline; no procedural bomber or avatar geometry
            </p>
          </div>

          <div className="rounded-xl border border-slate-800 bg-slate-900/60 p-4">
            <div className="flex items-center gap-2 text-xs font-medium text-slate-400">
              <Gamepad2 className="h-4 w-4 text-amber-400" />
              Integrated Screens
            </div>
            <div className="mt-2 flex items-center gap-3 text-lg font-semibold text-white">
              <span className="inline-flex items-center gap-1.5">
                <ShoppingBag className="h-4 w-4 text-slate-300" />
                Shop
              </span>
              <span className="text-slate-600">&amp;</span>
              <span>Game</span>
            </div>
            <p className="mt-1 text-xs text-slate-400">
              Unified <code className="text-slate-300">GOBomberView</code> &amp;{' '}
              <code className="text-slate-300">CAAvatarRenderer</code>
            </p>
          </div>
        </section>

        <section className="space-y-6">
          {WORK_LOG_ENTRIES.map((entry) => (
            <article
              key={entry.id}
              className="rounded-2xl border border-slate-800 bg-slate-900/50 p-6"
            >
              <div className="flex flex-wrap items-start justify-between gap-3 border-b border-slate-800/80 pb-4">
                <div>
                  <div className="flex items-center gap-2 text-xs font-medium text-emerald-400">
                    <CheckCircle2 className="h-4 w-4" />
                    <span>{entry.date}</span>
                    <span className="text-slate-600">•</span>
                    <span className="text-slate-400">{entry.scope}</span>
                  </div>
                  <h2 className="mt-2 text-lg font-semibold text-white">{entry.title}</h2>
                </div>
              </div>

              <p className="mt-4 text-sm leading-relaxed text-slate-300">{entry.summary}</p>

              <ul className="mt-5 space-y-2.5 text-sm text-slate-300">
                {entry.details.map((item, idx) => (
                  <li key={idx} className="flex items-start gap-2.5">
                    <span className="mt-1.5 h-1.5 w-1.5 shrink-0 rounded-full bg-sky-400" />
                    <span>{item}</span>
                  </li>
                ))}
              </ul>

              <div className="mt-6 border-t border-slate-800/80 pt-4">
                <div className="mb-2 flex items-center gap-1.5 text-xs font-medium text-slate-400">
                  <Code2 className="h-3.5 w-3.5 text-sky-400" />
                  Verified C Symbols (<code className="text-slate-300">ca_part1.c</code> /{' '}
                  <code className="text-slate-300">ca_part2.c</code>)
                </div>
                <div className="flex flex-wrap gap-1.5 font-mono text-[11px] text-slate-300">
                  {entry.cRefs.map((addr) => (
                    <span
                      key={addr}
                      className="rounded border border-slate-800 bg-slate-950 px-2 py-0.5"
                    >
                      {addr}
                    </span>
                  ))}
                </div>
              </div>
            </article>
          ))}
        </section>
      </main>
    </div>
  );
}
