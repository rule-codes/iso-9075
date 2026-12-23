extension ISO.`9075`.`11`.Schema {
    public struct Column: Hashable, Sendable {
        public let name: String
        public let kind: ISO.`9075`.`2`.Value.Kind?
        public let nullable: Bool

        public init(name: String, kind: ISO.`9075`.`2`.Value.Kind?, nullable: Bool) {
            self.name = name
            self.kind = kind
            self.nullable = nullable
        }
    }
}

extension ISO.`9075`.`11`.Schema.Column: CustomStringConvertible {
    public var description: String {
        var text = ""
        text.reserveCapacity(capacity)
        write(into: &text)
        return text
    }
}

extension ISO.`9075`.`11`.Schema.Column {
    var capacity: Int { name.utf8.count + 2 + 1 + type.utf8.count + constraint.utf8.count }

    func write(into text: inout String) {
        ISO.`9075`.`2`.write(name, quotedBy: "\"", into: &text)
        text += " "
        text += type
        text += constraint
    }

    private var constraint: String { nullable ? "" : " NOT NULL" }

    private var type: String {
        switch kind {
        case .bool: "BOOL"
        case .int: "INT"
        case .double: "DOUBLE"
        case .text: "TEXT"
        case .blob: "BLOB"
        case .timestamp: "TIMESTAMP"
        case .uuid: "UUID"
        case .decimal: "DECIMAL"
        case .json: "JSON"
        case nil: "UNKNOWN"
        }
    }
}
