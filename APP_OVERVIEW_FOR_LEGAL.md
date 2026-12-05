# Bach Studio: App Overview for Privacy Policy and Terms & Conditions

Purpose of this document: give a lawyer or policy writer everything needed to draft a Privacy Policy and Terms & Conditions (Terms of Use) for the app. It describes what the app does, what data it handles, where that data goes, who the third parties are, and what is still unknown.

How to read it:
- Sections 1 to 12 are facts taken from the app's source code (version 1.0, build 1).
- Anything marked **[CONFIRM]** is something the code cannot show. It depends on the back-end server or on business decisions and must be answered by the developers before the documents are finalized. Section 14 collects all open questions in one list.
- Where the document says "the server", it means the developer-run back-end at `https://api.farrellhrs.dpdns.org`, which the app talks to. The server's code was not available when this document was written.

---

## 1. App identity

| Item | Value |
|---|---|
| Name shown to users | Bach Studio (two words). The Xcode project and target are internally named "BachStudio", which users do not see. |
| Bundle identifier | `com.nicksonhermawan.BachStudio` |
| Version | 1.0 (build 1) |
| Platforms | iPhone and iPad, iOS 17.0 or later |
| Distribution | First through Apple TestFlight (beta), later possibly the App Store |
| Price | Free. No in-app purchases, no subscriptions, no ads. |
| Accounts | None. There is no sign-up, login, or user profile. |
| Languages | English only |
| Developer / legal entity | **[CONFIRM: legal name, country, contact email, postal address]** |
| Back-end operator | The server domain `api.farrellhrs.dpdns.org` is controlled by a team member. **[CONFIRM who legally operates it]** |

## 2. What the app does (summary)

Bach Studio helps musicians find existing songs that sound similar to music they play or sing. The user records a short piece of audio with the microphone, or imports an audio file from their device. The app uploads that audio to the developers' server. The server compares it against a catalog of songs and returns a ranked list of matching songs, each with a short preview clip. The user can listen to the previews, open a song's details, and save songs into their own "projects" on the device. Projects also hold the user's own recordings ("takes") so they can organize reference songs and their own ideas together.

The in-app welcome text reads: "Get in Composing. All you need for fast accurate chords and melody." Features listed there: "Record your melody" and "Get your suggested music based on your melody." (See section 13 about the "chords" claim.)

## 3. The catalog and where song content comes from

