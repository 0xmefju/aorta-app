# Changelog

## 0.5.3 - 2026-12-31

### Fixed

- Removed the blank gap between Suggestions and the footer by capping Suggestions at 6 and raising the popup height slightly (`615×369` at 100% scaling), so all 6 suggestions plus the Apps section and at least one app fit together across every layout.

## 0.5.2 - 2026-12-31

### Changed

- Positioned the popup higher on the screen (`2/9` down the work-area slack instead of `1/3`), matching Spotlight/Raycast placement across displays.
- Widened the Mode, Selector and Glass segmented controls in Settings and increased pill height so labels like `Hollow Frame` have comfortable padding.

## 0.5.1 - 2026-12-31

### Changed

- More compact popup size: shorter window height and sleeker 85% overall UI scaling (`615×355` at 100% Windows scaling, `765×442` at 125%, `915×529` at 150%), with Settings layout thumbnails updated to match.

## 0.5.0 - 2026-12-31

### Added

- Rebranded Aorta to **Flicklance**, with the new Twin // icon, app identity and automatic migration of existing Aorta settings, history, shortcuts and startup preference on upgrade.
- Dark and Light appearance modes: Dark (Infrared Carbon) and Light (Alabaster Ink), with adaptive Frosted and Liquid Glass backdrops for both modes.
- Six dual-mode accent colours (Infrared, Ember, Nordic, Ultraviolet, Sakura and Mercury), with legacy accent preferences mapped automatically.
- Four layouts: Standard, Compact, Split Deck (detached search bar slab above a separate results slab) and Pill (compact 64 px bar that expands when typing, pressing Down or opening Settings).
- Three row selector styles (Left Pill, Comet Fade and Hollow Frame) with an inline Enter keycap badge on the selected result.
- Inline ghost autocomplete in the search box: pressing Tab or Right Arrow at the end of the query accepts the suggested completion, and Ctrl+Z undoes it.

### Changed

- Updated the PowerShell install command and GitHub repository URLs to `0xmefju/flicklance-app` and `flicklance.exe`.
- Faster Settings scrolling (over 2× faster per frame via a cached body sprite), faster search and arrangement, faster Frosted and Liquid Glass blur, and smaller internal glass cache memory footprint.

### Fixed

- Hardened high-DPI monitor placement, multi-layout window regions, narrow Frosted Glass edges, Pill Escape collapse and IME composition handling.
- Fixed stale ghost suggestions on scroll or edits, surrogate-pair word deletion with Ctrl+Backspace, and keeping the launcher open if launching a result fails.
- Hardened data migration, atomic settings/usage/recent saves, startup registry rollback, WinHTTP request cancellation and installer download verification.

## 0.4.0 - 2026-12-30

### Added

- Suggestions before typing: the 8 apps, files and folders opened most in the last 7 days.
- Folders: find Desktop, Documents, Downloads, `%appdata%`, `%temp%` and other Windows folders by name in the system language, in English or by variable. Typed paths such as `%appdata%\Code` open directly.
- Path completion: `%appdata%\Co` suggests matching folders and files, a trailing backslash lists what is in the folder, and Tab fills the selected path into the search box.
- Time zone conversion: `1am pst to utc`, `17:00 in tokyo` and `now in new york`, with daylight rules from Windows.
- Calculator phrases: `40% of 10`, `20% off 80`, `10 is what % of 40`, `half of 10`, `sqrt 9`, factorials like `5!`, word operators like `plus` and `divided by`, and wording like `what is 2+2`.
- Your language: time zone, calculator, currency and unit words work in the Windows display language and in English, with city, country, currency and unit names from Windows. Windows apps are also found by their English names, so `calculator` finds Kalkulator and `task manager` finds Menedżer zadań while the shown name stays in the system language. System tools are found by file name too, such as `regedit` and `taskmgr`.
- Undo and redo in the search box: Ctrl+Z steps back through every edit and completion, and Ctrl+Y or Ctrl+Shift+Z steps forward.

### Changed

- Paths, application labels and currency names are right-aligned in the Main theme too, like Compact.
- Faster and lighter: names, folders, the app list and icons load from small caches checked for changes, background work and memory use are much lower, and Settings scrolling and typing repaint less. The program file is 1.25 MB, down from 1.83 MB.

### Fixed

