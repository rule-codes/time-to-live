#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Testing
    import Time_To_Live

    extension Allocations {
        // SAFETY: made once and never mutated; the suite runs serialized.
        nonisolated(unsafe) static let start: ContinuousClock.Instant = ContinuousClock.now
        // SAFETY: made once and never mutated; the suite runs serialized.
        nonisolated(unsafe) static let policy: TTL<ContinuousClock.Instant> = TTL(.seconds(1), from: Self.start)

        @Test
        func `TTL.init(_:from:) makes no allocation`() {
            Self.record("`Time To Live`.init(_:from:)", expected: 0) {
                Benchmark.consume(TTL<ContinuousClock.Instant>(.seconds(1), from: Self.start))
            }
        }

        @Test
        func `TTL.isExpired(at:) makes no allocation`() {
            Self.record("`Time To Live`.isExpired(at:)", expected: 0) {
                Benchmark.consume(Self.policy.isExpired(at: Self.start))
            }
        }
    }
#endif
