#if Dependencies
    public import Clock_Concurrency
    import Dependencies
    public import Time
    public import Time_To_Live
    public import Time_To_Live_Store

    extension TimeToLive.Store where Instant == Clock.`Any`<Time::Duration>.Instant {

        public func insert(
            _ value: Value,
            forKey key: Key,
            expiresIn duration: Time::Duration? = nil
        ) {
            @Dependency(\.clock) var clock
            let now = clock.now
            insert(value, forKey: key, ttl: TimeToLive(duration, from: now), at: now)
        }

        public func value(forKey key: Key) -> Value? {
            @Dependency(\.clock) var clock
            return value(forKey: key, at: clock.now)
        }

        public func prune() {
            @Dependency(\.clock) var clock
            prune(at: clock.now)
        }
    }
#endif
