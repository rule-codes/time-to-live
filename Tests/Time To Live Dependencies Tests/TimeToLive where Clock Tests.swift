#if Dependencies
    import Clock_Concurrency
    import Clock_Dependency
    import Dependency
    import Dependency_Test_Support
    import Testing
    import Time
    import Time_To_Live

    @testable import Time_To_Live_Dependencies

    enum `TimeToLive where Clock Tests` {}

    extension `TimeToLive where Clock Tests` {
        @Suite
        struct `TimeToLive Dependencies Tests` {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
            @Suite struct Integration {}
        }
    }

    extension `TimeToLive where Clock Tests`.`TimeToLive Dependencies Tests`.Unit {
        @Test
        func `the injected clock supplies the current instant`() async {
            let test = Clock.Test()
            let clock = Clock.`Any`(test)
            let start = clock.now
            let policy = TimeToLive<Clock.`Any`<Swift.Duration>.Instant>(.seconds(5), from: start)

            await withDependencies {
                $0.clock = clock
            } operation: {
                #expect(!policy.isExpired())
                await test.advance(by: .seconds(5))
                #expect(policy.isExpired())
            }
        }
    }

    extension `TimeToLive where Clock Tests`.`TimeToLive Dependencies Tests`.`Edge Case` {
        @Test
        func `an absent duration remains unexpired`() {
            let test = Clock.Test()
            let clock = Clock.`Any`(test)
            let policy = TimeToLive<Clock.`Any`<Swift.Duration>.Instant>(from: clock.now)

            withDependencies {
                $0.clock = clock
            } operation: {
                #expect(!policy.isExpired())
            }
        }
    }
#endif