- Typing letters outside English such as `ą`, `ł` and `€` no longer closes Aorta.
- Ctrl+Backspace in very long text, a clock moved backwards and a full usage counter no longer close Aorta.
- Long repeated queries no longer freeze typing.
- History and settings are no longer lost if their files can't be read for a moment, are never overwritten after a failed read, and survive power loss. Damaged files are moved aside as `.bak`.
- Background results arriving while a menu is open are no longer lost.
- Failed installs and updates undo themselves, leftover temporary files are cleaned up, and a failed uninstall can be retried.
- 29 currency names and several time and currency conversions, including autumn clock changes in Europe, zones without daylight saving and `$50 pln`.

## 0.3.2 - 2026-12-30

### Changed

- Redesigned the terminal installer as a card with each step, live download progress, and the install folder, Start menu and desktop status.

### Fixed

- Ctrl+A in an empty search box no longer highlights the "Search apps and files" placeholder.
- The search box repaints after every input, so selection changes and clicks no longer leave stray pixels.

## 0.3.1 - 2026-12-30

### Added

- Terminal install screen with clear steps, download progress, SHA-256 verification, install folder and shortcut status, and Aorta opens when it is done.
- Desktop shortcut on install and update.
- Start at sign-in switch in Settings. It is off on new installs and updates keep your choice.
- Settings scrolls when it does not fit, with a scrollbar, mouse wheel, drag and keyboard navigation.

### Changed

- The install command downloads `aorta.exe` directly instead of `AortaSetup.exe`, and installing no longer uses a separate setup program.

## 0.3.0 - 2026-12-30

### Added

- Built-in installer and uninstaller: Aorta installs per user without admin rights, updates in place, keeps an existing install folder, writes the font licence beside `aorta.exe`, creates a Start menu shortcut and appears in Windows Settings > Apps.
- Uninstall from Windows Settings > Apps asks whether to keep or delete settings and history.
- Existing Inno Setup installs move to the built-in installer on update.
- Fresh installs add Aorta to sign-in.

### Changed

- Replaced the Inno Setup installer with the built-in installer.
- Runs without the Microsoft Visual C++ runtime package.

## 0.2.0 - 2026-12-30

### Added

- Web search row at the end of the results: `Search the web for "..."` opens Google in the browser.
- Shortcut section in Settings to choose the global shortcut. The default is Alt+Space, with Ctrl+Alt+Space when it is taken; the box records a new combination, rejects unsupported ones and reports taken ones.
- PowerShell install command (`irm https://raw.githubusercontent.com/0xmefju/aorta-app/main/installer/install.ps1 | iex`) and a Command Prompt equivalent.

## 0.1.2 - 2026-12-30

### Changed

- Much less memory in the background: compact file index, and threads, Windows components and background services start only when needed.
- Faster opening with Liquid and Frosted glass.
- Smaller program file: smaller calculator, unit, currency and rates code, and unused font features removed.

### Fixed

- Windows system DLLs are loaded only from System32, never from the app folder or the current folder.

## 0.1.1 - 2026-12-29

### Changed

- Search the file index 13 to 131 times faster for queries of two or more letters.
- Files are scanned in parallel, alongside the app list, after the first frame is painted.
- The search box redraws only the changed part and reuses its cached background.
- Faster Liquid and Frosted glass.
- Smaller bundled font and a smaller program file.

## 0.1.0 - 2026-12-29

First release.

### Added

- Keyboard launcher opened with Alt+Space (Ctrl+Alt+Space when taken), with a tray icon, a single running copy and settings.
- Search for installed apps from the Start menu and Microsoft Store, and for files and folders in Desktop, Documents, Downloads, Pictures, Music and Videos. Matching ignores case and accents, accepts initials and skipped letters, and ranks results by past opens.
- Calculator for `+`, `-`, `*`, `/`, `^`, parentheses, percent (`200 + 15%`), decimal comma and grouped numbers (`1 000 * 2`), with exact decimals (`0.1 + 0.2` is `0.3`) and dates, versions and phone numbers left out.
- Unit conversions for length, mass, temperature, volume, area, speed, time and data (`10 km to mi`).
- Currency and cryptocurrency conversions with live exchange rates from Coinbase (`50 usd to pln`, `$50`, `€`, `£`, `₿`), with other currencies listed under the card.
- Two themes (Main and Compact), eight accent colours and three glass modes (Off, Frosted, Liquid), saved in settings.
- Enter opens the selected row or copies a card result; Ctrl+Enter shows a file or folder in Explorer; Ctrl+, opens Settings; Ctrl+A selects all; Ctrl+Backspace deletes a word.
- Per-user installer (`AortaSetup.exe`) without admin rights, with optional Start at sign-in and desktop shortcut.
