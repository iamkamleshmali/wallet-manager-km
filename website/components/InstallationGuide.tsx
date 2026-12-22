"use client";

import { Download, ShieldCheck, Smartphone, HelpCircle } from "lucide-react";
import { useGitHubRelease } from "@/hooks/useGitHubRelease";
import { triggerDownloadConfetti } from "@/lib/confetti";

const steps = [
  {
    num: "01",
    title: "Download Official APK",
    desc: "Tap the Direct APK button to download the signed app-release.apk directly from GitHub Releases.",
  },
  {
    num: "02",
    title: "Allow Browser Install",
    desc: "When Android prompts, enable 'Install unknown apps' once for your browser. The APK is signed and verifiable.",
  },
  {
    num: "03",
    title: "Launch & Set Up Wallets",
    desc: "Open Wallet Manager, create your Cash, Bank, or UPI wallets, and optionally enable PIN/Biometric lock.",
  },
];

export default function InstallationGuide() {
  const { tagName, apkUrl, apkSizeMb } = useGitHubRelease();

  return (
    <section id="install" className="relative py-20 lg:py-28 bg-[#090D16]">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="text-center max-w-2xl mx-auto mb-14">
          <div className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-indigo-400/10 text-indigo-300 border border-indigo-400/25 text-xs font-bold uppercase tracking-wider mb-4">
            <Smartphone className="w-3.5 h-3.5" />
            2-Minute Setup
          </div>
          <h2 className="text-3xl sm:text-4xl font-extrabold text-white tracking-tight mb-4">
            Install on Android in{" "}
            <span className="bg-gradient-to-r from-sky-400 to-indigo-400 bg-clip-text text-transparent">
              3 simple steps
            </span>
          </h2>
          <p className="text-slate-400 text-base">
            Future updates install directly inside the app via the built-in GitHub Releases OTA updater.
          </p>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-3 gap-6 mb-12">
          {steps.map((s) => (
            <div
              key={s.num}
              className="p-7 rounded-3xl bg-white/[0.06] backdrop-blur-xl border border-white/[0.12]"
            >
              <span className="text-3xl font-black bg-gradient-to-r from-sky-400 to-indigo-400 bg-clip-text text-transparent tabular-nums">
                {s.num}
              </span>
              <h3 className="text-lg font-bold text-white mt-3 mb-2">
                {s.title}
              </h3>
              <p className="text-sm text-slate-400 leading-relaxed">
                {s.desc}
              </p>
            </div>
          ))}
        </div>

        <div className="flex flex-col items-center gap-4">
          <a
            href={apkUrl}
            download="app-release.apk"
            rel="noopener noreferrer"
            onClick={() => triggerDownloadConfetti()}
            className="inline-flex items-center gap-3 px-8 py-4 rounded-full bg-gradient-to-r from-sky-400 to-indigo-400 text-slate-950 font-extrabold text-sm sm:text-base shadow-glow-sky hover:brightness-110 active:scale-95 transition-all duration-200"
          >
            <Download className="w-5 h-5" />
            <span className="tabular-nums">
              Download Android APK ({tagName} • {apkSizeMb})
            </span>
          </a>

          <div className="flex items-center gap-2 text-xs text-slate-400">
            <HelpCircle className="w-4 h-4 text-sky-400 flex-shrink-0" />
            <span>Upgrading from an older version? Your local SQLite data is preserved automatically.</span>
          </div>
        </div>
      </div>
    </section>
  );
}
