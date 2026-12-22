import {
  Sparkles,
  PlusCircle,
  Wallet,
  TrendingUp,
  Lock,
  Cloud,
} from "lucide-react";

const features = [
  {
    icon: Sparkles,
    title: "Dark-Mode Fluid Glass UI",
    description:
      "Deep midnight slate canvas (#090D16) with frosted translucent glass cards, 1px specular borders, and tabular ₹ typography.",
    accent: "text-sky-400 bg-sky-400/15 border-sky-400/25",
  },
  {
    icon: PlusCircle,
    title: "Quick-Add Bottom Sheet",
    description:
      "Log Expense, Income, or Transfer in seconds with ₹20/₹50/₹100/₹500 preset chips, tinted category pills, and a compact calculator keypad.",
    accent: "text-indigo-400 bg-indigo-400/15 border-indigo-400/25",
  },
  {
    icon: Wallet,
    title: "Layered Wallet Cards",
    description:
      "Organize Cash, Bank, UPI, Cards, and Investments in frosted digital wallet cards with real-time Total Net Worth tracking.",
    accent: "text-violet-400 bg-violet-400/15 border-violet-400/25",
  },
  {
    icon: TrendingUp,
    title: "Cashflow Segmented Analytics",
    description:
      "Switch between Daily, Weekly, and Monthly views with curved gradient cashflow charts, category donuts, and net savings pills.",
    accent: "text-pink-400 bg-pink-400/15 border-pink-400/25",
  },
  {
    icon: Lock,
    title: "Auto-Lock & Biometric Guard",
    description:
      "Salted SHA-256 PIN stored in Android Keystore, Fingerprint/Face unlock, and automatic background resume re-locking.",
    accent: "text-emerald-400 bg-emerald-400/15 border-emerald-400/25",
  },
  {
    icon: Cloud,
    title: "Offline SQLite & Drive Sync",
    description:
      "Double-entry SQLite ledger on your device with optional Google Drive AppData backup, local DB export, and CSV import/export.",
    accent: "text-sky-400 bg-sky-400/15 border-sky-400/25",
  },
];

export default function FeatureGrid() {
  return (
    <section id="features" className="relative py-20 lg:py-28 bg-[#090D16]">
      <div className="absolute inset-0 pointer-events-none">
        <div className="absolute top-12 right-1/4 w-96 h-96 rounded-full bg-indigo-400/10 blur-[120px]" />
      </div>

      <div className="relative max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="text-center max-w-2xl mx-auto mb-14">
          <div className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-sky-400/10 text-sky-300 border border-sky-400/25 text-xs font-bold uppercase tracking-wider mb-4">
            Built for Speed & Privacy
          </div>
          <h2 className="text-3xl sm:text-4xl font-extrabold text-white tracking-tight mb-4">
            Everything you need, zero clutter
          </h2>
          <p className="text-slate-400 text-base">
            Engineered with an airy Fluid Glass interface on top of a rock-solid
            offline double-entry accounting core.
          </p>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
          {features.map((item) => {
            const Icon = item.icon;
            return (
              <div
                key={item.title}
                className="p-6 rounded-3xl bg-white/[0.06] backdrop-blur-xl border border-white/[0.12] hover:border-sky-400/35 hover:bg-white/[0.08] transition-all duration-300"
              >
                <div
                  className={`w-12 h-12 rounded-2xl border flex items-center justify-center mb-5 ${item.accent}`}
                >
                  <Icon className="w-6 h-6" />
                </div>
                <h3 className="text-lg font-bold text-white mb-2">
                  {item.title}
                </h3>
                <p className="text-sm text-slate-400 leading-relaxed">
                  {item.description}
                </p>
              </div>
            );
          })}
        </div>
      </div>
    </section>
  );
}
