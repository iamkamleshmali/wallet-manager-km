import {
  Cloud,
  Database,
  ShieldCheck,
  Smartphone,
  ArrowRight,
  Lock,
} from "lucide-react";

export default function GoogleDriveSyncSection() {
  return (
    <section id="sync" className="relative py-20 lg:py-28 bg-[#090D16] overflow-hidden">
      <div className="absolute inset-0 pointer-events-none">
        <div className="absolute bottom-0 left-1/4 w-96 h-96 rounded-full bg-sky-400/10 blur-[120px]" />
      </div>

      <div className="relative max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-10 items-center">
          {/* Left Explanation */}
          <div className="lg:col-span-6">
            <div className="w-12 h-12 rounded-2xl bg-sky-400/15 border border-sky-400/25 text-sky-400 flex items-center justify-center mb-6">
              <Cloud className="w-6 h-6" />
            </div>
            <div className="text-xs font-bold uppercase tracking-wider text-sky-400 mb-2">
              Google Drive AppData Sync
            </div>
            <h2 className="text-3xl sm:text-4xl font-extrabold text-white tracking-tight mb-4">
              Your backups, in your own hidden Drive vault.
            </h2>
            <p className="text-slate-300 text-base leading-relaxed mb-6">
              Wallet Manager stores your SQLite backup directly inside your
              personal Google Drive <code className="text-sky-300 bg-white/[0.06] px-1.5 py-0.5 rounded">appDataFolder</code> over encrypted HTTPS—completely isolated from other apps and without any intermediary servers.
            </p>

            <div className="space-y-3">
              <div className="flex items-center gap-3 text-sm font-semibold text-slate-200">
                <ShieldCheck className="w-5 h-5 text-emerald-400 flex-shrink-0" />
                <span>Restricted <code className="text-sky-300">drive.appdata</code> scope only</span>
              </div>
              <div className="flex items-center gap-3 text-sm font-semibold text-slate-200">
                <Lock className="w-5 h-5 text-indigo-400 flex-shrink-0" />
                <span>Atomic SQLite verification & rollback on restore</span>
              </div>
              <div className="flex items-center gap-3 text-sm font-semibold text-slate-200">
                <Database className="w-5 h-5 text-violet-400 flex-shrink-0" />
                <span>Plus one-tap local SQLite & Excel/CSV export</span>
              </div>
            </div>
          </div>

          {/* Right Architecture Flow Card */}
          <div className="lg:col-span-6">
            <div className="p-6 sm:p-8 rounded-3xl bg-white/[0.06] backdrop-blur-xl border border-white/[0.12] shadow-glass">
              <div className="flex flex-col sm:flex-row items-center justify-between gap-4">
                <div className="flex-1 w-full p-4 rounded-2xl bg-white/[0.05] border border-white/[0.10] text-center">
                  <Smartphone className="w-7 h-7 text-sky-400 mx-auto mb-2" />
                  <div className="text-sm font-bold text-white">Local SQLite</div>
                  <div className="text-xs text-slate-400 mt-1">On-device ledger</div>
                </div>

                <ArrowRight className="w-5 h-5 text-sky-400 rotate-90 sm:rotate-0 flex-shrink-0" />

                <div className="flex-1 w-full p-4 rounded-2xl bg-sky-400/10 border border-sky-400/25 text-center">
                  <Lock className="w-7 h-7 text-indigo-400 mx-auto mb-2" />
                  <div className="text-sm font-bold text-white">HTTPS Transit</div>
                  <div className="text-xs text-slate-400 mt-1">Direct OAuth 2.0</div>
                </div>

                <ArrowRight className="w-5 h-5 text-sky-400 rotate-90 sm:rotate-0 flex-shrink-0" />

                <div className="flex-1 w-full p-4 rounded-2xl bg-white/[0.05] border border-white/[0.10] text-center">
                  <Cloud className="w-7 h-7 text-emerald-400 mx-auto mb-2" />
                  <div className="text-sm font-bold text-white">AppData Vault</div>
                  <div className="text-xs text-slate-400 mt-1">Hidden Drive space</div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
