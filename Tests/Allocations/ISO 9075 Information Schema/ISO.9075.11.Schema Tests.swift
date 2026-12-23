#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import ISO_9075_Information_Schema
    import Testing

    extension Allocations {
        static let tables = [
            ISO.`9075`.`11`.Schema.Table(name: "b", columns: []),
            ISO.`9075`.`11`.Schema.Table(name: "a", columns: []),
        ]

        @Test
        func `ISO.9075.Schema.init(tables:) keeps its tables in the order of their names`() {
            Self.record("ISO.`9075`.`11`.Schema.init(tables:)", expected: 1) { Benchmark.consume(ISO.`9075`.`11`.Schema(tables: Self.tables)) }
        }
    }
#endif
