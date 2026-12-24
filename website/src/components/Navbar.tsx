import React from 'react'
import { motion, useScroll, useSpring } from 'framer-motion'
import { BookOpen, Github, Globe, Moon, Palette, Sun } from 'lucide-react'
import { Lang, REPO_URL, SkinId, assetUrl } from '../data/content'
import { BrandWordmark } from './BrandWordmark'

interface NavbarProps {
  skin: SkinId
  onSkinChange: (skin: SkinId) => void
  lang: Lang
  onLangToggle: () => void
}

const SKIN_OPTIONS: { id: SkinId; icon: React.FC<{ className?: string }>; label: Record<Lang, string> }[] = [
  { id: 'eyeCare', icon: BookOpen, label: { zh: '护眼', en: 'Paper' } },
  { id: 'night', icon: Moon, label: { zh: '黑夜', en: 'Night' } },
  { id: 'classic', icon: Sun, label: { zh: '默认', en: 'Classic' } },
]

export const Navbar: React.FC<NavbarProps> = ({
  skin,
  onSkinChange,
  lang,
  onLangToggle,
}) => {
  const { scrollYProgress } = useScroll()
  const scaleX = useSpring(scrollYProgress, {
    stiffness: 180,
    damping: 30,
    restDelta: 0.001,
  })

  const navItems = [
    { href: '#workflow', label: lang === 'zh' ? '多 Agent 整理' : 'AI Workflow' },
    { href: '#features', label: lang === 'zh' ? '核心能力' : 'Features' },
    { href: '#companions', label: lang === 'zh' ? '水彩陪伴' : 'Companions' },
    { href: '#privacy', label: lang === 'zh' ? '本地隐私' : 'Local-First' },
  ]

  return (
    <header className="fixed top-0 left-0 right-0 z-50 px-4 pt-3 sm:px-6">
      {/* Top hairline reading progress bar */}
      <motion.div
        className="fixed top-0 left-0 right-0 h-[2.5px] origin-left z-50"
        style={{
          scaleX,
          background: 'linear-gradient(90deg, var(--primary), var(--warm-amber), var(--mineral-blue))',
        }}
      />

      <div
        className="mx-auto flex max-w-6xl items-center justify-between rounded-2xl border px-3.5 py-2.5 backdrop-blur-xl transition-colors duration-300 sm:px-5"
        style={{
          backgroundColor: 'var(--bg-glass)',
          borderColor: 'var(--border)',
          boxShadow: 'var(--shadow-card)',
        }}
      >
        {/* Brand */}
        <a href="#top" className="flex items-center gap-2.5 group">
          <div className="relative flex h-9 w-9 items-center justify-center overflow-hidden rounded-xl border transition-transform duration-300 group-hover:scale-105"
            style={{ borderColor: 'var(--border)' }}
          >
            <img
              src={assetUrl('assets/icon.png')}
              alt="C.O.L.O.R."
              className="h-full w-full object-cover"
            />
          </div>
          <div className="flex flex-col">
            <BrandWordmark className="text-sm sm:text-base" />
            <span className="hidden text-[10px] sm:block" style={{ color: 'var(--text-tertiary)' }}>
              {lang === 'zh' ? '本地优先 · 开源 AI 手账' : 'Local-First AI Journal'}
            </span>
          </div>
        </a>

        {/* Center Nav Links */}
        <nav className="hidden items-center gap-6 md:flex">
          {navItems.map((item) => (
            <a
              key={item.href}
              href={item.href}
              className="text-sm font-medium transition-colors duration-200 hover:opacity-100 opacity-75"
              style={{ color: 'var(--text-primary)' }}
            >
              {item.label}
            </a>
          ))}
        </nav>

        {/* Right Controls: Live 3-Skin Hot Switcher + Lang + GitHub */}
        <div className="flex items-center gap-2">
          <div
            className="flex items-center rounded-xl border p-0.5"
            style={{
              backgroundColor: 'var(--bg-muted)',
              borderColor: 'var(--border)',
            }}
            title={lang === 'zh' ? '体验 App 同款三套皮肤热切换' : 'Try live 3-skin hot-switching'}
          >
            {SKIN_OPTIONS.map((opt) => {
              const Icon = opt.icon
              const active = skin === opt.id
              return (
                <button
                  key={opt.id}
                  type="button"
                  onClick={() => onSkinChange(opt.id)}
                  className="relative flex items-center gap-1 rounded-lg px-2 py-1 text-xs font-medium transition-colors cursor-pointer"
                  style={{
                    color: active ? 'var(--on-primary)' : 'var(--text-secondary)',
                  }}
                >
                  {active && (
                    <motion.span
                      layoutId="active-skin-pill"
                      transition={{ type: 'spring', stiffness: 420, damping: 32 }}
                      className="absolute inset-0 rounded-lg"
                      style={{ backgroundColor: 'var(--primary)' }}
                    />
                  )}
                  <Icon className="relative z-10 h-3.5 w-3.5" />
                  <span className="relative z-10 hidden sm:inline">{opt.label[lang]}</span>
                </button>
              )
            })}
          </div>

          <button
            type="button"
            onClick={onLangToggle}
            className="flex h-8 items-center gap-1 rounded-xl border px-2.5 text-xs font-medium transition-colors cursor-pointer hover:opacity-90"
            style={{
              backgroundColor: 'var(--bg-elevated)',
              borderColor: 'var(--border)',
              color: 'var(--text-secondary)',
            }}
            aria-label="Switch language"
          >
            <Globe className="h-3.5 w-3.5" />
            <span>{lang === 'zh' ? 'EN' : '中'}</span>
          </button>

          <a
            href={REPO_URL}
            target="_blank"
            rel="noreferrer"
            className="hidden h-8 items-center gap-1.5 rounded-xl px-3 text-xs font-semibold transition-transform duration-200 hover:scale-[1.03] sm:flex"
            style={{
              backgroundColor: 'var(--inverse-bg)',
              color: 'var(--inverse-text)',
            }}
          >
            <Github className="h-3.5 w-3.5" />
            <span>GitHub</span>
          </a>
        </div>
      </div>

      {/* Tiny skin hint badge on mobile */}
      <div className="mx-auto mt-1.5 flex max-w-6xl justify-end md:hidden">
        <span
          className="inline-flex items-center gap-1 rounded-full border px-2.5 py-0.5 text-[10px] backdrop-blur-md"
          style={{
            backgroundColor: 'var(--bg-glass)',
            borderColor: 'var(--border)',
            color: 'var(--text-tertiary)',
          }}
        >
          <Palette className="h-2.5 w-2.5" />
          {lang === 'zh' ? '支持三套 App 皮肤热切' : 'Live App skin switcher'}
        </span>
      </div>
    </header>
  )
}
