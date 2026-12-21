# Changelog

All notable changes to **Keysi Notes** will be documented in this file.

## [1.3.0] - 2026-12-22

### Added
- **Rich Block-Based Note Editor:** Unified plain notes and checklists into a single structured block editor supporting headings, bulleted and numbered lists, checklists, quotes, dividers, inline text formatting (bold, italic, underline, strikethrough, highlight), text alignment, indentation, undo/redo history, and a compact formatting toolbar.
- **Encrypted Image Attachments:** Insert images directly into notes with AES-256-GCM encryption at rest on disk, inline expand/minimize controls, a fullscreen zoomable lightbox viewer, note card image previews, automatic orphaned media cleanup, and encrypted backup/restore support for attached images.

### Changed
- **Streamlined Note Creation:** Replaced the two-option expandable FAB with a single **Create Note** button and unified note routes under `/note/new` and `/note/edit/:id`, with automatic database schema migration (v5) preserving existing notes and checklists.
- **Shared Architecture Cleanup:** Consolidated runtime environment detection, hex encoding, vault PIN verification, PIN entry UI, and sidebar menu buttons across features, and removed the deprecated `Config` facade.

### Maintenance
- Added `AGENTS.md` to `.gitignore`.

## [1.2.0] - 2026-12-16

### Added
- **In-App GitHub Releases Updater:** Keysi Notes now checks GitHub Releases on startup (and on demand via **Settings > Check for Updates**), displays a **New** badge on the Settings sidebar item, and shows a **"New version is out"** card in Settings with an **Update** button, **What's new** release notes sheet, and live in-app download progress.
- **Android In-App APK Installer Bridge:** Downloads the matching ABI `.apk` into app cache, verifies its ZIP/APK header and SHA-256 digest when provided, launches Android's Package Installer via `FileProvider` (automatically resuming after granting *"Allow from this source"* permission), and posts a tap-to-open notification once the update completes.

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
