import {
  ShieldCheck,
  Fingerprint,
  EyeOff,
  ShieldAlert,
} from "lucide-react";

const securityPillars = [
  {
    icon: Fingerprint,
    title: "PIN + Biometric Auto-Lock",
    description:
      "Your 4-digit passcode is salted and SHA-256 hashed in Android Keystore, with automatic re-lock whenever the app resumes from background.",
    accent: "from-sky-400 to-indigo-400",
  },
  {
    icon: EyeOff,
    title: "Zero SMS or Contact Access",
    description:
      "We never request SMS or Contact permissions. Your bank alerts, OTPs, and personal communications stay completely private on your device.",
    accent: "from-indigo-400 to-violet-400",
  },
  {
    icon: ShieldAlert,
    title: "Zero Telemetry & Zero Ads",
    description:
      "No analytics SDKs, no crash trackers, and no ad networks inside the Android app. Open-source MIT code you can audit anytime.",
    accent: "from-emerald-400 to-sky-400",
  },
];

export default function SecuritySection() {
  return (
    <section id="security" className="relative py-20 lg:py-28 bg-[#090D16]">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="text-center max-w-2xl mx-auto mb-14">
          <div className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-emerald-400/10 text-emerald-300 border border-emerald-400/25 text-xs font-bold uppercase tracking-wider mb-4">
            <ShieldCheck className="w-3.5 h-3.5" />
            Privacy by Architecture
          </div>
          <h2 className="text-3xl sm:text-4xl font-extrabold text-white tracking-tight mb-4">
            Your financial ledger stays yours
          </h2>
          <p className="text-slate-400 text-base">
            Designed for people who refuse to trade their bank history for a pretty chart.
          </p>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
          {securityPillars.map((pillar) => {
            const Icon = pillar.icon;
            return (
              <div
                key={pillar.title}
                className="p-7 rounded-3xl bg-white/[0.06] backdrop-blur-xl border border-white/[0.12] flex flex-col"
              >
                <div
                  className={`w-12 h-12 rounded-2xl bg-gradient-to-tr ${pillar.accent} text-slate-950 flex items-center justify-center mb-5 shadow-glow-sky`}
                >
                  <Icon className="w-6 h-6" />
                </div>
                <h3 className="text-lg font-bold text-white mb-2">
                  {pillar.title}
                </h3>
                <p className="text-sm text-slate-400 leading-relaxed">
                  {pillar.description}
                </p>
              </div>
            );
          })}
        </div>
      </div>
    </section>
  );
}
