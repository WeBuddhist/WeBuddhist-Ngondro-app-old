# Brands

Each app built from this code has a brand: a folder `brand/<app-id>/` whose `brand.json` holds its name, look, languages and feature switches. This repo holds `webuddhist/` (today's values) and `template/` (neutral placeholders that each community app copies). A community app keeps its own `brand/<app-id>/` in its fork.

## Picking a brand
Pass the brand file to any `flutter run`, `build` or `test` command:

```
flutter run --flavor prod -t lib/main_staging.dart --dart-define-from-file=brand/<app-id>/brand.json
```

Without it the app builds as WeBuddhist, so existing commands, CI and tests work unchanged. The code reads every value through `lib/core/brand/brand.dart`; nothing else reads `brand.json`.

An Android build also needs a Firebase file with a client for the brand's package name, `android/app/src/prod/google-services.json`: the one in this repo knows only WeBuddhist's, so the template and a new brand don't build for Android until their own is in place. Web builds and tests don't need it.

## Keys
All keys are flat in `brand.json`. Text and colours are JSON strings, colours as `"0xAARRGGBB"`; numbers and `true`/`false` are plain JSON. Every brand file has exactly the keys of `webuddhist/brand.json`.

| Key | What it sets |
|---|---|
| `BRAND_ID` | The app ID: the folder name, the `X-Application` header community apps send, and the `application` tag on analytics. Lowercase letters, digits and dashes. |
| `BRAND_APP_NAME` | The app's name on the phone and in the app |
| `BRAND_PACKAGE_NAME` | The Android package name, which the Play Store and Firebase use to tell apps apart |
| `BRAND_WORDMARK_FIRST`, `BRAND_WORDMARK_SECOND` | The two words of the splash screen wordmark; the second may be empty |
| `BRAND_LOGO_ASSET` | The logo image, in a folder `pubspec.yaml` lists under `assets:` ([Images](#images)). Empty: the app's first letter in a circle |
| `BRAND_FOUR_THOUGHTS_IMAGE` | The image behind the four thoughts, in the same kind of folder. Empty: a plain dark background |
| `BRAND_FOUR_THOUGHTS_AUDIO` | The recordings that guide the four thoughts (`.mp3` or `.m4a`), in the same folder: four files, comma-separated, in the order human life, impermanence, karma, samsara. Give a new recording a new file name. Empty: the thoughts are only read |
| `BRAND_GURU_YOGA_AUDIO` | A recording of guru yoga's mantra, said once (`.mp3` or `.m4a`), in the same folder. It repeats while people count, and hands-free counts each time it ends. Empty: the mantra is only read |
| `BRAND_LANGUAGES` | Interface languages, comma-separated: any of `en,zh,zh-Hans,bo,hi,mr,mn,ne,th,my,vi,si,it` |
| `BRAND_COLOR_PRIMARY` … `_PRIMARY_SURFACE` | The main colour and its shades: light (20% white), dark (25% black), darkest (42% black), container (90% white), surface (95% white) |
| `BRAND_COLOR_SURFACE_LIGHT` | The light theme's background |
| `BRAND_RADIUS_CARD`, `_BUTTON`, `_INPUT`, `_CHIP` | Corner radii in points, whole numbers; snack bars use the chip radius |
| `BRAND_TEXT_SIZE_*` | The nine text sizes, from caption to display, whole numbers |
| `BRAND_FONT_UI`, `BRAND_FONT_CONTENT` | Latin interface and reading fonts, as Google Fonts names; a name Google Fonts doesn't have falls back to Inter. Tibetan, Chinese and Devanagari fonts don't change |
| `BRAND_FEATURE_*` | Feature switches, below |

## Images
- **App icon:** the images in `brand/<app-id>/icon/` and their settings in `brand/<app-id>/flutter_launcher_icons.yaml`. Regenerate with `dart run flutter_launcher_icons -f brand/<app-id>/flutter_launcher_icons.yaml`. WeBuddhist's settings are in `brand/webuddhist/`; its images stay in `assets/launcher/`.
- **Logo and other images:** a community app keeps its own in `brand/<app-id>/assets/`, which its `pubspec.yaml` lists; `dart run tool/brand.dart new` adds the folder and the line. WeBuddhist's stay in `assets/images/`.

## Feature switches
A switch that's `false` removes the feature's own ways in: its tabs, tiles, buttons and menu rows. A link or notification into it opens Home. Other features' flows still open it (a plan task still opens the timer), so nothing breaks halfway. Its code stays in the build.

Switches: `CONNECT`, `SPACES`, `PRACTICE`, `PLANS`, `READER`, `CHAT`, `PRAYER_REQUESTS`, `MALA`, `CALENDAR`, `TIMER`, `POEMS`, `LEARN`, `FOUR_THOUGHTS` (the four thoughts card that leads Home, and its timed practice), `FOUR_THOUGHTS_LAUNCH` (the launch screen turns the logo and shows one of the four thoughts, the next one each launch; off, it shows the tagline), `REFUGE` (the refuge counter on Home; it uses the four thoughts' image), `BODHICITTA` (bodhicitta and its counter on Home; it uses the four thoughts' image), `VAJRASATTVA` (the Vajrasattva practice and its counter on Home), `MANDALA` (the mandala offering and its counter on Home), `GURU_YOGA` (guru yoga and its counter on Home; it uses the four thoughts' image), `PRACTICE_PATH` (the Practice tab is a path of the counted practices, which leave Home; off, it is the hub of plans and chants), `HOME_PRACTICES` (the shortcuts row and My practices on Home; the Practice tab keeps its own), `HOME_VERSE` (the verse of the day on Home; the phone's verse widget stays), `HOME_SHARE` (the block in Home's feed that asks to share the app and give feedback), `FLOATING_NAV` (the tabs float in a frosted pill; off, the bar is attached to the bottom edge). Sign-in, onboarding, notifications, Home and Me have none.

A new feature in a community app goes behind a new switch, off for `webuddhist` and `template`, so it can be offered to the mother app.
