"use client";

import { Download } from "lucide-react";
import { useGitHubRelease } from "@/hooks/useGitHubRelease";
import { triggerDownloadConfetti } from "@/lib/confetti";

export default function MobileStickyDownload() {
  const { tagName, apkUrl, apkSizeMb } = useGitHubRelease();

  return (
    <div className="sm:hidden fixed bottom-4 left-4 right-4 z-40">
      <a
        href={apkUrl}
        download="app-release.apk"
        rel="noopener noreferrer"
        onClick={() => triggerDownloadConfetti()}
        className="min-h-[52px] flex items-center justify-between px-5 py-3 rounded-full bg-gradient-to-r from-sky-400 to-indigo-400 text-slate-950 font-extrabold text-sm shadow-glow-sky border border-white/20 active:scale-95 transition-transform"
      >
        <div className="flex items-center gap-2.5">
          <Download className="w-4 h-4" />
          <div>
            <div className="leading-tight">Download Android APK</div>
            <div className="text-[10px] text-slate-900/80 font-semibold tabular-nums">
              {tagName} • {apkSizeMb}
            </div>
          </div>
        </div>
        <span className="text-[11px] bg-slate-950/15 text-slate-950 font-extrabold px-2.5 py-1 rounded-full">
          DIRECT
        </span>
      </a>
    </div>
  );
}
