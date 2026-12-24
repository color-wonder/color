import React from 'react'
import { motion } from 'framer-motion'
import { Globe2, Layers, Palette } from 'lucide-react'
import { LANGUAGES_LIST, Lang, SkinId, assetUrl } from '../data/content'
import { AppIcon } from './AppIcon'
import { SpotlightCard } from './SpotlightCard'

interface BentoFeaturesProps {
  lang: Lang
  skin: SkinId
  onSkinChange: (skin: SkinId) => void
}

export const BentoFeatures: React.FC<BentoFeaturesProps> = ({
  lang,
  skin,
  onSkinChange,
}) => {
  const skinCards: {
    id: SkinId
    name: Record<Lang, string>
    bg: string
    accent: string
    ink: string
    shot: string
  }[] = [
    {
      id: 'eyeCare',
      name: { zh: '护眼暖纸', en: 'Eye Care' },
      bg: '#F7F4EE',
      accent: '#2F5D4B',
      ink: '#1F1C18',
      shot: assetUrl('assets/screenshots/home_eyecare.png'),
    },
    {
      id: 'night',
      name: { zh: '深曜黑夜', en: 'Obsidian' },
      bg: '#06080F',
      accent: '#93A4FF',
      ink: '#F7F9FF',
      shot: assetUrl('assets/screenshots/home_night.png'),
    },
    {
      id: 'classic',
      name: { zh: '经典默认', en: 'Classic' },
      bg: '#F7F8FA',
      accent: '#5B6CFF',
      ink: '#0A0A0A',
      shot: assetUrl('assets/screenshots/home_classic.png'),
    },
  ]

  return (
    <section id="features" className="py-24 sm:py-32">
      <div className="mx-auto max-w-6xl px-4 sm:px-6">
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          whileInView={{ opacity: 1, y: 0 }}
          viewport={{ once: true }}
          className="max-w-2xl"
        >
          <span
            className="inline-flex items-center gap-1.5 rounded-full border px-3.5 py-1 text-xs font-semibold"
            style={{
              backgroundColor: 'var(--bg-soft)',
              borderColor: 'var(--border)',
              color: 'var(--primary)',
            }}
          >
            <Layers className="h-3.5 w-3.5" />
            {lang === 'zh' ? '匠心打磨的每一处细节' : 'CRAFTED FOR DAILY LONGEVITY'}
          </span>
          <h2 className="font-editorial mt-4 text-3xl font-semibold tracking-tight sm:text-5xl">
            {lang === 'zh'
              ? '不只是手账，而是一座属于你的本地生活操作系统'
              : 'More than a diary. A local-first operating system for life.'}
          </h2>
        </motion.div>

        {/* Asymmetric 12-col Bento Grid */}
        <div className="mt-12 grid gap-5 md:grid-cols-12">
          {/* Card 1: Live 3-Skin Hot Switch (7 cols) */}
          <SpotlightCard className="p-6 sm:p-8 md:col-span-7" delay={0.04}>
            <div className="flex items-start justify-between gap-4">
              <div>
                <div className="flex items-center gap-2 text-xs font-semibold" style={{ color: 'var(--primary)' }}>
                  <Palette className="h-4 w-4" />
                  <span>{lang === 'zh' ? '点选即刻热切换 · 支持跟随系统' : 'INSTANT HOT-SWAP · FOLLOW SYSTEM'}</span>
                </div>
                <h3 className="mt-2 text-xl font-bold sm:text-2xl">
                  {lang === 'zh' ? '三套手工调校皮肤，不丢草稿、不重载页面' : 'Three bespoke skins. Zero reloads, zero lost drafts.'}
                </h3>
                <p className="mt-2 text-sm leading-relaxed" style={{ color: 'var(--text-secondary)' }}>
                  {lang === 'zh'
                    ? '点一下下方色卡，直接在当前网页体验与 C.O.L.O.R. App 完全一致的色彩令牌热切换。'
                    : 'Click any swatch below to hot-swap this entire site using the exact color tokens from C.O.L.O.R.'}
                </p>
              </div>
            </div>

            <div className="mt-6 grid grid-cols-3 gap-3">
              {skinCards.map((s) => {
                const active = skin === s.id
                return (
                  <button
                    key={s.id}
                    type="button"
                    onClick={() => onSkinChange(s.id)}
                    className="group relative overflow-hidden rounded-2xl border p-2.5 text-left transition-all duration-300 hover:-translate-y-1 cursor-pointer"
                    style={{
                      backgroundColor: s.bg,
                      borderColor: active ? s.accent : 'var(--border)',
                      boxShadow: active ? `0 0 0 2px ${s.accent}` : undefined,
                    }}
                  >
                    <div className="relative mb-2.5 aspect-[1080/1500] w-full overflow-hidden rounded-xl border border-black/10">
                      <img
                        src={s.shot}
                        alt={s.name[lang]}
                        className="h-full w-full object-cover object-top transition-transform duration-300 group-hover:scale-105"
                      />
                      {active && (
                        <span
                          className="absolute right-1.5 top-1.5 rounded-full px-2 py-0.5 text-[9px] font-bold shadow"
                          style={{ backgroundColor: s.accent, color: s.bg }}
                        >
                          ON
                        </span>
                      )}
                    </div>
                    <div className="flex items-center justify-between px-0.5">
                      <span className="text-xs font-bold" style={{ color: s.ink }}>
                        {s.name[lang]}
                      </span>
                      <span className="h-3 w-3 rounded-full" style={{ backgroundColor: s.accent }} />
                    </div>
                  </button>
                )
              })}
            </div>
          </SpotlightCard>

          {/* Card 2: Android Home Widget (5 cols) */}
          <SpotlightCard className="p-6 sm:p-8 md:col-span-5" delay={0.08}>
            <div className="flex items-center gap-2 text-xs font-semibold" style={{ color: 'var(--warm-amber)' }}>
              <AppIcon name="tab_todo" className="h-4 w-4" />
              <span>{lang === 'zh' ? '多实例桌面小组件' : 'MULTI-INSTANCE WIDGETS'}</span>
            </div>
            <h3 className="mt-2 text-xl font-bold">
              {lang === 'zh' ? 'C.O.L.O.R. 桌面卡片' : 'C.O.L.O.R. Home Cards'}
            </h3>
            <p className="mt-1.5 text-sm leading-relaxed" style={{ color: 'var(--text-secondary)' }}>
              {lang === 'zh'
                ? '便签、待办、长期目标直达桌面，状态与 App 毫秒级同步。'
                : 'Pin quick notes, todos, and milestones directly to your Android home screen.'}
            </p>

            {/* Simulated Android widget cluster */}
            <div className="mt-5 grid grid-cols-2 gap-2.5">
              <div
                className="rounded-2xl border p-3"
                style={{ backgroundColor: 'var(--bg)', borderColor: 'var(--border)' }}
              >
                <div className="text-[10px] font-bold uppercase tracking-wider" style={{ color: 'var(--primary)' }}>
                  {lang === 'zh' ? '今日待办' : 'TODAY'}
                </div>
                <div className="mt-2 space-y-1.5 text-[11px]" style={{ color: 'var(--text-primary)' }}>
                  <div className="flex items-center gap-1.5">
                    <span className="h-2 w-2 rounded-full" style={{ backgroundColor: 'var(--success)' }} />
                    <span className="truncate">{lang === 'zh' ? '发布 v1.0.39' : 'Ship v1.0.39'}</span>
                  </div>
                  <div className="flex items-center gap-1.5">
                    <span className="h-2 w-2 rounded-full" style={{ backgroundColor: 'var(--warm-amber)' }} />
                    <span className="truncate">{lang === 'zh' ? '晚间 5km 慢跑' : 'Evening 5k'}</span>
                  </div>
                </div>
              </div>

              <div
                className="rounded-2xl border p-3"
                style={{ backgroundColor: 'var(--bg-soft)', borderColor: 'var(--border)' }}
              >
                <div className="text-[10px] font-bold uppercase tracking-wider" style={{ color: 'var(--warm-amber)' }}>
                  {lang === 'zh' ? '长期目标' : 'GOAL'}
                </div>
                <div className="mt-1.5 text-lg font-bold font-mono-code" style={{ color: 'var(--text-primary)' }}>
                  78%
                </div>
                <div className="mt-1.5 h-1.5 overflow-hidden rounded-full" style={{ backgroundColor: 'var(--border)' }}>
                  <div className="h-full w-[78%] rounded-full" style={{ backgroundColor: 'var(--primary)' }} />
                </div>
              </div>
            </div>
          </SpotlightCard>

          {/* Card 3: Pure Text & Export Freedom (5 cols) */}
          <SpotlightCard className="p-6 sm:p-8 md:col-span-5" delay={0.12}>
            <div className="flex items-center gap-2 text-xs font-semibold" style={{ color: 'var(--mineral-blue)' }}>
              <AppIcon name="file_doc" className="h-4 w-4" />
              <span>{lang === 'zh' ? '零平台锁定 · 可读导出' : 'ZERO LOCK-IN · OPEN EXPORT'}</span>
            </div>
            <h3 className="mt-2 text-xl font-bold">
              {lang === 'zh' ? '随时带走你的全部人生档案' : 'Leave anytime with clean open files'}
            </h3>
            <p className="mt-1.5 text-sm leading-relaxed" style={{ color: 'var(--text-secondary)' }}>
              {lang === 'zh'
                ? '按任意日期范围一键导出 Markdown + CSV + 原图 zip 包，无缝迁移至 Obsidian、Notion 或任何文本编辑器。'
                : 'Export any date range as readable Markdown, CSV, and original images in a single zip—ready for Obsidian or any editor.'}
            </p>

            <div
              className="mt-5 rounded-2xl border p-4 font-mono-code text-xs leading-6"
              style={{
                backgroundColor: 'var(--bg)',
                borderColor: 'var(--border)',
                color: 'var(--text-secondary)',
              }}
            >
              <div className="font-semibold" style={{ color: 'var(--primary)' }}>
                color_export_2026-12.zip
              </div>
              <div className="pl-3">├── notes/2026-12-24.md</div>
              <div className="pl-3">├── summaries/weekly_review.md</div>
              <div className="pl-3">├── todos_and_moods.csv</div>
              <div className="pl-3">└── images/sunset_run.jpg</div>
            </div>
          </SpotlightCard>

          {/* Card 4: Custom Agent & SKILL.md Engine (7 cols) */}
          <SpotlightCard className="p-6 sm:p-8 md:col-span-7" delay={0.16}>
            <div className="grid items-center gap-6 sm:grid-cols-12">
              <div className="sm:col-span-6">
                <div className="flex items-center gap-2 text-xs font-semibold" style={{ color: 'var(--accent-purple)' }}>
                  <AppIcon name="ai_sparkle" className="h-4 w-4" />
                  <span>{lang === 'zh' ? '开放 AGENT SKILLS 标准' : 'OPEN AGENT SKILLS STANDARD'}</span>
                </div>
                <h3 className="mt-2 text-xl font-bold">
                  {lang === 'zh' ? '在手机上构建你自己的 AI Agent' : 'Build custom AI agents right on your phone'}
                </h3>
                <p className="mt-2 text-sm leading-relaxed" style={{ color: 'var(--text-secondary)' }}>
                  {lang === 'zh'
                    ? '支持 SKILL.md / .zip 技能资料导入与增删，内置端侧 JS 运行时与事件总线，可为每个 Agent 独立分配模型与依赖链。'
                    : 'Import SKILL.md / .zip packages, execute local JS with fetch(), wire into the event bus, and assign per-agent models.'}
                </p>
                <div className="mt-4 flex flex-wrap gap-1.5">
                  {['SKILL.md', 'Event Bus', 'Local JS', 'dependsOn', 'Per-Agent LLM'].map((chip) => (
                    <span
                      key={chip}
                      className="rounded-lg border px-2 py-0.5 font-mono-code text-[11px]"
                      style={{
                        backgroundColor: 'var(--bg)',
                        borderColor: 'var(--border)',
                        color: 'var(--text-secondary)',
                      }}
                    >
                      {chip}
                    </span>
                  ))}
                </div>
              </div>

              <div
                className="rounded-2xl border p-4 font-mono-code text-[11px] leading-relaxed sm:col-span-6"
                style={{
                  backgroundColor: 'var(--bg)',
                  borderColor: 'var(--border)',
                  color: 'var(--text-secondary)',
                }}
              >
                <div className="mb-2 flex items-center gap-1.5">
                  <span className="h-2.5 w-2.5 rounded-full bg-rose-400/80" />
                  <span className="h-2.5 w-2.5 rounded-full bg-amber-400/80" />
                  <span className="h-2.5 w-2.5 rounded-full bg-emerald-400/80" />
                  <span className="ml-2 text-[10px]" style={{ color: 'var(--text-tertiary)' }}>
                    SKILL.md
                  </span>
                </div>
                <pre className="overflow-x-auto whitespace-pre-wrap">
                  <span style={{ color: 'var(--primary)' }}>name:</span> reading-distiller{'\n'}
                  <span style={{ color: 'var(--primary)' }}>trigger:</span> card.saved{'\n'}
                  <span style={{ color: 'var(--primary)' }}>model:</span> deepseek-chat{'\n'}
                  <span style={{ color: 'var(--primary)' }}>mode:</span> async_background{'\n'}
                  <span style={{ color: 'var(--warm-amber)' }}>---</span>{'\n'}
                  Extract mental models &amp; link{'\n'}
                  to local P.A.R.A. notes.
                </pre>
              </div>
            </div>
          </SpotlightCard>

          {/* Card 5: 18 Languages Matrix (12 cols) */}
          <SpotlightCard className="p-6 sm:p-8 md:col-span-12" delay={0.2}>
            <div className="flex flex-col justify-between gap-6 lg:flex-row lg:items-center">
              <div className="max-w-md">
                <div className="flex items-center gap-2 text-xs font-semibold" style={{ color: 'var(--primary)' }}>
                  <Globe2 className="h-4 w-4" />
                  <span>{lang === 'zh' ? '全球化多语言原生支持' : 'GLOBAL BY DEFAULT'}</span>
                </div>
                <h3 className="mt-2 text-xl font-bold">
                  {lang === 'zh' ? '内置 18 种界面语言与完整 RTL 适配' : '18 native UI locales with RTL layout support'}
                </h3>
                <p className="mt-1.5 text-sm" style={{ color: 'var(--text-secondary)' }}>
                  {lang === 'zh'
                    ? '从简繁中文、英日韩到阿拉伯语从右向左排版，界面与 AI 提示词同步本地化。'
                    : 'Synchronized ARB strings and agent language instructions across 18 locales, including Arabic RTL.'}
                </p>
              </div>

              <div className="flex flex-wrap gap-2 lg:max-w-xl lg:justify-end">
                {LANGUAGES_LIST.map((item) => (
                  <span
                    key={item}
                    className="inline-flex items-center gap-1 rounded-full border px-3 py-1 text-xs font-medium transition-colors"
                    style={{
                      backgroundColor: 'var(--bg)',
                      borderColor: 'var(--border)',
                      color: 'var(--text-secondary)',
                    }}
                  >
                    <AppIcon name="ai_sparkle" className="h-2.5 w-2.5 opacity-70" style={{ color: 'var(--primary)' }} />
                    {item}
                  </span>
                ))}
              </div>
            </div>
          </SpotlightCard>
        </div>
      </div>
    </section>
  )
}
