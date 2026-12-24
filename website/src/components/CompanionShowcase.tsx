import React, { useState } from 'react'
import { AnimatePresence, motion } from 'framer-motion'
import { Brain, MessageSquareQuote, Search } from 'lucide-react'
import { CHARACTERS, Lang } from '../data/content'
import { AppIcon } from './AppIcon'
import { SpotlightCard } from './SpotlightCard'

interface CompanionShowcaseProps {
  lang: Lang
}

export const CompanionShowcase: React.FC<CompanionShowcaseProps> = ({ lang }) => {
  const [activeId, setActiveId] = useState(CHARACTERS[0].id)
  const active = CHARACTERS.find((c) => c.id === activeId) ?? CHARACTERS[0]

  return (
    <section id="companions" className="py-24 sm:py-32">
      <div className="mx-auto max-w-6xl px-4 sm:px-6">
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
            {lang === 'zh' ? '水彩 AI 陪伴好友' : 'WATERCOLOR AI COMPANIONS'}
          </span>
          <h2 className="font-editorial mt-4 text-3xl font-semibold tracking-tight sm:text-5xl">
            {lang === 'zh'
              ? '记录不是对着黑洞说话，而是被懂你的人接住'
              : 'Not a silent void—a circle of companions who remember your story.'}
          </h2>
          <p className="mt-4 text-base leading-relaxed sm:text-lg" style={{ color: 'var(--text-secondary)' }}>
            {lang === 'zh'
              ? '内置 6 位定制水彩好友（含默认预装「查理·芒格视角」），支持自动评论卡片、1v1 私聊发图与引用、跨场景长期记忆，以及 SillyTavern V2 角色卡导入。'
              : '6 bespoke watercolor personas—including Munger Perspective by default—with card auto-comments, image & quote chat, long-term memory, and SillyTavern V2 card import.'}
          </p>
        </motion.div>

        {/* Character Selector Strip */}
        <div className="mt-10 flex flex-wrap items-center justify-center gap-3">
          {CHARACTERS.map((char) => {
            const isSelected = char.id === active.id
            return (
              <button
                key={char.id}
                type="button"
                onClick={() => setActiveId(char.id)}
                className="group flex items-center gap-2.5 rounded-full border py-1.5 pl-1.5 pr-4 transition-all duration-300 cursor-pointer"
                style={{
                  backgroundColor: isSelected ? 'var(--primary)' : 'var(--bg-elevated)',
                  borderColor: isSelected ? 'var(--primary)' : 'var(--border)',
                  color: isSelected ? 'var(--on-primary)' : 'var(--text-primary)',
                  transform: isSelected ? 'translateY(-2px)' : undefined,
                  boxShadow: isSelected ? 'var(--shadow-card)' : undefined,
                }}
              >
                <img
                  src={char.avatar}
                  alt={char.name[lang]}
                  className="h-8 w-8 rounded-full object-cover ring-2 ring-white/40"
                />
                <span className="text-xs font-semibold sm:text-sm">{char.name[lang]}</span>
              </button>
            )
          })}
        </div>

        {/* Interactive Watercolor Stage */}
        <SpotlightCard className="mt-8 overflow-hidden">
          <div className="relative grid min-h-[420px] lg:grid-cols-12">
            {/* Ambient watercolor backdrop */}
            <AnimatePresence mode="wait">
              <motion.img
                key={active.bg}
                src={active.bg}
                alt=""
                initial={{ opacity: 0, scale: 1.04 }}
                animate={{ opacity: 0.2, scale: 1 }}
                exit={{ opacity: 0 }}
                transition={{ duration: 0.5 }}
                className="pointer-events-none absolute inset-0 h-full w-full object-cover"
              />
            </AnimatePresence>

            {/* Left: Persona Identity Card */}
            <div className="relative z-10 flex flex-col justify-between p-6 sm:p-10 lg:col-span-5">
              <AnimatePresence mode="wait">
                <motion.div
                  key={`info-${active.id}`}
                  initial={{ opacity: 0, y: 12 }}
                  animate={{ opacity: 1, y: 0 }}
                  exit={{ opacity: 0, y: -8 }}
                  transition={{ duration: 0.3 }}
                >
                  <div className="flex items-center gap-4">
                    <img
                      src={active.avatar}
                      alt={active.name[lang]}
                      className="h-18 w-18 rounded-2xl object-cover border-2 shadow-md"
                      style={{ borderColor: 'var(--bg-elevated)' }}
                    />
                    <div>
                      <span
                        className="inline-block rounded-full px-2.5 py-0.5 text-[11px] font-semibold"
                        style={{
                          backgroundColor: 'var(--bg-soft)',
                          color: 'var(--primary)',
                        }}
                      >
                        {active.tag[lang]}
                      </span>
                      <h3 className="mt-1 text-2xl font-bold">{active.name[lang]}</h3>
                      <p className="text-xs" style={{ color: 'var(--text-secondary)' }}>
                        {active.role[lang]}
                      </p>
                    </div>
                  </div>

                  <blockquote
                    className="font-editorial mt-6 border-l-2 pl-4 text-lg italic leading-relaxed"
                    style={{
                      borderColor: 'var(--primary)',
                      color: 'var(--text-primary)',
                    }}
                  >
                    “{active.quote[lang]}”
                  </blockquote>
                </motion.div>
              </AnimatePresence>

              {/* Feature capabilities pills */}
              <div className="mt-8 flex flex-wrap gap-2">
                {[
                  { icon: Brain, zh: '跨场景持久记忆', en: 'Long-term memory' },
                  { icon: MessageSquareQuote, zh: '引用回复', en: 'Quote replies' },
                  { icon: 'camera' as const, zh: '私聊发图', en: 'Image chat' },
                  { icon: Search, zh: '记录检索', en: 'Chat search' },
                ].map((f) => (
                  <span
                    key={f.en}
                    className="inline-flex items-center gap-1.5 rounded-xl border px-3 py-1.5 text-xs font-medium backdrop-blur-md"
                    style={{
                      backgroundColor: 'var(--bg-glass)',
                      borderColor: 'var(--border)',
                      color: 'var(--text-secondary)',
                    }}
                  >
                    {typeof f.icon === 'string' ? (
                      <AppIcon name={f.icon} className="h-3.5 w-3.5" style={{ color: 'var(--primary)' }} />
                    ) : (
                      <f.icon className="h-3.5 w-3.5" style={{ color: 'var(--primary)' }} />
                    )}
                    {f[lang]}
                  </span>
                ))}
              </div>
            </div>

            {/* Right: Live Simulated 1v1 Chat Canvas */}
            <div className="relative z-10 flex flex-col justify-center border-t p-6 sm:p-10 lg:col-span-7 lg:border-t-0 lg:border-l"
              style={{ borderColor: 'var(--border)' }}
            >
              <AnimatePresence mode="wait">
                <motion.div
                  key={`chat-${active.id}`}
                  initial={{ opacity: 0, y: 12 }}
                  animate={{ opacity: 1, y: 0 }}
                  exit={{ opacity: 0, y: -12 }}
                  transition={{ duration: 0.3 }}
                  className="space-y-4"
                >
                  {/* Memory context bar */}
                  <div
                    className="inline-flex items-center gap-2 rounded-full border px-3.5 py-1 text-xs font-medium backdrop-blur-md"
                    style={{
                      backgroundColor: 'var(--bg-glass)',
                      borderColor: 'var(--border)',
                      color: 'var(--primary)',
                    }}
                  >
                    <Brain className="h-3.5 w-3.5" />
                    <span>{active.memoryBadge[lang]}</span>
                  </div>

                  {/* User message */}
                  <div className="flex justify-end">
                    <div
                      className="max-w-[82%] rounded-2xl rounded-br-sm px-4 py-3 text-sm leading-relaxed shadow-sm"
                      style={{
                        backgroundColor: 'var(--primary)',
                        color: 'var(--on-primary)',
                      }}
                    >
                      {active.userMsg[lang]}
                    </div>
                  </div>

                  {/* Character reply */}
                  <div className="flex items-start gap-3">
                    <img
                      src={active.avatar}
                      alt=""
                      className="mt-1 h-9 w-9 shrink-0 rounded-full object-cover border"
                      style={{ borderColor: 'var(--border)' }}
                    />
                    <div
                      className="max-w-[86%] rounded-2xl rounded-tl-sm border p-4 text-sm leading-relaxed backdrop-blur-xl shadow-sm"
                      style={{
                        backgroundColor: 'var(--bg-glass)',
                        borderColor: 'var(--border)',
                        color: 'var(--text-primary)',
                      }}
                    >
                      {active.replyMsg[lang]}
                    </div>
                  </div>
                </motion.div>
              </AnimatePresence>
            </div>
          </div>
        </SpotlightCard>
      </div>
    </section>
  )
}
