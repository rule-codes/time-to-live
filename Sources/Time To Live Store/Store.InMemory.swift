import Cache
public import Cardinal
import Lock
public import Time_To_Live

extension Store {

    public struct InMemory<
        Key: Hashable & Sendable,
        Value: Sendable,
        Instant: Swift.InstantProtocol
    >: Sendable {
        private let cache: Lock<Cache<Key, Entry>.Bounded>

        /// A store that holds `capacity` entries. Traps unless `capacity` is positive.
        public init(capacity: Cardinal = 1000) {
            self.cache = Lock(Cache<Key, Entry>.Bounded(capacity: capacity))
        }
    }
}

extension Store.InMemory {

    /// Inserts a value without knowing the current instant: when the store is full, the oldest
    /// entry is evicted even if it is live and an expired one still holds a slot. Prefer
    /// ``insert(_:forKey:ttl:at:)``.
    public func insert(_ value: Value, forKey key: Key, ttl: TTL<Instant>) {
        cache.withLock { $0.insert(Entry(value: value, ttl: ttl), forKey: key) }
    }

    /// Inserts a value at `instant`: when the store is full, entries expired at `instant` are
    /// removed first, so a live entry is evicted only when no expired one holds a slot.
    public func insert(_ value: Value, forKey key: Key, ttl: TTL<Instant>, at instant: Instant) {
        cache.withLock { cache in
            if cache.count >= Int(clamping: cache.capacity), cache.value(forKey: key) == nil {
                cache.filter { _, entry in !entry.ttl.isExpired(at: instant) }
            }
            cache.insert(Entry(value: value, ttl: ttl), forKey: key)
        }
    }
}

extension Store.InMemory {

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

extension Store.InMemory {

    @discardableResult
    public func removeValue(forKey key: Key) -> Value? {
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

extension Store.InMemory {

    public var count: Int {
        cache.withLock { $0.count }
    }

    public var isEmpty: Bool {
        cache.withLock { $0.isEmpty }
    }
}
