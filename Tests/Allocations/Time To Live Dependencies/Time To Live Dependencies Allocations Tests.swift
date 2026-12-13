#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Clock_Concurrency
    import Clock_Dependency
    import Dependency
    import Testing
    import Time_To_Live
    import Time_To_Live_Dependencies
    import Time_To_Live_Store

    extension Allocations {
        typealias Instant = Clock.`Any`<Swift.Duration>.Instant

        // SAFETY: made once and never mutated; the suite runs serialized.
        nonisolated(unsafe) static let clock: Clock.`Any`<Swift.Duration> = Clock.`Any`(Clock.Immediate())
        // SAFETY: made once and never mutated; the suite runs serialized.
        nonisolated(unsafe) static let policy: TTL<Instant> = TTL(.seconds(1), from: Self.clock.now)
        static let store: TTL<Instant>.Store<Int, Int> = TTL<Instant>.Store<Int, Int>(capacity: 4)

        static func counting(_ call: Swift.String, expected: Swift.UInt, _ body: () -> Swift.Void) {
            withDependencies {
                $0.clock = Self.clock
            } operation: {
                Self.record(call, expected: expected, body)
            }
        }

        static func counting(_ call: Swift.String, expected: Swift.UInt, _ body: () async -> Swift.Void) {
            withDependencies {
                $0.clock = Self.clock
            } operation: {
                Self.record(call, expected: expected, body)
            }
        }

        @Test
        func `Hand count of TTL.isExpired() makes the allocations of the clock lookup`() {
            Self.counting("TTL.isExpired()", expected: 2) {
                Benchmark.consume(Self.policy.isExpired())
            }
        }

        @Test
        func `Hand count of TTL.Store.insert(_:forKey:expiresIn:) makes the allocations of the clock lookup`() {
            Self.counting("TTL.Store.insert(_:forKey:expiresIn:)", expected: 2) {
                await Self.store.insert(1, forKey: 1, expiresIn: .seconds(10))
            }
        }

        @Test
        func `Hand count of TTL.Store.value(forKey:) makes the allocations of the clock lookup`() {
            Self.counting("TTL.Store.value(forKey:)", expected: 2) {
                Benchmark.consume(await Self.store.value(forKey: 1))
            }
        }

        @Test
        func `Hand count of TTL.Store.prune() makes the allocations of the clock lookup`() {
            Self.counting("TTL.Store.prune()", expected: 2) {
                await Self.store.prune()
            }
        }
    }
#endif
