# Densen Academy

**Learn dance · Create · Share · Connect** — a social dance platform prototype for children, teens and dancers, inspired by STEEZY's education depth combined with a TikTok/Instagram-style community, wrapped in a premium charcoal-and-gold identity.

## Stack

- React 18 + TypeScript + Vite
- Custom CSS design system (no UI framework) — Sora/Inter, Densen gold `#e3b341` on charcoal `#0b0d10`
- React Router (hash routing for static hosting)
- Backend foundation: **Convex** (`convex/`) — 36-table schema, fail-closed security layer, PII sanitizers, append-only audit log. See **[ARCHITECTURE.md](./ARCHITECTURE.md)**.
- Prototype state persists to `localStorage`; backend wiring lands with auth (ARCHITECTURE.md §9)

## Run

```bash
bun install
bun run dev      # dev server on 0.0.0.0:5173
bun run build    # production build to dist/
```

## Godot 4 projection

The app data is also projected to plain JSON for Godot 4. See
[godot/densen-app/README.md](./godot/densen-app/README.md).

```bash
bun run godot:export   # write godot/densen-app/data/*.json from src/
bun run godot:check    # exit 1 when the data files are out of date
bun run godot:zip      # rebuild godot/densen-app.zip for the Godot phone editor
```

On a phone, download [godot/densen-app.zip](./godot/densen-app.zip) and
import that zip in Godot. Do not use the GitHub "Download ZIP" button.
To build an Android APK, see
[godot/densen-app/ANDROID.md](./godot/densen-app/ANDROID.md).

## Bilingual

Full English 🇬🇧 / Albanian 🇦🇱 dictionaries (`src/i18n.ts`). Switch from **Profile → Settings → Language**; the choice persists.

## Feature map

| Area | Route |
| --- | --- |
| Home (hero, continue learning, class rails, categories) | `/` |
| Vertical video feed (For You / Following, likes, comments, saves, duets) | `/feed` |
| Discover (universal search + trending) | `/discover` |
| Create (post composer, formats, visibility, audio picker) | `/create` |
| Duet / collaboration studio | `/duet/:postId` |
| Choreography versions page | `/versions/:postId` |
| Learn (courses by style & level) | `/learn` |
| Course detail + lesson player (Watch / Learn / Practice / Complete) | `/course/:id`, `/lesson/:courseId/:lessonId` |
| Challenges (join, leaderboard, entries) | `/challenges`, `/challenge/:id` |
| Progress dashboard (XP, streak, goals, achievements) | `/progress` |
| Events, Live classes, Leaderboards | `/events`, `/live`, `/leaderboards` |
| Messages (1:1 + group chats, lesson sharing) | `/messages` |
| Notifications center | `/notifications` |
| Profiles (dancer / teacher / own) with tabs | `/user/:id`, `/profile` |
| Dance teams | `/teams`, `/team/:id` |
| Trending audio | `/audio` |
| Settings & Privacy (incl. minor protections, language) | `/settings` |
| Admin dashboard (stats, moderation queue, revenue) | `/admin` |

## Media

Placeholder photography from Unsplash and dance video clips from Pexels (all URLs verified reachable). Swap with real content by editing `src/data/media.ts`.

## Prototype scope

Deliberately excluded per product brief: payments, real authentication, video upload/storage, realtime messaging. All social actions (likes, follows, saves, joins, progress, XP) are real, interactive and persisted locally so the prototype feels alive.
