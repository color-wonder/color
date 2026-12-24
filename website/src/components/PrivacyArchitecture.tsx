import React, { useState } from 'react'
import { motion } from 'framer-motion'
import {
  ArrowRight,
  Cloud,
  Cpu,
  EyeOff,
  Fingerprint,
  HardDrive,
  KeyRound,
  ShieldCheck,
  Smartphone,
} from 'lucide-react'
import { Lang } from '../data/content'
import { SpotlightCard } from './SpotlightCard'

interface PrivacyArchitectureProps {
  lang: Lang
}

export const PrivacyArchitecture: React.FC<PrivacyArchitectureProps> = ({ lang }) => {
  const [mode, setMode] = useState<'local' | 'byo'>('local')

  const pillars = [
    {
      icon: HardDrive,
      title: lang === 'zh' ? '零自有服务器' : 'Zero Proprietary Servers',
      desc:
        lang === 'zh'
          ? '不设任何官方云端数据库。你的日记、照片、语音与知识库全部留在手机 SQLite 与 Markdown 目录中。'
          : 'No cloud backend operated by us. Every note, photo, audio clip, and knowledge entry stays on your device.',
    },
    {
      icon: EyeOff,
      title: lang === 'zh' ? '0 追踪 · 0 广告 SDK' : '0 Trackers · 0 Ad SDKs',
      desc:
        lang === 'zh'
          ? '不含行为埋点、遥测上报或商业广告代码；OCR 文字识别与图像标注全部通过端侧 ML Kit 离线运行。'
          : 'No telemetry, analytics, or ad SDKs. On-device OCR and image labeling run entirely offline via ML Kit.',
    },
    {
      icon: Fingerprint,
      title: lang === 'zh' ? '生物识别应用锁' : 'Biometric App Lock',
      desc:
        lang === 'zh'
          ? '调用操作系统原生指纹 / 面容认证保护私密手账，应用自身绝不读取或保存你的生物特征数据。'
          : 'OS-native fingerprint and Face ID locking; biometric templates never leave the secure enclave.',
    },
    {
      icon: KeyRound,
      title: lang === 'zh' ? '备份默认脱敏机制' : 'Sanitized Backups by Default',
      desc:
        lang === 'zh'
          ? '默认备份自动排除 API Key 等凭证；同时提供设备本地开关，按需选择是否携带 AI 配置方便换机。'
          : 'Backups strip API keys by default, with an explicit opt-in toggle if you want to carry model configs across installs.',
    },
  ]

  return (
    <section id="privacy" className="py-24 sm:py-32">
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
              backgroundColor: 'var(--success-bg)',
              borderColor: 'var(--border)',
              color: 'var(--success)',
            }}
          >
            <ShieldCheck className="h-3.5 w-3.5" />
            {lang === 'zh' ? '隐私与数据主权' : 'PRIVACY & DATA SOVEREIGNTY'}
          </span>
          <h2 className="font-editorial mt-4 text-3xl font-semibold tracking-tight sm:text-5xl">
            {lang === 'zh'
              ? '你的记忆只属于你，代码完全开源可审计'
              : 'Your memories belong solely to you—open source & verifiable.'}
          </h2>
        </motion.div>

        {/* Interactive Data Flow Visualizer */}
        <SpotlightCard className="mt-10 p-6 sm:p-10">
          <div className="flex flex-col items-center justify-between gap-4 sm:flex-row">
            <div>
              <h3 className="text-lg font-bold">
                {lang === 'zh' ? '交互式数据流向透明视图' : 'Interactive Data-Flow Transparency'}
              </h3>
              <p className="text-xs sm:text-sm" style={{ color: 'var(--text-secondary)' }}>
                {lang === 'zh'
                  ? '切换下方模式，查看两种场景下数据是否离开你的设备'
                  : 'Toggle between modes to inspect exactly where your data goes'}
              </p>
            </div>

            <div
              className="flex rounded-xl border p-1"
              style={{ backgroundColor: 'var(--bg)', borderColor: 'var(--border)' }}
            >
              <button
                type="button"
                onClick={() => setMode('local')}
                className="rounded-lg px-3.5 py-1.5 text-xs font-semibold transition-colors cursor-pointer"
                style={{
                  backgroundColor: mode === 'local' ? 'var(--primary)' : 'transparent',
                  color: mode === 'local' ? 'var(--on-primary)' : 'var(--text-secondary)',
                }}
              >
                {lang === 'zh' ? '完全离线 / Ollama' : 'Offline / Ollama'}
              </button>
              <button
                type="button"
                onClick={() => setMode('byo')}
                className="rounded-lg px-3.5 py-1.5 text-xs font-semibold transition-colors cursor-pointer"
                style={{
                  backgroundColor: mode === 'byo' ? 'var(--primary)' : 'transparent',
                  color: mode === 'byo' ? 'var(--on-primary)' : 'var(--text-secondary)',
                }}
              >
                {lang === 'zh' ? '自带云端 API 直连' : 'BYO Cloud API'}
              </button>
            </div>
          </div>

          <div className="mt-8 grid items-center gap-4 md:grid-cols-3">
            {/* Node 1: Phone */}
            <div
              className="rounded-2xl border p-5 text-center"
              style={{ backgroundColor: 'var(--bg)', borderColor: 'var(--border)' }}
            >
              <div
                className="mx-auto flex h-12 w-12 items-center justify-center rounded-2xl"
                style={{ backgroundColor: 'var(--bg-soft)', color: 'var(--primary)' }}
              >
                <Smartphone className="h-6 w-6" />
              </div>
              <div className="mt-3 text-sm font-bold">{lang === 'zh' ? '你的手机设备' : 'Your Device'}</div>
              <div className="mt-1 font-mono-code text-[11px]" style={{ color: 'var(--text-tertiary)' }}>
                SQLite · Markdown · OCR
              </div>
            </div>

            {/* Middle Link: Animated Flow */}
            <div className="flex flex-col items-center justify-center py-2">
              <div className="flex items-center gap-2 text-xs font-semibold" style={{ color: mode === 'local' ? 'var(--success)' : 'var(--mineral-blue)' }}>
                <span>
                  {mode === 'local'
                    ? lang === 'zh'
                      ? '0 公网出站 · 本地闭环'
                      : '0 External Traffic'
                    : lang === 'zh'
                      ? '设备直连 · 无中间服务器'
                      : 'Direct TLS · Zero Relay'}
                </span>
                <ArrowRight className="h-4 w-4" />
              </div>
              <div className="relative mt-2 h-1.5 w-full max-w-[220px] overflow-hidden rounded-full" style={{ backgroundColor: 'var(--bg-muted)' }}>
                <motion.div
                  animate={{ x: ['-100%', '200%'] }}
                  transition={{ duration: 1.8, repeat: Infinity, ease: 'linear' }}
                  className="h-full w-1/2 rounded-full"
                  style={{
                    backgroundColor: mode === 'local' ? 'var(--success)' : 'var(--mineral-blue)',
                  }}
                />
              </div>
              <div className="mt-2 rounded-full border px-2.5 py-0.5 text-[10px]" style={{ borderColor: 'var(--border)', color: 'var(--text-tertiary)' }}>
                {lang === 'zh' ? 'C.O.L.O.R. 不经手、不存储任何数据' : 'Maintainers never see your prompts'}
              </div>
            </div>

            {/* Node 3: Destination */}
            <div
              className="rounded-2xl border p-5 text-center transition-colors"
              style={{
                backgroundColor: mode === 'local' ? 'var(--success-bg)' : 'var(--bg)',
                borderColor: mode === 'local' ? 'var(--success)' : 'var(--border)',
              }}
            >
              <div
                className="mx-auto flex h-12 w-12 items-center justify-center rounded-2xl"
                style={{
                  backgroundColor: 'var(--bg-elevated)',
                  color: mode === 'local' ? 'var(--success)' : 'var(--mineral-blue)',
                }}
              >
                {mode === 'local' ? <Cpu className="h-6 w-6" /> : <Cloud className="h-6 w-6" />}
              </div>
              <div className="mt-3 text-sm font-bold">
                {mode === 'local'
                  ? lang === 'zh'
                    ? '本地 / 局域网 Ollama'
                    : 'Local / LAN Ollama'
                  : lang === 'zh'
                    ? '你自选的 LLM 服务商'
                    : 'Your Chosen LLM Provider'}
              </div>
              <div className="mt-1 font-mono-code text-[11px]" style={{ color: 'var(--text-tertiary)' }}>
                {mode === 'local'
                  ? '100% Private Local Loop'
                  : 'OpenAI · Claude · Gemini · DeepSeek'}
              </div>
            </div>
          </div>
        </SpotlightCard>

        {/* 4 Security Pillars */}
        <div className="mt-6 grid gap-5 sm:grid-cols-2 lg:grid-cols-4">
          {pillars.map((p, idx) => {
            const Icon = p.icon
            return (
              <SpotlightCard key={p.title} className="p-6" delay={idx * 0.05}>
                <div
                  className="flex h-10 w-10 items-center justify-center rounded-xl"
                  style={{ backgroundColor: 'var(--bg-soft)', color: 'var(--primary)' }}
                >
                  <Icon className="h-5 w-5" />
                </div>
                <h3 className="mt-4 text-base font-bold">{p.title}</h3>
                <p className="mt-2 text-xs leading-relaxed sm:text-sm" style={{ color: 'var(--text-secondary)' }}>
                  {p.desc}
                </p>
              </SpotlightCard>
            )
          })}
        </div>
      </div>
    </section>
  )
}
