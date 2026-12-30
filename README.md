# AniStrime

**Netflix-style Anime Streaming Android App** built with Flutter. Features full Netflix-inspired dark UI, dual streaming sources (Primary **MP4** + customizable **Server 2** backup/HLS/embed link), Google Sign-In, automatic Owner detection (`kf5961000@gmail.com`), and a powerful **Owner & Admin Dashboard** with Analytics.

---

## Key Features

### Netflix-Style Streaming Experience
- **Hero Billboard Banner**: Full-bleed featured anime with gradient scrim, match percentage, maturity badge, genres, **Play**, **My List**, and **Info** controls.
- **Horizontal Carousels**: *Continue Watching* (with red progress bars & episode resume), *Trending Now*, *Top 10 on AniStrime Today* (outlined giant rank numbers), *Blockbuster Anime Movies*, *Action/Cyberpunk/Mecha*, and *Fantasy/Romance/Mystery*.
- **Category Filters**: Filter quickly by `Series`, `Movies`, or any anime genre.
- **Live Search**: Instant search by title, studio, year, or genre + *Top Searches* list.
- **New & Hot Feed**: Release timeline with reminder toggles and instant preview playback.
- **My List**: Saved watchlist grid filtered by Series/Movies.
- **Custom Dual-Source Video Player**:
  - **Server 1 (Primary MP4)**: Native ExoPlayer (`video_player`) with landscape fullscreen, ±10s skip, seek bar, playback speed (`0.5x–2.0x`), episode drawer, and auto-resume.
  - **Server 2 (Customizable Secondary Link)**: Supports `.mp4`, HLS `.m3u8`, or Web Embed links (built-in `webview_flutter`) — ready for your second streaming provider anytime!

### Google Sign-In & Owner Detection
- **Real Google Sign-In SDK (`google_sign_in`)** wired into `Profile`.
- **Automatic Owner Email Detection**: Signing in with **`kf5961000@gmail.com`** automatically unlocks the **`Owner Dashboard`** inside Profile with a gold `OWNER` badge.
- **Preview Mode Fallback**: If `google-services.json` / Firebase OAuth SHA-1 has not yet been attached to your Firebase Console project, the app transparently shows a Preview Google Email Sign-In sheet so you can test Owner/Admin controls immediately without crashing.

### Powerful Owner & Admin Dashboard (4 Tabs)
1. **Analytics**: Total Views, Published/Draft count, Movies vs Series breakdown, Total Episodes, Watchlist Saves, Registered Users, **7-Day Views Bar Chart**, Top Performing Anime leaderboard, Genre Breakdown, and Recent Activity Log.
2. **Content Manager**: Search & filter titles (`All`, `Published`, `Drafts`, `Series`, `Movies`), instant **Publish/Unpublish switch**, Edit card, Manage Episodes, Delete title, and **`+ Add Anime / Movie`** editor with **Live Netflix Card Preview** & bundled artwork picker.
3. **Admins & Roles (Owner Only)**: Permanently locked Owner card (`kf5961000@gmail.com`), **Add/Set Admin by Email** with role (`Admin` / `Editor`) and granular permissions (`Can Publish`, `Can Delete`, `Can View Analytics`), revoke admin access, and promote registered viewers.
4. **Settings & Backup**: Global **Server 2** configuration (enable/disable, display label, default type: `Auto` / `MP4` / `HLS` / `Embed WebView`), Home Announcement Banner, Maintenance Mode, **Catalog JSON Export/Import backup**, and copyable Firebase setup details (Package Name, SHA-1, SHA-256).

---

## Release APK Details

| Field | Value |
|---|---|
| **App Name** | AniStrime |
| **Package Name** | `com.anistrime.app` |
| **Owner Email** | `kf5961000@gmail.com` |
| **Version** | `1.0.0+1` |
| **Min Android SDK** | 23 (Android 6.0+) |
| **Target SDK** | 36 |
| **Release SHA-1** | `D8:8E:98:6B:75:7B:AC:E5:0F:BE:2F:BF:F8:66:46:54:5A:C1:10:8C` |
| **Release SHA-256** | `B1:5F:6C:09:63:07:DD:59:7F:C1:78:96:B3:63:EB:A4:B2:65:01:B5:4C:80:93:14:57:C5:A3:1C:B2:1F:3C:9D` |

> Download the signed release APK from the **[Releases](../../releases)** tab.

---

## Enable Live Firebase Google Sign-In

1. Go to the [Firebase Console](https://console.firebase.google.com) and create/open a project.
2. Add an Android app with package name **`com.anistrime.app`** and paste the **Release SHA-1** above.
3. Enable **Authentication → Sign-in method → Google**.
4. Download `google-services.json` and place it at `android/app/google-services.json`.
5. Rebuild with `flutter build apk --release`.

---

## Build Locally

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

Output APK: `build/app/outputs/flutter-apk/app-release.apk`
