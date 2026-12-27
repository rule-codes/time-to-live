#if Store
    import Testing
    import Time
    import Time_To_Live
    import Time_To_Live_Store

    enum `TTL.Store Boundary Tests` {}

    extension `TTL.Store Boundary Tests` {
        @Suite
        struct `TTL Store boundaries` {
            private static let t0 = Time.Instant(secondsSinceUnixEpoch: 1_000_000)

            @Test(.timeLimit(.minutes(1)))
            func `a value is gone at exactly its expiration`() async {
                let store = TTL<Time.Instant>.Store<String, Int>()
                await store.insert(1, forKey: "a", ttl: TTL(.seconds(10), from: Self.t0))

                #expect(await store.value(forKey: "a", at: Self.t0.advanced(by: .seconds(10))) == nil)
                #expect(await store.isEmpty)
            }

            @Test(.timeLimit(.minutes(1)))
            func `re-inserting a key replaces its value and expiration`() async {
                let store = TTL<Time.Instant>.Store<String, Int>()
                await store.insert(1, forKey: "a", ttl: TTL(.seconds(10), from: Self.t0))
                await store.insert(2, forKey: "a", ttl: TTL(.seconds(100), from: Self.t0))

                #expect(await store.count == 1)
                #expect(await store.value(forKey: "a", at: Self.t0.advanced(by: .seconds(50))) == 2)
            }

            @Test(.timeLimit(.minutes(1)))
            func `the store never holds more entries than its capacity`() async {
                let store = TTL<Time.Instant>.Store<Int, Int>(capacity: 2)
                for key in (0..<5) {
                    await store.insert(key, forKey: key, ttl: TTL(from: Self.t0))
                }

                #expect(await store.count == 2)
            }

            @Test(.timeLimit(.minutes(1)))
            func `inserting into a full store evicts expired entries before a live one`() async {
                let store = TTL<Time.Instant>.Store<String, Int>(capacity: 2)
                await store.insert(1, forKey: "live", ttl: TTL(.seconds(100), from: Self.t0))
                await store.insert(2, forKey: "expired", ttl: TTL(.seconds(10), from: Self.t0))

                let now = Self.t0.advanced(by: .seconds(50))
                await store.insert(3, forKey: "new", ttl: TTL(.seconds(100), from: now), at: now)

                #expect(await store.count == 2)
                #expect(await store.value(forKey: "live", at: now) == 1)
                #expect(await store.value(forKey: "new", at: now) == 3)
            }

            @Test(.timeLimit(.minutes(1)))
            func `inserting into a full store with only live entries evicts the oldest`() async {
                let store = TTL<Time.Instant>.Store<String, Int>(capacity: 2)
                await store.insert(1, forKey: "first", ttl: TTL(.seconds(100), from: Self.t0), at: Self.t0)
                await store.insert(2, forKey: "second", ttl: TTL(.seconds(100), from: Self.t0), at: Self.t0)
                await store.insert(3, forKey: "third", ttl: TTL(.seconds(100), from: Self.t0), at: Self.t0)

                #expect(await store.count == 2)
                #expect(await store.value(forKey: "first", at: Self.t0) == nil)
                #expect(await store.value(forKey: "third", at: Self.t0) == 3)
            }

            @Test(.timeLimit(.minutes(1)))
            func `a store of capacity zero holds nothing`() async {
                let store = TTL<Time.Instant>.Store<String, Int>(capacity: 0)
                await store.insert(1, forKey: "a", ttl: TTL(from: Self.t0))
                await store.insert(2, forKey: "b", ttl: TTL(from: Self.t0), at: Self.t0)
                await store.prune(at: Self.t0)

                #expect(await store.value(forKey: "a", at: Self.t0) == nil)
                #expect(await store.remove(forKey: "b") == nil)
                #expect(await store.count == 0)
                #expect(await store.isEmpty)
            }

            @Test(.timeLimit(.minutes(1)))
            func `pruning an empty store is a no-op`() async {
                let store = TTL<Time.Instant>.Store<String, Int>()
                await store.prune(at: Self.t0)

                #expect(await store.isEmpty)
            }
        }
    }
#endif
