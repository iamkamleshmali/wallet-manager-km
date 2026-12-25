import type { Metadata, Viewport } from "next";
import { Plus_Jakarta_Sans, JetBrains_Mono } from "next/font/google";
import { GitHubReleaseProvider } from "@/hooks/useGitHubRelease";
import "./globals.css";

const plusJakartaSans = Plus_Jakarta_Sans({
  subsets: ["latin"],
  display: "swap",
  variable: "--font-sans",
});

const jetbrainsMono = JetBrains_Mono({
  subsets: ["latin"],
  display: "swap",
  variable: "--font-mono",
});

export const viewport: Viewport = {
  themeColor: "#090D16",
  width: "device-width",
  initialScale: 1,
};

export const metadata: Metadata = {
  metadataBase: new URL("https://walletmanager.pages.dev"),
  title: "Wallet Manager — Offline-First Personal Finance & Expense Tracker",
  description:
    "Dark-Mode Fluid Glass personal finance app with double-entry SQLite ledger, curved cashflow analytics, layered wallet cards, and Google Drive AppData sync. 100% private Android app.",
  keywords: [
    "Wallet Manager",
    "Money Manager",
    "Expense Tracker",
    "Personal Finance",
    "Offline Budget App",
    "Double Entry Bookkeeping",
    "Android APK Download",
    "Google Drive Sync Expense",
  ],
  authors: [{ name: "Kamlesh Mali" }],
  alternates: {
    canonical: "/",
  },
  openGraph: {
    title: "Wallet Manager — Fluid Glass Personal Finance for Android",
    description:
      "Offline-first, 100% private expense tracker with double-entry ledger, layered wallet cards, and Google Drive AppData sync.",
    type: "website",
    url: "https://walletmanager.pages.dev",
    siteName: "Wallet Manager",
    images: [
      {
        url: "/og-image.png",
        width: 1200,
        height: 630,
        alt: "Wallet Manager — Offline-First Personal Finance & Expense Tracker",
      },
    ],
  },
  twitter: {
    card: "summary_large_image",
    title: "Wallet Manager — Offline-First Expense Tracker",
    description:
      "Manage transactions, cashflow analytics, and Google Drive AppData sync with zero tracking.",
    images: ["/og-image.png"],
  },
  icons: {
    icon: [
      { url: "/favicon.ico" },
      { url: "/icon-192.png", sizes: "192x192", type: "image/png" },
      { url: "/icon-512.png", sizes: "512x512", type: "image/png" },
    ],
    apple: [
      { url: "/apple-touch-icon.png", sizes: "180x180", type: "image/png" },
    ],
  },
  manifest: "/site.webmanifest",
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html
      lang="en"
      className={`dark scroll-smooth ${plusJakartaSans.variable} ${jetbrainsMono.variable}`}
      suppressHydrationWarning
    >
      <body className="min-h-screen bg-[#090D16] text-slate-100 font-sans antialiased selection:bg-sky-400 selection:text-slate-950">
        <GitHubReleaseProvider>{children}</GitHubReleaseProvider>
      </body>
    </html>
  );
}
