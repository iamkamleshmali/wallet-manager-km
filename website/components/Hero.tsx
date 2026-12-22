"use client";

import {
  Download,
  ShieldCheck,
  Cloud,
  RefreshCw,
  CheckCircle2,
  Plus,
  ArrowLeftRight,
  Eye,
  TrendingUp,
  LayoutGrid,
  Wallet,
  SlidersHorizontal,
  Utensils,
  Briefcase,
  Smartphone,
} from "lucide-react";
import { GithubIcon } from "@/components/icons/GithubIcon";
import { useGitHubRelease } from "@/hooks/useGitHubRelease";
import { triggerDownloadConfetti } from "@/lib/confetti";
import { SITE_CONFIG } from "@/lib/config";

export default function Hero() {
  const { tagName, apkUrl, apkSizeMb, totalDownloads, publishedAt } =
    useGitHubRelease();

  return (
    <section className="relative overflow-hidden pt-28 pb-20 lg:pt-36 lg:pb-28 bg-[#090D16] text-white">
      {/* Ambient Mesh Glow Accents */}
      <div className="absolute inset-0 pointer-events-none">
        <div className="absolute -top-32 -left-32 w-[480px] h-[480px] rounded-full bg-sky-400/20 blur-[120px]" />
        <div className="absolute top-1/4 -right-32 w-[460px] h-[460px] rounded-full bg-indigo-400/20 blur-[120px]" />
        <div className="absolute -bottom-32 left-1/3 w-[420px] h-[420px] rounded-full bg-violet-400/15 blur-[120px]" />
      </div>

      <div className="relative max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-12 lg:gap-10 items-center">
          {/* Left Column */}
          <div className="lg:col-span-7 flex flex-col items-center lg:items-start text-center lg:text-left">
            {/* Release Pill */}
            <div className="inline-flex items-center gap-2 px-3.5 py-1.5 rounded-full bg-white/[0.06] backdrop-blur-xl border border-white/[0.12] text-xs font-semibold text-slate-200 mb-6">
              <span className="flex h-2 w-2 rounded-full bg-emerald-400 animate-pulse" />
              <span>Latest Android Release:</span>
              <span className="bg-sky-400/20 text-sky-300 border border-sky-400/30 font-bold px-2.5 py-0.5 rounded-full text-[11px] tabular-nums">
                {tagName}
              </span>
              <span className="text-slate-400 hidden sm:inline tabular-nums">• {apkSizeMb}</span>
            </div>

            {/* Headline */}
            <h1 className="text-4xl sm:text-5xl lg:text-6xl font-extrabold tracking-tight leading-[1.1] mb-6 text-white">
              Fluid Glass clarity for your{" "}
              <span className="bg-gradient-to-r from-sky-400 via-indigo-400 to-violet-400 bg-clip-text text-transparent">
                personal finances.
              </span>
            </h1>

            {/* Subheadline */}
            <p className="text-base sm:text-lg text-slate-300 leading-relaxed max-w-2xl mb-8">
              An offline-first double-entry ledger built for Indian Rupees (₹).
              Features frosted glass wallet cards, curved cashflow analytics,
              instant quick-add sheets, and private Google Drive AppData sync.
            </p>

            {/* Trust Badges Trio */}
            <div className="grid grid-cols-1 sm:grid-cols-3 gap-3 w-full max-w-xl mb-9">
              <div className="flex items-center gap-2.5 px-3.5 py-3 rounded-2xl bg-white/[0.06] backdrop-blur-xl border border-white/[0.12] text-left">
                <ShieldCheck className="w-5 h-5 text-emerald-400 flex-shrink-0" />
                <div className="text-xs">
                  <div className="font-bold text-white">100% Private</div>
                  <div className="text-slate-400 text-[11px]">No Ads • No SMS Scraping</div>
                </div>
              </div>

              <div className="flex items-center gap-2.5 px-3.5 py-3 rounded-2xl bg-white/[0.06] backdrop-blur-xl border border-white/[0.12] text-left">
                <Cloud className="w-5 h-5 text-sky-400 flex-shrink-0" />
                <div className="text-xs">
                  <div className="font-bold text-white">Drive AppData</div>
                  <div className="text-slate-400 text-[11px]">HTTPS & Hidden Folder</div>
                </div>
              </div>

              <div className="flex items-center gap-2.5 px-3.5 py-3 rounded-2xl bg-white/[0.06] backdrop-blur-xl border border-white/[0.12] text-left">
                <RefreshCw className="w-5 h-5 text-indigo-400 flex-shrink-0" />
                <div className="text-xs">
                  <div className="font-bold text-white">Auto-Lock & OTA</div>
                  <div className="text-slate-400 text-[11px]">Biometric + Direct Updates</div>
                </div>
              </div>
            </div>

            {/* Primary CTAs */}
            <div className="flex flex-col sm:flex-row items-center gap-4 w-full sm:w-auto mb-6">
              <a
                href={apkUrl}
                download="app-release.apk"
                rel="noopener noreferrer"
                onClick={() => triggerDownloadConfetti()}
                className="w-full sm:w-auto inline-flex items-center justify-center gap-3 px-7 py-3.5 rounded-full bg-gradient-to-r from-sky-400 to-indigo-400 text-slate-950 font-extrabold text-sm shadow-glow-sky hover:brightness-110 active:scale-95 transition-all duration-200 group"
                id="hero-download-btn"
              >
                <Download className="w-5 h-5 group-hover:translate-y-0.5 transition-transform" />
                <div className="text-left">
                  <div className="flex items-center gap-1.5 leading-tight">
                    <span>Download Android APK</span>
                    <span className="text-[10px] bg-slate-950/15 text-slate-950 font-extrabold px-2 py-0.5 rounded-full">
                      DIRECT
                    </span>
                  </div>
                  <div className="text-[11px] text-slate-900/80 font-semibold tabular-nums">
                    {tagName} • {apkSizeMb} • Android 7.0+
                  </div>
                </div>
              </a>

              <a
                href={SITE_CONFIG.github.repoUrl}
                target="_blank"
                rel="noopener noreferrer"
                className="w-full sm:w-auto inline-flex items-center justify-center gap-2.5 px-6 py-4 rounded-full bg-white/[0.06] hover:bg-white/[0.12] backdrop-blur-xl border border-white/[0.12] text-white font-semibold text-sm transition-all"
              >
                <GithubIcon className="w-4 h-4" />
                <span>View on GitHub</span>
              </a>
            </div>

            {/* Live Release Metadata */}
            <div className="flex flex-wrap items-center justify-center lg:justify-start gap-4 text-xs text-slate-400 tabular-nums">
              <span className="flex items-center gap-1.5">
                <CheckCircle2 className="w-4 h-4 text-emerald-400" />
                {totalDownloads > 0
                  ? `${totalDownloads.toLocaleString()} verified downloads`
                  : "Verified release on GitHub"}
              </span>
              <span className="hidden sm:inline">•</span>
              <span>Updated: {publishedAt}</span>
              <span className="hidden sm:inline">•</span>
              <span>MIT Open Source</span>
            </div>
          </div>

          {/* Right Column: Fluid Glass Phone Mockup */}
          <div className="lg:col-span-5 relative flex items-center justify-center">
            <div className="absolute inset-0 bg-gradient-to-tr from-sky-400/20 via-indigo-400/20 to-violet-400/20 rounded-full blur-3xl scale-90" />

            {/* Floating Glass Pill Badge 1 */}
            <div className="hidden sm:flex absolute -left-4 top-16 z-20 items-center gap-2.5 px-3.5 py-2.5 rounded-2xl bg-[#0F172A]/85 backdrop-blur-xl border border-white/[0.14] shadow-glass animate-float-slow">
              <div className="w-7 h-7 rounded-xl bg-sky-400/20 text-sky-400 flex items-center justify-center">
                <TrendingUp className="w-4 h-4" />
              </div>
              <div className="text-[11px]">
                <div className="font-bold text-white">Curved Cashflow</div>
                <div className="text-slate-400">Daily • Weekly • Monthly</div>
              </div>
            </div>

            {/* Floating Glass Pill Badge 2 */}
            <div className="hidden sm:flex absolute -right-4 bottom-24 z-20 items-center gap-2.5 px-3.5 py-2.5 rounded-2xl bg-[#0F172A]/85 backdrop-blur-xl border border-white/[0.14] shadow-glass animate-float-reverse">
              <div className="w-7 h-7 rounded-xl bg-emerald-400/20 text-emerald-400 flex items-center justify-center">
                <ShieldCheck className="w-4 h-4" />
              </div>
              <div className="text-[11px]">
                <div className="font-bold text-white">Auto-Lock Guard</div>
                <div className="text-slate-400">PIN + Biometrics</div>
              </div>
            </div>

            {/* Phone Frame */}
            <div className="relative z-10 w-[308px] sm:w-[330px] rounded-[42px] bg-[#060911] p-2.5 shadow-phone-dark border border-white/[0.14]">
              <div className="w-full h-[610px] rounded-[34px] bg-[#090D16] overflow-hidden flex flex-col relative">
                {/* Ambient Mesh inside Phone */}
                <div className="absolute -top-10 -left-10 w-44 h-44 rounded-full bg-sky-400/20 blur-2xl pointer-events-none" />
                <div className="absolute top-12 -right-10 w-44 h-44 rounded-full bg-indigo-400/20 blur-2xl pointer-events-none" />

                {/* Status Bar */}
                <div className="flex items-center justify-between px-6 pt-3 pb-2 text-[10px] font-semibold text-slate-400">
                  <span>9:41</span>
                  <div className="w-16 h-4 rounded-full bg-black border border-white/10" />
                  <span>5G</span>
                </div>

                {/* App Header */}
                <div className="px-4 pt-1 pb-2 flex items-center justify-between">
                  <div>
                    <div className="text-sm font-extrabold text-white tracking-tight">Wallet Manager</div>
                    <div className="inline-flex items-center gap-1 mt-0.5 px-2 py-0.5 rounded-full bg-white/[0.06] border border-white/[0.10] text-[10px] text-slate-300">
                      Dec 2026
                    </div>
                  </div>
                  <div className="w-7 h-7 rounded-full bg-white/[0.06] border border-white/[0.10] flex items-center justify-center text-slate-400">
                    <Eye className="w-3.5 h-3.5" />
                  </div>
                </div>

                {/* Frosted My Balance Hero Card */}
                <div className="mx-3.5 mt-1 p-4 rounded-3xl bg-white/[0.07] backdrop-blur-xl border border-white/[0.14]">
                  <div className="flex items-center justify-between mb-1">
                    <span className="text-[11px] font-semibold text-slate-400">My Balance</span>
                    <span className="text-[10px] font-bold px-2 py-0.5 rounded-full bg-emerald-400/15 text-emerald-400 border border-emerald-400/30 tabular-nums">
                      +12.4% vs last mo
                    </span>
                  </div>
                  <div className="text-2xl font-extrabold text-white tracking-tight tabular-nums mb-3">
                    ₹1,42,850
                  </div>
                  <div className="grid grid-cols-2 gap-2">
                    <div className="py-2 rounded-2xl bg-gradient-to-r from-sky-400 to-indigo-400 text-slate-950 font-bold text-[11px] flex items-center justify-center gap-1">
                      <Plus className="w-3.5 h-3.5" />
                      <span>Add Entry</span>
                    </div>
                    <div className="py-2 rounded-2xl bg-white/[0.08] border border-white/[0.12] text-white font-bold text-[11px] flex items-center justify-center gap-1">
                      <ArrowLeftRight className="w-3.5 h-3.5" />
                      <span>Transfer</span>
                    </div>
                  </div>
                </div>

                {/* Income vs Expense Strip */}
                <div className="mx-3.5 mt-2.5 p-3 rounded-2xl bg-white/[0.05] border border-white/[0.10]">
                  <div className="flex items-center justify-between text-[11px] mb-2 tabular-nums">
                    <div>
                      <span className="text-slate-400 block text-[10px]">Income</span>
                      <span className="font-bold text-sky-400">+₹68,500</span>
                    </div>
                    <div className="text-right">
                      <span className="text-slate-400 block text-[10px]">Expense</span>
                      <span className="font-bold text-pink-400">-₹24,180</span>
                    </div>
                  </div>
                  <div className="h-1.5 rounded-full bg-white/[0.08] overflow-hidden flex gap-0.5">
                    <div className="h-full w-[72%] bg-sky-400 rounded-full" />
                    <div className="h-full w-[28%] bg-pink-400 rounded-full" />
                  </div>
                </div>

                {/* Recent Transactions */}
                <div className="px-4 pt-3 pb-1 flex items-center justify-between">
                  <span className="text-[11px] font-bold text-white">Recent Transactions</span>
                  <span className="text-[10px] text-slate-400">Today</span>
                </div>

                <div className="mx-3.5 rounded-2xl bg-white/[0.05] border border-white/[0.10] divide-y divide-white/[0.08]">
                  <div className="px-3 py-2.5 flex items-center justify-between">
                    <div className="flex items-center gap-2.5">
                      <div className="w-8 h-8 rounded-xl bg-pink-400/15 border border-pink-400/25 text-pink-400 flex items-center justify-center">
                        <Utensils className="w-3.5 h-3.5" />
                      </div>
                      <div>
                        <div className="text-[11.5px] font-semibold text-white">Dinner & Cafe</div>
                        <span className="text-[9.5px] px-1.5 py-0.5 rounded bg-white/[0.06] text-slate-400">UPI</span>
                      </div>
                    </div>
                    <span className="text-xs font-bold text-pink-400 tabular-nums">-₹640</span>
                  </div>

                  <div className="px-3 py-2.5 flex items-center justify-between">
                    <div className="flex items-center gap-2.5">
                      <div className="w-8 h-8 rounded-xl bg-sky-400/15 border border-sky-400/25 text-sky-400 flex items-center justify-center">
                        <Briefcase className="w-3.5 h-3.5" />
                      </div>
                      <div>
                        <div className="text-[11.5px] font-semibold text-white">Monthly Salary</div>
                        <span className="text-[9.5px] px-1.5 py-0.5 rounded bg-white/[0.06] text-slate-400">HDFC Bank</span>
                      </div>
                    </div>
                    <span className="text-xs font-bold text-sky-400 tabular-nums">+₹68,500</span>
                  </div>

                  <div className="px-3 py-2.5 flex items-center justify-between">
                    <div className="flex items-center gap-2.5">
                      <div className="w-8 h-8 rounded-xl bg-indigo-400/15 border border-indigo-400/25 text-indigo-400 flex items-center justify-center">
                        <Smartphone className="w-3.5 h-3.5" />
                      </div>
                      <div>
                        <div className="text-[11.5px] font-semibold text-white">Fiber Broadband</div>
                        <span className="text-[9.5px] px-1.5 py-0.5 rounded bg-white/[0.06] text-slate-400">UPI</span>
                      </div>
                    </div>
                    <span className="text-xs font-bold text-pink-400 tabular-nums">-₹999</span>
                  </div>
                </div>

                {/* Floating Pill Bottom Dock */}
                <div className="mt-auto mx-3 mb-3 px-3 py-2 rounded-full bg-[#0F172A]/90 backdrop-blur-xl border border-white/[0.14] flex items-center justify-around">
                  <div className="flex flex-col items-center text-sky-400">
                    <LayoutGrid className="w-4 h-4" />
                    <span className="text-[8.5px] font-bold mt-0.5">Overview</span>
                  </div>
                  <div className="flex flex-col items-center text-slate-400">
                    <TrendingUp className="w-4 h-4" />
                    <span className="text-[8.5px] mt-0.5">Cashflow</span>
                  </div>
                  <div className="w-9 h-9 rounded-full bg-gradient-to-tr from-sky-400 to-indigo-400 text-slate-950 flex items-center justify-center shadow-glow-sky">
                    <Plus className="w-5 h-5" />
                  </div>
                  <div className="flex flex-col items-center text-slate-400">
                    <Wallet className="w-4 h-4" />
                    <span className="text-[8.5px] mt-0.5">Accounts</span>
                  </div>
                  <div className="flex flex-col items-center text-slate-400">
                    <SlidersHorizontal className="w-4 h-4" />
                    <span className="text-[8.5px] mt-0.5">Settings</span>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
