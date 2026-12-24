import React, { useEffect, useState } from 'react'
import { motion } from 'framer-motion'
import {
  ArrowRight,
  Download,
  Github,
  Scale,
  Shield,
  Terminal,
} from 'lucide-react'
import {
  LLM_PROVIDERS,
  Lang,
  RELEASES_URL,
  REPO_URL,
  SkinId,
  assetUrl,
} from './data/content'
import { Navbar } from './components/Navbar'
import { HeroPhoneMockup } from './components/HeroPhoneMockup'
import { AgentPipeline } from './components/AgentPipeline'
import { BentoFeatures } from './components/BentoFeatures'
import { CompanionShowcase } from './components/CompanionShowcase'
import { PrivacyArchitecture } from './components/PrivacyArchitecture'
import { BrandWordmark } from './components/BrandWordmark'
import { AppIcon } from './components/AppIcon'

export const App: React.FC = () => {
  const [skin, setSkin] = useState<SkinId>('eyeCare')
  const [lang, setLang] = useState<Lang>('zh')

  useEffect(() => {
    document.documentElement.setAttribute('data-skin', skin)
  }, [skin])

  return (
    <div id="top" className="relative min-h-screen bg-editorial-grid">
      {/* Subtle atmospheric orbs */}
      <div className="pointer-events-none fixed inset-0 overflow-hidden">
        <div
          className="absolute -top-40 left-[12%] h-[520px] w-[520px] rounded-full blur-[120px] transition-colors duration-700"
          style={{ background: 'var(--hero-orb-1)' }}
        />
        <div
          className="absolute top-[28%] -right-24 h-[460px] w-[460px] rounded-full blur-[120px] transition-colors duration-700"
          style={{ background: 'var(--hero-orb-2)' }}
        />
        <div
          className="absolute bottom-10 left-[25%] h-[420px] w-[420px] rounded-full blur-[130px] transition-colors duration-700"
          style={{ background: 'var(--hero-orb-3)' }}
        />
      </div>

      <Navbar
        skin={skin}
        onSkinChange={setSkin}
        lang={lang}
        onLangToggle={() => setLang((prev) => (prev === 'zh' ? 'en' : 'zh'))}
      />

      <main className="relative z-10">
        {/* ================= HERO SECTION ================= */}
        <section className="pt-28 pb-16 sm:pt-36 sm:pb-24">
          <div className="mx-auto grid max-w-6xl items-center gap-12 px-4 sm:px-6 lg:grid-cols-12">
            {/* Left Copy */}
            <div className="lg:col-span-6">
              <motion.div
                initial={{ opacity: 0, y: 14 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ duration: 0.45 }}
                className="inline-flex items-center gap-2 rounded-full border px-3.5 py-1.5 text-xs font-semibold backdrop-blur-md"
                style={{
                  backgroundColor: 'var(--bg-glass)',
                  borderColor: 'var(--border)',
                  color: 'var(--primary)',
                }}
              >
                <AppIcon name="ai_sparkle" className="h-3.5 w-3.5" />
                <span>
                  {lang === 'zh'
                    ? '开源 · GPL-3.0 · v1.0.39 现已发布'
                    : 'Open Source · GPL-3.0 · v1.0.39 Now Available'}
                </span>
              </motion.div>

              <motion.h1
                initial={{ opacity: 0, y: 18 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ duration: 0.55, delay: 0.08, ease: [0.22, 1, 0.36, 1] }}
                className="font-editorial mt-6 text-4xl font-semibold leading-[1.12] tracking-tight sm:text-6xl"
              >
                {lang === 'zh' ? (
                  <>
                    把散落的生活碎片，
                    <br />
                    <span style={{ color: 'var(--primary)' }}>酿成只属于你的色彩</span>
                  </>
                ) : (
                  <>
                    Turn everyday fragments into{' '}
                    <span style={{ color: 'var(--primary)' }}>living personal clarity.</span>
                  </>
                )}
              </motion.h1>

              <motion.p
                initial={{ opacity: 0, y: 18 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ duration: 0.55, delay: 0.16 }}
                className="mt-6 max-w-xl text-base leading-relaxed sm:text-lg"
                style={{ color: 'var(--text-secondary)' }}
              >
                {lang === 'zh'
                  ? 'C.O.L.O.R. 是一款本地优先的 AI 手账与个人知识工作区。不必强迫自己写长篇日记——随手记下文字、图片或语音，由多智能体自动整理为结构化卡片、P.A.R.A. 知识库、待办目标与情绪趋势。'
                  : 'C.O.L.O.R. is a local-first AI journal and knowledge workspace. Capture raw notes, photos, or voice effortlessly—collaborating agents turn them into structured cards, Markdown vaults, todos, mood trends, and lasting insights.'}
              </motion.p>

              {/* CTA Buttons */}
              <motion.div
                initial={{ opacity: 0, y: 18 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ duration: 0.55, delay: 0.24 }}
                className="mt-8 flex flex-wrap items-center gap-3.5"
              >
                <a
                  href={RELEASES_URL}
                  target="_blank"
                  rel="noreferrer"
                  className="group inline-flex items-center gap-2 rounded-2xl px-6 py-3.5 text-sm font-semibold shadow-lg transition-all duration-200 hover:-translate-y-0.5 hover:shadow-xl"
                  style={{
                    backgroundColor: 'var(--primary)',
                    color: 'var(--on-primary)',
                  }}
                >
                  <Download className="h-4 w-4" />
                  <span>{lang === 'zh' ? '下载 Android 安装包' : 'Download Android APK'}</span>
                  <ArrowRight className="h-4 w-4 transition-transform group-hover:translate-x-0.5" />
                </a>

                <a
                  href={REPO_URL}
                  target="_blank"
                  rel="noreferrer"
                  className="inline-flex items-center gap-2 rounded-2xl border px-6 py-3.5 text-sm font-semibold backdrop-blur-md transition-all duration-200 hover:-translate-y-0.5"
                  style={{
                    backgroundColor: 'var(--bg-elevated)',
                    borderColor: 'var(--border-strong)',
                    color: 'var(--text-primary)',
                  }}
                >
                  <Github className="h-4 w-4" />
                  <span>{lang === 'zh' ? '浏览开源源码' : 'Star on GitHub'}</span>
                </a>
              </motion.div>

              {/* Compact Trust Metrics */}
              <motion.div
                initial={{ opacity: 0 }}
                animate={{ opacity: 1 }}
                transition={{ duration: 0.6, delay: 0.35 }}
                className="mt-10 grid max-w-lg grid-cols-3 gap-4 border-t pt-6"
                style={{ borderColor: 'var(--border)' }}
              >
                <div>
                  <div className="font-mono-code text-xl font-bold sm:text-2xl" style={{ color: 'var(--text-primary)' }}>
                    100%
                  </div>
                  <div className="mt-0.5 text-xs" style={{ color: 'var(--text-tertiary)' }}>
                    {lang === 'zh' ? '本地 SQLite + MD' : 'Local-first storage'}
                  </div>
                </div>
                <div>
                  <div className="font-mono-code text-xl font-bold sm:text-2xl" style={{ color: 'var(--text-primary)' }}>
                    13+
                  </div>
                  <div className="mt-0.5 text-xs" style={{ color: 'var(--text-tertiary)' }}>
                    {lang === 'zh' ? '自由接入大模型' : 'LLM providers & Ollama'}
                  </div>
                </div>
                <div>
                  <div className="font-mono-code text-xl font-bold sm:text-2xl" style={{ color: 'var(--text-primary)' }}>
                    18
                  </div>
                  <div className="mt-0.5 text-xs" style={{ color: 'var(--text-tertiary)' }}>
                    {lang === 'zh' ? '内置界面语言' : 'Native UI locales'}
                  </div>
                </div>
              </motion.div>
            </div>

            {/* Right Interactive 3D Phone Mockup */}
            <motion.div
              initial={{ opacity: 0, scale: 0.94, y: 20 }}
              animate={{ opacity: 1, scale: 1, y: 0 }}
              transition={{ duration: 0.7, delay: 0.15, ease: [0.22, 1, 0.36, 1] }}
              className="lg:col-span-6"
            >
              <HeroPhoneMockup lang={lang} skin={skin} />
            </motion.div>
          </div>
        </section>

        {/* ================= LLM ECOSYSTEM MARQUEE ================= */}
        <section
          className="overflow-hidden border-y py-6 backdrop-blur-sm"
          style={{
            borderColor: 'var(--border)',
            backgroundColor: 'var(--bg-glass)',
          }}
        >
          <div className="mb-3 text-center text-[11px] font-semibold uppercase tracking-[0.2em]" style={{ color: 'var(--text-tertiary)' }}>
            {lang === 'zh'
              ? '自带模型 · 每个 AGENT 可独立配置不同 LLM 服务商'
              : 'BRING YOUR OWN LLM · INDEPENDENT MODEL PER AGENT'}
          </div>
          <div className="relative overflow-hidden">
            <div className="animate-marquee gap-3">
              {[...LLM_PROVIDERS, ...LLM_PROVIDERS].map((p, idx) => (
                <div
                  key={`${p.name}-${idx}`}
                  className="mx-1.5 flex items-center gap-2 rounded-full border px-4 py-2 text-xs font-semibold whitespace-nowrap"
                  style={{
                    backgroundColor: 'var(--bg-elevated)',
                    borderColor: 'var(--border)',
                    color: 'var(--text-primary)',
                  }}
                >
                  <span>{p.name}</span>
                  <span
                    className="rounded-full px-2 py-0.5 text-[10px] font-normal"
                    style={{
                      backgroundColor: 'var(--bg-muted)',
                      color: 'var(--text-tertiary)',
                    }}
                  >
                    {p.tag}
                  </span>
                </div>
              ))}
            </div>
          </div>
        </section>

        {/* ================= CORE SECTIONS ================= */}
        <AgentPipeline lang={lang} />
        <BentoFeatures lang={lang} skin={skin} onSkinChange={setSkin} />
        <CompanionShowcase lang={lang} />
        <PrivacyArchitecture lang={lang} />

        {/* ================= FINAL CTA & BUILD SNIPPET ================= */}
        <section className="py-20 sm:py-28">
          <div className="mx-auto max-w-5xl px-4 sm:px-6">
            <motion.div
              initial={{ opacity: 0, y: 24 }}
              whileInView={{ opacity: 1, y: 0 }}
              viewport={{ once: true }}
              className="relative overflow-hidden rounded-[36px] border p-8 text-center sm:p-14"
              style={{
                backgroundColor: 'var(--bg-elevated)',
                borderColor: 'var(--border-strong)',
                boxShadow: 'var(--shadow-card)',
              }}
            >
              <div
                className="pointer-events-none absolute -top-24 left-1/2 h-64 w-96 -translate-x-1/2 rounded-full blur-3xl"
                style={{ background: 'var(--hero-orb-1)' }}
              />

              <div className="relative z-10">
                <img
                  src={assetUrl('assets/icon.png')}
                  alt="C.O.L.O.R."
                  className="mx-auto h-16 w-16 rounded-2xl border shadow-md"
                  style={{ borderColor: 'var(--border)' }}
                />
                <h2 className="font-editorial mt-6 text-3xl font-semibold tracking-tight sm:text-5xl">
                  {lang === 'zh'
                    ? '开始用 C.O.L.O.R. 记录属于你的每一天'
                    : 'Start capturing your days with C.O.L.O.R.'}
                </h2>
                <p className="mx-auto mt-4 max-w-xl text-sm leading-relaxed sm:text-base" style={{ color: 'var(--text-secondary)' }}>
                  {lang === 'zh'
                    ? '免费、开源、完全本地优先。下载签名 APK 即可直接体验，也可以从源码自行构建与定制你的专属智能体。'
                    : 'Free, open source, and strictly local-first. Install the signed APK in seconds or build directly from source.'}
                </p>

                {/* Quick clone command */}
                <div
                  className="mx-auto mt-7 inline-flex max-w-full items-center gap-2.5 overflow-x-auto rounded-2xl border px-4 py-2.5 font-mono-code text-xs"
                  style={{
                    backgroundColor: 'var(--bg)',
                    borderColor: 'var(--border)',
                    color: 'var(--text-secondary)',
                  }}
                >
                  <Terminal className="h-3.5 w-3.5 shrink-0" style={{ color: 'var(--primary)' }} />
                  <code>git clone https://github.com/color-wonder/color.git</code>
                </div>

                <div className="mt-8 flex flex-wrap items-center justify-center gap-3.5">
                  <a
                    href={RELEASES_URL}
                    target="_blank"
                    rel="noreferrer"
                    className="inline-flex items-center gap-2 rounded-2xl px-7 py-3.5 text-sm font-semibold shadow-lg transition-transform hover:-translate-y-0.5"
                    style={{
                      backgroundColor: 'var(--primary)',
                      color: 'var(--on-primary)',
                    }}
                  >
                    <Download className="h-4 w-4" />
                    <span>{lang === 'zh' ? '获取最新 Release APK' : 'Get Latest Release'}</span>
                  </a>
                  <a
                    href={REPO_URL}
                    target="_blank"
                    rel="noreferrer"
                    className="inline-flex items-center gap-2 rounded-2xl border px-7 py-3.5 text-sm font-semibold transition-transform hover:-translate-y-0.5"
                    style={{
                      backgroundColor: 'var(--bg)',
                      borderColor: 'var(--border-strong)',
                      color: 'var(--text-primary)',
                    }}
                  >
                    <Github className="h-4 w-4" />
                    <span>{lang === 'zh' ? '前往 GitHub 仓库' : 'View Repository'}</span>
                  </a>
                </div>
              </div>
            </motion.div>
          </div>
        </section>
      </main>

      {/* ================= FOOTER ================= */}
      <footer className="relative z-10 border-t py-10" style={{ borderColor: 'var(--border)' }}>
        <div className="mx-auto flex max-w-6xl flex-col items-center justify-between gap-4 px-4 text-xs sm:flex-row sm:px-6" style={{ color: 'var(--text-tertiary)' }}>
          <div className="flex items-center gap-2.5">
            <img src={assetUrl('assets/icon.png')} alt="" className="h-6 w-6 rounded-lg" />
            <BrandWordmark className="text-sm" />
            <span>·</span>
            <span>{lang === 'zh' ? '开源本地优先 AI 手账' : 'Local-First Open-Source AI Journal'}</span>
          </div>

          <div className="flex flex-wrap items-center gap-5">
            <a
              href={`${REPO_URL}/blob/main/PRIVACY_POLICY_CN.md`}
              target="_blank"
              rel="noreferrer"
              className="inline-flex items-center gap-1 transition-colors hover:opacity-100 opacity-80"
              style={{ color: 'var(--text-secondary)' }}
            >
              <Shield className="h-3.5 w-3.5" />
              <span>{lang === 'zh' ? '隐私政策' : 'Privacy'}</span>
            </a>
            <a
              href={`${REPO_URL}/blob/main/LICENSE`}
              target="_blank"
              rel="noreferrer"
              className="inline-flex items-center gap-1 transition-colors hover:opacity-100 opacity-80"
              style={{ color: 'var(--text-secondary)' }}
            >
              <Scale className="h-3.5 w-3.5" />
              <span>GPL-3.0</span>
            </a>
            <a
              href="mailto:837401300@qq.com"
              className="transition-colors hover:opacity-100 opacity-80"
              style={{ color: 'var(--text-secondary)' }}
            >
              837401300@qq.com
            </a>
          </div>
        </div>
      </footer>
    </div>
  )
}

export default App
