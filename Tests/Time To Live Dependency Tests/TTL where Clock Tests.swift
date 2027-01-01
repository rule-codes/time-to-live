#if Dependency
    import Clock_Concurrency
    import Clock_Dependency
    import Dependency
    import Dependency_Test_Support
    import Standard_Library_Extensions_Test_Support
    import Testing
    import Time
    import Time_To_Live

    @testable import Time_To_Live_Dependency

    enum `TTL where Clock Tests` {}

    extension `TTL where Clock Tests` {
        @Suite
        struct `TTL Dependency Tests` {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
            @Suite struct Integration {}
        }
    }

    extension `TTL where Clock Tests`.`TTL Dependency Tests`.Unit {
        @Test(.hang)
        func `the injected clock supplies the current instant`() async {
            let test = Clock.Test()
            let clock = Clock.`Any`(test)
            let start = clock.now
            let policy = TTL<Clock.`Any`<Swift.Duration>.Instant>(.seconds(5), from: start)

            await withDependencies {
                $0.clock = clock
            } operation: {
                #expect(!policy.isExpired())
                await test.advance(by: .seconds(5))
                #expect(policy.isExpired())
            }
        }
    }

    extension `TTL where Clock Tests`.`TTL Dependency Tests`.`Edge Case` {
        @Test
        func `an absent duration remains unexpired`() {
            let test = Clock.Test()
            let clock = Clock.`Any`(test)
            let policy = TTL<Clock.`Any`<Swift.Duration>.Instant>(from: clock.now)

            withDependencies {
                $0.clock = clock
            } operation: {
                #expect(!policy.isExpired())
            }
        }
    }
#endif
