# 0003 One Flutter codebase for Android and Windows

- Status: proposed
- Date: 2026-12-23
- Decides: D-01
- Accepted by:

## Context

The product needs a full Android client and a Windows client for the cashier's computer (F-OFF-004), both Arabic and right-to-left (F-LIC-001), both working with no connection (F-OFF-001), on low-end phones and older computers (Q-10). It is delivered as a direct APK and a Windows installer (F-LIC-002). Almost every one of the 175 features appears on both clients, and one owner builds them through Claude Code.

Two criteria decide between options that would all work: the tools must be usable from Syria (C-09), and Claude Code must be able to build, run and see the result on this Windows machine.

What shops run is an assumption (Q-10). The only figures found are web-traffic shares for the whole country, not for shops: in November 2026, [Windows 11 had 58.9%, Windows 10 40.0% and Windows 7 1.0%](https://gs.statcounter.com/windows-version-market-share/desktop/syrian-arab-republic); [Android 11 to 16 made up 82%](https://gs.statcounter.com/android-version-market-share/mobile/syrian-arab-republic), and the page does not break down the remaining 18%.

## Options considered

- **A. Flutter, one codebase.** One language (Dart) and one interface toolkit that draws its own controls, so a screen looks the same on both platforms.
- **B. Kotlin with Compose Multiplatform, one codebase.** Android's own language and toolkit; on Windows it runs on a bundled Java runtime.
- **C. Two native clients: Kotlin on Android, C# on Windows.** The best fit to each system and the most mature Windows desktop toolkit. Every screen and every business rule is written, tested and kept identical twice.
- **D. Web interface in a shell (Tauri).** The largest supply of interface libraries, and Claude's strongest tooling is for browsers. On a cheap or old phone the interface runs in whatever system web component the phone has, so behaviour varies by phone. The [test documentation](https://v2.tauri.app/develop/tests/webdriver/) covers desktop only.

React Native was left out early: its Windows version is [a separate project](https://microsoft.github.io/react-native-windows/docs/getting-started) (0.85) with its own tooling and release schedule.

| | A. Flutter | B. Compose | C. Two clients | D. Tauri |
|---|---|---|---|---|
| Written once | yes | yes | no | yes |
| Oldest Android supported | [7.0 (API 24)](https://docs.flutter.dev/reference/supported-platforms) | [5.0 (API 21)](https://kotlinlang.org/docs/multiplatform/compose-compatibility-and-versioning.html) | our choice | [7.0 (API 24)](https://v2.tauri.app/distribute/google-play/) |
| Oldest Windows supported | [10, 64-bit](https://docs.flutter.dev/reference/supported-platforms) | [10, 64-bit](https://kotlinlang.org/docs/multiplatform/compose-compatibility-and-versioning.html) | 7 is possible with an old toolkit | needs [WebView2](https://v2.tauri.app/start/prerequisites/) |
| Arabic | correct in the trial | [open caret faults with mixed direction and Arabic digits](https://kotlinlang.org/docs/multiplatform/compose-rtl.html) | native on each | native in the web component |
| Whole-journey test on both platforms from one file | yes, seen in the trial | by running the suite on each target; the shared test API is [marked experimental](https://kotlinlang.org/docs/multiplatform/compose-test.html) | no, two suites | desktop only |
| Installed on this machine already | yes | Java, Gradle and Android tools yes | Android yes, a current .NET no | Rust yes |

### Trial in throwaway code

The same screen (title, IMEI field with the Luhn check, error text, save button, list with a Latin model name, an IMEI and an SYP price inside Arabic text) was written in A and in B outside this repository. No code from it is kept.

**A. Flutter 3.41.2 (the version installed here), seen working:**

- One end-to-end test file passed unchanged on the Windows application (35 s with the build) and on an Android emulator (38 s with the build).
- Two image tests, at 360 x 640 and 1024 x 640, passed with no window open. The phone image was opened: Arabic shaping, mirroring, and the order of the IMEI, the model name and the price are correct. The image drew an empty box in place of an icon until its font is loaded in the test.
- Release size: 13.0 MB (32-bit ARM) and 15.4 MB (64-bit ARM) per APK; 28 MB for the Windows folder before an installer.
- Opening the release build on the emulator: 1.1 to 1.2 s, and 1.7 s the first time, with 75 MB of memory. On Windows the window appeared in under 0.5 s with 112 MB. This machine is fast, so these figures compare options; they do not predict a cheap phone.

**B. Compose Multiplatform 1.13.0, not finished:** the first attempt failed because the Android plugin needs a newer Gradle than the one installed, which is a version mismatch in the trial and not a fault of Compose. The second was still downloading its compiler and libraries over a link of about 200 KB/s when this was written. B was therefore judged on its documentation, not on a run.

### Available from Syria

All options need the Android tools from `dl.google.com`. The only tracker found, a volunteer project, reports [Android Studio partly available, with `dl.google.com` downloads failing from Syria](https://unblocksyria.com/en/services/android-studio) (December 2026), so this does not separate the options. It reports [pub.dev, Flutter's package registry, as available](https://unblocksyria.com/en/services/pub-dev) and [Maven Central, which B and C also need for everything, as partly available](https://unblocksyria.com/en/services/maven-central) (both November 2026). Flutter [documents how to switch to mirror servers](https://docs.flutter.dev/community/china) with two settings. None of this was tested from inside Syria. The finished product needs none of these services at run time.

## Decision

We will build both clients from one Flutter codebase. It is written once, it was seen working and testable on both platforms on this machine, and it rests on the package registry with the best reported access from Syria. B is the close second: it is written once too, and loses on its open Arabic caret faults, an experimental shared test API and a heavier Java runtime on Windows.

- **Minimum Android: 7.0 (API 24)**, with a build for older 32-bit processors as well as 64-bit.
- **Minimum Windows: 10, 64-bit.** Windows 7 and 8, and 32-bit Windows, are not supported.
- The Flutter version is pinned in the repository and installed separately from the owner's other projects. It starts from the current stable line (3.50 at the time of writing).

## Consequences

- One rule, one screen and one test serve both clients, and a fix reaches both at once.
- Flutter draws its own controls: Windows conventions (keyboard shortcuts, dense tables, focus order, right-click) do not come free and must be designed and tested. The cashier screen is where this will cost most.
- Packages for Windows hardware are fewer and less proven than for Android. Thermal printing and USB scanning on Windows are the largest unknown; D-09 must try them on real devices before the design depends on them.
- Low-level Android or Windows features need small pieces of Kotlin or C++.
- A shop whose computer runs Windows 7 or a 32-bit Windows cannot use the Windows client; it can use a phone.
- Flutter is steered by one company. The business rules are therefore kept in plain Dart with no dependency on the interface toolkit.
- Flutter [turned on a new drawing engine for Windows by default in 3.47](https://docs.flutter.dev/perf/impeller). The trial ran 3.41.2, before that change, so behaviour on old graphics hardware is unproven.
- Out of reach of this decision but found on the way: Google will [extend developer verification worldwide from 2027](https://developer.android.com/developer-verification). An APK from an unverified developer then installs only through a warning flow with a one-day wait, and [Syria is not a listed country for developer registration](https://support.google.com/googleplay/android-developer/answer/9306917). It affects every option equally, and F-LIC-002 and D-11.

## Confirmation

- The walking skeleton of M0 builds, runs and passes the same journey on Windows and on the Android emulator from this codebase.
- A check in `scripts/verify.mjs` fails when the business-rule package imports the interface toolkit, and when the installed Flutter version differs from the pinned one. Added in step 3 of M0 (Harness).
- The minimum versions are written once in the build files and checked by the same script.

## Revisit when

- D-09 finds that a common thermal printer cannot be driven from Flutter on Windows, even with a small native piece.
- Shop visits (Q-10) show that more than a few shops depend on Windows 7, 32-bit Windows or an Android older than 7.0.
- The real application takes longer than about three seconds to open, or scrolls badly, on the reference low-end phone.
