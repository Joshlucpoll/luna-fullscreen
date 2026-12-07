<p align="center">
  <img src="./assets/readme/hero.png" width="100%" alt="Luna Fullscreen: Amazon Luna running edge to edge on an iPad, with no status bar, home indicator or browser chrome">
</p>

Safari won't let a web app hide the iPad status bar or home indicator, so Luna never quite fills the screen. **Luna Fullscreen** is a tiny native wrapper that runs [Amazon Luna](https://luna.amazon.com) in a full-screen `WKWebView` and tells Luna it's an installed web app. You get the whole screen for the game.

> [!TIP]
> On Apple TV? **[luna-atv](https://github.com/Joshlucpoll/luna-atv)** brings Luna to tvOS, with native WebRTC, Siri Remote support and a Top Shelf.

## Install

The app isn't on the App Store. [SideStore](https://sidestore.io) is the easy route, because it signs the app on the iPad and refreshes it every 7 days:

1. In SideStore, go to **Browse → Sources → +** and add this source:

   ```
   https://raw.githubusercontent.com/Joshlucpoll/luna-fullscreen/main/apps.json
   ```

2. Install **Luna Fullscreen** from the source. SideStore shows new versions as updates.

AltStore reads the same source. To sideload by hand instead, download `LunaFullscreen.ipa` from the [latest release](https://github.com/Joshlucpoll/luna-fullscreen/releases/latest) and add it in SideStore under **My Apps → +**.

To run it from Xcode instead, see [Build](#build).

## What it changes

| | Safari web app | Luna Fullscreen |
|---|---|---|
| Status bar | always shown | hidden |
| Home indicator | always shown | auto-hides |
| Luna sees | a browser tab | an installed PWA (`display-mode: standalone`) |
| Auto-lock while playing with a controller | locks | stays awake |

Amazon's sign-in pop-up opens in the same view, so you never leave the app. iPad only, landscape, iOS 17+.

## Build

```sh
echo 'DEVELOPMENT_TEAM = ABCDE12345' > Local.xcconfig   # your Apple Team ID (git-ignored)
xcodegen generate                                       # after editing project.yml
open LunaFullscreen.xcodeproj
```

- `scripts/build-ipa.sh` builds the unsigned `LunaFullscreen.ipa` that SideStore uses. CI runs the same script on every change, and publishes a release when you push a version tag (`git tag v1.0.0 && git push origin v1.0.0`). The release run also adds the new version to `apps.json`.
- Without `Local.xcconfig` the project still builds, just unsigned.
- Regenerate the icon with `swift scripts/make-icon.swift LunaFullscreen/Assets.xcassets/AppIcon.appiconset/AppIcon.png`.

---

<sub>A personal project, not affiliated with Amazon. Luna and its logo are Amazon trademarks.</sub>
