extension ISO.`9075`.`11`.Schema {
    public struct Table: Hashable, Sendable {
        public let name: String
        public let columns: [Column]

        public init(name: String, columns: [Column]) {
            self.name = name
            self.columns = columns
        }
    }
}

extension ISO.`9075`.`11`.Schema.Table: CustomStringConvertible {
    public var description: String {
        var text = ""
        text.reserveCapacity(capacity)
        write(into: &text)
        return text
    }
}

extension ISO.`9075`.`11`.Schema.Table {
    private static let head = "TABLE "
    private static let indent = "\n  "

    var capacity: Int {
        columns.reduce(Self.head.utf8.count + name.utf8.count + 2) { $0 + Self.indent.utf8.count + $1.capacity }
    }

    func write(into text: inout String) {
        text += Self.head
        ISO.`9075`.`2`.write(name, quotedBy: "\"", into: &text)
        for column in columns {
            text += Self.indent
            column.write(into: &text)
        }
    }
}
