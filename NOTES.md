# Notes

## Architecture
- The pages are single bundled HTML exports from Claude Design. The app's markup and code sit JSON-encoded in `<script type="__bundler/template">`: decode, edit the targeted part, re-encode (escape `</`). A new Claude Design export overwrites these edits.
- Kept items are stored in IndexedDB `memoryBox.keepsakes` before upload; export is ZIP files of about 150 MB.
- Both pages share settings in `localStorage`.
- This PC has no Node or Python; use Perl or PowerShell.
- The GitHub repo and Pages site are public. Don't push private notes.

## Progress (2026-12-27)
- `index.html` (live booth): unchanged.
- `index-with-saving.html`: on `main`, adds iPad saving and export; owner confirmed it works on an iPad.
- PRODUCT.md, CLAUDE.md, NOTES.md: uncommitted on `docs/product-brief`.
- Design review: `.impeccable/critique/` (21/40).

## Next
- Fix: guests can change event wording; countdown shows more than the photo keeps; reload opens settings.
- Make the saving version the live page.
- Upload retry for offline QR codes (needs a Cloudinary account).

## Improvement plan (approved 2026-12-27, keeping cream and gold)
Base: `index-with-saving.html` (has Cloudinary, templates, iPad saving). Keep the cream and gold look; bring only the logo (in dark ink) and voice messages over from `fixes-asha`. Not an Expo project. Work on a copy; one stage at a time, with before/after screenshots at 1180x820 and 820x1180 and a regression pass of photo, video, keep, save, export.

1. Event safety (no visual change): guests can't edit event wording; reload opens welcome; countdown shows the saved crop; whole welcome screen starts.
2. Shared styles: cream and gold colours, type scale, buttons, spacing.
3. Welcome. 4. Choose. 5. Camera setup, countdown, recording. 6. Review. 7. Share, upload failure, offline. 8. Loading and camera errors. 9. Voice message. 10. Settings.
11. Performance and accessibility pass, then final audit and iPad check.

### Progress
- iPad runs in **landscape** at events: design and test at 1180x820 first; portrait only has to not break.
- 2026-12-27 Stage 1 done in `index-with-saving.html` (not committed or published). Guests can no longer edit frame words or colours: these live in settings, Photo frame, with a preview drawn by the same code that prints. Guests can still turn the frame off or change its style, for their session only. Sample wording (`ENTER NAMES`, `ADD A NAME`, `08 · 23 · 2026`) is never printed. A reload opens the welcome screen; hold the settings corner (bottom right by default) to reach settings. Only an iPad that was never set up opens settings by itself. Countdown and recording show the saved crop. The whole welcome screen starts, except the hidden corners.
- Fixed: the update step crashed on every change because the runtime passes only previous props. This had also broken the Tile background.
- QR: read back from the screen for photo and video, each matching its own upload. The free host shows guests a third-party page with ads and deletes files after about an hour, so use Cloudinary at events. A real Cloudinary upload is still untested: it needs the owner's account.
- 2026-12-27 Stage 2 done in `index-with-saving.html` (not committed or published). Shared styles sit in the last `<style>` block of the template. Tokens: `--gold` fill means "do this"; gold outline and tint (`aria-pressed="true"`) means "selected"; `--text`, `--line`, `--fill`, `--danger` switch from dark guest screens to cream settings by themselves. Type: Cormorant Garamond titles (`title`, `title-lg`, `title-sm`), Jost for the rest, sentence case, 15px minimum. Buttons: `btn` with `btn-primary`, `btn-quiet`, `btn-danger`, plus `btn-lg`; also `option`, `toggle`, `tab`, `field`, `panel`. Use these on new screens instead of inline styles. The printed photo frame and the welcome seal were left alone.
- 2026-12-27 Stages 3 to 6 done in `index-with-saving.html` (not committed or published): welcome, choose, camera, review.
  - Logo: trimmed transparent PNG from the branded version, embedded in the CSS as a mask (`.logo`), so it takes each event's ink colour.
  - The event's paper, ink and accent now cover the welcome and choose screens. Camera, review and share stay dark.
  - Photo frame: one drawing (`frameArt`, `drawOverlay`) feeds the live view, the photo, the video and the settings preview. Long wording shrinks to fit. Change the frame there only.
  - Countdown and recording controls sit beside the picture (below it in portrait), never on top of it.
  - Discard needs a second tap within 4 seconds.
