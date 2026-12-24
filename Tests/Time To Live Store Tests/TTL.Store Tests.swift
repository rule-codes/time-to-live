#if Store
    import Testing
    import Time
    import Time_To_Live
    import Time_To_Live_Store

    enum `TTL.Store Tests` {}

    extension `TTL.Store Tests` {
        @Suite
        struct `TTL Store Tests` {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
            @Suite struct Integration {}
        }
    }

    extension `TTL.Store Tests`.`TTL Store Tests` {
        @Suite
        struct Lookup {
            @Test(.timeLimit(.minutes(1)))
            func `returns a live value`() async throws {
                let t0 = Time.Instant(secondsSinceUnixEpoch: 1_000_000)
                let store = TTL<Time.Instant>.Store<String, Int>()

                await store.insert(42, forKey: "answer", ttl: TTL(.seconds(60), from: t0))

                #expect(await store.value(forKey: "answer", at: t0) == 42)
                #expect(await store.value(forKey: "missing", at: t0) == nil)
            }

            @Test(.timeLimit(.minutes(1)))
            func `a policy with no expiration never expires`() async throws {
                let t0 = Time.Instant(secondsSinceUnixEpoch: 1_000_000)
                let store = TTL<Time.Instant>.Store<String, Int>()

                await store.insert(7, forKey: "eternal", ttl: TTL(nil, from: t0))

                #expect(await store.value(forKey: "eternal", at: t0) == 7)
                #expect(await store.value(forKey: "eternal", at: t0.advanced(by: .seconds(10_000))) == 7)
            }
        }

        @Suite
        struct Expiry {
            @Test(.timeLimit(.minutes(1)))
            func `an expired value is absent and removed on lookup`() async throws {
                let t0 = Time.Instant(secondsSinceUnixEpoch: 1_000_000)
                let store = TTL<Time.Instant>.Store<String, Int>()

                await store.insert(1, forKey: "a", ttl: TTL(.seconds(10), from: t0))
                #expect(await store.count == 1)

                #expect(await store.value(forKey: "a", at: t0.advanced(by: .seconds(5))) == 1)

                #expect(await store.value(forKey: "a", at: t0.advanced(by: .seconds(20))) == nil)
                #expect(await store.count == 0)
            }

            @Test(.timeLimit(.minutes(1)))
            func `prune removes only the expired entries`() async throws {
                let t0 = Time.Instant(secondsSinceUnixEpoch: 1_000_000)
                let store = TTL<Time.Instant>.Store<String, Int>()

                await store.insert(1, forKey: "short", ttl: TTL(.seconds(10), from: t0))
                await store.insert(2, forKey: "long", ttl: TTL(.seconds(100), from: t0))
                await store.insert(3, forKey: "eternal", ttl: TTL(nil, from: t0))
                #expect(await store.count == 3)

                await store.prune(at: t0.advanced(by: .seconds(50)))

                #expect(await store.count == 2)
                #expect(await store.value(forKey: "short", at: t0.advanced(by: .seconds(50))) == nil)
                #expect(await store.value(forKey: "long", at: t0.advanced(by: .seconds(50))) == 2)
                #expect(await store.value(forKey: "eternal", at: t0.advanced(by: .seconds(50))) == 3)
            }
        }

        @Suite
        struct Removal {
            @Test(.timeLimit(.minutes(1)))
            func `remove returns and removes the entry`() async throws {
                let t0 = Time.Instant(secondsSinceUnixEpoch: 1_000_000)
                let store = TTL<Time.Instant>.Store<String, Int>()

                await store.insert(9, forKey: "k", ttl: TTL(nil, from: t0))

                #expect(await store.remove(forKey: "k") == 9)
                #expect(await store.remove(forKey: "k") == nil)
                #expect(await store.value(forKey: "k", at: t0) == nil)
            }

            @Test(.timeLimit(.minutes(1)))
            func `removeAll empties the store`() async throws {
                let t0 = Time.Instant(secondsSinceUnixEpoch: 1_000_000)
                let store = TTL<Time.Instant>.Store<String, Int>()

                await store.insert(1, forKey: "a", ttl: TTL(nil, from: t0))
                await store.insert(2, forKey: "b", ttl: TTL(nil, from: t0))
                #expect(await !store.isEmpty)

                await store.removeAll()
                #expect(await store.isEmpty)
                #expect(await store.count == 0)
            }
        }

        @Suite
        struct Capacity {
            @Test(.timeLimit(.minutes(1)))
            func `inserting a new key at capacity evicts the oldest`() async throws {
                let t0 = Time.Instant(secondsSinceUnixEpoch: 1_000_000)
                let store = TTL<Time.Instant>.Store<String, Int>(capacity: 2)

                await store.insert(1, forKey: "a", ttl: TTL(nil, from: t0))
                await store.insert(2, forKey: "b", ttl: TTL(nil, from: t0))
                await store.insert(3, forKey: "c", ttl: TTL(nil, from: t0))

                #expect(await store.count == 2)
                #expect(await store.value(forKey: "a", at: t0) == nil)
                #expect(await store.value(forKey: "b", at: t0) == 2)
                #expect(await store.value(forKey: "c", at: t0) == 3)
            }

            @Test(.timeLimit(.minutes(1)))
            func `a new key at capacity drops the expired entries before the oldest`() async throws {
                let t0 = Time.Instant(secondsSinceUnixEpoch: 1_000_000)
                let later = t0.advanced(by: .seconds(20))
                let store = TTL<Time.Instant>.Store<String, Int>(capacity: 2)

                await store.insert(1, forKey: "a", ttl: TTL(.seconds(60), from: t0), at: t0)
                await store.insert(2, forKey: "b", ttl: TTL(.seconds(10), from: t0), at: t0)
                await store.insert(3, forKey: "c", ttl: TTL(.seconds(60), from: later), at: later)

                #expect(await store.value(forKey: "a", at: later) == 1)
                #expect(await store.value(forKey: "b", at: later) == nil)
                #expect(await store.value(forKey: "c", at: later) == 3)
            }

            @Test(.timeLimit(.minutes(1)))
            func `replacing an existing key does not evict`() async throws {
                let t0 = Time.Instant(secondsSinceUnixEpoch: 1_000_000)
                let store = TTL<Time.Instant>.Store<String, Int>(capacity: 2)

                await store.insert(1, forKey: "a", ttl: TTL(nil, from: t0))
                await store.insert(2, forKey: "b", ttl: TTL(nil, from: t0))
                await store.insert(20, forKey: "b", ttl: TTL(nil, from: t0))

                #expect(await store.count == 2)
                #expect(await store.value(forKey: "a", at: t0) == 1)
                #expect(await store.value(forKey: "b", at: t0) == 20)
            }
        }
    }
#endif
