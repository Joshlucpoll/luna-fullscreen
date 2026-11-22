# Luna Fullscreen

A personal iPad wrapper for [Amazon Luna](https://luna.amazon.com). It runs Luna in a full-screen `WKWebView` with the status bar and home indicator hidden, which iPadOS doesn't allow for Safari web apps.

- Hides the status bar and auto-hides the home indicator. iPad only, landscape only, iOS 17+.
- Makes Luna think it runs as an installed PWA (`navigator.standalone` and `display-mode: standalone`).
- Opens pop-ups, such as Amazon sign-in, in the same view.

## Build

- **Xcode:** open `LunaFullscreen.xcodeproj`, set your signing team, and run on the iPad.
- **SideStore:** run `scripts/build-ipa.sh` to build an unsigned `LunaFullscreen.ipa`, then add it in SideStore.
- **Project changes:** edit `project.yml`, then run `xcodegen generate`.
- **App icon:** run `swift scripts/make-icon.swift LunaFullscreen/Assets.xcassets/AppIcon.appiconset/AppIcon.png`.

For personal use only. Luna and its logo are Amazon trademarks.
