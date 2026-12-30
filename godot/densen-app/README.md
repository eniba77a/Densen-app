# Densen — Godot 4 projection

This folder lets the Densen app data run inside **Godot 4**. The React app in
`src/` stays the source of truth. A script projects its data into plain JSON
here, and a Godot autoload loads that JSON.

## Files

| Path | What it is |
| --- | --- |
| `project.godot` | Godot 4 project. Open this folder in the Godot project manager. |
| `export_presets.cfg` | `Android` export preset (APK, arm64-v8a). See `ANDROID.md`. |
| `autoload/densen_projection.gd` | `DensenProjection` singleton. Loads every JSON file once. |
| `data/*.json` | Generated data. Do not edit by hand. |
| `scenes/main.tscn`, `scripts/main.gd` | Small demo scene that lists the courses. |
| `scenes/check.tscn`, `scripts/check.gd` | Smoke check: runs the demo scene and verifies the courses loaded from JSON. |
| `scenes/screenshot.tscn`, `scripts/screenshot.gd` | Saves a PNG of the demo scene. |

## Open on a phone (Godot Android editor)

The Godot editor on a phone can import a `.zip` file, but not a GitHub folder.
Download `godot/densen-app.zip` from the repo, then in Godot choose
**Import** and pick that zip file. The zip has `project.godot` at its top
level, so Godot finds it right away.

Do not pick the repo zip from GitHub (the "Code → Download ZIP" button).
That zip has no `project.godot` at its top level, and Godot shows: *please
choose a project.godot, a directory with one, or a .zip file*.

Rebuild `godot/densen-app.zip` after you change this folder:

```bash
bun run godot:zip
```

## Regenerate the data

From the repo root:

```bash
bun run godot:export   # write godot/densen-app/data/*.json from src/
bun run godot:check    # exit 1 when the data files are out of date
```

Run `godot:export` after you change catalog, content or translation data in
`src/`.

## Run and check

Set `GODOT_BIN` to your Godot 4 binary, or use `godot` from PATH.

```bash
bun run godot:smoke        # headless: run the demo scene and check the JSON data
bun run godot:screenshot   # save godot/screenshots/course-list.png (needs a display)
```

The check prints `GODOT CHECK: PASS — demo scene loaded 8 courses from JSON`
and exits 0. It exits 1 and prints the reason when a JSON file is missing or a
course row is missing.

## Export an Android APK

To build an APK and open it on your phone, follow [ANDROID.md](./ANDROID.md).

## Data files

| File | Contents |
| --- | --- |
| `manifest.json` | Schema version and file list. Read this first. |
| `users.json` | `users` array and `me`. |
| `courses.json` | Courses with lessons, `minutes` and `pricing`. |
| `posts.json`, `challenges.json`, `events.json`, `live_classes.json` | Feed and event data. |
| `teams.json`, `audio.json`, `achievements.json`, `hashtags.json` | Extra catalog data. |
| `leaderboards.json` | Leaderboards for 6 categories × 3 periods. |
| `i18n.json` | English and Albanian dictionaries plus language list. |
| `rules.json` | Playback speeds, learn categories, content types, pricing, free track. |
| `media.json` | Image, video and avatar URL registry. |
| `progress.json` | Initial completed lessons and recent lessons. |

## Use it in GDScript

The autoload is available in every scene:

```gdscript
var course: Dictionary = DensenProjection.course_by_id("c_hiphop1")
print(course["title"], " — ", DensenProjection.course_minutes(course), " min")
print(DensenProjection.t("nav.learn", "sq"))
print(DensenProjection.user_by_id("u_sara")["name"])
```

Helpers: `user_by_id`, `course_by_id`, `lesson_by_id`, `audio_by_id`,
`course_minutes`, `t(key, lang, vars)`, `bi(value, lang)`, `reload()`.

## Limits

The projection carries data and constants only. App logic that lives in
`src/lib` / `convex` (safety scanners, session rules, feed ranking) is not
ported. Write the Godot version of that logic in GDScript or call the Convex
backend over HTTP.
