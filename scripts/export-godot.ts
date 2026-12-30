/**
 * DENSEN — Godot projection exporter.
 * ===================================
 * Projects the app's engine-agnostic data (catalog, content, i18n, game rules)
 * into plain JSON files under `godot/densen-app/data/`. The Godot 4 project in
 * `godot/densen-app/` loads those files with the `DensenProjection` autoload,
 * so the same content powers the React SPA and the Godot build.
 *
 * Run:
 *   bun run godot:export          # write the data files
 *   bun run godot:check           # fail if the committed files are out of date
 */
import { mkdirSync, readFileSync, writeFileSync, existsSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { dirname, join, resolve } from "node:path";

import {
  ME,
  users,
  teams,
  audios,
  courses,
  posts,
  challenges,
  events,
  liveClasses,
  achievements,
  hashtags,
  leaderboardCategory,
  initialCompletedLessons,
  initialRecentlyWatched,
} from "../src/data/store.ts";
import { IMG, VID, AVATARS } from "../src/data/media.ts";
import {
  LEARN_CATEGORIES,
  CONTENT_TYPES,
  CONTENT_TYPE_META,
  CLASS_PRICING,
  FREE_TRACK_IDS,
  FREE_TRACK,
  accessModelOf,
  courseMinutes,
} from "../src/data/learning.ts";
import { PLAYBACK_SPEEDS, DEFAULT_SPEED } from "../src/lib/practicePlayer.ts";
import { dictionaries, LANGS } from "../src/i18n.ts";

const here = dirname(fileURLToPath(import.meta.url));
export const GODOT_DATA_DIR = resolve(here, "../godot/densen-app/data");

export const SCHEMA_VERSION = 1;

/** Leaderboard categories and periods exported as static tables. */
const LEADERBOARD_CATEGORIES = ["dancers", "creators", "improved", "challenge", "consistent", "teachers"] as const;
const LEADERBOARD_PERIODS = ["Weekly", "Monthly", "All time"] as const;

function leaderboards(): Record<string, Record<string, ReturnType<typeof leaderboardCategory>>> {
  const out: Record<string, Record<string, ReturnType<typeof leaderboardCategory>>> = {};
  for (const cat of LEADERBOARD_CATEGORIES) {
    out[cat] = {};
    for (const period of LEADERBOARD_PERIODS) out[cat][period] = leaderboardCategory(cat, period);
  }
  return out;
}

/** Courses with their derived display data (minutes, what-you-learn, pricing). */
function projectedCourses() {
  return courses.map((c) => ({
    ...c,
    minutes: courseMinutes(c),
    pricing: CLASS_PRICING[c.id] ?? { accessModel: accessModelOf({ priceCents: 0, creditPrice: 0 }), priceCents: 0, creditPrice: 0 },
  }));
}

/**
 * Build every projection file in memory. Keys are file names, values are the
 * exact JSON text written to disk (deterministic, no timestamps).
 */
export function buildProjection(): Record<string, string> {
  const files: Record<string, unknown> = {
    "manifest.json": {
      schemaVersion: SCHEMA_VERSION,
      generator: "scripts/export-godot.ts",
      source: "Densen Academy app — src/data, src/i18n.ts, src/lib",
      engine: "godot-4",
      files: [
        "manifest.json",
        "users.json",
        "teams.json",
        "audio.json",
        "courses.json",
        "posts.json",
        "challenges.json",
        "events.json",
        "live_classes.json",
        "achievements.json",
        "hashtags.json",
        "leaderboards.json",
        "i18n.json",
        "rules.json",
        "media.json",
        "progress.json",
      ],
    },
    "users.json": { users, me: ME },
    "teams.json": teams,
    "audio.json": audios,
    "courses.json": projectedCourses(),
    "posts.json": posts,
    "challenges.json": challenges,
    "events.json": events,
    "live_classes.json": liveClasses,
    "achievements.json": achievements,
    "hashtags.json": hashtags,
    "leaderboards.json": leaderboards(),
    "i18n.json": { langs: LANGS, dictionaries },
    "rules.json": {
      schemaVersion: SCHEMA_VERSION,
      playbackSpeeds: PLAYBACK_SPEEDS,
      defaultSpeed: DEFAULT_SPEED,
      learnCategories: LEARN_CATEGORIES,
      contentTypes: CONTENT_TYPES,
      contentTypeMeta: CONTENT_TYPE_META,
      classPricing: CLASS_PRICING,
      freeTrackIds: FREE_TRACK_IDS,
      freeTrack: FREE_TRACK,
    },
    "media.json": { IMG, VID, AVATARS },
    "progress.json": {
      completedLessons: initialCompletedLessons,
      recentlyWatched: initialRecentlyWatched,
    },
  };

  const out: Record<string, string> = {};
  for (const [name, value] of Object.entries(files)) {
    out[name] = JSON.stringify(value, null, 2) + "\n";
  }
  return out;
}

function main() {
  const check = process.argv.includes("--check");
  const projection = buildProjection();
  const names = Object.keys(projection).sort();

  if (check) {
    const stale: string[] = [];
    for (const name of names) {
      const path = join(GODOT_DATA_DIR, name);
      if (!existsSync(path) || readFileSync(path, "utf8") !== projection[name]) stale.push(name);
    }
    if (stale.length > 0) {
      console.error(`Godot projection is out of date: ${stale.join(", ")}`);
      console.error("Run: bun run godot:export");
      process.exit(1);
    }
    console.log(`Godot projection is up to date (${names.length} files).`);
    return;
  }

  mkdirSync(GODOT_DATA_DIR, { recursive: true });
  for (const name of names) writeFileSync(join(GODOT_DATA_DIR, name), projection[name], "utf8");
  console.log(`Exported ${names.length} files to ${GODOT_DATA_DIR}`);
}

if (import.meta.main) main();
