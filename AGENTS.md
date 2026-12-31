# HN

A SwiftUI Hacker News reader for iPhone and iPad, with a widget extension.

## Commands

- Generate the Xcode project: `mise exec -- xcodegen generate`. `HN.xcodeproj`, the Info.plists and the entitlements all come from `project.yml`, so make changes there.
- Format: `xcrun swift-format format --in-place --recursive HN HNWidgets`
- Lint: `xcrun swift-format lint --strict --recursive HN HNWidgets`
- Build: `xcodebuild build -project HN.xcodeproj -scheme HN -destination 'generic/platform=iOS Simulator' -derivedDataPath .build/DerivedData CODE_SIGNING_ALLOWED=NO`

There are no tests. CI (`.github/workflows/ci.yml`) runs the lint and the build.

## Conventions

- The widget extension shares code by listing individual `HN/` files under its target in `project.yml`. Add a file there when widget code starts to depend on it.
- Use `appFont(_:weight:)` instead of `font(_:)`, so text follows the reader's chosen font.
- Previews and screenshots use the invented stories in `HN/Samples`, never real posts.

## Merging

Merging a pull request to `main` is routine once CI is green on its head commit. Rebase to merge: `gh pr merge --rebase`.
