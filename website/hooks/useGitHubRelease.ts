"use client";

import {
  createContext,
  createElement,
  useContext,
  useEffect,
  useState,
  type ReactNode,
} from "react";
import { SITE_CONFIG } from "@/lib/config";

export interface GitHubReleaseInfo {
  tagName: string;
  releaseName: string;
  publishedAt: string;
  apkUrl: string;
  apkName: string;
  apkSizeMb: string;
  totalDownloads: number;
  releaseNotes: string;
  htmlUrl: string;
  isLoading: boolean;
  isError: boolean;
  isFallback: boolean;
}

const DEFAULT_RELEASE: GitHubReleaseInfo = {
  tagName: "Latest",
  releaseName: "Wallet Manager — Double-Entry Ledger & Cloud Sync",
  publishedAt: "Latest Stable",
  apkUrl: SITE_CONFIG.github.latestApkDownloadUrl,
  apkName: "app-release.apk",
  apkSizeMb: "~30 MB",
  totalDownloads: 0,
  releaseNotes:
    "• Encrypted Google Drive AppData sync\n• SQLite local database export & import\n• Reinforced multi-account balance sheets\n• High-performance interactive donut statistics",
  htmlUrl: SITE_CONFIG.github.latestReleaseUrl,
  isLoading: false,
  isError: false,
  isFallback: true,
};

const CACHE_KEY = "wallet_manager_latest_release_v1";
const CACHE_TTL_MS = 10 * 60 * 1000; // 10 minutes

const GitHubReleaseContext = createContext<GitHubReleaseInfo>(DEFAULT_RELEASE);

function readCachedRelease(): GitHubReleaseInfo | null {
  try {
    const raw = sessionStorage.getItem(CACHE_KEY);
    if (!raw) return null;
    const parsed = JSON.parse(raw) as {
      timestamp: number;
      data: GitHubReleaseInfo;
    };
    if (Date.now() - parsed.timestamp > CACHE_TTL_MS) {
      sessionStorage.removeItem(CACHE_KEY);
      return null;
    }
    return { ...parsed.data, isLoading: false };
  } catch {
    return null;
  }
}

function writeCachedRelease(data: GitHubReleaseInfo) {
  try {
    sessionStorage.setItem(
      CACHE_KEY,
      JSON.stringify({ timestamp: Date.now(), data })
    );
  } catch {
    // Ignore storage quota or private browsing errors
  }
}

export function GitHubReleaseProvider({ children }: { children: ReactNode }) {
  const [release, setRelease] = useState<GitHubReleaseInfo>({
    ...DEFAULT_RELEASE,
    isLoading: true,
  });

  useEffect(() => {
    let isMounted = true;

    const cached = readCachedRelease();
    if (cached) {
      setRelease(cached);
      return () => {
        isMounted = false;
      };
    }

    async function fetchRelease() {
      try {
        const response = await fetch(SITE_CONFIG.github.latestReleaseApiUrl, {
          headers: {
            Accept: "application/vnd.github.v3+json",
          },
        });

        if (!response.ok) {
          throw new Error(`GitHub API responded with status ${response.status}`);
        }

        const data = await response.json();
        if (!isMounted) return;

        // Find .apk asset
        const apkAsset = data.assets?.find((asset: { name?: string }) =>
          asset.name?.toLowerCase().endsWith(".apk")
        );

        // Compute decimal MB (bytes / 1,000,000) matching Android & Chrome download view
        const sizeInMb = apkAsset?.size
          ? (apkAsset.size / 1_000_000).toFixed(1) + " MB"
          : "~30 MB";

        const formattedDate = data.published_at
          ? new Date(data.published_at).toLocaleDateString("en-US", {
              month: "short",
              day: "numeric",
              year: "numeric",
            })
          : "Recently";

        const downloadCount =
          data.assets?.reduce(
            (acc: number, item: { download_count?: number }) =>
              acc + (item.download_count || 0),
            0
          ) ||
          apkAsset?.download_count ||
          0;

        const tagName = data.tag_name || "Latest";
        const assetName = apkAsset?.name || "app-release.apk";
        const directApkUrl =
          apkAsset?.browser_download_url ||
          `${SITE_CONFIG.github.releasesUrl}/latest/download/${assetName}`;

        const resolved: GitHubReleaseInfo = {
          tagName,
          releaseName: data.name || `Release ${tagName}`,
          publishedAt: formattedDate,
          apkUrl: directApkUrl,
          apkName: assetName,
          apkSizeMb: sizeInMb,
          totalDownloads: downloadCount,
          releaseNotes: data.body || DEFAULT_RELEASE.releaseNotes,
          htmlUrl: data.html_url || DEFAULT_RELEASE.htmlUrl,
          isLoading: false,
          isError: false,
          isFallback: false,
        };

        writeCachedRelease(resolved);
        setRelease(resolved);
      } catch {
        if (!isMounted) return;
        // Fallback gracefully on rate limit / network error
        setRelease({
          ...DEFAULT_RELEASE,
          isLoading: false,
          isError: true,
          isFallback: true,
        });
      }
    }

    fetchRelease();

    return () => {
      isMounted = false;
    };
  }, []);

  return createElement(
    GitHubReleaseContext.Provider,
    { value: release },
    children
  );
}

export function useGitHubRelease(): GitHubReleaseInfo {
  return useContext(GitHubReleaseContext);
}
