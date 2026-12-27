#if Dependency
    import Clock_Concurrency
    import Clock_Dependency
    import Dependency
    import Dependency_Test_Support
    import Testing
    import Time
    import Time_To_Live
    import Time_To_Live_Store

    @testable import Time_To_Live_Dependency

    enum `TTL.Store where Clock Tests` {}

    extension `TTL.Store where Clock Tests` {
        @Suite
        struct `TTL Store Dependency Tests` {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
            @Suite struct Integration {}
        }
    }

    extension `TTL.Store where Clock Tests`.`TTL Store Dependency Tests`.Unit {
        @Test(.timeLimit(.minutes(1)))
        func `insert expiresIn and value resolve the injected clock`() async {
            let test = Clock.Test()
            let clock = Clock.`Any`(test)
            let store = TTL<Clock.`Any`<Swift.Duration>.Instant>.Store<String, Int>()

            await withDependencies {
                $0.clock = clock
            } operation: {
                await store.insert(1, forKey: "a", expiresIn: .seconds(10))
                #expect(await store.value(forKey: "a") == 1)

                await test.advance(by: .seconds(20))
                #expect(await store.value(forKey: "a") == nil)
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `an absent duration never expires`() async {
            let test = Clock.Test()
            let clock = Clock.`Any`(test)
            let store = TTL<Clock.`Any`<Swift.Duration>.Instant>.Store<String, Int>()

            await withDependencies {
                $0.clock = clock
            } operation: {
                await store.insert(7, forKey: "eternal")

                await test.advance(by: .seconds(10_000))
                #expect(await store.value(forKey: "eternal") == 7)
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `prune drops entries expired at the injected instant`() async {
            let test = Clock.Test()
            let clock = Clock.`Any`(test)
            let store = TTL<Clock.`Any`<Swift.Duration>.Instant>.Store<String, Int>()

            await withDependencies {
                $0.clock = clock
            } operation: {
                await store.insert(1, forKey: "short", expiresIn: .seconds(10))
                await store.insert(2, forKey: "long", expiresIn: .seconds(100))

                await test.advance(by: .seconds(50))
                await store.prune()

                #expect(await store.count == 1)
                #expect(await store.value(forKey: "long") == 2)
            }
        }
    }

    extension `TTL.Store where Clock Tests`.`TTL Store Dependency Tests`.`Edge Case` {
        @Test(.timeLimit(.minutes(1)))
        func `a value can expire at the last instant the clock can state`() async {
            let test = Clock.Test()
            let store = TTL<Clock.`Any`<Swift.Duration>.Instant>.Store<String, Int>()

            await withDependencies {
                $0.clock = Clock.`Any`(test)
            } operation: {
                await store.insert(1, forKey: "a", expiresIn: Swift.Duration(attoseconds: .max))
                #expect(await store.value(forKey: "a") == 1)
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `a value that expires past the last instant of the clock stops the process`() async {
            await #expect(processExitsWith: .failure) {
                let test = Clock.Test()
                let store = TTL<Clock.`Any`<Swift.Duration>.Instant>.Store<String, Int>()

                await withDependencies {
                    $0.clock = Clock.`Any`(test)
                } operation: {
                    await test.advance(by: Swift.Duration(attoseconds: 1))
                    await store.insert(1, forKey: "a", expiresIn: Swift.Duration(attoseconds: .max))
                }
            }
        }
    }
#endif
