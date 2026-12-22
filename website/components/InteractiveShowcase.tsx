"use client";

import { useState } from "react";
import {
  LayoutGrid,
  TrendingUp,
  Wallet,
  PlusCircle,
  Utensils,
  Briefcase,
  ArrowLeftRight,
  Plus,
} from "lucide-react";

type ShowcaseTab = "overview" | "cashflow" | "wallets" | "quickadd";

const tabs: { id: ShowcaseTab; label: string; icon: typeof LayoutGrid }[] = [
  { id: "overview", label: "Overview", icon: LayoutGrid },
  { id: "cashflow", label: "Cashflow", icon: TrendingUp },
  { id: "wallets", label: "Wallets", icon: Wallet },
  { id: "quickadd", label: "Quick Add", icon: PlusCircle },
];

export default function InteractiveShowcase() {
  const [activeTab, setActiveTab] = useState<ShowcaseTab>("overview");

  return (
    <section id="screenshots" className="relative py-20 lg:py-28 bg-[#090D16] overflow-hidden">
      <div className="absolute inset-0 pointer-events-none">
        <div className="absolute top-1/3 left-1/4 w-96 h-96 rounded-full bg-violet-400/15 blur-[130px]" />
        <div className="absolute bottom-1/4 right-1/4 w-96 h-96 rounded-full bg-sky-400/15 blur-[130px]" />
      </div>

      <div className="relative max-w-6xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="text-center max-w-2xl mx-auto mb-10">
          <div className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-violet-400/10 text-violet-300 border border-violet-400/25 text-xs font-bold uppercase tracking-wider mb-4">
            Interactive App Preview
          </div>
          <h2 className="text-3xl sm:text-4xl font-extrabold text-white tracking-tight mb-4">
            Explore the Fluid Glass experience
          </h2>
          <p className="text-slate-400 text-base">
            Switch between screens to preview the Overview balance card, curved Cashflow charts, layered Wallet cards, and Quick-Add sheet.
          </p>
        </div>

        {/* Segmented Pill Tabs */}
        <div className="flex justify-center mb-10">
          <div className="inline-flex flex-wrap justify-center gap-1.5 p-1.5 rounded-full bg-white/[0.06] backdrop-blur-xl border border-white/[0.12]">
            {tabs.map((tab) => {
              const Icon = tab.icon;
              const selected = activeTab === tab.id;
              return (
                <button
                  key={tab.id}
                  onClick={() => setActiveTab(tab.id)}
                  className={`flex items-center gap-2 px-4 py-2 rounded-full text-xs font-bold transition-all ${
                    selected
                      ? "bg-gradient-to-r from-sky-400 to-indigo-400 text-slate-950 shadow-glow-sky"
                      : "text-slate-300 hover:text-white hover:bg-white/[0.06]"
                  }`}
                >
                  <Icon className="w-3.5 h-3.5" />
                  <span>{tab.label}</span>
                </button>
              );
            })}
          </div>
        </div>

        {/* Interactive Phone Screen */}
        <div className="flex justify-center">
          <div className="w-full max-w-md rounded-[32px] bg-white/[0.06] backdrop-blur-2xl border border-white/[0.14] p-6 shadow-glass">
            {activeTab === "overview" && (
              <div className="space-y-4">
                <div className="p-5 rounded-3xl bg-white/[0.06] border border-white/[0.12]">
                  <div className="flex items-center justify-between mb-1">
                    <span className="text-xs font-semibold text-slate-400">My Balance</span>
                    <span className="text-[11px] font-bold px-2.5 py-0.5 rounded-full bg-emerald-400/15 text-emerald-400 border border-emerald-400/30 tabular-nums">
                      +12.4% vs last mo
                    </span>
                  </div>
                  <div className="text-3xl font-extrabold text-white tabular-nums mb-4">
                    ₹1,42,850
                  </div>
                  <div className="grid grid-cols-2 gap-2.5">
                    <div className="py-2.5 rounded-2xl bg-gradient-to-r from-sky-400 to-indigo-400 text-slate-950 font-bold text-xs flex items-center justify-center gap-1.5">
                      <Plus className="w-4 h-4" />
                      <span>Add Entry</span>
                    </div>
                    <div className="py-2.5 rounded-2xl bg-white/[0.08] border border-white/[0.12] text-white font-bold text-xs flex items-center justify-center gap-1.5">
                      <ArrowLeftRight className="w-4 h-4" />
                      <span>Transfer</span>
                    </div>
                  </div>
                </div>

                <div className="rounded-2xl bg-white/[0.05] border border-white/[0.10] divide-y divide-white/[0.08]">
                  <div className="px-4 py-3 flex items-center justify-between">
                    <div className="flex items-center gap-3">
                      <div className="w-9 h-9 rounded-xl bg-pink-400/15 border border-pink-400/25 text-pink-400 flex items-center justify-center">
                        <Utensils className="w-4 h-4" />
                      </div>
                      <div>
                        <div className="text-xs font-bold text-white">Cafe & Dining</div>
                        <span className="text-[10px] px-1.5 py-0.5 rounded bg-white/[0.06] text-slate-400">UPI</span>
                      </div>
                    </div>
                    <span className="text-sm font-bold text-pink-400 tabular-nums">-₹640</span>
                  </div>
                  <div className="px-4 py-3 flex items-center justify-between">
                    <div className="flex items-center gap-3">
                      <div className="w-9 h-9 rounded-xl bg-sky-400/15 border border-sky-400/25 text-sky-400 flex items-center justify-center">
                        <Briefcase className="w-4 h-4" />
                      </div>
                      <div>
                        <div className="text-xs font-bold text-white">Salary Credit</div>
                        <span className="text-[10px] px-1.5 py-0.5 rounded bg-white/[0.06] text-slate-400">HDFC Bank</span>
                      </div>
                    </div>
                    <span className="text-sm font-bold text-sky-400 tabular-nums">+₹68,500</span>
                  </div>
                </div>
              </div>
            )}

            {activeTab === "cashflow" && (
              <div className="space-y-4">
                <div className="grid grid-cols-3 gap-1 p-1 rounded-2xl bg-white/[0.05] border border-white/[0.10] text-center text-xs font-bold">
                  <div className="py-1.5 text-slate-400">Daily</div>
                  <div className="py-1.5 text-slate-400">Weekly</div>
                  <div className="py-1.5 rounded-xl bg-sky-400/20 text-sky-300 border border-sky-400/35">Monthly</div>
                </div>
                <div className="p-5 rounded-3xl bg-white/[0.06] border border-white/[0.12]">
                  <div className="flex items-center justify-between mb-1">
                    <span className="text-xs text-slate-400 font-semibold">Monthly Spend</span>
                    <span className="text-[11px] font-bold text-emerald-400 tabular-nums">Net +₹44,320</span>
                  </div>
                  <div className="text-2xl font-extrabold text-white tabular-nums mb-4">₹24,180</div>
                  {/* Curved SVG Cashflow Wave */}
                  <svg viewBox="0 0 300 90" className="w-full h-24 overflow-visible">
                    <defs>
                      <linearGradient id="cashflowFill" x1="0" y1="0" x2="0" y2="1">
                        <stop offset="0%" stopColor="#F472B6" stopOpacity="0.35" />
                        <stop offset="100%" stopColor="#F472B6" stopOpacity="0" />
                      </linearGradient>
                    </defs>
                    <path
                      d="M0,70 C50,65 70,25 120,38 C170,50 200,15 250,30 C275,38 290,22 300,18 L300,90 L0,90 Z"
                      fill="url(#cashflowFill)"
                    />
                    <path
                      d="M0,70 C50,65 70,25 120,38 C170,50 200,15 250,30 C275,38 290,22 300,18"
                      fill="none"
                      stroke="#F472B6"
                      strokeWidth="3"
                      strokeLinecap="round"
                    />
                  </svg>
                </div>
                <div className="grid grid-cols-2 gap-3 tabular-nums">
                  <div className="p-4 rounded-2xl bg-white/[0.05] border border-white/[0.10]">
                    <div className="text-xs text-slate-400">Income</div>
                    <div className="text-lg font-extrabold text-sky-400 mt-1">₹68,500</div>
                  </div>
                  <div className="p-4 rounded-2xl bg-white/[0.05] border border-white/[0.10]">
                    <div className="text-xs text-slate-400">Expense</div>
                    <div className="text-lg font-extrabold text-pink-400 mt-1">₹24,180</div>
                  </div>
                </div>
              </div>
            )}

            {activeTab === "wallets" && (
              <div className="space-y-3">
                <div className="p-4 rounded-2xl bg-gradient-to-br from-emerald-400/20 to-sky-400/10 border border-white/[0.14] flex items-center justify-between">
                  <div>
                    <div className="text-xs text-slate-300 font-semibold">Cash Wallet</div>
                    <div className="text-lg font-extrabold text-white tabular-nums mt-0.5">₹8,450</div>
                  </div>
                  <span className="text-[11px] font-bold text-emerald-300 px-2.5 py-1 rounded-full bg-emerald-400/15">Cash</span>
                </div>
                <div className="p-4 rounded-2xl bg-gradient-to-br from-sky-400/20 to-indigo-400/10 border border-white/[0.14] flex items-center justify-between">
                  <div>
                    <div className="text-xs text-slate-300 font-semibold">HDFC Savings</div>
                    <div className="text-lg font-extrabold text-white tabular-nums mt-0.5">₹1,14,200</div>
                  </div>
                  <span className="text-[11px] font-bold text-sky-300 px-2.5 py-1 rounded-full bg-sky-400/15">Bank</span>
                </div>
                <div className="p-4 rounded-2xl bg-gradient-to-br from-pink-400/20 to-indigo-400/10 border border-white/[0.14] flex items-center justify-between">
                  <div>
                    <div className="text-xs text-slate-300 font-semibold">Credit Card</div>
                    <div className="text-lg font-extrabold text-pink-400 tabular-nums mt-0.5">-₹4,800</div>
                  </div>
                  <span className="text-[11px] font-bold text-pink-300 px-2.5 py-1 rounded-full bg-pink-400/15">Card</span>
                </div>
              </div>
            )}

            {activeTab === "quickadd" && (
              <div className="space-y-4">
                <div className="grid grid-cols-3 gap-1 p-1 rounded-2xl bg-white/[0.05] border border-white/[0.10] text-center text-xs font-bold">
                  <div className="py-1.5 rounded-xl bg-pink-400/20 text-pink-300 border border-pink-400/35">Expense</div>
                  <div className="py-1.5 text-slate-400">Income</div>
                  <div className="py-1.5 text-slate-400">Transfer</div>
                </div>
                <div className="p-5 rounded-3xl bg-white/[0.05] border border-pink-400/30 text-center">
                  <div className="text-3xl font-extrabold text-pink-400 tabular-nums mb-3">₹ 450</div>
                  <div className="flex justify-center gap-2">
                    {["₹20", "₹50", "₹100", "₹500"].map((p) => (
                      <span
                        key={p}
                        className="px-2.5 py-1 rounded-full bg-white/[0.06] border border-white/[0.12] text-[11px] font-semibold text-slate-200 tabular-nums"
                      >
                        {p}
                      </span>
                    ))}
                  </div>
                </div>
                <div className="py-3 rounded-full bg-gradient-to-r from-sky-400 to-indigo-400 text-slate-950 font-extrabold text-xs text-center shadow-glow-sky">
                  Save Entry
                </div>
              </div>
            )}
          </div>
        </div>
      </div>
    </section>
  );
}
