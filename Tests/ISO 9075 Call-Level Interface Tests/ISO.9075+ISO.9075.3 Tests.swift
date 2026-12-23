#if Interface
    import ISO_9075_Call_Level_Interface
    import Testing

    @Suite
    struct `ISO.9075+ISO.9075.3 Tests` {

        @Test
        func `the old path names the type of part 3`() {
            #expect(ISO.`9075`.Error.self == ISO.`9075`.`3`.Error.self)
            #expect(ISO.`9075`.Diagnostic.State.self == ISO.`9075`.`3`.Diagnostic.State.self)
            #expect(ISO.`9075`.Iteration.self == ISO.`9075`.`3`.Iteration.self)
            #expect(ISO.`9075`.Failure<ISO.`9075`.Error>.self == ISO.`9075`.`3`.Failure<ISO.`9075`.`3`.Error>.self)
        }
    }
#endif
