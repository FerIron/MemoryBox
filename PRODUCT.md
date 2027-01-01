# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

The target is the web page running in Safari on an iPad. The owner chose to stay on the web for now; a native iPad app is not current scope.

## Stack

The web version is designed in Claude Design (claude.ai) and exported as single bundled HTML files. The exports are not practical to edit by hand; web changes belong in the Claude Design project.

## Users

- **Event guests (primary on screen).** People of all ages at weddings and other events, including older guests and children, walking up to an iPad and using it without help. Their job: leave a photo or message for the hosts and take a copy with them.
- **The operator.** The Memory Box is a rental service. The owner's team brings the iPad, sets it up for each event, and takes it home. Their job: tailor the booth to the event quickly, confirm it works at the venue, and trust it to run unattended.
- **The hosts (paying clients).** Couples and event hosts who hire the service. They receive the memories; they do not configure the booth.

## Product Purpose

The Memory Box is a rented iPad booth where event guests leave keepsakes for the hosts. Success means guests of any age finish without help, every kept item reaches the guest by QR code, is also saved on the iPad, and reaches the hosts as one collection after the event, and the booth feels made for that event.

## Positioning

- **Three in one:** photo, video, and voice messages from a single station.
- **Tailored to each event:** names, wording, colours, backgrounds, borders, and frames are set per event.
- **Instant take-home:** guests leave with their keepsake by scanning a QR code.

## Operating Context

- Runs full screen, unattended, on an operator-supplied iPad at the venue.
- Venue Wi-Fi may be weak. Capturing and keeping must still work when the connection is poor.
- Current guest flow: welcome screen, choose photo or video, get ready, countdown or recording, review (keep, retake, discard), then QR code and save. It returns to the welcome screen when idle.
- Operator settings open by long-pressing a corner of the welcome screen, so guests cannot reach them mid-session.

## Capabilities and Constraints

Baseline: `index.html` on `origin/main`, chosen by the owner as the version going forward.

**In the baseline**
- Photo and video capture with a countdown, mirroring, flash, and minimum/maximum video length (defaults 5 and 30 seconds).
- Optional keepsake frame with names, top and bottom lines, and date.
- Review step: nothing is sent until the guest taps keep.
- QR sharing through Cloudinary (photo and video), ImgBB (photo only), the operator's own server, or a free temporary host. The operator can test the QR before an event.
- Per-event settings, ready-made looks, and saved templates, stored only on that iPad.

**Added in `index-with-saving.html` (built from the baseline; the owner confirmed saving, reopening, export, video playback, and offline saving on an iPad on 2026-12-27)**
- Every kept item is saved in the browser's storage on the iPad before it is uploaded.
- Operator settings have a "Saved items" tab: export as ZIP files of about 150 MB, confirm each file arrived, then clear exported items. A web page cannot save silently to Photos.

**Required, not yet in the baseline**
- Voice messages. A version exists on the `fixes-asha` branch.
- The Memory Box name and logo (see Brand Commitments).
- Keeping and sharing that tolerate weak Wi-Fi. Kept items are now safe on the iPad, but a failed upload is not retried, so an offline guest still gets no QR code.

**Requirements**
- Running costs should be as close to free as possible, including hosting, guest links, and the gallery.
- Each guest gets a QR code for their own photo, video, or voice message.
- The QR code must work reliably at a live event. The app's own help text calls the free temporary host unreliable for this.
- When the venue is offline, the guest still gets a QR code straight away. Its link starts working once the iPad is online and has uploaded the item, so the link must be known before the upload, and must say the item is on its way until then.
- Every kept item is saved on the iPad first. After the event, the operator's team exports the collection, puts it in Google Drive if needed, and makes the hosts' link themselves. An automatic gallery is optional, only if it turns out easier.
- The full collection is for hosts only: its link or QR code is never shown to guests on the booth, and a guest's own link must not lead to it.

**Open decisions**
- How long shared media stays online, who can open it, and how guests are told.
- Hosting for the guest links. Cloudinary Free is the proposed choice because the baseline already supports it (25 credits a month, no card needed, per its docs on 2026-12-27); not yet tested with the owner's account.

## Brand Commitments

- The name "The Memory Box", with the descriptor "Photobooth & Audiobook", is final.
- The logo is final. It appears as an embedded image in `index.html` on `fixes-asha`; the uncommitted `test.html` has a separately drawn version. Confirm which is the master and get the original file before using it.
- "Photo Mirror" is an old working name found in exports; do not use it in the product.

## Evidence on Hand

- Working web versions in this repository: `index.html` on `origin/main` and `fixes-asha`, plus older `test*.html` files.
- Four ready-made looks in the baseline: Classic Gold, Toy Box, Party, Midnight.
- No testimonials, client names, event photos, pricing, or usage figures were found. Do not invent them.

## Product Principles

1. A guest who has never seen it should finish without help.
2. Never lose a memory: capture and keep first, share when the connection allows.
3. The event is the star: the hosts' names, words, and look lead.
4. Guests stay in control: nothing is kept or sent until they say so.
5. Operator setup is quick, checkable before guests arrive, and out of guests' reach.

## Accessibility & Inclusion

Must suit guests of all ages, including older guests and children: large touch targets, readable text, and simple steps. No formal accessibility standard has been set.
