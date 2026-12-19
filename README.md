# SeatSpot IIUM — CSCI 4311 Group Project

Section 2 · Group 16 · Topic 16 — Library Seat Finder

Find a free study seat before you walk over. SeatSpot shows free seats across IIUM library and KICT study zones.

## Members

1. Muhammad Zulharizi bin Zafran (2310077) — built: Zone List screen (search, type filter, free-seats-only toggle), `FreeSeatsChip` custom widget, E8 status badge, light/dark mode
2. Muhammad Hilman bin Mohd Rizal (2317797) — built: Zone Detail screen (check in / check out alone or as a group, 60-minute auto check-out), delete confirm dialog, E1 favourites + Saved screen
3. Muhammad Syamil bin Jeffry (2312689) — built: `StudyZone` model (JSON save / load), Add / Edit form with validation, Book a seat (lecturer's request)
4. Muhammad Safwan bin Samsudin (2317391) — built: `shared_preferences` storage, bottom nav shell, About screen, E4 swipe to delete + Undo

Each member's AI Declaration file's are in this repository

## How to run it

```bash
flutter pub get
flutter run
```

Full setup steps are under [Install and run](#install-and-run) below.

## Demo videos (unlisted — total ~10 min)

| Member     | Demonstrates                                                                                    | Link                         |
| ---------- | ----------------------------------------------------------------------------------------------- | ---------------------------- |
| Zulharizi  | intro, zone list, search + type filter + free-seats filter, FreeSeatsChip, status badge         | https://youtu.be/T1_vj7xDnUc |
| Hilman     | zone detail, group check in / check out, 60-min auto check-out, favourites, delete with confirm | https://youtu.be/0SlUVcwOcwA |
| Syamil     | StudyZone model, add / edit form + validation, book a seat                                      | https://youtu.be/ShM56VUITxk |
| Safwan     | bottom nav, swipe to delete + Undo, shared_preferences, restart proof, About, closing           | https://youtu.be/eKbNQs42-L0 |
| Full video | all 4 parts joined (intro → closing)                                                            | https://youtu.be/07bMIEZY2mw |

## Install and run

### 1. Prerequisites

| Tool               | Version                                                                              | Check with          |
| ------------------ | ------------------------------------------------------------------------------------ | ------------------- |
| Flutter SDK        | 3.47 or newer (comes with Dart 3.13+)                                                | `flutter --version` |
| Git                | any recent                                                                           | `git --version`     |
| Android Studio     | latest, with **Android SDK**, **SDK Command-line Tools** and an **Android Emulator** | `flutter doctor`    |
| JDK                | 17 (bundled with Android Studio)                                                     | `java -version`     |
| VS Code (optional) | with the **Flutter** and **Dart** extensions                                         | —                   |

Install Flutter from <https://docs.flutter.dev/get-started/install> and add `flutter/bin` to your `PATH`.
Then accept the Android licences and check that everything is green:

```bash
flutter doctor --android-licenses
flutter doctor
```

You only need the **Android toolchain** and **a device** to be OK. Xcode is only needed to run on iPhone (macOS only).

### 2. Get the code

```bash
git clone https://github.com/sayasafwan/SeatSpot-IIUM.git
cd SeatSpot-IIUM
flutter pub get
```

### 3. Pick a device

- **Emulator:** Android Studio → _Device Manager_ → _Create device_ (e.g. Pixel 7, API 34) → press ▶.
- **Real Android phone:** _Settings → About phone_ → tap _Build number_ 7 times → _Developer options_ → turn on _USB debugging_, then plug it in and allow the prompt.
- **Chrome (quick look only):** `flutter run -d chrome`.

Check the device is seen:

```bash
flutter devices
```

### 4. Run

```bash
flutter run            # picks the only device, or asks you to choose
flutter run -d <id>    # a specific device from `flutter devices`
```

While it runs: press `r` for hot reload, `R` for hot restart, `q` to quit.

### 5. Build an APK (to install on any Android phone)

```bash
flutter build apk --release
```

The file is at `build/app/outputs/flutter-apk/app-release.apk` (about 50 MB, first build takes ~5 minutes). Copy it to the phone and open it (allow _Install unknown apps_). It is signed with the debug key, which is fine for installing on your own phone but not for the Play Store.

A good backup for the live demo: install the APK on a real phone before presentation day.

### 6. Change the launcher icon

1. Put a square **1024×1024 PNG** at `assets/icon/app_icon.png` (keep the logo away from the edges: Android may crop it to a circle).
2. Run:

```bash
dart run flutter_launcher_icons
```

This writes the Android and iOS icon files. Then fully stop the app and run it again (hot reload does not change the icon).

### 7. Check before a pull request

```bash
flutter analyze
flutter test
```

### Troubleshooting

| Problem                              | Fix                                                                                                                                                                                                               |
| ------------------------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `No devices found`                   | Start the emulator first, or re-plug the phone and accept _Allow USB debugging_.                                                                                                                                  |
| `Android license status unknown`     | `flutter doctor --android-licenses` and accept all.                                                                                                                                                               |
| `version solving failed` / wrong SDK | `flutter upgrade`, then `flutter pub get`. Needs Dart 3.13+.                                                                                                                                                      |
| Gradle build fails after pulling     | `flutter clean`, then `flutter pub get`, then run again.                                                                                                                                                          |
| Old data still showing               | Uninstall the app (or clear its storage); zones and bookings are saved on the device with `shared_preferences`. If saved data is ever unreadable, the app starts again with the sample zones instead of crashing. |

## How check-in works (auto check-out)

- **Check in** on a zone's detail screen: pick how many people (1 up to the seats free right now), and `inUse` goes up by that number. The time is remembered. You can only be checked in once per zone.
- **Check out** gives seats back. Alone: one tap. As a group: choose how many are leaving; anyone staying keeps their seat on the same timer.
- People forget to check out when they leave, so a check-in **expires after 60 minutes**: the whole group's seats are freed automatically and a message says so. The detail screen shows the exact auto check-out time.
- The check runs when the app opens, when it comes back from the background, and every minute while it is open, so the free-seat counts on the list stay correct even if you never open that zone again.
- The timeout is one constant: `StudyZone.checkInTimeout` in `lib/models/study_zone.dart`.
- Limit: there is no server, so the seat is freed the next time **that phone** opens the app, not while it is switched off.

## Features checklist

### Core spec

- [x] 1. Four screens — list, detail, add/edit form, About (Navigator + bottom nav)
- [x] 2. One model class `StudyZone` with 5+ fields, list held in state
- [x] 3. Full CRUD — add, read, edit, delete with confirm dialog
- [x] 4. Data survives a restart (`shared_preferences`)
- [x] 5. Search / filter on the list
- [x] 6. Form validation — 3 rules (name not empty, capacity >= 1, 0 <= inUse <= capacity)
- [x] 7. Custom widget `FreeSeatsChip` reused in 3 places (list tile, detail header, Saved tab)

### Topic twist

- [x] Free seats computed as `capacity - inUse`, chip turns red / FULL at 0
- [x] Filter by zone type (All / Silent / Discussion / Group room) + "only with free seats"
- [x] Check in / Check out on detail screen, alone or as a group, with 60-minute auto check-out
- [x] Book seats for an upcoming day (lecturer's request), for one person or a group: saved on the device, listed under _My bookings_ on the Saved tab (cancel with Undo), double bookings blocked

### Extensions (required: members - 1 = 3)

- [x] E1 Favourite zones + favourites-only filter
- [x] E4 Swipe to delete + Undo SnackBar
- [x] E8 Status badge on list tiles

## Contribution table

Work was split evenly, as planned in the proposal: each member owns 3 parts of the app (a core part, a supporting part, and an extension or extra feature). Each file starts with an `// OWNER:` comment.

| Member                         | Core part                                                                                                          | Supporting part                                                             | Extension / extra feature                                                             |
| ------------------------------ | ------------------------------------------------------------------------------------------------------------------ | --------------------------------------------------------------------------- | ------------------------------------------------------------------------------------- |
| Muhammad Zulharizi bin Zafran  | Zone List screen: search, type filter, "free seats only" (`zone_list_screen.dart`)                                 | `FreeSeatsChip` custom widget, reused on 3 screens (`free_seats_chip.dart`) | E8 status badge on list tiles                                                         |
| Muhammad Hilman bin Mohd Rizal | Zone Detail screen: check in / check out alone or as a group, 60-minute auto check-out (`zone_detail_screen.dart`) | Delete confirm dialog                                                       | E1 favourite zones + Saved screen (`saved_screen.dart`)                               |
| Muhammad Syamil bin Jeffry     | `StudyZone` model with JSON save / load (`study_zone.dart`)                                                        | Add / Edit form with 3 validation rules (`zone_form_screen.dart`)           | Book seats ahead, alone or as a group, the lecturer's request (`booking_screen.dart`) |
| Muhammad Safwan bin Samsudin   | Storage with `shared_preferences`, so data survives a restart (`zone_storage.dart`)                                | Bottom nav shell + About screen (`shell_screen.dart`, `about_screen.dart`)  | E4 swipe to delete + Undo SnackBar                                                    |

All four together: the proposal, the 2-minute screen recording and the presentation.

## Project structure

```
lib/
  main.dart                 app entry + theme
  shell_screen.dart         bottom nav, holds the zone list in state
  theme/app_theme.dart      colours, fonts, component styles
  models/                   StudyZone and Booking models
  data/dummy_zones.dart     sample zones
  screens/                  one file per screen
  widgets/                  reusable widgets (FreeSeatsChip, PeopleStepper, MyBookingsList)
  services/                 storage (shared_preferences)
google_fonts/               Plus Jakarta Sans bundled, so the app works offline
assets/icon/app_icon.png    launcher icon source (see step 6)
```

## Team workflow

1. `git pull origin main` before you start.
2. Branch per feature: `git checkout -b feat/zone-list` (or `feat/zone-detail`, `feat/zone-form`, ...).
3. Commit small and often, with clear messages: `feat(list): add type filter chips`.
4. `git push -u origin feat/zone-list`, then open a Pull Request on GitHub.
5. One teammate reviews, then merge. Never push straight to `main`.
6. Only edit the files you own. If you need a change in someone else's file, tell them in the PR.

Run `flutter analyze` and `flutter test` before opening a PR.
