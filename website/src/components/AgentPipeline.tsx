import React, { useState } from 'react'
import { motion, AnimatePresence } from 'framer-motion'
import { Database } from 'lucide-react'
import { DEMO_SCENARIOS, Lang } from '../data/content'
import { AppIcon } from './AppIcon'
import { SpotlightCard } from './SpotlightCard'

interface AgentPipelineProps {
  lang: Lang
}

export const AgentPipeline: React.FC<AgentPipelineProps> = ({ lang }) => {
  const [selected, setSelected] = useState(0)
  const scenario = DEMO_SCENARIOS[selected]

  const skills = [
    {
      icon: 'tab_timeline_active',
      title: lang === 'zh' ? '时间线卡片' : 'Timeline Card',
      output: scenario.cardType[lang],
      color: 'var(--primary)',
    },
    {
      icon: 'tab_library_inactive',
      title: lang === 'zh' ? 'P.A.R.A. 知识库' : 'P.A.R.A. Vault',
      output: scenario.pkmPath,
      color: 'var(--mineral-blue)',
    },
    {
      icon: 'tab_todo',
      title: lang === 'zh' ? '待办与日程' : 'Todos & Goals',
      output: scenario.extractedTodo[lang],
      color: 'var(--warm-amber)',
    },
    {
      icon: 'tab_mood',
      title: lang === 'zh' ? '情绪洞察' : 'Mood Insight',
      output: scenario.moodLabel[lang],
      color: 'var(--terracotta)',
    },
    {
      icon: 'tab_ai',
      title: lang === 'zh' ? '角色评论与记忆' : 'Companion Reply',
      output: scenario.aiComment[lang],
      color: 'var(--accent-purple)',
    },
  ]

  return (
    <section id="workflow" className="relative py-24 sm:py-32">
      <div className="mx-auto max-w-6xl px-4 sm:px-6">
        {/* Section Header */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          whileInView={{ opacity: 1, y: 0 }}
          viewport={{ once: true }}
          className="mx-auto max-w-3xl text-center"
        >
          <span
            className="inline-flex items-center gap-1.5 rounded-full border px-3.5 py-1 text-xs font-semibold"
            style={{
              backgroundColor: 'var(--bg-soft)',
              borderColor: 'var(--border)',
              color: 'var(--primary)',
            }}
          >
            <AppIcon name="ai_sparkle" className="h-3.5 w-3.5" />
            {lang === 'zh' ? 'MULTI-AGENT 协作编排' : 'MULTI-AGENT ORCHESTRATION'}
          </span>
          <h2 className="font-editorial mt-4 text-3xl font-semibold tracking-tight sm:text-5xl">
            {lang === 'zh'
              ? '你只需随手丢下一句话，其余交给多智能体协作'
              : 'Drop one raw thought. Watch specialized agents organize everything.'}
          </h2>
          <p className="mt-4 text-base leading-relaxed sm:text-lg" style={{ color: 'var(--text-secondary)' }}>
            {lang === 'zh'
              ? '无需提前分类或套模板。SuperAgent 自动调度 5 类专业 Skill 并行处理，同时完整保留你的原始文本，全部落盘到本地。'
              : 'No folders or rigid templates up front. SuperAgent fans out your fragment across specialist skills in parallel—while preserving your original words locally.'}
          </p>
        </motion.div>

        {/* Scenario Switcher Pills */}
        <div className="mt-8 flex flex-wrap items-center justify-center gap-2">
          {DEMO_SCENARIOS.map((sc, idx) => {
            const active = selected === idx
            return (
              <button
                key={sc.id}
                type="button"
                onClick={() => setSelected(idx)}
                className="relative rounded-full border px-4 py-2 text-xs font-semibold transition-colors cursor-pointer sm:text-sm"
                style={{
                  borderColor: active ? 'var(--primary)' : 'var(--border)',
                  color: active ? 'var(--on-primary)' : 'var(--text-secondary)',
                  backgroundColor: active ? 'var(--primary)' : 'var(--bg-elevated)',
                }}
              >
                {sc.inputType[lang]}
              </button>
            )
          })}
        </div>

        {/* Visual Pipeline Container */}
        <SpotlightCard className="mt-10 p-6 sm:p-10">
          <div className="grid items-center gap-8 lg:grid-cols-12">
            {/* Column 1: Raw Fragment Input */}
            <div className="lg:col-span-4">
              <div className="mb-2 flex items-center gap-2 text-xs font-semibold uppercase tracking-wider" style={{ color: 'var(--text-tertiary)' }}>
                <AppIcon name="icon_edit_pen" className="h-3.5 w-3.5" style={{ color: 'var(--warm-amber)' }} />
                {lang === 'zh' ? 'Step 01 · 随手碎片输入' : 'Step 01 · Raw Fragment'}
              </div>
              <AnimatePresence mode="wait">
                <motion.div
                  key={scenario.id}
                  initial={{ opacity: 0, x: -10 }}
                  animate={{ opacity: 1, x: 0 }}
                  exit={{ opacity: 0, x: 10 }}
                  transition={{ duration: 0.25 }}
                  className="rounded-2xl border p-5"
                  style={{
                    backgroundColor: 'var(--bg)',
                    borderColor: 'var(--border)',
                  }}
                >
                  <div className="mb-2 flex items-center justify-between text-xs">
                    <span className="font-semibold" style={{ color: 'var(--primary)' }}>
                      {scenario.inputType[lang]}
                    </span>
                    <span className="font-mono-code" style={{ color: 'var(--text-tertiary)' }}>
                      {scenario.time}
                    </span>
                  </div>
                  <p className="text-sm leading-relaxed" style={{ color: 'var(--text-primary)' }}>
                    “{scenario.rawInput[lang]}”
                  </p>
                </motion.div>
              </AnimatePresence>
            </div>

            {/* Column 2: Animated Orchestrator Hub */}
            <div className="flex flex-col items-center justify-center lg:col-span-3">
              <div className="relative flex h-28 w-28 items-center justify-center">
                {/* Pulsing concentric rings */}
                <motion.div
                  animate={{ scale: [1, 1.32, 1], opacity: [0.45, 0, 0.45] }}
                  transition={{ duration: 2.8, repeat: Infinity, ease: 'easeInOut' }}
                  className="absolute inset-0 rounded-full border"
                  style={{ borderColor: 'var(--primary)' }}
                />
                <motion.div
                  animate={{ rotate: 360 }}
                  transition={{ duration: 18, repeat: Infinity, ease: 'linear' }}
                  className="absolute inset-2 rounded-full border border-dashed"
                  style={{ borderColor: 'var(--border-strong)' }}
                />
                <div
                  className="relative z-10 flex h-20 w-20 flex-col items-center justify-center rounded-2xl border shadow-lg"
                  style={{
                    backgroundColor: 'var(--primary)',
                    borderColor: 'var(--primary-dark)',
                    color: 'var(--on-primary)',
                  }}
                >
                  <AppIcon name="ai_sparkle" className="h-6 w-6" />
                  <span className="mt-1 text-[10px] font-bold tracking-wider">SUPER</span>
                </div>
              </div>

              {/* Flowing beam indicator */}
              <div className="mt-4 flex items-center gap-1.5 rounded-full border px-3 py-1 text-[11px] font-mono-code"
                style={{
                  backgroundColor: 'var(--bg)',
                  borderColor: 'var(--border)',
                  color: 'var(--text-secondary)',
                }}
              >
                <Database className="h-3 w-3" style={{ color: 'var(--success)' }} />
                <span>SQLite + Markdown</span>
              </div>
            </div>

            {/* Column 3: 5 Parallel Skill Outputs */}
            <div className="space-y-2.5 lg:col-span-5">
              <div className="mb-2 text-xs font-semibold uppercase tracking-wider" style={{ color: 'var(--text-tertiary)' }}>
                {lang === 'zh' ? 'Step 02 · 并行沉淀为结构化本地资产' : 'Step 02 · Parallel Local Outputs'}
              </div>
              <AnimatePresence mode="wait">
                <motion.div
                  key={`out-${scenario.id}`}
                  initial={{ opacity: 0 }}
                  animate={{ opacity: 1 }}
                  exit={{ opacity: 0 }}
                  className="space-y-2.5"
                >
                  {skills.map((skill, idx) => (
                      <motion.div
                        key={skill.title}
                        initial={{ opacity: 0, x: 14 }}
                        animate={{ opacity: 1, x: 0 }}
                        transition={{ delay: idx * 0.06, duration: 0.3 }}
                        className="flex items-start gap-3 rounded-2xl border p-3 transition-colors"
                        style={{
                          backgroundColor: 'var(--bg)',
                          borderColor: 'var(--border)',
                        }}
                      >
                        <div
                          className="mt-0.5 flex h-8 w-8 shrink-0 items-center justify-center rounded-xl"
                          style={{
                            backgroundColor: 'var(--bg-elevated)',
                            color: skill.color,
                            border: '1px solid var(--border)',
                          }}
                        >
                          <AppIcon name={skill.icon} className="h-4 w-4" />
                        </div>
                        <div className="min-w-0 flex-1">
                          <div className="text-xs font-bold" style={{ color: 'var(--text-primary)' }}>
                            {skill.title}
                          </div>
                          <div className="mt-0.5 truncate text-xs" style={{ color: 'var(--text-secondary)' }}>
                            {skill.output}
                          </div>
                        </div>
                      </motion.div>
                    ))}
                </motion.div>
              </AnimatePresence>
            </div>
          </div>
        </SpotlightCard>
      </div>
    </section>
  )
}
