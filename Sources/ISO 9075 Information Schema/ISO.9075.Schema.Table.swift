extension ISO.`9075`.Schema {
    public struct Table: Hashable, Sendable {
        public let name: String
        public let columns: [Column]

        public init(name: String, columns: [Column]) {
            self.name = name
            self.columns = columns
        }
    }
}

extension ISO.`9075`.Schema.Table: CustomStringConvertible {
    public var description: String {
        (["TABLE \(ISO.`9075`.Identifier(name).delimited)"] + columns.map { "  \($0)" }).joined(separator: "\n")
    }
}
