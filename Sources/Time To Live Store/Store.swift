#if Store
    import Time_To_Live

    @available(*, deprecated, message: "Store.InMemory<Key, Value, Instant> is TTL<Instant>.Store<Key, Value>")
    public enum Store {}
#endif
