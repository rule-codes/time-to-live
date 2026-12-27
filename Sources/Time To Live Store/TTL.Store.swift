#if Store
    public import Cache
    public import Cardinal
    public import Time_To_Live

    extension TTL {

        public actor Store<Key: Hashable & Sendable, Value: Sendable> {
            @usableFromInline internal var cache: Cache<Key, Entry>.Bounded
            private let limit: Int

            public init(capacity: Cardinal = 1000) {
                self.cache = Cache<Key, Entry>.Bounded(capacity: max(capacity, 1))
                self.limit = Int(clamping: capacity)
            }
        }
    }

    extension TTL.Store {

        public func insert(_ value: Value, forKey key: Key, ttl: TTL<Instant>) {
            guard limit > 0 else { return }
            cache.insert(Entry(value: value, ttl: ttl), forKey: key)
        }

        public func insert(_ value: Value, forKey key: Key, ttl: TTL<Instant>, at instant: Instant) {
            guard limit > 0 else { return }
            if cache.count >= limit, cache.value(forKey: key) == nil {
                cache.filter { _, entry in !entry.ttl.isExpired(at: instant) }
            }
            cache.insert(Entry(value: value, ttl: ttl), forKey: key)
        }
    }

    extension TTL.Store {

        public func value(forKey key: Key, at instant: Instant) -> Value? {
            guard let entry = cache.value(forKey: key) else { return nil }
            guard !entry.ttl.isExpired(at: instant) else {
                cache.removeValue(forKey: key)
                return nil
            }
            return entry.value
        }
    }

    extension TTL.Store {

        @discardableResult
        public func remove(forKey key: Key) -> Value? {
            cache.removeValue(forKey: key)?.value
        }

        public func prune(at instant: Instant) {
            cache.filter { _, entry in !entry.ttl.isExpired(at: instant) }
        }

        public func removeAll() {
            cache.removeAll()
        }
    }

    extension TTL.Store {

        public var count: Int {
            cache.count
        }

        public var isEmpty: Bool {
            cache.isEmpty
        }
    }
#endif
