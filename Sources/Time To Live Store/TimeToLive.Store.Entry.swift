#if Store
    import Time_To_Live

    extension TimeToLive.Store {

        internal struct Entry: Sendable {
            let value: Value
            let ttl: TimeToLive
        }
    }
#endif
