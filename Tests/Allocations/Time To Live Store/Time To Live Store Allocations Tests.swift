#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Testing
    import Time_To_Live
    import Time_To_Live_Store

    extension Allocations {
        typealias Policy = TTL<ContinuousClock.Instant>

        // SAFETY: made once and never mutated; the suite runs serialized.
        nonisolated(unsafe) static let start: ContinuousClock.Instant = ContinuousClock.now
        // SAFETY: made once and never mutated; the suite runs serialized.
        nonisolated(unsafe) static let policy: Policy = Policy(.seconds(1), from: Self.start)
        static let store: Policy.Store<Int, Int> = Policy.Store<Int, Int>(capacity: 4)

        @Test
        func `Hand count of TTL.Store.init(capacity:) makes one allocation, the actor`() {
            Self.record("TTL.Store.init(capacity:)", expected: 1) {
                Benchmark.consume(Policy.Store<Int, Int>(capacity: 4))
            }
        }

        @Test
        func `Hand count of TTL.Store.insert(_:forKey:ttl:) makes no allocation`() {
            Self.record("TTL.Store.insert(_:forKey:ttl:)", expected: 0) {
                await Self.store.insert(1, forKey: 1, ttl: Self.policy)
            }
        }

        @Test
        func `Hand count of TTL.Store.insert(_:forKey:ttl:at:) makes no allocation`() {
            Self.record("TTL.Store.insert(_:forKey:ttl:at:)", expected: 0) {
                await Self.store.insert(1, forKey: 1, ttl: Self.policy, at: Self.start)
            }
        }

        @Test
        func `Hand count of TTL.Store.value(forKey:at:) makes no allocation`() {
            Self.record("TTL.Store.value(forKey:at:)", expected: 0) {
                Benchmark.consume(await Self.store.value(forKey: 1, at: Self.start))
            }
        }

        @Test
        func `Hand count of TTL.Store.remove(forKey:) makes no allocation`() {
            Self.record("TTL.Store.remove(forKey:)", expected: 0) {
                Benchmark.consume(await Self.store.remove(forKey: 2))
            }
        }

        @Test
        func `Hand count of TTL.Store.prune(at:) makes no allocation`() {
            Self.record("TTL.Store.prune(at:)", expected: 0) {
                await Self.store.prune(at: Self.start)
            }
        }

        @Test
        func `Hand count of TTL.Store.removeAll() makes no allocation`() {
            let store = Policy.Store<Int, Int>(capacity: 4)
            Self.record("TTL.Store.removeAll()", expected: 0) {
                await store.removeAll()
            }
        }

        @Test
        func `Hand count of TTL.Store.count makes no allocation`() {
            Self.record("TTL.Store.count", expected: 0) {
                Benchmark.consume(await Self.store.count)
            }
        }

        @Test
        func `Hand count of TTL.Store.isEmpty makes no allocation`() {
            Self.record("TTL.Store.isEmpty", expected: 0) {
                Benchmark.consume(await Self.store.isEmpty)
            }
        }
    }
#endif
