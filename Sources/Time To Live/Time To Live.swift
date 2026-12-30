@frozen
public struct `Time To Live`<Instant: Swift.InstantProtocol> where Instant: Sendable {

    public let expiration: Instant?
}

extension `Time To Live` {

    @inlinable
    public init(_ duration: Instant.Duration? = nil, from start: Instant) {
        self.expiration = duration.map { start.advanced(by: $0) }
    }

    @inlinable
    public func isExpired(at instant: Instant) -> Bool {
        guard let expiration else { return false }
        return instant >= expiration
    }
}

extension `Time To Live`: Swift.Equatable where Instant: Swift.Equatable {}
extension `Time To Live`: Swift.Hashable where Instant: Swift.Hashable {}
