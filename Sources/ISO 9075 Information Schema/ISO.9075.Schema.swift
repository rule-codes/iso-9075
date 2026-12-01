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
        tables.map(\.description).joined(separator: "\n") + "\n"
    }
}
