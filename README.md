# Orange Paper

<img src="HN/Assets.xcassets/AppIcon.appiconset/AppIcon.png" alt="Orange Paper app icon" width="128">

A calm Hacker News reader for iPhone and iPad, written in SwiftUI with no third-party packages.

[![CI](https://github.com/wyattjoh/orange-paper/actions/workflows/ci.yml/badge.svg)](https://github.com/wyattjoh/orange-paper/actions/workflows/ci.yml)

<img src="docs/unfolded.jpg" alt="The story list beside a comment thread on an unfolded iPhone" width="100%">

<p>
  <img src="docs/stories.jpg" alt="The story list" width="49%">
  <img src="docs/comments.jpg" alt="A comment thread" width="49%">
</p>

The stories and people in these screenshots are invented.

## Features

- Top, New, Best, Ask and Show feeds from the [official Hacker News API](https://github.com/HackerNews/API)
- Threaded comments
- Articles as clean reader text or as the original web page
- Bookmarks that sync through iCloud
- Home Screen, Lock Screen and StandBy widgets for any feed, including saved stories
- A layout that adapts between a single stack and a sidebar, including when a foldable iPhone opens
- Blocked people, muted words, and reports to the Hacker News moderators
- A choice of tint, font and paper grain background

## Building

You need Xcode 27.3 and [mise](https://mise.jdx.dev), which installs the pinned version of [XcodeGen](https://github.com/yonaskolb/XcodeGen). The app runs on iOS 27.1 or later.

```sh
mise install
mise exec -- xcodegen generate
open HN.xcodeproj
```

The Xcode project is generated from `project.yml` and isn't checked in, so run `xcodegen generate` again after changing that file or adding sources.

To run on a device, change `DEVELOPMENT_TEAM`, the bundle identifiers and the app group in `project.yml` to your own. The app group also appears in `HN/API/StoryCache.swift` and `HN/Models/AppTint.swift`.

CI checks formatting and builds for the simulator. To check formatting yourself:

```sh
xcrun swift-format lint --strict --recursive HN HNWidgets
```

Get help in [SUPPORT.md](SUPPORT.md), and read the [privacy policy](PRIVACY.md).

## License

[MIT](LICENSE). The bundled Paper Mono font is under the [SIL Open Font License](HN/Fonts/PaperMono-OFL.txt).

This is an unofficial app and isn't affiliated with Y Combinator or Hacker News.
