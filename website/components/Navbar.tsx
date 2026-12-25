"use client";

import { useState, useEffect } from "react";
import Link from "next/link";
import {
  Wallet,
  Download,
  Menu,
  X,
  ShieldCheck,
} from "lucide-react";
import { GithubIcon } from "@/components/icons/GithubIcon";
import { useGitHubRelease } from "@/hooks/useGitHubRelease";
import { triggerDownloadConfetti } from "@/lib/confetti";
import { SITE_CONFIG } from "@/lib/config";

export default function Navbar() {
  const [isScrolled, setIsScrolled] = useState(false);
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  const { tagName, apkUrl, apkSizeMb } = useGitHubRelease();

  useEffect(() => {
    const handleScroll = () => {
      setIsScrolled(window.scrollY > 20);
    };
    window.addEventListener("scroll", handleScroll);
    return () => window.removeEventListener("scroll", handleScroll);
  }, []);

  const navLinks = [
    { name: "Features", href: "#features" },
    { name: "App Views", href: "#screenshots" },
    { name: "Drive Sync", href: "#sync" },
    { name: "Security", href: "#security" },
    { name: "Install", href: "#install" },
    { name: "FAQ", href: "#faq" },
  ];

  return (
    <header className="fixed top-0 left-0 right-0 z-50 px-3 sm:px-6 pt-3 sm:pt-4 pointer-events-none">
      <div
        className={`pointer-events-auto max-w-6xl mx-auto rounded-full transition-all duration-300 px-4 sm:px-6 py-2.5 flex items-center justify-between ${
          isScrolled
            ? "bg-[#0F172A]/85 backdrop-blur-2xl border border-white/[0.14] shadow-glass"
            : "bg-white/[0.06] backdrop-blur-xl border border-white/[0.12] shadow-lg"
        }`}
      >
        {/* Logo & Brand */}
        <Link
          href="/"
          className="flex items-center gap-2.5 group focus:outline-none"
        >
          <div className="w-9 h-9 rounded-full bg-gradient-to-tr from-sky-400 to-indigo-400 flex items-center justify-center shadow-glow-sky group-hover:scale-105 transition-transform duration-200">
            <Wallet className="w-4 h-4 text-slate-950" />
          </div>
          <div className="flex items-center gap-2">
            <span className="font-bold text-base tracking-tight text-white">
              Wallet Manager
            </span>
            <span className="hidden md:inline-flex items-center gap-1 text-[10px] font-semibold tracking-wider uppercase px-2 py-0.5 rounded-full bg-emerald-500/15 text-emerald-300 border border-emerald-500/25">
              <ShieldCheck className="w-3 h-3 text-emerald-400" />
              Offline
            </span>
          </div>
        </Link>

        {/* Desktop Navigation Links */}
        <nav className="hidden lg:flex items-center gap-6">
          {navLinks.map((link) => (
            <a
              key={link.name}
              href={link.href}
              className="text-xs font-semibold text-slate-300 hover:text-sky-400 transition-colors"
            >
              {link.name}
            </a>
          ))}
        </nav>

        {/* Action CTAs */}
        <div className="hidden sm:flex items-center gap-2.5">
          <a
            href={SITE_CONFIG.github.repoUrl}
            target="_blank"
            rel="noopener noreferrer"
            className="min-h-[38px] flex items-center gap-1.5 px-3.5 py-1.5 text-xs font-semibold rounded-full bg-white/[0.06] border border-white/[0.12] text-slate-200 hover:bg-white/[0.12] transition-all"
            title="View on GitHub"
            aria-label="View source code on GitHub"
          >
            <GithubIcon className="w-3.5 h-3.5" />
            <span>GitHub</span>
          </a>

          <a
            href={apkUrl}
            download="app-release.apk"
            rel="noopener noreferrer"
            onClick={() => triggerDownloadConfetti()}
            aria-label={`Download Wallet Manager APK ${tagName}`}
            className="min-h-[38px] flex items-center gap-2 px-4 py-1.5 rounded-full bg-gradient-to-r from-sky-400 to-indigo-400 text-slate-950 font-bold text-xs shadow-glow-sky hover:brightness-110 active:scale-95 transition-all duration-200"
          >
            <Download className="w-3.5 h-3.5" />
            <span>Download APK</span>
            <span className="text-[10px] bg-slate-950/15 text-slate-950 font-extrabold px-1.5 py-0.5 rounded-full">
              {tagName}
            </span>
          </a>
        </div>

        {/* Mobile Menu Button */}
        <button
          onClick={() => setMobileMenuOpen(!mobileMenuOpen)}
          className="sm:hidden min-w-[40px] min-h-[40px] flex items-center justify-center rounded-full bg-white/[0.06] border border-white/[0.12] text-white"
          aria-label="Toggle Menu"
        >
          {mobileMenuOpen ? <X className="w-5 h-5" /> : <Menu className="w-5 h-5" />}
        </button>
      </div>

      {/* Mobile Dropdown Glass Panel */}
      {mobileMenuOpen && (
        <div className="pointer-events-auto sm:hidden mt-2 max-w-6xl mx-auto rounded-3xl bg-[#0F172A]/95 backdrop-blur-2xl border border-white/[0.12] p-4 shadow-glass">
          <div className="flex flex-col gap-1.5">
            {navLinks.map((link) => (
              <a
                key={link.name}
                href={link.href}
                onClick={() => setMobileMenuOpen(false)}
                className="px-4 py-2.5 text-sm font-semibold text-slate-200 rounded-2xl hover:bg-white/[0.08] transition-colors"
              >
                {link.name}
              </a>
            ))}
            <div className="h-px bg-white/[0.10] my-2" />
            <a
              href={apkUrl}
              download="app-release.apk"
              onClick={() => {
                triggerDownloadConfetti();
                setMobileMenuOpen(false);
              }}
              className="w-full flex items-center justify-center gap-2 py-3 rounded-full bg-gradient-to-r from-sky-400 to-indigo-400 text-slate-950 font-bold text-sm shadow-glow-sky"
            >
              <Download className="w-4 h-4" />
              <span>Download APK ({tagName} • {apkSizeMb})</span>
            </a>
            <a
              href={SITE_CONFIG.github.repoUrl}
              target="_blank"
              rel="noopener noreferrer"
              className="w-full flex items-center justify-center gap-2 py-2.5 rounded-full bg-white/[0.06] border border-white/[0.12] text-slate-200 font-semibold text-xs mt-1"
            >
              <GithubIcon className="w-4 h-4" />
              <span>View Source on GitHub</span>
            </a>
          </div>
        </div>
      )}
    </header>
  );
}
