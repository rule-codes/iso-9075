extension ISO.`9075` {
    public struct Schema: Hashable, Sendable {
        public let tables: [Table]

        public init(tables: [Table]) {
            self.tables = tables.sorted { $0.name.utf8.lexicographicallyPrecedes($1.name.utf8) }
        }
    }
}

extension ISO.`9075`.Schema: CustomStringConvertible {
    public var description: String {
        var text = ""
        text.reserveCapacity(tables.reduce(1) { $0 + $1.capacity + 1 })
        for table in tables {
            if !text.isEmpty { text += "\n" }
            table.write(into: &text)
        }
        text += "\n"
        return text
    }
}
