# The Memory Box, iPad app

The same booth as `index-with-saving.html`, wrapped in a small iPad app (iPadOS 16 or later). What the app adds:

- Everything guests keep goes straight into the Files app: On My iPad > The Memory Box > (names and date) > `Album` or `Not sent by guest`. No share window, nothing to export.
- Sent pictures and videos are also added to an album called The Memory Box in Photos. Turn this off in Saved items.
- "Print it" prints straight to the printer chosen in the Printing settings.
- It opens with no internet, stays awake, and reopens itself if the page stops.

## Files
- `MemoryBox.swiftpm/Package.swift`: name, version, permissions. Set your own `bundleIdentifier` before publishing.
- `Booth.swift` shows the page and answers it, `Album.swift` saves files and adds to Photos, `BoothPrinter.swift` prints.
- `Resources/booth.html` is the booth page. `Resources/bridge.js` links the page to the app as `window.boothApp`. In Safari that is missing and the page works as before.

## Putting it on an iPad
- The first time it opens, the iPad asks about the camera, microphone and Photos. Tap Allow, and for Photos choose Allow Full Access.
- To try it: copy `MemoryBox.swiftpm` to the iPad, open it in Apple's free Swift Playgrounds app and tap Run.
- To install it like a normal app: an Apple Developer account (paid, yearly), then upload from Swift Playgrounds or Xcode and install with TestFlight.

## Test build
Each push to `ipad-app` builds the app on GitHub and tries saving and sending on a simulated iPad (`.github/workflows/ipad-app.yml`, `selftest.js`). It publishes nothing.
