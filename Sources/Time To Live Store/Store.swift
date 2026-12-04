#if Store
    public import Time_To_Live

    @available(*, deprecated, message: "Store.InMemory<Key, Value, Instant> is TimeToLive<Instant>.Store<Key, Value>")
    public enum Store {}

    @available(*, deprecated)
    extension Store {

        @available(*, deprecated, message: "rewrite: TimeToLive<$2>.Store<$0, $1>")
        public typealias InMemory<
            Key: Hashable & Sendable,
            Value: Sendable,
            Instant: Swift.InstantProtocol
        > = TimeToLive<Instant>.Store<Key, Value>
    }
#endif
