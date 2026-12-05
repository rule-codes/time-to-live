import Testing
import Time

@testable import Time_To_Live

@Suite
struct `TimeToLive Tests` {
    @Suite
    struct Unit {
        @Test
        func `missing duration never expires`() throws {
            let start = Time.Instant(secondsSinceUnixEpoch: 1_000_000)
            let policy = TimeToLive<Time.Instant>(from: start)

            #expect(policy.expiration == nil)
            #expect(!policy.isExpired(at: start))
        }
    }

    @Suite
    struct `Edge Case` {
        @Test
        func `negative duration is already expired`() throws {
            let start = Time.Instant(secondsSinceUnixEpoch: 1_000_000)
            let policy = TimeToLive<Time.Instant>(.seconds(-1), from: start)

            #expect(policy.isExpired(at: start))
        }
    }

    @Suite
    struct Integration {
        @Test
        func `duration creates an expiry deadline`() throws {
            let start = Time.Instant(secondsSinceUnixEpoch: 1_000_000)
            let policy = TimeToLive<Time.Instant>(.seconds(1), from: start)

            #expect(policy.expiration == start.advanced(by: .seconds(1)))
            #expect(!policy.isExpired(at: start))
            #expect(policy.isExpired(at: start.advanced(by: .seconds(1))))
        }

        @Test
        func `TTL is the acronym of TimeToLive`() throws {
            let start = Time.Instant(secondsSinceUnixEpoch: 1_000_000)
            let policy: TTL<Time.Instant> = TimeToLive(.seconds(1), from: start)

            #expect(policy.expiration == start.advanced(by: .seconds(1)))
        }
    }
}
