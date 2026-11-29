# Discord Mobile UI Replica

An interactive, mobile-sized Discord interface recreation built with plain HTML, CSS, and JavaScript — no frameworks or build step.

## Screens

- **Server view** — Rokori banner, server header, search, boost goal, and a collapsible searchable channel list.
- **Messages view** — friend carousel and DM list with search.
- **Conversation view** — DM thread with date separator, system message, sticker, and a working composer with emoji picker.
- **Profile sheets** — tap your avatar/name in the user bar to view and edit your own profile, or tap the info button on a DM (or a chat avatar) to view another user's profile with Add Friend, note, and activity sections.
- **Profile banner picker** — on your own profile, tap the ⋯ button to open the banner sheet. Pick a colour, a preset, or any picture in `img/banners` — the sheet lists every image in that folder (colour and image banners are free).

## Persistence and animation

- Profile edits, notes, and sent messages are saved in `localStorage` via `store.js`, so they survive a reload.
- Screens slide in on navigation, profile sheets slide up with a dimmed backdrop, and new messages animate into the thread.

## Icons

All interface icons are inline SVG from `icons.js`, drawn in a 24x24 box and coloured with `currentColor`.

- `iconEl(name, size)` returns an `<svg>` element; `iconMarkup(name, size)` returns the markup string.
- In `index.html`, an empty `<span data-icon="search" data-size="18"></span>` is filled on load by `hydrateIcons()`.
- To add an icon, put its paths in `ICON_PATHS` and use its key.

## Banners

Every picture in `img/banners` (`webp`, `png`, `jpg`, `gif`, `avif`, `svg`) is offered in the banner picker.

- `banners.js` builds the list: the names in `BANNER_MANIFEST` keep a fixed order, and the folder is also listed at runtime when the host allows it, so a new file appears on its own.
- To guarantee a new picture shows up everywhere, add its file name to `BANNER_MANIFEST` in `banners.js`.

## Run the web version

Open `index.html` in a browser, or use the project preview. No install or build is required.

## iOS app (SwiftUI)

The same app is rebuilt natively for iPhone and iPad in SwiftUI — `ios/` holds an Xcode project. Open `ios/Nitros.xcodeproj` in Xcode and run it, or let GitHub Actions build the IPA.

- `RootView.swift` — the server rail, the three screens (server, messages, chat) and the sheet layers.
- `ServerView.swift`, `MessagesView.swift`, `ChatView.swift` — the screens.
- `ProfileSheet.swift` — your profile, other users' profiles, the inline editor and notes.
- `BannerPickerSheet.swift` — the ⋯ banner menu: colour, presets and every picture in the banners folder (all free).
- `AppStore.swift` — the simple database; JSON in `UserDefaults`, so edits, notes and sent messages persist.
- `Media.swift` — bundled pictures, animated GIF playback and the banner library.
- `Icons.swift` — interface icons as SF Symbols (the iOS counterpart of `icons.js`).

Pictures live in `ios/Nitros/Assets/banners` (copied into the app bundle). The web version's SVG banners cannot be drawn by iOS, so they are rebuilt as SwiftUI gradients under the same names.

### IPA via GitHub Actions

`.github/workflows/ios.yml` runs on every push to `main` (and on demand) on a macOS runner: it makes an app icon from `img/icon.png`, builds `Nitros` for the device with code signing switched off, and uploads `Nitros-unsigned.ipa` as a workflow artifact.

Download the artifact from the run's page and install it with a sideloading tool (AltStore, Sideloadly, TrollStore) that signs it with your own Apple ID. To ship a signed build you need an Apple Developer certificate and provisioning profile — that part is not in the workflow.