- Song titles, artist names, album names, cover artwork, mood tags and audio previews come from **Jamendo** (https://www.jamendo.com), a platform that distributes music under **Creative Commons (CC)** licenses. The server queries Jamendo's API. The app itself never contacts the Jamendo API directly with an API key. It only displays what the developers' server returns, and it loads cover images from the image URLs the server provides (these point to Jamendo's servers). **[CONFIRM that the catalog is Jamendo only.]**
- Jamendo's public API is free for **non-commercial** use only. Commercial use requires a separate agreement with Jamendo. The app is therefore intended to stay free, with no advertising or paid features, unless a commercial license is obtained.
- Each Jamendo track has its own CC license. Many are "BY-NC-ND" (credit required, non-commercial, no modifications). All CC licenses on Jamendo require credit to the artist and a link to the license. The app shows a credit line on every song detail screen ("title by artist, via Jamendo") with a link to Jamendo and, when the server provides one, a link to the track's license page.
- The app does not offer any button to download a Jamendo track. It only plays previews as a stream.
- The previews are short clips of the matching section of a track. The server cuts or serves them using start and end timestamps. **[CONFIRM how the server produces clips and whether that is permitted by the license of each track.]**
- The app is not affiliated with or endorsed by Jamendo, Creative Commons, or Apple.

## 4. Screens and user flows (step by step)

### 4.1 Record tab (home screen)
- Title: "Let's Compose Music".
- Optional text field: "Name this project". Helper text: "Each recording creates a new project if left empty."
- Large microphone button. Tapping starts recording, tapping again stops. A timer and an animated waveform are shown. The waveform is decorative and is not drawn from real microphone levels.
- "Add File" button: opens a pop-up "Import Audio File" with "Browse Files" and "Cancel". "Browse Files" opens the iOS Files picker, restricted to audio files, one file at a time.
- After recording or importing, two buttons appear: "Re-Record" (deletes the recording and starts over) and "Next".
- Link: "Record to existing project?" opens the project list.

### 4.2 Microphone permission
- The first time the user taps record, iOS shows the system permission prompt. The text the user sees: "Bach Studio records your playing so it can be sent to our server to find similar songs."
- If the user denies access, the app shows an alert "Microphone Access Needed" with an "Open Settings" button. The app does not record without permission.
- Recording only happens while the app is in the foreground and the user has tapped record. There is no background recording and no always-on listening.
- Recording format: AAC audio in an `.m4a` file, 44.1 kHz, mono, high quality.

### 4.3 Emotion screen ("Current State")
- After tapping Next, the user sees a card stack of six emotions: Anger, Disgust, Fear, Happiness, Sadness, Surprise. The user may mark up to three ("n/3 selected"), then tap "Continue".
- In version 1.0 this selection is **not stored, not sent to the server, and does not change the search results.** It exists only on the screen. (If a future version uses or transmits it, the policies must be updated.)

### 4.4 Results screen
- The app uploads the recording to the server (details in section 6) and shows "Analyzing your recording…" with the note "Finding songs that match your melody. This may take up to a minute. Your recording is sent to our server for matching."
- Results are shown as a horizontally scrolling set of cards (five at first, then "Show More"). Each card shows the cover image, song title, artist, and a "See Details" button. When the user scrolls to a card, a preview of that song starts playing automatically, and the first result plays automatically when results appear.
- If the request fails, the app shows "Something went wrong", the error text, and a "Try Again" button.

### 4.5 Song detail screen
- Shows the cover image, title, artist, an audio player (play, pause, skip forward and back 5 seconds, seek bar), up to two mood tags (for example "Happy", "Calm"), and the credit line described in section 3.
- "Add to Project" button: opens a sheet to save the song (see 4.6).
- The screen has a "Matching Chords" area, but it appears only when chord data exists. The server currently sends no chord data, so it is not shown for real results.

### 4.6 Add to Project
- Sheet with "New project" (name field, prefilled with the name typed on the Record screen; if left empty the app names it "Project 1", "Project 2", and so on) and a list of existing projects (a project already containing the song is greyed out and marked "Added").
- Saving also stores the user's current recording as a take inside that project.
- A confirmation "Added to <project name>" appears.

### 4.7 Projects tab
- Lists the user's projects as cards (name, latest mood, and overlapping cover images of up to three saved songs). Empty state: "No projects yet".
- Press and hold a project to rename or delete it. Deleting asks for confirmation ("Delete <name>?" with the warning "Its saved songs and recordings will be removed. This can't be undone.").
- "Add New Project" button opens the Record screen.

### 4.8 Project detail screen
- Header "Library / <project name>".
- "Current Base Recording": audio player for the selected take (newest by default).
- "Selected Emotion": the first mood tag of the most recently saved song.
- "Song References": the saved songs, each opening the song detail screen. Press and hold a song to remove it from the project (with confirmation).
- "Recording History": the user's takes, sortable by latest or earliest. Each row has play/pause and a share button. Press and hold a row to delete that recording (with confirmation).
- "Record New Take": opens a recording screen that records or imports another take for the same project and saves it to the project.

### 4.9 Info pop-up
- An "i" button in the navigation bar opens a card with the app logo, the tagline, and the two feature lines. It contains no links yet. (A link to the Privacy Policy and Terms must be added here once they are published.)

## 5. Data inventory

| Data | Where it comes from | Leaves the device? | Stored where and how long |
|---|---|---|---|
| Microphone audio (recordings) | User's microphone, only after tapping record | **Yes**, uploaded to the server when the user continues to results | On device: temporary folder until re-record, until iOS clears it, or until the app is deleted. Also copied into a project when saved (see below). Server: **[CONFIRM]** |
| Imported audio files | Files app (user picks a file) | **Yes**, uploaded the same way | A copy is made in the app's temporary folder. The original file is untouched. |
| Takes (recordings saved in projects) | Copy of a recording | No (unless the user shares it, see below) | App storage on the device, until the project is deleted or the app is removed |
| Project names | Typed by the user | No | App storage on the device |
| Saved songs (title, artist, album, cover URL, mood tags, Jamendo song id, preview timestamps, license link) | Returned by the server | No | App storage on the device |
| Emotion selection (Anger, Fear, etc.) | Picked by the user | No | Not stored |
| Network metadata (IP address, request time, device and OS type via the standard HTTP user agent) | Automatically sent with every network request | Yes, to the server and to image hosts | **[CONFIRM server logging and retention]** |
| Device identifiers (advertising ID, device ID), location, contacts, photos, camera, health, analytics events | **Not accessed or collected by the app** | n/a | n/a |

Notes:
- The upload does not include the user's name, email, account, project name, device identifier, or any user ID. It contains the audio file and a numeric setting called `alpha` (value 0.5, an internal search-weighting parameter).
- The upload request is an HTTPS POST with `multipart/form-data` to `https://api.farrellhrs.dpdns.org/api/v1/search?alpha=0.5`. The file is labelled "recording" with its real audio extension (for recordings, `recording.m4a`). There is no size limit enforced in the app. The request times out after 120 seconds.
- The app sends no authentication token or API key to the server.

## 6. Network activity (every outgoing connection)

1. **Audio search.** `POST https://api.farrellhrs.dpdns.org/api/v1/search?alpha=0.5` with the user's audio. Returns a list of ranked matches. For each match the server returns: rank, song id, similarity score, timestamp range (start and end), mood tags, track title, artist name, album name, audio URL, album image URL, artist image URL, and optionally a license URL and a Jamendo page URL.
2. **Preview playback.** `GET https://api.farrellhrs.dpdns.org/api/v1/audio/<songId>/snippet?start=…&end=…` streams a preview clip. A full-length audio URL builder exists in the code but is not used in the user interface.
3. **Cover images.** The album image URLs from the search results are loaded directly from the hosts named in those URLs (expected to be Jamendo's image servers). This means those hosts see the user's IP address when images load. **[CONFIRM the image host.]**
4. **Links the user taps.** "View on Jamendo" and "Creative Commons license" open the user's web browser. After that the user leaves the app.

All app-to-server connections use HTTPS. The server appears to sit behind Cloudflare (it returned Cloudflare's error 530 during testing), so Cloudflare probably handles network traffic for it. **[CONFIRM hosting setup and any other processors.]**

There are no third-party SDKs in the app. No analytics, advertising, crash-reporting, social, or payment libraries. The app uses only Apple frameworks (SwiftUI, AVFoundation, Combine, UniformTypeIdentifiers).

## 7. On-device storage and user control

- **Location.** Projects are saved as a JSON file in the app's private "Application Support/StudioBach" folder. Takes are audio files in "Application Support/StudioBach/Takes". Other apps cannot read these files. The folder is excluded from iCloud and computer backups, so if a user restores their device from a backup or moves to a new device, their projects and takes are not restored.
- **Temporary files.** Recordings and imported files are first written to the app's temporary folder. They are removed on Re-Record, and every leftover is deleted the next time the app launches. iOS may also clear the temporary folder on its own.
- **Delete a project.** Press and hold, then confirm. This removes the project, its saved songs, and its recording files from the device.
- **Delete a single recording or song.** Press and hold it inside the project, then confirm. Deleting a recording removes its audio file.
- **Rename a project.** Press and hold the project and choose Rename.
- **Delete everything.** Uninstalling the app removes all of its data from the device.
- **Not possible in version 1.0:** exporting all data at once, or deleting audio that was already uploaded to the server. There is no in-app way to request deletion from the server. **[CONFIRM how a user would make such a request, for example by email.]**
- **Sharing.** Each take in a project has a share button (iOS share sheet). Nothing is shared unless the user taps it and chooses a destination.
- **Permission control.** The user can withdraw microphone permission at any time in iOS Settings, Privacy & Security, Microphone.

## 8. Content and rights issues relevant to the Terms

- **User audio may include other people's music.** The core use case is humming, singing, or playing a melody, often someone else's song or a cover. Users may also import any audio file. The Terms should say the user must have the right to upload the audio and that the user keeps ownership of their recordings, with a limited license to the developers to process them for matching **[CONFIRM scope and whether audio is kept or used to improve the service]**.
- **Not a public platform.** The app has no profiles, feeds, comments, or public sharing. User recordings are not visible to other users. This likely means the "user-generated content" rules for social apps do not apply, but the document writer should confirm.
- **Matches are approximate.** Results rely on audio similarity and may be wrong. Mood tags come from Jamendo, not from analysis by the app. The app does not identify the exact song or detect copyright infringement, and it must not be presented as a plagiarism or clearance tool. The Terms should disclaim accuracy and say results do not give any right to copy or reuse a song.
- **Third-party music licenses.** Previews are for listening inside the app only. Users who want to use a track elsewhere must follow that track's license on Jamendo. The app grants no rights to the music.
- **Beta status.** During TestFlight the app is a pre-release test version. Features may change, break, or be removed, the server may be unavailable, and data in the app could be lost. Apple's TestFlight terms also apply.
- **Availability.** The matching feature depends on the developer-run server and on Jamendo. Either may be unavailable at any time, and the app shows an error when it is.
- **Trademarks.** "Jamendo", "Creative Commons", "Apple", "TestFlight" and "App Store" belong to their owners.

## 9. Children

The app does not ask for age and has no age gate. It is not designed for children. **[CONFIRM the intended minimum age and the App Store age rating.]** It collects no personal information such as name or email, but it does upload voice or music recordings, which can include a person's voice.

## 10. Permissions the app requests

| Permission | Purpose string shown to the user | When |
|---|---|---|
| Microphone | "Bach Studio records your playing so it can be sent to our server to find similar songs." | First tap on the record button |

The app does not request camera, photos, location, contacts, notifications, Bluetooth, tracking (App Tracking Transparency), or health access. Choosing an imported file uses the standard iOS Files picker, which gives access only to the file the user selects.

## 11. Security measures in the app

- All network requests use HTTPS.
- App data is kept in the app's private sandbox storage. The code sets no extra file protection, so it uses the iOS default.
- No credentials or secrets are stored in the app.
- Server-side security (access control, encryption at rest, logging) **[CONFIRM]**.

## 12. Technical summary

- Built with Swift and SwiftUI. Minimum iOS 17.0, with extra visual effects (Liquid Glass) on iOS 26 and later.
- Audio is recorded with AVAudioRecorder and played with AVPlayer. The audio session is set to play-and-record with output to the speaker.
- Export compliance: the app uses only standard HTTPS and declares no non-exempt encryption.
- No background modes, no push notifications, no iCloud sync, no widgets or extensions.
- Data collected by Apple, not by the developers: when the app is distributed through TestFlight or the App Store, Apple may give the developers crash reports, usage statistics, and tester feedback (including screenshots a tester chooses to send). This is covered by Apple's own terms and privacy policy and should be mentioned in the Privacy Policy.

## 13. Known gaps between what the app says and what it does (resolve before publishing)

1. The welcome pop-up says "fast accurate chords and melody". Version 1.0 does **not** analyze or display chords for real results, and it does not guarantee accuracy. The wording should be changed, or the policies should not repeat the claim.
2. The "Current State" emotion screen collects a selection that is not used. Either remove the screen or have the app use the data (and then update the policies).
3. "Each recording creates a new project if left empty" refers to the project name only. A project is actually created when the user taps "Add to Project", not at the time of recording.
4. Internal names still use "StudioBach" or "BachStudio" (the storage folder "Application Support/StudioBach", the target and bundle identifier). Users never see these, but use "Bach Studio" in the policies and in App Store Connect.
5. There is no link to the Privacy Policy or Terms in the app yet. Apple requires an easy-to-find link to the Privacy Policy inside the app and in App Store Connect.

## 14. Open questions the developers must answer

**About the server and uploaded audio**
1. Who operates the server (person or company), and in which country is it hosted?
2. Is uploaded audio stored after matching? If yes, for how long, where, and is it deleted automatically?
3. Is the audio, or anything derived from it (such as fingerprints or embeddings), used for anything other than producing the match (for example improving models, research, or analytics)?
4. Is the audio shared with anyone else (cloud providers, other APIs)?
5. What does the server log (IP address, timestamps, file size, user agent) and for how long? Is Cloudflare analytics enabled?
6. How can a user ask for their audio or logs to be deleted, and what contact address should be used?
7. Does the server limit file size, file length, or request rate?
8. What security measures protect the server and any stored audio?

**About content and licensing**
9. Is Jamendo the only source of songs? Which Jamendo plan and Terms of Use does the server rely on, and has Jamendo approved this use?
10. Are the preview clips cut by the server, and is that allowed under the license of every track returned (including "no derivatives" licenses)?
11. Does the server filter out tracks whose license forbids this use?
12. Will the app ever be monetized (ads, subscription, paid download)? If so, a commercial Jamendo license is required.

**About the business and legal side**
13. What is the legal name of the publisher, the country, and the contact email for legal notices and privacy requests?
14. Which law should govern the Terms (country or state) and where should disputes be heard?
15. Which regions will the app be offered in? Rules such as GDPR (Europe and the UK), CCPA/CPRA (California), and Indonesia's personal data protection law (UU PDP) depend on where users and the developers are located.
16. What is the intended minimum user age?
17. Will the app collect anything new later, such as accounts, analytics, crash reporting, or saving the emotion selection?

## 15. What the documents should cover (suggested checklist for the writer)

**Privacy Policy**
- Who we are and how to contact us.
- What is collected: audio recordings and imported audio files; automatically sent technical data (IP address, device and OS type, request time); data kept only on the device (projects, saved songs, takes, names).
- What is not collected: name, email, account data, location, contacts, advertising ID, analytics.
- How and why audio is used: only to find matching songs **[CONFIRM]**.
- Who receives data: the developers' server and hosting/network provider (Cloudflare), image and preview hosts (Jamendo), Apple (TestFlight/App Store diagnostics). No sale of data, no advertising, no tracking.
- Retention and deletion: on-device (delete a project or uninstall) and on the server **[CONFIRM]**.
- User rights and how to exercise them (access, deletion, withdrawal of microphone permission) and contact details.
- Security measures.
- International data transfers (server location) **[CONFIRM]**.
- Children's privacy.
- Changes to the policy and the effective date.
- Region-specific sections as needed (GDPR, CCPA/CPRA, UU PDP).

**Terms & Conditions**
- Acceptance and eligibility (age).
- Description of the service and its beta status; no warranty of availability or accuracy.
- License to use the app; restrictions (no reverse engineering, no abuse of the server, no automated scraping, no uploading of unlawful content).
- User content: ownership of recordings, user's promise that they have the rights to what they upload, limited license for the developers to process it for matching **[CONFIRM scope]**.
- Third-party music: Jamendo and Creative Commons licenses, credit requirements, non-commercial nature of the service, no rights granted to the music, user responsibility for any later use.
- Copyright complaints and a contact for takedown or rights-holder requests.
- Disclaimers (results may be inaccurate, not legal advice, not a copyright clearance tool) and limitation of liability.
- Termination and changes to the service.
- Apple-specific terms (Apple is not a party to the agreement and has no obligation to provide support; Apple's standard EULA may apply unless a custom EULA is supplied).
- Governing law and dispute resolution **[CONFIRM]**.
- Contact information.
