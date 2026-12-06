<p align="center">
  <img src="assets/via.svg" alt="Via Icon" width="200">
</p>

<p align="center">
  <strong>Via</strong> is a lightweight coordinator abstraction for iOS navigation in <code>UIKit</code> (<code>UINavigationController</code>, iOS 13+) and <code>SwiftUI</code> (<code>NavigationStack</code>, iOS 16+).
  <br>
  <em>Simplify your navigation flow by separating state from view construction.</em>
</p>

<p align="center">
  <a href="https://github.com/israman30/Via-Navigation/actions/workflows/build.yml">
    <img alt="Build" src="https://github.com/israman30/Via-Navigation/actions/workflows/build.yml/badge.svg?branch=main&event=push">
  </a>
  <img alt="iOS 13+" src="https://img.shields.io/badge/iOS-13%2B-0A84FF">
  <img alt="SwiftUI host iOS 16+" src="https://img.shields.io/badge/SwiftUI%20host-iOS%2016%2B-0A84FF">
  <img alt="Swift 6.3" src="https://img.shields.io/badge/Swift-6.3-F05138">
</p>

# ViaNavigation

[![GitHub release](https://img.shields.io/github/v/release/israman30/Via-Navigation)](https://github.com/israman30/Via-Navigation/releases)

## Latest release: 1.1.0

### What's new

- **UIKit table-view integration**: tap a 20-row `UITableView` list and navigate to SwiftUI details through `ViaNavigatorViewController`.
- **Deep-link table actions**: open `myapp://item/:id` and replace the current stack with the matching item detail.
- **External navigation**: open HTTP, HTTPS, email, and phone destinations in the system browser or URL handler.
- **JSONPlaceholder demo**: load a user list from a network API and navigate to each detail view.
- **Navigation test preview**: exercise push, replace, set-path, back, and root-navigation behavior.
- **Cross-platform previews**: improved SwiftUI preview availability for iOS and macOS samples.
- **Platform compatibility**: documented support for iOS 13+, iOS 15–27 targets, and macOS 13+ SwiftUI hosts.

## Features

- **SwiftUI NavigationStack coordinator**: typed routes + centralized destination building (iOS 16+ host)
- **UIKit hosting**: drive a `UINavigationController` from the same coordinator model (iOS 13+)
- **UIKit table navigation**: connect 20-row `UITableView` cells to typed Via routes and SwiftUI detail views
- **TabView support**: one independent navigation stack per tab (iOS 16+ host)
- **Deep links / URL routing**: pattern matching with path/query params (single-stack + tab-aware)
- **External navigation**: open web, email, and phone destinations in the system browser or URL handler
- **Modal presentation**: sheet detents + full screen presentation via coordinator state
- **Transition customization**: push with `.native` / `.none` / `.fade` (UIKit host supports real fade)
- **Navigation title helper**: `viaNavigationTitle(..., displayMode:)` (bridged to UIKit hosting)

## Platform support

Via uses capability-based minimums rather than advertising support only for the newest iOS release:

| Platform / host | Minimum | Supported scope |
|---|---:|---|
| UIKit core / `ViaNavigatorViewController` | iOS 13 | Navigation stacks, routes, pop APIs, and UIKit presentation |
| SwiftUI `ViaNavigatorView` | iOS 16 | SwiftUI `NavigationStack` and presentation hosting |
| SwiftUI `ViaTabNavigatorView` | iOS 16 | Tab-aware navigation with independent stacks |
| macOS SwiftUI hosts | macOS 13 | SwiftUI navigation, tabs, routing, and presentation |

The package remains compatible with iOS 13 and newer. Current iOS releases—including iOS 18, iOS 26, and iOS 27—use the appropriate system APIs guarded by availability checks. iOS 15 and iOS 16 can use UIKit/core APIs where the required system framework is available; SwiftUI `NavigationStack` hosts require iOS 16+.

## Requirements

- **iOS**: 13+ (core + UIKit host), 16+ for SwiftUI hosts (`NavigationStack` / `TabView` hosts)
- **macOS**: 13+ (SwiftUI hosts)
- **Swift tools**: 6.3 (Swift 6 toolchain)

## Installation (Swift Package Manager)

- **Package URL**: `https://github.com/israman30/Via-Navigation.git`
- **Product**: `Via`
- **Xcode**: `File → Add Package Dependencies…` → paste the URL → select product `Via`.

## Documentation

Detailed setup, implementation, and usage live in [`Documentation/`](Documentation/README.md):

- **SwiftUI**: [`Documentation/SwiftUI.md`](Documentation/SwiftUI.md)
- **UIKit**: [`Documentation/UIKit.md`](Documentation/UIKit.md)
- **Authentication**: [`Documentation/Authentication.md`](Documentation/Authentication.md)
- **TabView**: [`Documentation/TabView.md`](Documentation/TabView.md)
- **DeepLink**: [`Documentation/DeepLink.md`](Documentation/DeepLink.md)
- **URLRouting**: [`Documentation/URLRouting.md`](Documentation/URLRouting.md)
- **ExternalNavigation**: [`Documentation/ExternalNavigation.md`](Documentation/ExternalNavigation.md)

## Examples / Preview

This repo includes a demo target you can run in Xcode:

- **Scheme/target**: `ViaDemoUI`
- **Screens**:
  - [`Via/Examples/SampleView.swift`](Via/Examples/SampleView.swift)
  - [`Via/Examples/AuthImplementation.swift`](Via/Examples/AuthImplementation.swift)
  - [`Via/Examples/TabSampleView.swift`](Via/Examples/TabSampleView.swift)
  - [`Via/Examples/DeepLinkSampleView.swift`](Via/Examples/DeepLinkSampleView.swift)
  - [`Via/Examples/JSONPlaceholderSampleView.swift`](Via/Examples/JSONPlaceholderSampleView.swift)
  - [`Via/Examples/NavigationTestView.swift`](Via/Examples/NavigationTestView.swift)
  - [`Via/Examples/ExternalNavigationSampleView.swift`](Via/Examples/ExternalNavigationSampleView.swift)
  - [`Via/Examples/UIKitSetupSample.swift`](Via/Examples/UIKitSetupSample.swift)
  - [`Via/Examples/UIKitImplementationSample.swift`](Via/Examples/UIKitImplementationSample.swift)

## UIKit table + deep-link example

Use a UIKit table controller as the navigation entry point, while Via owns routing and destination construction:

```swift
override func tableView(
    _ tableView: UITableView,
    didSelectRowAt indexPath: IndexPath
) {
    tableView.deselectRow(at: indexPath, animated: true)
    coordinator.navigate(to: .detail(id: indexPath.row + 1))
}
```

The `UIKitSetupSample` registers `myapp://item/:id` and validates IDs from 1 through 20:

```swift
urlRouter.register("myapp://item/:id") { request in
    guard let value = request.pathParameters["id"],
          let id = Int(value),
          (1...20).contains(id) else { return nil }
    return .replace(with: .detail(id: id))
}
```

Open it directly with:

```swift
_ = coordinator.handle(url: "myapp://item/10")
```

The complete implementation is in [`Via/Examples/UIKitSetupSample.swift`](Via/Examples/UIKitSetupSample.swift).

## External navigation

Open a website or other supported external URL without changing the app's navigation stack:

```swift
Button("Visit Via") {
    ViaExternalNavigation.openInBrowser("github.com/israman30/Via-Navigation")
}
```

Bare domains automatically receive an `https://` prefix. URL strings and `URL` values are both supported:

```swift
_ = ViaExternalNavigation.open("https://swift.org")
_ = ViaExternalNavigation.open(URL(string: "mailto:hello@example.com")!)
```

Coordinators also expose `openInBrowser(...)` and `openExternalURL(...)`. iOS/iPadOS uses the system URL handler, while macOS uses `NSWorkspace`.

See [`Documentation/ExternalNavigation.md`](Documentation/ExternalNavigation.md) for supported schemes, platform behavior, and the complete sample.

## Debugging / Troubleshooting

If you hit errors like **"No such module ..."** (or the package builds in isolation but fails in your app), try these in order.

### 1) The "Magic" reset

Before diving into settings, clear cached build data which can get corrupted:

- **Clean Build Folder**: press Command + Shift + K.
- **Nuke Derived Data**: go to Xcode Settings → Locations, click the small arrow next to the Derived Data path, and delete the contents of that folder.
- **Restart Xcode**: sometimes the IDE just needs a fresh start to re-index modules.

### 2) Verify target membership

The library might be added to the project but not assigned to the target you’re building (App, Unit Tests, etc.):

- Select your project in the Project Navigator.
- Select your Target (e.g., your app name).
- Go to the General tab.
- Scroll to **Frameworks, Libraries, and Embedded Content**.
- If your module isn’t listed, click **+** and add it.

### 3) Dependency-specific fixes

- **Swift Package Manager (SPM)**: go to File → Packages → Update to Latest Package Versions. If you’re on Xcode 16+, try disabling **Explicitly Built Modules** in Build Settings if errors persist.
- **CocoaPods**: ensure you’re opening the `.xcworkspace` file (not the `.xcodeproj`). Run `pod install` if you recently changed your `Podfile`.
- **Unit tests**: if the error is in a test file, ensure your main app target has **Enable Testability** set to **Yes** in Build Settings.

### 4) Check for naming conflicts

Ensure your project name is not identical to the module you’re trying to import (for example, naming your project “Firebase” and then trying to `import Firebase`). This can create a circular dependency that confuses the compiler.

## Contribution policy

Contributions are welcome.

- **Before you start**: open an issue describing the bug/feature and the intended approach.
- **Branching**: create a feature branch from `main` (or the default branch).
- **Code style**: keep changes small and focused; prefer clarity over cleverness.
- **Examples**: if you change the navigation API, update the demos in [`Via/Examples/`](Via/Examples/).
- **Verification**: ensure the package builds and the previews in `ViaDemoUI` still work.
- **PRs**: include a short summary and a minimal test plan (even if it’s “Run Preview X”).

## License

Via is released under the **MIT License**. See [`LICENSE`](LICENSE).