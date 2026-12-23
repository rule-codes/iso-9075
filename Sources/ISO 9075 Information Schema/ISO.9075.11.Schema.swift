extension ISO.`9075`.`11` {
    public struct Schema: Hashable, Sendable {
        public let tables: [Table]

        public init(tables: [Table]) {
            self.tables = tables.sorted { $0.name.utf8.lexicographicallyPrecedes($1.name.utf8) }
        }

        public init(columns: some Swift.Sequence<(table: String, column: Column)>) {
            var tables: [String: [Column]] = [:]
            for (table, column) in columns { tables[table, default: []].append(column) }
            self.init(tables: tables.map { Table(name: $0.key, columns: $0.value) })
        }
    }
}

extension ISO.`9075`.`11`.Schema: CustomStringConvertible {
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
