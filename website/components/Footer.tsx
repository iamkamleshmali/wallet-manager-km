"use client";

import { useState } from "react";
import Link from "next/link";
import { Wallet, Download, ShieldCheck } from "lucide-react";
import { GithubIcon } from "@/components/icons/GithubIcon";
import { useGitHubRelease } from "@/hooks/useGitHubRelease";
import { triggerDownloadConfetti } from "@/lib/confetti";
import { SITE_CONFIG } from "@/lib/config";
import PrivacyModal from "./PrivacyModal";

export default function Footer() {
  const { tagName, apkUrl, apkSizeMb } = useGitHubRelease();
  const [privacyOpen, setPrivacyOpen] = useState(false);

  return (
    <footer className="bg-[#060911] border-t border-white/[0.10] pt-14 pb-28 sm:py-14 text-slate-400">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="grid grid-cols-1 md:grid-cols-12 gap-10 pb-10 border-b border-white/[0.08]">
          {/* Brand */}
          <div className="md:col-span-5">
            <div className="flex items-center gap-2.5 mb-3">
              <div className="w-9 h-9 rounded-full bg-gradient-to-tr from-sky-400 to-indigo-400 flex items-center justify-center text-slate-950">
                <Wallet className="w-4 h-4" />
              </div>
              <span className="font-extrabold text-lg text-white">Wallet Manager</span>
              <span className="inline-flex items-center gap-1 text-[10px] font-semibold px-2 py-0.5 rounded-full bg-emerald-400/15 text-emerald-300 border border-emerald-400/25">
                <ShieldCheck className="w-3 h-3" />
                MIT Open Source
              </span>
            </div>
            <p className="text-sm text-slate-400 max-w-sm leading-relaxed">
              Offline-first double-entry personal finance manager for Android,
              crafted in Dark-Mode Fluid Glass.
            </p>
          </div>

          {/* Links */}
          <div className="md:col-span-3 space-y-2.5 text-sm">
            <div className="text-xs font-bold uppercase tracking-wider text-slate-300 mb-3">
              Resources
            </div>
            <div>
              <a
                href={SITE_CONFIG.github.repoUrl}
                target="_blank"
                rel="noopener noreferrer"
                className="hover:text-sky-400 transition-colors inline-flex items-center gap-1.5"
              >
                <GithubIcon className="w-3.5 h-3.5" />
                <span>GitHub Repository</span>
              </a>
            </div>
            <div>
              <a
                href={SITE_CONFIG.github.releasesUrl}
                target="_blank"
                rel="noopener noreferrer"
                className="hover:text-sky-400 transition-colors"
              >
                All Releases
              </a>
            </div>
            <div>
              <a
                href={SITE_CONFIG.github.issuesUrl}
                target="_blank"
                rel="noopener noreferrer"
                className="hover:text-sky-400 transition-colors"
              >
                Report an Issue
              </a>
            </div>
          </div>

          {/* Download & Legal */}
          <div className="md:col-span-4 space-y-3">
            <div className="text-xs font-bold uppercase tracking-wider text-slate-300">
              Latest Android Build
            </div>
            <a
              href={apkUrl}
              download="app-release.apk"
              onClick={() => triggerDownloadConfetti()}
              className="flex items-center justify-between px-4 py-3 rounded-2xl bg-white/[0.06] border border-white/[0.12] hover:border-sky-400/40 transition-colors"
            >
              <div className="flex items-center gap-2.5">
                <Download className="w-4 h-4 text-sky-400" />
                <span className="text-sm font-bold text-white">Download APK</span>
              </div>
              <span className="text-xs font-semibold text-sky-300 tabular-nums">
                {tagName} • {apkSizeMb}
              </span>
            </a>

            <div className="flex flex-wrap items-center gap-4 text-xs pt-2">
              <Link href="/privacy" className="hover:text-sky-400 transition-colors">
                Privacy Policy
              </Link>
              <Link href="/terms" className="hover:text-sky-400 transition-colors">
                Terms & Conditions
              </Link>
              <button
                onClick={() => setPrivacyOpen(true)}
                className="hover:text-sky-400 transition-colors"
              >
                Privacy Summary
              </button>
            </div>
          </div>
        </div>

        <div className="pt-8 flex flex-col sm:flex-row items-center justify-between gap-4 text-xs text-slate-500">
          <div>
            © {new Date().getFullYear()} Wallet Manager • Built by{" "}
            <a
              href={SITE_CONFIG.github.profileUrl}
              target="_blank"
              rel="noopener noreferrer"
              className="text-sky-400 hover:underline font-semibold"
            >
              {SITE_CONFIG.author}
            </a>
          </div>
          <div>100% Offline-First • Zero Telemetry</div>
        </div>
      </div>

      <PrivacyModal isOpen={privacyOpen} onClose={() => setPrivacyOpen(false)} />
    </footer>
  );
}
