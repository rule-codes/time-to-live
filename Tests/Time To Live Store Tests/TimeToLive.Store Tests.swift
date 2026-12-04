#if Store
    import Testing
    import Time
    import Time_To_Live
    import Time_To_Live_Store

    enum `TimeToLive.Store Tests` {}

    extension `TimeToLive.Store Tests` {
        @Suite
        struct `TimeToLive Store Tests` {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
            @Suite struct Integration {}
        }
    }

    extension `TimeToLive.Store Tests`.`TimeToLive Store Tests` {
        @Suite
        struct Lookup {
            @Test
            func `returns a live value`() throws {
                let t0 = Time.Instant(secondsSinceUnixEpoch: 1_000_000)
                let store = TimeToLive<Time.Instant>.Store<String, Int>()

                store.insert(42, forKey: "answer", ttl: TimeToLive(.seconds(60), from: t0))

                #expect(store.value(forKey: "answer", at: t0) == 42)
                #expect(store.value(forKey: "missing", at: t0) == nil)
            }

            @Test
            func `a policy with no expiration never expires`() throws {
                let t0 = Time.Instant(secondsSinceUnixEpoch: 1_000_000)
                let store = TimeToLive<Time.Instant>.Store<String, Int>()

                store.insert(7, forKey: "eternal", ttl: TimeToLive(nil, from: t0))

                #expect(store.value(forKey: "eternal", at: t0) == 7)
                #expect(store.value(forKey: "eternal", at: t0.advanced(by: .seconds(10_000))) == 7)
            }
        }

        @Suite
        struct Expiry {
            @Test
            func `an expired value is absent and removed on lookup`() throws {
                let t0 = Time.Instant(secondsSinceUnixEpoch: 1_000_000)
                let store = TimeToLive<Time.Instant>.Store<String, Int>()

                store.insert(1, forKey: "a", ttl: TimeToLive(.seconds(10), from: t0))
                #expect(store.count == 1)

                #expect(store.value(forKey: "a", at: t0.advanced(by: .seconds(5))) == 1)

                #expect(store.value(forKey: "a", at: t0.advanced(by: .seconds(20))) == nil)
                #expect(store.count == 0)
            }

            @Test
            func `prune removes only the expired entries`() throws {
                let t0 = Time.Instant(secondsSinceUnixEpoch: 1_000_000)
                let store = TimeToLive<Time.Instant>.Store<String, Int>()

                store.insert(1, forKey: "short", ttl: TimeToLive(.seconds(10), from: t0))
                store.insert(2, forKey: "long", ttl: TimeToLive(.seconds(100), from: t0))
                store.insert(3, forKey: "eternal", ttl: TimeToLive(nil, from: t0))
                #expect(store.count == 3)

                store.prune(at: t0.advanced(by: .seconds(50)))

                #expect(store.count == 2)
                #expect(store.value(forKey: "short", at: t0.advanced(by: .seconds(50))) == nil)
                #expect(store.value(forKey: "long", at: t0.advanced(by: .seconds(50))) == 2)
                #expect(store.value(forKey: "eternal", at: t0.advanced(by: .seconds(50))) == 3)
            }
        }

        @Suite
        struct Removal {
            @Test
            func `remove returns and removes the entry`() throws {
                let t0 = Time.Instant(secondsSinceUnixEpoch: 1_000_000)
                let store = TimeToLive<Time.Instant>.Store<String, Int>()

                store.insert(9, forKey: "k", ttl: TimeToLive(nil, from: t0))

                #expect(store.remove(forKey: "k") == 9)
                #expect(store.remove(forKey: "k") == nil)
                #expect(store.value(forKey: "k", at: t0) == nil)
            }

            @Test
            func `removeAll empties the store`() throws {
                let t0 = Time.Instant(secondsSinceUnixEpoch: 1_000_000)
                let store = TimeToLive<Time.Instant>.Store<String, Int>()

                store.insert(1, forKey: "a", ttl: TimeToLive(nil, from: t0))
                store.insert(2, forKey: "b", ttl: TimeToLive(nil, from: t0))
                #expect(!store.isEmpty)

                store.removeAll()
                #expect(store.isEmpty)
                #expect(store.count == 0)
            }
        }

        @Suite
        struct Capacity {
            @Test
            func `inserting a new key at capacity evicts the oldest`() throws {
                let t0 = Time.Instant(secondsSinceUnixEpoch: 1_000_000)
                let store = TimeToLive<Time.Instant>.Store<String, Int>(capacity: 2)

                store.insert(1, forKey: "a", ttl: TimeToLive(nil, from: t0))
                store.insert(2, forKey: "b", ttl: TimeToLive(nil, from: t0))
                store.insert(3, forKey: "c", ttl: TimeToLive(nil, from: t0))

                #expect(store.count == 2)
                #expect(store.value(forKey: "a", at: t0) == nil)
                #expect(store.value(forKey: "b", at: t0) == 2)
                #expect(store.value(forKey: "c", at: t0) == 3)
            }

            @Test
            func `replacing an existing key does not evict`() throws {
                let t0 = Time.Instant(secondsSinceUnixEpoch: 1_000_000)
                let store = TimeToLive<Time.Instant>.Store<String, Int>(capacity: 2)

                store.insert(1, forKey: "a", ttl: TimeToLive(nil, from: t0))
                store.insert(2, forKey: "b", ttl: TimeToLive(nil, from: t0))
                store.insert(20, forKey: "b", ttl: TimeToLive(nil, from: t0))

                #expect(store.count == 2)
                #expect(store.value(forKey: "a", at: t0) == 1)
                #expect(store.value(forKey: "b", at: t0) == 20)
            }
        }
    }
#endif
