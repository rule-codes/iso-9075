extension ISO.`9075`.Schema {
    public struct Column: Hashable, Sendable {
        public let name: String
        public let kind: ISO.`9075`.Value.Kind?
        public let nullable: Bool

        public init(name: String, kind: ISO.`9075`.Value.Kind?, nullable: Bool) {
            self.name = name
            self.kind = kind
            self.nullable = nullable
        }
    }
}

extension ISO.`9075`.Schema.Column: CustomStringConvertible {
    public var description: String {
        "\(ISO.`9075`.Identifier(name).delimited) \(kind.map { "\($0)".uppercased() } ?? "UNKNOWN")\(nullable ? "" : " NOT NULL")"
    }
}
