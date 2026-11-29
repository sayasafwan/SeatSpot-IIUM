# SeatSpot IIUM

Find a free study seat before you walk over. SeatSpot shows free seats across IIUM library and KICT study zones.

CSCI 4311 Mobile Application Development · Group project · Topic 16 Library Seat Finder

## How to run

```bash
flutter pub get
flutter run
```

Requires Flutter 3.47+ (Dart 3.13+).

## Features checklist

### Core spec

- [ ] 4 screens (list, detail, add/edit form, About) connected by Navigator + bottom nav
- [ ] One model class `StudyZone` with 5+ fields, list held in state
- [ ] Full CRUD (add, read, edit, delete with confirm dialog)
- [ ] Data survives a restart (`shared_preferences`)
- [ ] Search / filter on the list
- [ ] Form validation (capacity >= 1, 0 <= inUse <= capacity)
- [ ] Custom widget `FreeSeatsChip` reused on list tile and detail header

### Topic twist

- [ ] Free seats computed as `capacity - inUse`, chip turns red / FULL at 0
- [ ] Filter by zone type (All / Silent / Discussion / Group room) + "only with free seats"
- [ ] Check in / Check out on detail screen

### Extensions

- [ ] E1 Favourite zones + favourites-only filter
- [ ] E4 Swipe to delete + Undo SnackBar
- [ ] E8 Status badge on list tiles

## Contribution

| Member | Built |
| --- | --- |
| Muhammad Zulharizi bin Zafran | Zone List screen, FreeSeatsChip widget, search and type filter, E8 badge |
| Muhammad Hilman bin Mohd Rizal | Zone Detail screen, Check in / Check out, delete dialog, E1 favourites |
| Muhammad Syamil bin Jeffry | Add / Edit form screen, form validation, StudyZone model |
| Muhammad Safwan bin Samsudin | Project setup, theme, bottom nav, About screen, shared_preferences storage, E4 swipe to delete |

## Project structure

```
lib/
  main.dart                 app entry + theme
  shell_screen.dart         bottom nav, holds the zone list in state
  theme/app_theme.dart      colours, fonts, component styles
  models/study_zone.dart    StudyZone model
  data/dummy_zones.dart     sample zones
  screens/                  one file per screen
  widgets/                  reusable widgets (FreeSeatsChip)
  services/                 storage (shared_preferences)
```

## Team workflow

1. `git pull origin main` before you start.
2. Branch per feature: `git checkout -b feat/zone-list` (or `feat/zone-detail`, `feat/zone-form`, ...).
3. Commit small and often, with clear messages: `feat(list): add type filter chips`.
4. `git push -u origin feat/zone-list`, then open a Pull Request on GitHub.
5. One teammate reviews, then merge. Never push straight to `main`.
6. Only edit the files you own. If you need a change in someone else's file, tell them in the PR.

Run `flutter analyze` and `flutter test` before opening a PR.