- 2026-12-27 Start prompt is plain text at bottom centre, not a button (the whole screen starts).
- 2026-12-27 Stages 7 to 11 paused, nothing written. The owner asked for a new art direction first: `design/welcome-directions.html` (local mockups: Fill light, Four exposures, Signed). Don't restyle the app until one is approved.
- 2026-12-27 Owner chose the **Signed** direction (guest book page, handwritten names, blue ink). It replaces "keep cream and gold". Welcome screen built in `index-with-saving.html` (not committed or published); other screens wait for the owner's OK.
  - `signPage(W, H)` draws the page as SVG for both the welcome screen and the settings preview. Names sit on the ruled lines, shrink to fit and split over two lines when that is larger. An old setup with the date in the first line is swapped automatically. Rules hide when a background picture is set.
  - Fonts Mrs Saint Delafield and Schibsted Grotesk (Open Font License) are embedded. Cormorant and Jost remain on the screens not redone yet.
  - New "Signed" template and "Blue" palette are the defaults for a new iPad; saved setups keep their own colours.
- 2026-12-27 Owner likes the handwritten names but not the lined paper: wants it more professional and festive for weddings. Mockups in `design/welcome-weddings.html` (A Evening lights, B Garden, C Petals). App unchanged until one is picked.

## Welcome backgrounds (27 Dec 2026)
- Five looks drawn in code (`SCENES` / `paintScene`): Evening lights (default for a new iPad), Garden, Petals, Black and gold, White and gold (balloons). They replace the lined paper.
- Setting `scene` holds the decoration, separately from `bgImage`: with a picture uploaded, the decoration is drawn on top without its colour wash. Picking one never changes names or wording.
- Uploading a picture sets light or dark text from the picture's brightness; removing it restores the look's colours.
- Long couples' names go on three lines with the "&" centred between them.
- Setups saved before this keep a plain colour (`scene: 'none'`).
- Only in `index-with-saving.html`. Tested on PC with a simulated camera and upload, not on a real iPad.
- Names font: setting `nameFont` (`NAME_FONTS`): Handwritten, Classic (Cormorant Garamond), Modern (Jost Light). All were already embedded. Applies to the names on the welcome screen only; saved templates keep it.
- Welcome layout is measured, not fixed: names and date shrink and move to stay between the decoration and the start prompt (`signPage`, `sceneLift`). Check it at 1180x690 (Safari bars showing) as well as 1180x820. Date font follows the names font: Cormorant Garamond, or Jost with Modern.

## Choose, camera and review in the event look (27 Dec 2026)
- One shared background layer sits behind welcome, choose, loading, camera setup and review; the decoration lifts on the camera and review screens. Countdown and recording use the plain event colour. An uploaded picture is softened to at least 74% after the welcome screen.
- Guest buttons (`.guest`): one solid main button, everything else underlined words, in the date font. No pills or outlined boxes. Owner finds those "too AI"; don't bring them back.
- Choose is two photo prints with captions in the names font. The frame switch and three boxes became four small drawings: Ring, Bar, Corners, None.
- Settings and share use Schibsted Grotesk instead of Jost, with squarer corners.
- Share and camera error now use the event look too. Settings stay light, with the deeper of the event's paper/ink colours on buttons and selections (`hostMain`).
- Start prompt: one line at any width, smaller than the date and always in a different font from it (Schibsted Grotesk; Cormorant italic with Modern). Owner's request.
- Share screen (stage 7): plain messages for sending, slow, failed and no internet; "saved for the hosts" only appears once storage confirms it; Try again button, and it retries by itself when the internet returns. Raw link removed. Late uploads from a previous guest are ignored. Share screen waits at least 60s before resetting.
- Owner's choice: QR centred; "Send it to us" (was Save to Photos, old label upgraded automatically) is the main button, Done is secondary. It still opens the iPad share sheet; every kept item is already saved on the iPad without it.
- Loading and camera error (stage 8): permission hint and Back after 3s, gives up after 30s. Guests see one line ("ask the Memory Box team"); the likely fix and a reload button sit below for the team. Video problems offer "Take a picture instead" when both modes are on. `camRun` cancels a camera that answers after the guest has left. A missing chosen camera falls back to the default. If the camera is lost while filming, the clip so far goes to review.
