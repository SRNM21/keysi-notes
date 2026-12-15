# Changelog

All notable changes to **Keysi Notes** will be documented in this file.

## [1.1.0] - 2026-12-16

### Added
- **Press Back Again to Exit:** Pressing back on a root screen now shows a *"Press back again to exit"* prompt and requires a second back press within 2 seconds to exit the app, while keeping normal back navigation for pushed pages and open drawers.
- **Dark Mode on About Page:** The About screen now follows the app's active Light/Dark theme, including dark-mode surface, typography, link colors, and matching system status/navigation bar styling.

### Security
- **Vault PIN Required Before Restoring Backups:** Restoring a backup now requires verifying your current 4-digit Vault PIN before opening the file picker, preventing unauthorized users from replacing your current data (while still prompting for the backup's original PIN during decryption).

### Fixed
- **Disallow Duplicate Folder Names:** Creating or renaming folders now rejects duplicate names (case-insensitive, whitespace-trimmed, and reserving `All`) with inline validation feedback while still allowing you to keep or re-case a folder's own name when editing.
- **Add Reminder Spacing Polish:** Updated the Add Reminder screen's bottom action row to use uniform padding.

### Maintenance
- Added `skills-lock.json` to `.gitignore` and removed it from Git tracking.

## [1.0.2] - 2026-12-15

### Changed
- **Poppins Typography:** Switched the app-wide font family from DynaPuff to Poppins for improved readability across light and dark themes.

### Fixed
- **Home Folder Filter Strip Layout Fix:** Fixed alignment, horizontal clipping, spacing, large text-scale behavior, and reduced-motion scrolling for the folder filter bar on the Home screen.
