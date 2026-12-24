import React, { useState } from 'react'
import {
  AnimatePresence,
  motion,
  useMotionValue,
  useSpring,
  useTransform,
} from 'framer-motion'
import { Lang, SkinId, assetUrl } from '../data/content'
import { AppIcon } from './AppIcon'

interface HeroPhoneMockupProps {
  lang: Lang
  skin: SkinId
}

type ScreenId = 'home' | 'todo' | 'mood' | 'knowledge' | 'ai' | 'friends'

const SKIN_SUFFIX: Record<SkinId, string> = {
  eyeCare: 'eyecare',
  night: 'night',
  classic: 'classic',
}

const SCREENS: {
  id: ScreenId
  icon: string
  zh: string
  en: string
  caption: Record<Lang, string>
}[] = [
  {
    id: 'home',
    icon: 'tab_timeline_active',
    zh: '记录',
    en: 'Records',
    caption: { zh: '真实首页 · 欢迎卡与时光流', en: 'Real Home · Welcome & Timeline' },
  },
  {
    id: 'todo',
    icon: 'tab_todo',
    zh: '待办',
    en: 'Todos',
    caption: { zh: '真实待办 · 每日 / 每周 / 目标与逻辑日', en: 'Real Todos · Daily / Weekly / Goals' },
  },
  {
    id: 'mood',
    icon: 'tab_mood',
    zh: '情绪日记',
    en: 'Mood',
    caption: { zh: '真实情绪日记 · 日历与近 30 天 / 12 月趋势', en: 'Real Mood Journal · Calendar & Trends' },
  },
  {
    id: 'knowledge',
    icon: 'tab_library_inactive',
    zh: '知识库',
    en: 'Vault',
    caption: { zh: '真实知识库 · P.A.R.A. 与本地 Markdown', en: 'Real Knowledge Vault · P.A.R.A. Markdown' },
  },
  {
    id: 'ai',
    icon: 'tab_ai',
    zh: 'AI',
    en: 'AI',
    caption: { zh: '真实 AI 助手 · 图文对话与上下文打通', en: 'Real AI Assistant · Context-Aware Chat' },
  },
  {
    id: 'friends',
    icon: 'icon_agent_insight',
    zh: '好友私聊',
    en: 'Friends',
    caption: { zh: '真实水彩私聊 · 角色切换、引用与发图', en: 'Real Watercolor Chat · Personas & Memory' },
  },
]

