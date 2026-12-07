#if Dependencies
    public import Clock_Concurrency
    import Clock_Dependency
    import Dependency
    import Time
    public import Time_To_Live

    extension TimeToLive where Instant == Clock.`Any`<Swift.Duration>.Instant {

        public func isExpired() -> Bool {
            @Dependency(\.clock) var clock
            return self.isExpired(at: clock.now)
        }
    }
#endif
