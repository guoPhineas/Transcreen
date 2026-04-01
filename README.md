# Transcreen

A macOS hover-translation utility with a floating control window and a menu bar toggle.

## Features
- Hover to translate text near the cursor without covering the original.
- Floating control window stays on top and is draggable.
- Menu bar item for quick enable/disable and quit.

## Requirements
- macOS 26 or later (Translation framework).
- Screen Recording permission for OCR.
- Accessibility permission for hover monitoring.

## Quick Start
1. Open the project in Xcode.
2. Run the app.
3. Grant Screen Recording and Accessibility permissions when prompted.
4. Enable translation from the control window or menu bar.

## Notes
- OCR runs only after a brief hover delay.
- Translation is asynchronous to keep UI responsive.
