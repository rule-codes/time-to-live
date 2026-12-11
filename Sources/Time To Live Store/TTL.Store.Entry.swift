#if Store
    public import Time_To_Live

    extension TTL.Store {

        @usableFromInline
        internal struct Entry: Sendable {
            let value: Value
            let ttl: TTL<Instant>
        }
    }
#endif