export const HeroPhoneMockup: React.FC<HeroPhoneMockupProps> = ({ lang, skin }) => {
  const [activeScreen, setActiveScreen] = useState<ScreenId>('home')

  // Smooth 3D tilt physics
  const mouseX = useMotionValue(0)
  const mouseY = useMotionValue(0)
  const rotateX = useSpring(useTransform(mouseY, [-240, 240], [6, -6]), {
    stiffness: 170,
    damping: 22,
  })
  const rotateY = useSpring(useTransform(mouseX, [-240, 240], [-8, 8]), {
    stiffness: 170,
    damping: 22,
  })

  const handleMouseMove = (e: React.MouseEvent<HTMLDivElement>) => {
    const rect = e.currentTarget.getBoundingClientRect()
    mouseX.set(e.clientX - (rect.left + rect.width / 2))
    mouseY.set(e.clientY - (rect.top + rect.height / 2))
  }

  const handleMouseLeave = () => {
    mouseX.set(0)
    mouseY.set(0)
  }

  const suffix = SKIN_SUFFIX[skin]
  const imgSrc = assetUrl(`assets/screenshots/${activeScreen}_${suffix}.png`)
  const currentMeta = SCREENS.find((s) => s.id === activeScreen) ?? SCREENS[0]

  return (
    <div
      className="relative mx-auto flex flex-col items-center justify-center py-2 [perspective:1200px]"
      onMouseMove={handleMouseMove}
      onMouseLeave={handleMouseLeave}
    >
      {/* Ambient aura behind phone */}
      <div
        className="pointer-events-none absolute h-[460px] w-[320px] rounded-full blur-3xl transition-colors duration-500"
        style={{ background: 'var(--shadow-glow)' }}
      />

      {/* 3D Interactive Real-Screenshot Phone Frame (exact 1080:2424 ratio) */}
      <motion.div
        style={{
          rotateX,
          rotateY,
          transformStyle: 'preserve-3d',
          backgroundColor: skin === 'night' ? '#0F1522' : '#1B1917',
          borderColor: 'var(--border-strong)',
          boxShadow: 'var(--shadow-card)',
        }}
        className="relative z-10 w-[292px] sm:w-[314px] rounded-[44px] border-[5px] p-[8px] transition-colors duration-300"
      >
        {/* Real Screen Viewport */}
        <div
          className="relative aspect-[1080/2424] w-full overflow-hidden rounded-[36px]"
          style={{ backgroundColor: 'var(--bg)' }}
        >
          <AnimatePresence mode="wait">
            <motion.img
              key={imgSrc}
              src={imgSrc}
              alt={currentMeta.caption[lang]}
              initial={{ opacity: 0.25, scale: 1.015 }}
              animate={{ opacity: 1, scale: 1 }}
              exit={{ opacity: 0.25 }}
              transition={{ duration: 0.24, ease: [0.22, 1, 0.36, 1] }}
              className="h-full w-full object-cover select-none"
              draggable={false}
            />
          </AnimatePresence>

          {/* Invisible interactive tap hotspots aligned to the real 5 bottom tabs */}
          {activeScreen !== 'friends' && (
            <div className="absolute inset-x-0 bottom-[2.2%] z-20 grid h-[8.5%] grid-cols-5 px-[2%]">
              {(['home', 'todo', 'mood', 'knowledge', 'ai'] as const).map((tabId) => (
                <button
                  key={tabId}
                  type="button"
                  onClick={() => setActiveScreen(tabId)}
                  aria-label={`Switch to ${tabId}`}
                  className="h-full w-full cursor-pointer rounded-xl transition-colors hover:bg-white/10"
                />
              ))}
            </div>
          )}

          {/* Subtle glass reflection sheen */}
          <div className="pointer-events-none absolute inset-0 rounded-[36px] ring-1 ring-inset ring-white/15" />
        </div>
      </motion.div>

      {/* Screen Switcher Bar using REAL C.O.L.O.R. native SVG icons */}
      <div className="relative z-20 mt-5 flex flex-col items-center gap-2">
        <div
          className="flex flex-wrap items-center justify-center gap-1 rounded-2xl border p-1.5 backdrop-blur-xl"
          style={{
            backgroundColor: 'var(--bg-glass)',
            borderColor: 'var(--border)',
            boxShadow: 'var(--shadow-card)',
          }}
        >
          {SCREENS.map((item) => {
            const active = activeScreen === item.id
            return (
              <button
                key={item.id}
                type="button"
                onClick={() => setActiveScreen(item.id)}
                className="relative flex items-center gap-1.5 rounded-xl px-2.5 py-1.5 text-xs font-semibold transition-colors cursor-pointer"
                style={{
                  color: active ? 'var(--on-primary)' : 'var(--text-secondary)',
                }}
              >
                {active && (
                  <motion.span
                    layoutId="hero-real-screen-pill"
                    transition={{ type: 'spring', stiffness: 420, damping: 32 }}
                    className="absolute inset-0 rounded-xl"
                    style={{ backgroundColor: 'var(--primary)' }}
                  />
                )}
                <AppIcon name={item.icon} className="relative z-10 h-3.5 w-3.5" />
                <span className="relative z-10">{item[lang]}</span>
              </button>
            )
          })}
        </div>

        <div className="text-[11px] font-medium" style={{ color: 'var(--text-tertiary)' }}>
          {currentMeta.caption[lang]} ·{' '}
          {lang === 'zh' ? '可点击手机底栏或上方按钮切换真机界面' : 'Tap tabs inside the phone or buttons above'}
        </div>
      </div>
    </div>
  )
}
