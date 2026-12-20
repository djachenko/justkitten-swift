# JustKitten

A personal Swift utility belt — the code that used to live as copy-paste across my
apps and got rewritten from scratch in every new one. Published because depending
on it is easier than copying it, not because the world was waiting for another
extensions package.

Four separate products, so nothing pulls in more than it needs:

| Product | Depends on | What's inside |
|---|---|---|
| `JustKitten` | — | Foundation, CoreGraphics and `UserDefaults` conveniences |
| `JustKittenDI` | Swinject | autoregistration on parameter packs, typed keys, `@MainActor` services |
| `ParaMap` | Swinject | resolving a service with runtime values |
| `Traitor` | — | values selected by a `Hashable` trait from the current environment |

## Requirements

iOS 18 / macOS 14, Swift 6 toolchain.

## Installation

```swift
// Package.swift
.package(url: "https://github.com/djachenko/justkitten-swift.git", from: "0.2.0")
```

Then depend on the products you actually use:

```swift
.target(name: "MyApp", dependencies: [
    .product(name: "JustKitten", package: "justkitten-swift"),
    .product(name: "JustKittenDI", package: "justkitten-swift"),
])
```

## JustKitten

Sorting and picking by a key instead of by a closure pair:

```swift
words.min(by: \.count)
words.max(by: \.count)
words.sorted(by: \.count, reverse: true)
```

Clamping, for both closed and half-open ranges:

```swift
value.clamped(to: 0...10)
index.clamped(to: 0..<items.count)   // never returns count
```

JSON without the decoder boilerplate:

```swift
let config = try Config.fromJson(name: "config")      // from the bundle
let backup = try Config.fromJson(at: fileURL)
try config.toJson(at: fileURL)
```

`@Preference` — `UserDefaults` as a property wrapper, with `RawRepresentable`
and optional support:

```swift
@Preference(key: "tankSize", initialValue: 5) var tankSize: Int
@Preference(key: "theme", initialValue: Theme.system) var theme: Theme
@Preference(key: "remoteURL") var remoteURL: String?
```

The optional form has no `initialValue` — that's what makes it optional. Passing
`nil` as an initial value is not expressible, by design. It covers the types
`UserDefaults` stores natively: `Bool?`, `Int?`, `Double?`, `String?`, `Data?`.

Plus `CGPoint.distance`, `CGRect.center`, `String.removing(suffix:)`,
`TimeInterval.minutes(_:)`.

## JustKittenDI

`autoregister` without listing the argument types — parameter packs read them off
the initializer:

```swift
container.autoregister(PhotosetService.init)
container.autoregister(FeedViewModel.init)
```

Registration under a typed key rather than a string name. The key lives in
`ServiceKey.option`, so it takes part in the key's hash and equality alongside
the service type:

```swift
container.autoregister(Logger.self, key: LogCategory.feed, initializer: LoggerImpl.init)

let logger: Logger = resolver ~> LogCategory.feed
```

The key is anything conforming to Swinject's `ServiceKeyOption`, which an enum
of your own picks up in a few lines:

```swift
extension LogCategory: ServiceKeyOption {
    public var description: String { rawValue }

    public func isEqualTo(_ another: ServiceKeyOption) -> Bool {
        another as? Self == self
    }
}
```

`@MainActor` initializers, which the plain factories cannot take:

```swift
container.autoregisterOnMain(FeedViewModel.init)
container.registerOnMain(ModelContext.self) { _ in modelContainer.mainContext }
```

Swinject's factories are nonisolated, and `MainActor.assumeIsolated` is no help:
it hands the value back across an isolation boundary and therefore requires
`Sendable`, which view models and `ModelContext` are not, by design. So the
isolation is erased from the closure instead, under a `precondition` that the
resolve really happens on the main thread. Resolve such services from the main
thread — from a SwiftUI `body` or an app entry point, which is where they are
needed anyway.

## ParaMap

Swinject resolves arguments by type and wants them declared in the registration,
which couples every registration in the graph to the arguments its dependencies
happen to need. `ParaMap` takes the other route: the values go into a short-lived
child container, so anything resolved through it sees them as ordinary
dependencies.

```swift
let viewModel: DetailViewModel = resolver ~> (DetailViewModel.self, with: photosetID)
let runner: SessionRunner = resolver ~> (SessionRunner.self, with: session, logCategory)
```

Up to five values, keyed by their static types. The child container lives exactly
as long as the resolve call, so nothing leaks into the parent graph.

## Traitor

Maps a `Hashable` trait to a value and reads the current trait through an
environment closure on each access:

```swift
import Traitor

enum Layout: Hashable {
    case compact
    case regular
}

var layout = Layout.compact
let spacing = Traitor<Layout, Double>(environment: { layout })
spacing.register(value: 8, for: .compact)
spacing.register(value: 16, for: .regular)

spacing.value   // 8
layout = .regular
*spacing        // 16; prefix operator, same as spacing.value

let labels = spacing.map { "Spacing: \($0)" }
```

Unregistered traits return `nil`. `map` transforms the registered values into
a new container that shares the environment closure; subsequent registrations
remain independent.

For device-specific values, the built-in `DeviceTrait` covers `.tvOS` and
`.iOS(orientation, screen)`, with portrait/landscape and iPhone/iPad variants:

```swift
var orientation = DeviceTrait.Orientation.portrait
var screen = DeviceTrait.Screen.iPhone
let inset = Traitor<DeviceTrait, Double>(
    orientation: { orientation },
    screen: { screen }
)
inset.register(value: 24, for: .iOS(.portrait, .iPhone))
inset.register(value: 40, for: .iOS(.portrait, .iPad))

*inset          // 24
screen = .iPad
*inset          // 40
```

To share an environment across containers or select between iOS and tvOS traits,
use `TraitEnvironment { currentDeviceTrait }` and pass it to
`Traitor<DeviceTrait, Value>(environment:)`. The caller supplies the current state;
no UIKit or SwiftUI dependency is required.

Traitor is available in the working tree and has not been released yet; the
`0.2.0` release shown above does not include it. To migrate from the standalone
package, replace its package dependency with `justkitten-swift` and select
`.product(name: "Traitor", package: "justkitten-swift")`. Keep `import Traitor`
and existing API calls. The package requirements above also apply to Traitor.

## Known rough edges

- **`autoregister` crashes the compiler** when one of the initializer's parameters
  is a closure — `swift-frontend` traps in SIL while emitting a reabstraction
  thunk, with no diagnostic. Register such types explicitly with
  `container.register` until this is resolved.
- **Default parameter values are not honored.** An initializer becomes a plain
  function value, and defaults do not survive that: `init(id: String = "x")`
  makes `autoregister` look for a registered `String` and trap when there is
  none. Give such types an initializer without defaults.
- **`autoregisterOnMain` erases isolation unsafely.** The `precondition` turns a
  wrong-thread resolve into a loud trap rather than a race, but it is a
  precondition, not a proof.

## License

MIT
