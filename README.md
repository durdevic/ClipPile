# ClipPile

A tiny native macOS clipboard accumulator.

## What it does

- Watches the macOS clipboard for copied text.
- Appends every copied text snippet into one continuous editable document.
- Keeps each captured clip as an internal section.
- Lets you show or hide subtle separators between captured clips.
- Copy All always copies clean text without separator lines.
- Lets you select everything normally with Command-A.
- Includes Copy All, Clear, and Pause/Resume capture.
- Persists captured sections locally between launches.

## Run

1. Open `ClipPile.xcodeproj` in Xcode.
2. Select the `ClipPile` target.
3. Choose your Apple Development Team under Signing & Capabilities if Xcode asks.
4. Press Run.

## Export a .app

For personal use, Product > Archive is not required. You can build Release and locate the generated app in Xcode's Products folder.

For distribution:

1. Set your own Bundle Identifier.
2. Select your Apple Developer Team.
3. Product > Archive.
4. In Organizer, choose Distribute App.
5. Use Developer ID for distribution outside the Mac App Store, then notarize when prompted.

## Shortcuts

- Command-A: Select all text when the editor is focused.
- Command-Shift-C: Copy all accumulated text, without separators.
- Command-Shift-S: Show/hide clip separators.
- Command-Shift-P: Pause/resume clipboard capture.

## Note

The separator toggle is primarily a viewing aid. If you edit the text while separators are hidden, the edited document becomes one section. Toggling separators without editing preserves the original section boundaries.
