<p align="center"><img src="assets/strict-v3-banner.svg" alt="ScrollRevive Strict V3 — original by sebvannistel, modifications by SehyPX" width="100%"></p>

<p align="center">Enhanced mouse wheel filtering for persistent encoder faults.</p>

## 01 / What's new

- **Strict direction filtering** — Strict mode is enabled by default, with stronger confirmation of direction changes.
- **Timing-based confirmation** — rejects short bursts using both tick count and elapsed time.
- **Post-pause protection** — opposite-direction input is evaluated even after a pause.
- **Early reversal recovery** — sustained direction changes can be accepted before the lock expires.
- **Adjustable filtering** — configure lock time, confirmation ticks and confirmation window.
- **Adaptive mode retained** — the original adaptive filtering remains available.
- **Updated diagnostics** — shows confirmation settings and blocked-event rates, not a measured hardware error rate.

## 02 / Download

<p align="center">
<a href="https://github.com/SehyPX/ScrollRevive/releases/download/v3.0.0/ScrollRevive-Strict-V3-Setup.exe"><img src="assets/strict-v3-setup.svg" width="46%" alt="Installer — Download"></a>
<a href="https://github.com/SehyPX/ScrollRevive/releases/download/v3.0.0/ScrollRevive-Strict-V3-Portable.exe"><img src="assets/strict-v3-portable.svg" width="46%" alt="Portable — Download"></a>
</p>

## 03 / Usage

1. Launch ScrollRevive-Strict-V3 and select settings in the tray menu.
2. Start with the settings below, then test your mouse and adjust as needed.

| Setting | Recommended | Available values |
| :--- | :--- | :--- |
| Strict lock time | **250 ms** | 100, 150, 175, 250, 325, 400, 600 ms |
| Strict confirmation ticks | **3** | 2, 3, 4, 5 |
| Strict confirmation window | **150 ms** | 80, 150, 250 ms |

Higher confirmation requirements can improve stability at the cost of responsiveness. A longer confirmation window allows more time to collect candidate ticks; 80 ms disables early reversal recovery.

## 04 / How it works

ScrollRevive Strict V3 evaluates the direction and timing of scroll events before accepting a new direction. Once established, same-direction input passes normally and clears any pending reversal candidate.

<img src="assets/strict-v3-filtering.svg" width="100%" alt="Illustration of false reversal ticks being suppressed while established direction is preserved">

A candidate must meet the configured tick count within the confirmation window and span at least **35 ms**. During the direction lock, early recovery requires at least **5 consecutive ticks spanning 90 ms**. Candidate ticks that are blocked are discarded, not replayed.

<img src="assets/strict-v3-timing.svg" width="100%" alt="Three ticks within 8 ms are blocked; three spanning 40 ms can confirm a reversal after the lock expires">

With the default settings and an expired direction lock, three ticks spanning 40 ms can confirm a new direction; three within 8 ms cannot. These examples come from the included regression tests; diagrams are illustrations, not benchmark data.

### Limitations

This is a software workaround, not a physical encoder repair. Initial ticks and short or slow intentional reversals may be suppressed. Longer faulty bursts may still be accepted. Confirmation settings are session-local. No new dependencies or networking are introduced by this fork.

### Credits & license

