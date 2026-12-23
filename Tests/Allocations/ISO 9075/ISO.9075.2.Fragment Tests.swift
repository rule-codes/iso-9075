#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import ISO_9075
    import Testing

    extension Allocations {
        @Test
        func `ISO.9075.Fragment.init(_:) keeps its segments`() {
            Self.record("ISO.`9075`.`2`.Fragment.init(_:)", expected: 1) { Benchmark.consume(ISO.`9075`.`2`.Fragment("SELECT 1")) }
        }

        @Test
        func `ISO.9075.Fragment.init(quote:) keeps its segments`() {
            Self.record("ISO.`9075`.`2`.Fragment.init(quote:)", expected: 1) { Benchmark.consume(ISO.`9075`.`2`.Fragment(quote: "name")) }
        }

        @Test
        func `ISO.9075.Fragment.init(stringLiteral:) keeps its segments`() {
            Self.record("ISO.`9075`.`2`.Fragment.init(stringLiteral:)", expected: 1) {
                Benchmark.consume(ISO.`9075`.`2`.Fragment(stringLiteral: "SELECT 1"))
            }
        }

        @Test
        func `ISO.9075.Fragment.StringInterpolation.init(literalCapacity:interpolationCount:) reserves its segments and text`() {
            Self.record("ISO.`9075`.`2`.Fragment.StringInterpolation.init(literalCapacity:interpolationCount:)", expected: 2) {
                Benchmark.consume(ISO.`9075`.`2`.Fragment.StringInterpolation(literalCapacity: 32, interpolationCount: 1))
            }
        }
    }
#endif
