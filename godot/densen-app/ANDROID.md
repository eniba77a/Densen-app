# Export Densen as an Android APK

The folder has an `Android` export preset in `export_presets.cfg`. It builds
an APK for `arm64-v8a` phones. The preset packs `data/*.json` with the app, so
the course list works offline.

## Before you export

Godot needs two things on the device that does the export:

1. **Godot 4.3** (desktop) or the **Godot Android editor** (phone).
2. **Export templates** for the same Godot version. In Godot open
   **Editor → Manage Export Templates → Download and Install**.

For a desktop export, also set the **Android SDK Path** and the **Java SDK Path**
in **Editor → Editor Settings → Export → Android**. Godot then creates a debug
keystore for you. A debug APK is enough to open the app on your phone. It is not
for the Play Store.

## Export on a computer (recommended)

1. Open `godot/densen-app` in Godot 4.3.
2. Choose **Project → Export…**.
3. Pick the **Android** preset and click **Export Project…**.
4. Save the file as `godot/densen-app/build/densen-app.apk`.
5. Copy the APK to your phone (USB, cloud drive or chat app).
6. On the phone, tap the APK and allow **Install unknown apps** for that app.

Or from the repo root:

```bash
godot --headless --path godot/densen-app --export-debug "Android" build/densen-app.apk
```

## Export on the phone only

1. Open the Godot Android editor and import the project
   (see `README.md` → *Open on a phone*).
2. Install export templates from **Editor → Manage Export Templates**.
3. Choose **Project → Export…**, pick **Android**, then **Export Project…**.
4. Install the APK when the phone asks.

The phone editor can be slow and needs a lot of free storage.

## Check the result

When the app opens, you see the heading `Learn · 8` and eight course rows,
from `Hip Hop Foundations` to `Advanced: Performance Intensive`. If the list is
empty, the JSON files were not packed. Check that the preset still has
`include_filter="*.json"`.