Original project: [sebvannistel/ScrollRevive](https://github.com/sebvannistel/ScrollRevive). Strict V3 modifications by [SehyPX](https://github.com/SehyPX).

Distributed under the original [MIT License](LICENSE).

<p align="center"><img src="assets/strict-v3-footer.svg" width="100%" alt="Imperfect hardware. Refined input."></p>



# ScrollRevive

<p align="center">
  <img src="assets/ScrollRevive.png" width="220" alt="ScrollRevive mouse-and-shield icon">
</p>

<p align="center">
  <a href="https://github.com/sebvannistel/ScrollRevive/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/sebvannistel/ScrollRevive"></a>
  <a href="https://github.com/sebvannistel/ScrollRevive/actions/workflows/build.yml"><img alt="Build status" src="https://github.com/sebvannistel/ScrollRevive/actions/workflows/build.yml/badge.svg"></a>
  <img alt="Windows 10 and 11" src="https://img.shields.io/badge/Windows-10%20%7C%2011-0078D4?logo=windows">
  <a href="LICENSE"><img alt="MIT License" src="https://img.shields.io/badge/license-MIT-green.svg"></a>
</p>

**Fix a worn mouse wheel without opening the mouse or guessing debounce
settings. ScrollRevive learns your wheel automatically.**

Install it once and leave it running in the tray. ScrollRevive learns the
timing of false reverse ticks from a worn encoder and blocks them before they
reach your browser, terminal, or other applications.

**No AutoHotkey. No threshold guessing. No administrator rights. No telemetry.**

> Current status: **v0.2.0 early public release.** It has been validated with a
> real faulty USB mouse and automated trace replay; reports from more mouse
> models are welcome.

<p align="center">
  <img src="assets/before-after.gif" width="820" alt="Illustrated replay showing a false reverse scroll tick without filtering and the same tick blocked by ScrollRevive">
</p>

The animation replays the direction pattern seen with a worn encoder. It is an
illustration of recorded input, not a performance benchmark.

## Download

[**Download installer**](https://github.com/sebvannistel/ScrollRevive/releases/latest/download/ScrollReviveSetup.exe)
·
[**Download portable ZIP**](https://github.com/sebvannistel/ScrollRevive/releases/latest/download/ScrollRevive-portable.zip)
·
[View all releases](https://github.com/sebvannistel/ScrollRevive/releases)

## Install

Download [**`ScrollReviveSetup.exe`**](https://github.com/sebvannistel/ScrollRevive/releases/latest/download/ScrollReviveSetup.exe)
and run it.

The installer:

- Requires no administrator rights.
- Installs only for the current Windows account.
- Enables automatic startup by default.
- Waits five seconds at sign-in so other mouse utilities can initialize first.
- Launches ScrollRevive after installation.
- Registers ScrollRevive in Windows **Installed apps** for normal uninstallation.

Because releases are currently unsigned, Windows SmartScreen may show a
warning. The complete source, automated Windows build, and SHA-256 checksums
are available so every binary can be independently verified.

### Portable use

Download [**`ScrollRevive-portable.zip`**](https://github.com/sebvannistel/ScrollRevive/releases/latest/download/ScrollRevive-portable.zip),
extract it, and run `ScrollRevive.exe`. Portable mode does not register startup
or an uninstaller.

## Why ScrollRevive?

Mechanical wheel encoders can become dirty or worn and briefly report the
opposite direction: down, down, **up**, down. A fixed-delay script can hide
that behavior, but every mouse and degree of wear is different.

ScrollRevive measures confirmed bounce patterns and derives its own lock time:

- Starts conservatively at 250 ms.
- Learns after five confirmed bounce samples.
- Uses the recent 90th-percentile bounce timing plus a safety margin.
- Stays bounded between 60 and 300 ms.
- Recognizes continued opposite input as an intentional reversal.
- Never delays ordinary same-direction scrolling.

Manual values remain available when desired, but automatic tuning is the
default. Normal users do not need to understand or choose a debounce value.

## Using ScrollRevive

ScrollRevive runs in the Windows notification area. Right-click its icon to:

- Enable or pause filtering.
- Use Adaptive mode or select a manual lock time.
- Open the live diagnostics report.
- Reset diagnostics.
- Exit.

Double-click the tray icon to open diagnostics directly.

## Live diagnostics

<p align="center">
  <img src="assets/diagnostics.png" width="920" alt="ScrollRevive live diagnostics showing adaptive timing and recent wheel events">
</p>

The diagnostics window explains what the filter is seeing instead of asking
the user to guess at a suitable threshold. It reports:

- Current automatically selected lock time.
- Raw wheel events per second.
- Total and recently blocked events.
- Confirmed encoder bounces.
- Estimated recent jank percentage.
- Median and worst confirmed bounce timing.
- Sustained intentional reversals.
- The latest 100 raw directions, deltas, timings, and decisions.

The 100-event history is an in-memory ring buffer: old entries are overwritten
and everything disappears when ScrollRevive exits. There is no growing event
log.

## Privacy

ScrollRevive has no telemetry and makes no network connections. It does not
record keys, clicks, application names, documents, URLs, or window titles.

Only wheel direction, wheel delta, timing, and the filter decision are kept in
memory for diagnostics. Local settings contain only the selected mode and
manual fallback value.

## How it works

ScrollRevive uses the standard Windows `WH_MOUSE_LL` low-level mouse hook.
Same-direction events pass through immediately. An opposite event inside the
active lock interval is suppressed as a possible bounce:

1. If the next event returns to the original direction, the isolated event is
   confirmed as encoder bounce and becomes an adaptive timing sample.
2. If a second opposite event quickly follows, the new direction is treated as
   intentional and subsequent events pass immediately.
3. If the wheel was idle longer than the lock interval, the reversal passes.

This is a software workaround. Cleaning or replacing the rotary encoder is the
permanent hardware repair.

## Validation

Every push and pull request compiles the application and installer and runs
deterministic tests against the production filter path. The suite covers:

- Normal same-direction scrolling.
- Isolated false reverse ticks.
- Fast sustained and slow intentional reversals.
- Adaptive percentile learning and its 60-300 ms bounds.
- The 100-event diagnostics limit.
- Replay of an anonymized trace captured from a genuinely faulty USB mouse.

In the included 27-event [recorded trace](tests/traces/faulty-wheel-sample.csv),
both false reverse ticks are blocked and all 25 intended events pass. This is a
regression fixture from one mouse—not a claim of universal accuracy. More
captured traces and hardware reports are welcome.

## Compatibility and limitations

- Windows 10 or Windows 11.
- Uses the classic .NET Framework already present on normal Windows systems.
- Filters the vertical wheel and Ctrl+wheel zoom.
- Does not currently filter horizontal tilt-wheel events.
- A very fast single-notch intentional reversal can resemble encoder bounce.
- The first tick of a rapidly confirmed reversal is suppressed rather than
  delayed and replayed.
- Global input-hook utilities may be treated cautiously by security software;
  ScrollRevive does not inject code or access other processes' memory.

## Build and test from source

No package manager or third-party runtime dependency is required. On Windows:

```powershell
./build.ps1
```

The build script uses the .NET Framework C# compiler included with Windows,
runs the tests, and creates:

```text
dist/ScrollRevive.exe
dist/ScrollReviveSetup.exe
dist/ScrollRevive-portable.zip
dist/SHA256SUMS.txt
```

GitHub Actions repeats that process on every push and pull request. Tags
matching `v*` create a GitHub release containing the installer, portable ZIP,
and checksums.

The optional `tools/render_readme_assets.py` documentation script requires
Pillow only when regenerating the README images; the application does not.

## Project structure

```text
assets/       icon, diagnostics preview, and before/after animation
installer/    no-admin per-user installer and uninstaller
src/          ScrollRevive application source
tests/        deterministic behavior tests and recorded input trace
tools/        optional documentation-asset generator
.github/      continuous-integration and release workflows
build.ps1     reproducible local build, test, and packaging script
```

## License

ScrollRevive is available under the [MIT License](LICENSE). You may use,
modify, redistribute, and sell copies subject only to the license notice.

Created and maintained by **sebvannistel**.
