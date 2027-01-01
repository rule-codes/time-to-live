import Standard_Library_Extensions_Test_Support
import Testing
import Time

@testable import Time_To_Live

@Suite
struct `TTL Tests` {
    @Suite
    struct Unit {
        @Test
        func `missing duration never expires`() throws {
            let start = Time.Instant(secondsSinceUnixEpoch: 1_000_000)
            let policy = TTL<Time.Instant>(from: start)

            #expect(policy.expiration == nil)
            #expect(!policy.isExpired(at: start))
        }
    }

    @Suite
    struct `Edge Case` {
        @Test
        func `negative duration is already expired`() throws {
            let start = Time.Instant(secondsSinceUnixEpoch: 1_000_000)
            let policy = TTL<Time.Instant>(.seconds(-1), from: start)

            #expect(policy.isExpired(at: start))
        }

        @Test
        func `a policy can end at the last instant its clock can state`() throws {
            let start = Time.Instant(secondsSinceUnixEpoch: .max - 1)
            let policy = TTL<Time.Instant>(.seconds(1), from: start)

            #expect(policy.expiration == Time.Instant(secondsSinceUnixEpoch: .max))
        }

        @Test(.hang)
        func `a policy that ends past the last instant of its clock stops the process`() async {
            await #expect(processExitsWith: .failure) {
                _ = TTL<Time.Instant>(.seconds(1), from: Time.Instant(secondsSinceUnixEpoch: .max))
            }
        }
    }

    @Suite
    struct Integration {
        @Test
        func `duration creates an expiry deadline`() throws {
            let start = Time.Instant(secondsSinceUnixEpoch: 1_000_000)
            let policy = TTL<Time.Instant>(.seconds(1), from: start)

            #expect(policy.expiration == start.advanced(by: .seconds(1)))
            #expect(!policy.isExpired(at: start))
            #expect(policy.isExpired(at: start.advanced(by: .seconds(1))))
        }

        @Test
        func `TTL is the acronym of TTL`() throws {
            let start = Time.Instant(secondsSinceUnixEpoch: 1_000_000)
            let policy: TTL<Time.Instant> = TTL(.seconds(1), from: start)

            #expect(policy.expiration == start.advanced(by: .seconds(1)))
        }
    }
}
