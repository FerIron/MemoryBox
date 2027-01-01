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

## Voice messages and printing (31 Dec 2026)
Both only in `index-with-saving.html`; not committed or published. Tested on PC with a simulated camera, microphone and upload, not on an iPad or a real printer.
- Voice (stage 9): third print on the choose screen, then one "voice card" (`.voice-card`) through ready, recording, review and share, with the guest's voice drawn on it. Microphone only, never the camera; it is released before review so the iPad plays back at full volume. Files are `.m4a` in Safari. A lost microphone keeps what was recorded.
- `allow` still only means photo/video (`photo`, `video`, `both`, `none`) because the live page shares these settings; voice is `voiceOn`. Saved setups start with voice off, a new iPad with all three on. Use `kinds()`, not `allow`. Maximum length: `voiceMax` (60 s).
- Review and share no longer reset while a voice message or video is playing. Video review had no play button (`controls=""` counts as off in this runtime); fixed. `!important` in inline styles is dropped too: put it in the stylesheet.
- Printing: Canon Selphy, 100 x 148 mm postcards. `printOn` (Printing tab, off by default) adds "Print it" for pictures. It opens the iPad's print window; a web page can't print silently. `makeSheet` draws the whole picture with a white edge, never cropped; names go underneath only when the frame is off. Test picture: Printing tab, or `design/selphy-test-picture.jpg`.
- To check on the iPad: playback volume, voice file opening on a phone, and that one postcard comes out borderless.
- Photo strip: `photoStyle` (`single` or `strip`, Printing tab; single by default). Four pictures in a row, one strip on screen and by QR, two matching strips per postcard to cut apart. Guests choose the look (plain, flowers, lights: the welcome scenes drawn by `decoArt`) and the bottom (logo or the couple's initials); both go back to plain and logo for the next guest. `initials()` reads the welcome names line and needs two names; otherwise that choice is hidden. Photo frames and frame shape don't apply to strips.
- Keeping a strip saves it (mode `strip`) plus its four full pictures without decoration, for the hosts.
- The Selphy printed a hand-made strip from this PC without reported errors (about 70 s); the booth's own Print button is still untested on the iPad.

## Settings screens (stage 10, 31 Dec 2026)
In `index-with-saving.html` only; not committed or published. Tested on PC, not on an iPad. Polished with the unslop plugin; brand, fonts and setting keys are unchanged.
- Tabs: Templates, Names and words (`event`), Background (`back`), Photo frame, Camera (`capture`), Sharing, Printing (`printing`), Saved items, This iPad (`kiosk`). All guest wording and button names are in Names and words.
- Layout classes: `.set` with `.set-title` for a section, `.rows` / `.row` for a setting with its control on the right, `.pair` and `.trio` for fields. `.toggle` inside `.rows` draws a switch.
- Hidden corners are picked on a small iPad drawing (`.ipad`). Hold times show seconds but are still stored in ms.
- Picture, border and crop controls only show once there is a picture or border.
- Next: stage 11, performance, accessibility and the final iPad check.

## Guest checklist from the owner (31 Dec 2026)
Replaces the strip flow and the last screen described above.
- Pictures: guests pick a layout first (`LAYOUTS`: card of 4, strip of 4, strip of 3), then the look (plain, flowers, lights) and the bottom (logo, initials, plain). `photoStyle` is now `strip` by default ("Card or strip"); "One picture" still exists in Printing. A card prints alone, turned to fill one upright postcard; strips print in pairs.
- "Send it to us" no longer opens the iPad share sheet. Every kept item is still saved on the iPad first; sending marks it `sent: true`. The export ZIP has two folders, `Album` and `Not sent by guest`. After sending, the main button becomes Homepage (was Done).
- Video has no QR code and is never uploaded. Voice messages keep theirs.

## Performance and accessibility (stage 11, 31 Dec 2026)
- Measured on PC: nothing runs while the booth waits, memory stays level over 8 guests in a row, camera and temporary files are released. Nothing loads from outside except the chosen upload service.
- Fixed: 10 failed requests at every start (use `sc-camel-src`, not `src`, for bound images), two viewport tags, page name and language. A script error no longer shows guests a red box; it only shows over the settings. Settings say so when the iPad is out of space.
- Screen readers: every screen has a heading and takes focus there. Text contrast and 44px touch targets checked on every screen, look and colour preset.
- To check on a real iPad: camera and mirror, voice playback volume, a real Cloudinary upload and QR scan, AirPrint to the Selphy (card and strip, borderless), export to Files, a full evening on power, VoiceOver once through.

## iPad app (branch `ipad-app`, 31 Dec 2026)
- `docs/product-brief` stays the Safari version. The app lives in `ipad-app/`; see its README.
- It is a thin native shell around the same page, not a rewrite. `booth.html` is a copy of `index-with-saving.html` plus `APP` branches, so a fix to the Safari page has to be made in both.
- Files are the record: no database in the app. Whether an item was sent is the folder it sits in, and its type and time are in its name. The booth never deletes anything; that is done in Files.
- Settings are also kept in a file, because an iPad can clear a page's storage when space is short.
- Tested on PC with a stand-in for the iPad side: card, strip, video, voice, printing, full iPad, send button off, settings recovery. GitHub builds the app on every push to `ipad-app` and runs `ipad-app/selftest.js` in it on a simulated iPad: saving, sending, a 4 MB file and the settings copy pass. Still to check on a real iPad: camera, the Photos album, the Selphy.
- Before an App Store or TestFlight upload: own bundle identifier, and a privacy file covering free-space and saved-preference use.
