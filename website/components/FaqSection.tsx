"use client";

import { useState } from "react";
import { ChevronDown, HelpCircle } from "lucide-react";

const faqs = [
  {
    q: "Is Wallet Manager completely free and open source?",
    a: "Yes. Wallet Manager is 100% free, MIT-licensed open-source software with zero ads, zero subscriptions, and zero in-app purchases.",
  },
  {
    q: "Does the app read my bank SMS messages or OTPs?",
    a: "Never. Wallet Manager does not request SMS or Contact permissions. You have complete privacy and control over every entry.",
  },
  {
    q: "How does Google Drive sync work?",
    a: "When you sign in, backups are uploaded over encrypted HTTPS directly to your personal Google Drive appDataFolder using the restricted drive.appdata scope.",
  },
  {
    q: "Will updating the APK erase my existing transactions?",
    a: "No. Installing a newer signed APK preserves your local SQLite database, accounts, categories, and passcode settings.",
  },
];

export default function FaqSection() {
  const [openIndex, setOpenIndex] = useState<number | null>(0);

  return (
    <section id="faq" className="relative py-20 lg:py-28 bg-[#090D16]">
      <div className="max-w-3xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="text-center mb-12">
          <div className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-sky-400/10 text-sky-300 border border-sky-400/25 text-xs font-bold uppercase tracking-wider mb-4">
            <HelpCircle className="w-3.5 h-3.5" />
            FAQ
          </div>
          <h2 className="text-3xl sm:text-4xl font-extrabold text-white tracking-tight">
            Frequently asked questions
          </h2>
        </div>

        <div className="space-y-3">
          {faqs.map((item, idx) => {
            const isOpen = openIndex === idx;
            return (
              <div
                key={item.q}
                className="rounded-2xl bg-white/[0.06] backdrop-blur-xl border border-white/[0.12] overflow-hidden"
              >
                <button
                  onClick={() => setOpenIndex(isOpen ? null : idx)}
                  className="w-full px-6 py-4 flex items-center justify-between text-left gap-4"
                >
                  <span className="text-sm sm:text-base font-bold text-white">
                    {item.q}
                  </span>
                  <ChevronDown
                    className={`w-5 h-5 text-sky-400 flex-shrink-0 transition-transform ${
                      isOpen ? "rotate-180" : ""
                    }`}
                  />
                </button>
                {isOpen && (
                  <div className="px-6 pb-5 text-sm text-slate-400 leading-relaxed border-t border-white/[0.08] pt-3">
                    {item.a}
                  </div>
                )}
              </div>
            );
          })}
        </div>
      </div>
    </section>
  );
}
