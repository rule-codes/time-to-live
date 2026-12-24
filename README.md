# time-to-live

Use this package when values should stop being served after a set time, and you want to decide expiry against an instant you pass in, from any clock.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/time-to-live", branch: "main")`
- `.product(name: "Time To Live", package: "time-to-live")`
- `.product(name: "Time To Live Store", package: "time-to-live")`, which needs `traits: ["Store"]` on the `.package` line
- `.product(name: "Time To Live Dependency", package: "time-to-live")`, which needs `traits: ["Dependency"]` on the `.package` line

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
