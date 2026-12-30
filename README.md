# time-to-live

Use this package when values should stop being served after a set time, and you want to decide expiry against an instant you pass in, from any clock.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/time-to-live", branch: "main")`
- `.product(name: "Time To Live", package: "time-to-live")`
- `.product(name: "Time To Live Store", package: "time-to-live")`, which needs `traits: ["Store"]` on the `.package` line
- `.product(name: "Time To Live Dependency", package: "time-to-live")`, which needs `traits: ["Dependency"]` on the `.package` line

Module `Async` here has the same name as the one of vapor/core; to use both, write:

`.product(name: "Async", package: "core", moduleAliases: ["Async": "VaporAsync"])`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Time To Live` (library)
- `Time To Live Store` (library)
- `Time To Live Dependency` (library)

## Traits

- `Store`
- `Dependency`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Time_To_Live

- `TTL` (typealias)
- `Time To Live` (struct)

### Time_To_Live_Store

- `Store` (enum)
- `Time To Live.Store` (class)
