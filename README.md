# Bach Studio

Bach Studio is an iPhone and iPad app for musicians. Record a few seconds of a melody, or import an audio file, and the app finds songs that sound similar. You can preview the matches and save them, together with your own recordings, into projects.

## How it works
1. Record with the microphone or pick an audio file (Add File).
2. The audio is uploaded to the back-end server, which compares it with a catalog of Creative Commons songs from [Jamendo](https://www.jamendo.com) and returns ranked matches with preview clips.
3. Open a song to listen and see its details, then tap **Add to Project** to save it.
4. Projects keep your reference songs and your recordings (takes). Press and hold a project to rename or delete it. Press and hold a song or a recording inside a project to remove it.

## Requirements
- Xcode 26 or later
- iOS 17.0 or later (iPhone and iPad). iOS 26 gets Liquid Glass. Older versions use a translucent fallback (`GlassCompat.swift`).
- A running back-end server (see below). Without it, search and previews don't work.

## Build and run
1. Open `Studio.xcodeproj` in Xcode.
2. Select the **Bach Studio** scheme and a device or simulator.
3. In Signing & Capabilities, choose your team. The bundle identifier is `com.nicksonhermawan.BachStudio`.
4. Press Run. Recording needs a real device or a simulator with a microphone.

## Back-end
The app talks to one server, set in `Studio/App/AudioSearchService.swift` (`baseURL`):
- `POST /api/v1/search?alpha=0.5` with a `multipart/form-data` file. Returns matches.
- `GET /api/v1/audio/{songId}/snippet?start=&end=` streams a preview clip.

The server code is not in this repository.

## Project layout
```
Studio/
  App/        App entry point, networking (AudioSearchService), audio import, preview player
  Features/   Screens: recording, emotion picker, results, song detail, projects
  Commons/    Reusable views (cards, music player, glass fallback) and preview sample data
  Models/     Project, take and song models, and ProjectStore (saved projects)
  Root/       Tab bar
  Resources/  Assets and the app icon (Icon Composer file)
```

## Where data is stored
Projects and recordings are saved on the device in `Application Support/StudioBach` and are excluded from backups. Recordings and imports are first written to the temp folder, and leftovers are removed at launch. Nothing is stored on a server by the app itself. See `APP_OVERVIEW_FOR_LEGAL.md` for the full data description.

## Music licensing
Songs come from Jamendo and are licensed by their artists under Creative Commons. Jamendo's API is free for non-commercial use only, so the app must stay free and ad-free unless a commercial license is agreed. Each song screen credits the artist and links to Jamendo.

## Documents
- `APP_OVERVIEW_FOR_LEGAL.md`: a full description of the app for writing the privacy policy and terms.
- `PRIVACY_POLICY.md`: draft privacy policy with items still to confirm.
