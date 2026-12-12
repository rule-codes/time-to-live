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
        // SAFETY: the store is Sendable and holds its own lock; the suite runs serialized.
        nonisolated(unsafe) static let store: Policy.Store<Int, Int> = {
            let store = Policy.Store<Int, Int>(capacity: 4)
            store.insert(1, forKey: 1, ttl: Self.policy)
            return store
        }()

        @Test
        func `Hand count of TTL.Store.init(capacity:) makes no allocation`() {
            Self.record("TTL.Store.init(capacity:)", expected: 0) {
                Benchmark.consume(Policy.Store<Int, Int>(capacity: 4))
            }
        }

        @Test
        func `Hand count of TTL.Store.insert(_:forKey:ttl:) makes no allocation`() {
            Self.record("TTL.Store.insert(_:forKey:ttl:)", expected: 0) {
                Self.store.insert(1, forKey: 1, ttl: Self.policy)
            }
        }

        @Test
        func `Hand count of TTL.Store.insert(_:forKey:ttl:at:) makes no allocation`() {
            Self.record("TTL.Store.insert(_:forKey:ttl:at:)", expected: 0) {
                Self.store.insert(1, forKey: 1, ttl: Self.policy, at: Self.start)
            }
        }

        @Test
        func `Hand count of TTL.Store.value(forKey:at:) makes no allocation`() {
            Self.record("TTL.Store.value(forKey:at:)", expected: 0) {
                Benchmark.consume(Self.store.value(forKey: 1, at: Self.start))
            }
        }

        @Test
        func `Hand count of TTL.Store.remove(forKey:) makes no allocation`() {
            Self.record("TTL.Store.remove(forKey:)", expected: 0) {
                Benchmark.consume(Self.store.remove(forKey: 2))
            }
        }

        @Test
        func `Hand count of TTL.Store.prune(at:) makes no allocation`() {
            Self.record("TTL.Store.prune(at:)", expected: 0) {
                Self.store.prune(at: Self.start)
            }
        }

        @Test
        func `Hand count of TTL.Store.removeAll() makes no allocation`() {
            let store = Policy.Store<Int, Int>(capacity: 4)
            Self.record("TTL.Store.removeAll()", expected: 0) {
                store.removeAll()
            }
        }

        @Test
        func `Hand count of TTL.Store.count makes no allocation`() {
            Self.record("TTL.Store.count", expected: 0) {
                Benchmark.consume(Self.store.count)
            }
        }

        @Test
        func `Hand count of TTL.Store.isEmpty makes no allocation`() {
            Self.record("TTL.Store.isEmpty", expected: 0) {
                Benchmark.consume(Self.store.isEmpty)
            }
        }
    }
#endif
