#if Store
    public import Cache
    public import Cardinal
    public import Lock
    public import Time_To_Live

    extension TTL {

        @frozen public struct Store<Key: Hashable & Sendable, Value: Sendable>: Sendable {
            @usableFromInline internal let cache: Lock<Cache<Key, Entry>.Bounded>

            public init(capacity: Cardinal = 1000) {
                self.cache = Lock(Cache<Key, Entry>.Bounded(capacity: capacity))
            }
        }
    }

    extension TTL.Store {

        public func insert(_ value: Value, forKey key: Key, ttl: TTL<Instant>) {
            cache.withLock { $0.insert(Entry(value: value, ttl: ttl), forKey: key) }
        }

        public func insert(_ value: Value, forKey key: Key, ttl: TTL<Instant>, at instant: Instant) {
            cache.withLock { cache in
                if cache.count >= Int(clamping: cache.capacity), cache.value(forKey: key) == nil {
                    cache.filter { _, entry in !entry.ttl.isExpired(at: instant) }
                }
                cache.insert(Entry(value: value, ttl: ttl), forKey: key)
            }
        }
    }

    extension TTL.Store {

        public func value(forKey key: Key, at instant: Instant) -> Value? {
            cache.withLock { cache in
                guard let entry = cache.value(forKey: key) else { return nil }
                guard !entry.ttl.isExpired(at: instant) else {
                    cache.removeValue(forKey: key)
                    return nil
                }
                return entry.value
            }
        }
    }

    extension TTL.Store {

        @discardableResult
        public func remove(forKey key: Key) -> Value? {
            cache.withLock { $0.removeValue(forKey: key)?.value }
        }

        public func prune(at instant: Instant) {
            cache.withLock { cache in
                cache.filter { _, entry in !entry.ttl.isExpired(at: instant) }
            }
        }

        public func removeAll() {
            cache.withLock { $0.removeAll() }
        }
    }

    extension TTL.Store {

        public var count: Int {
            cache.withLock { $0.count }
        }

        public var isEmpty: Bool {
            cache.withLock { $0.isEmpty }
        }
    }
#endif
